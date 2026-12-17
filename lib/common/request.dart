import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_signature.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' show join;

class _DirectSubscriptionHttpOverrides extends HttpOverrides {}

class Request {
  static const _releasesPerPage = 100;
  static const _releasePages = 5;

  late final Dio dio;
  late final Dio _clashDio;
  late final Dio _onboardingDio = _downloadDio(
    () => _DirectSubscriptionHttpOverrides().createHttpClient(
      SecurityContext.defaultContext,
    ),
    findProxy: (_) => 'DIRECT',
  );
  final _pinnedDios = <String, Dio>{};

  /// Refuses an untrusted certificate even with the certificate check turned
  /// off, because what it fetches is installed, on Windows as administrator.
  @visibleForTesting
  late final Dio releaseDio;
  @visibleForTesting
  String updatePublicKey;
  String? userAgent;

  ProviderReader? _read;

  void attach(ProviderReader read) {
    _read = read;
  }

  Request({this.updatePublicKey = updateSigningPublicKey}) {
    dio = Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    _clashDio = _downloadDio(HttpClient.new);
    releaseDio = Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    releaseDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        return HttpClient()
          ..badCertificateCallback = ((_, _, _) => false)
          ..findProxy = _findProxy;
      },
    );
  }

  /// The route subscription downloads take, through the tunnel when it runs.
  String proxyFor(Uri uri) => _findProxy(uri);

  Dio _downloadDio(
    HttpClient Function() createHttpClient, {
    ValidateCertificate? validateCertificate,
    String Function(Uri)? findProxy,
  }) {
    return Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = createHttpClient();
          client.findProxy = (Uri uri) {
            client.userAgent = globalState.ua;
            return (findProxy ?? _findProxy)(uri);
          };
          return client;
        },
        validateCertificate: validateCertificate,
      );
  }

  /// A paired panel's subscriptions come from behind the certificate pinned
  /// for it, which the system may not trust.
  Future<Dio> _downloaderFor(Uri uri) async {
    final pin = panelPinFor(await preferences.getPanelServers(), uri);
    if (pin.isEmpty) {
      return _clashDio;
    }
    return _pinnedDios[pin] ??= _downloadDio(
      () => panelHttpClient(pin),
      validateCertificate: (certificate, _, _) =>
          certificateMatchesPin(certificate, pin),
    );
  }

  String _findProxy(Uri uri) {
    final read = _read;
    if (read == null) {
      return 'DIRECT';
    }
    return FlClashHttpOverrides.findProxyForReader(read, uri);
  }

  Future<Response<T>> _download<T>(
    String url,
    ResponseType responseType, {
    bool directOnboarding = false,
  }) async {
    final target = downloadTarget(url);
    final cancelToken = CancelToken();
    final downloader = directOnboarding
        ? _onboardingDio
        : await _downloaderFor(target.uri);
    return downloader
        .getUri<T>(
          target.uri,
          options: Options(responseType: responseType, headers: target.headers),
          cancelToken: cancelToken,
        )
        .timeout(
          downloadTimeoutDuration,
          onTimeout: () {
            cancelToken.cancel();
            throw DioException.receiveTimeout(
              timeout: downloadTimeoutDuration,
              requestOptions: RequestOptions(path: url),
            );
          },
        );
  }

  Future<Response<Uint8List>> getFileResponseForUrl(
    String url, {
    bool directOnboarding = false,
  }) async {
    try {
      return await _download<Uint8List>(
        url,
        ResponseType.bytes,
        directOnboarding: directOnboarding,
      );
    } catch (e) {
      commonPrint.log(
        'getFileResponseForUrl error ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      rethrow;
    }
  }

  Future<Response<String>> getTextResponseForUrl(String url) async {
    try {
      return await _download<String>(url, ResponseType.plain);
    } catch (e) {
      commonPrint.log(
        'getTextResponseForUrl error ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      rethrow;
    }
  }

  /// Null when this build is current; throws when GitHub cannot be asked.
  Future<Map<String, dynamic>?> checkForUpdate(UpdateChannel channel) async {
    final Map<String, dynamic> release;
    try {
      release = await newestRelease(channel);
    } on NoReleaseException {
      return null;
    }
    final remote = ReleaseVersion.tryParse(release['tag_name'] as String);
    final installed = installedReleaseVersion(globalState.packageInfo.version);
    return remote != null && remote.line == appReleaseLine && remote > installed
        ? release
        : null;
  }

  Future<Map<String, dynamic>> newestRelease(UpdateChannel channel) {
    final stable = channel == UpdateChannel.stable;
    // GitHub's latest release is always the standard edition's.
    return stable && appReleaseLine == ReleaseLine.dev
        ? latestRelease()
        : newestOfAllReleases(stable: stable);
  }

  /// `releases/latest` never names a prerelease, so this reads the list. The
  /// feed answers without the hourly API quota but carries no release body,
  /// and holds only GitHub's ten newest entries, so each can be probed.
  Future<Map<String, dynamic>> newestOfAllReleases({
    bool stable = false,
  }) async {
    try {
      for (var page = 1; page <= _releasePages; page++) {
        final response = await dio.get<List<dynamic>>(
          'https://api.github.com/repos/$repository/releases',
          queryParameters: {'per_page': _releasesPerPage, 'page': page},
          options: Options(responseType: ResponseType.json),
        );
        final listed = response.data!;
        final releases = {
          for (final release in listed)
            if (release case {'draft': false, 'tag_name': final String tag})
              tag: release as Map<String, dynamic>,
        };
        for (final tag in _candidates(releases.keys, stable)) {
          if (releases[tag] case {
            'assets': final List<dynamic> assets,
          } when _namesChecksums(assets, tag)) {
            return releases[tag]!;
          }
        }
        if (listed.length < _releasesPerPage) {
          break;
        }
      }
      throw NoReleaseException('No ${appReleaseLine.name} release in the list');
    } on DioException catch (error) {
      commonPrint.log(
        'release list API failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
    final response = await dio.get<String>(
      'https://github.com/$repository/releases.atom',
      options: Options(responseType: ResponseType.plain),
    );
    for (final tag in _candidates(
      releaseTagsOfFeed(response.data ?? ''),
      stable,
    )) {
      if (await _hasChecksums(tag)) return {'tag_name': tag};
    }
    throw NoReleaseException('No ${appReleaseLine.name} release in the feed');
  }

  Iterable<String> _candidates(Iterable<String> tags, bool stable) =>
      releaseTagsNewestFirst(tags, appReleaseLine).where(
        (tag) =>
            namesReleaseFiles(tag) &&
            !(stable && ReleaseVersion.tryParse(tag)!.isPrerelease),
      );

  bool _namesChecksums(List<dynamic> assets, String tag) {
    final name = updateChecksumsName(tag);
    return assets.any((asset) => asset is Map && asset['name'] == name);
  }

  /// The feed lists bare tags too, such as one whose release is still building.
  Future<bool> _hasChecksums(String tag) async {
    try {
      await dio.headUri<void>(
        releaseAssetUri(tag, updateChecksumsName(tag)),
        options: Options(
          followRedirects: false,
          validateStatus: (status) => status != null && status < 400,
        ),
      );
      return true;
    } on DioException catch (error) {
      if (error.response?.statusCode == HttpStatus.notFound) return false;
      rethrow;
    }
  }

  /// The release page redirect still answers once the hourly API quota is spent.
  Future<Map<String, dynamic>> latestRelease() async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        'https://api.github.com/repos/$repository/releases/latest',
        options: Options(responseType: ResponseType.json),
      );
      return response.data!;
    } on DioException catch (error) {
      commonPrint.log(
        'latest release API failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
    final response = await dio.get<void>(
      'https://github.com/$repository/releases/latest',
      options: Options(
        followRedirects: false,
        validateStatus: (status) => status != null && status < 400,
      ),
    );
    final location = response.headers.value(HttpHeaders.locationHeader);
    final segments = Uri.tryParse(location ?? '')?.pathSegments ?? const [];
    final tagIndex = segments.indexOf('tag') + 1;
    if (tagIndex == 0 || tagIndex >= segments.length) {
      throw FormatException('No release tag in the redirect', location);
    }
    return {'tag_name': segments[tagIndex]};
  }

  /// [keepSignedChecksums] leaves the signed listing beside the file, for
  /// the Windows Helper to check again before it runs the installer.
  Future<String> downloadVerifiedRelease({
    required String tag,
    required String name,
    required String directory,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
    Duration? timeout,
    bool keepSignedChecksums = false,
    Uri Function(String tag, String name) assetUri = releaseAssetUri,
  }) async {
    if (timeout != null) {
      final token = cancelToken ?? CancelToken();
      return downloadVerifiedRelease(
        tag: tag,
        name: name,
        directory: directory,
        onReceiveProgress: onReceiveProgress,
        cancelToken: token,
        keepSignedChecksums: keepSignedChecksums,
        assetUri: assetUri,
      ).timeout(
        timeout,
        onTimeout: () {
          token.cancel();
          throw DioException.receiveTimeout(
            timeout: timeout,
            requestOptions: RequestOptions(path: name),
          );
        },
      );
    }
    final checksums = updateChecksumsName(tag);
    final sums = await _releaseFile(
      checksums,
      () => releaseDio.getUri<List<int>>(
        assetUri(tag, checksums),
        options: Options(responseType: ResponseType.bytes),
        cancelToken: cancelToken,
      ),
    );
    final sumsBytes = sums.data ?? const <int>[];
    final signature = await _verifyChecksums(
      tag,
      sumsBytes,
      cancelToken,
      assetUri,
    );
    final expected = releaseChecksum(utf8.decode(sumsBytes), name);
    if (expected == null) {
      throw ReleaseFileMissingException(name);
    }
    if (keepSignedChecksums) {
      await File(join(directory, checksums)).writeAsBytes(sumsBytes);
      await File(
        join(directory, updateSignatureName(tag)),
      ).writeAsString(signature);
    }
    final path = join(directory, name);
    final uri = assetUri(tag, name);
    await _releaseFile(name, () async {
      if (app case final android?) {
        await android.downloadFile(
          uri,
          path,
          title: name,
          onReceiveProgress: onReceiveProgress ?? (_, _) {},
          cancelToken: cancelToken ?? CancelToken(),
        );
      } else {
        await releaseDio.downloadUri(
          uri,
          path,
          onReceiveProgress: onReceiveProgress,
          cancelToken: cancelToken,
        );
      }
    });
    if (await fileSha256(path) != expected) {
      throw ReleaseNotVerifiedException(name);
    }
    return path;
  }

  // Not ReleaseFileMissing: its release page link serves the unverified file.
  Future<String> _verifyChecksums(
    String tag,
    List<int> sums,
    CancelToken? cancelToken,
    Uri Function(String tag, String name) assetUri,
  ) async {
    final name = updateSignatureName(tag);
    final Response<String> signature;
    try {
      signature = await releaseDio.getUri<String>(
        assetUri(tag, name),
        options: Options(responseType: ResponseType.plain),
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == HttpStatus.notFound) {
        throw ReleaseNotVerifiedException(name);
      }
      rethrow;
    }
    final text = signature.data ?? '';
    final verified = await verifyReleaseChecksums(
      sums,
      text,
      publicKey: updatePublicKey,
    );
    if (!verified) {
      throw ReleaseNotVerifiedException(name);
    }
    return text;
  }
}

/// GitHub answered, with nothing of this edition on the channel.
final class NoReleaseException extends FormatException {
  const NoReleaseException(super.message);
}

// DownloadManager reports an HTTP failure by its status code.
Future<T> _releaseFile<T>(String name, Future<T> Function() fetch) async {
  try {
    return await fetch();
  } on DioException catch (error) {
    if (error.response?.statusCode == HttpStatus.notFound) {
      throw ReleaseFileMissingException(name);
    }
    rethrow;
  } on SystemDownloadException catch (error) {
    if (error.reason == HttpStatus.notFound) {
      throw ReleaseFileMissingException(name);
    }
    rethrow;
  }
}

final request = Request();

final _feedLink = RegExp(r'<link\b[^>]*\bhref="([^"]+)"');

@visibleForTesting
Iterable<String> releaseTagsOfFeed(String feed) sync* {
  for (final match in _feedLink.allMatches(feed)) {
    final segments = Uri.tryParse(match[1]!)?.pathSegments ?? const [];
    final tagIndex = segments.indexOf('tag') + 1;
    if (tagIndex > 0 && tagIndex < segments.length) {
      yield segments[tagIndex];
    }
  }
}

/// Some subscription servers send a gzip or zlib body without saying so in
/// Content-Encoding, which is the only signal dart:io decompresses on.
Uint8List decompressUnlabeled(Uint8List bytes) {
  final codec = switch (bytes) {
    [0x1f, 0x8b, ...] => gzip,
    [0x78, final flags, ...] when (0x78 << 8 | flags) % 31 == 0 => zlib,
    _ => null,
  };
  if (codec == null) {
    return bytes;
  }
  try {
    return Uint8List.fromList(codec.decode(bytes));
  } on FormatException {
    return bytes;
  }
}

/// dart:io turns [Uri.userInfo] into Basic credentials still percent-encoded.
@visibleForTesting
({Uri uri, Map<String, Object> headers}) downloadTarget(String url) {
  final uri = url.webUri ?? Uri.parse(url);
  if (uri.userInfo.isEmpty) {
    return (uri: uri, headers: const {});
  }
  final credentials = uri.userInfo.split(':').map(_decodeUserInfo).join(':');
  return (
    uri: uri.replace(userInfo: ''),
    headers: {
      HttpHeaders.authorizationHeader:
          'Basic ${base64.encode(utf8.encode(credentials))}',
    },
  );
}

String _decodeUserInfo(String value) {
  try {
    return Uri.decodeComponent(value);
  } on ArgumentError {
    return value;
  } on FormatException {
    // Bytes that are not UTF-8: Uri.parse has already escaped stray '%'.
    return value;
  }
}

String? getFileNameForDisposition(String? disposition) {
  if (disposition == null) return null;
  final parseValue = HeaderValue.parse(disposition);
  final parameters = parseValue.parameters;
  final fileNamePointKey = parameters.keys.firstWhere(
    (key) => key == 'filename*',
    orElse: () => '',
  );
  if (fileNamePointKey.isNotEmpty) {
    final res = parameters[fileNamePointKey]?.split("''") ?? [];
    if (res.length >= 2) {
      try {
        return Uri.decodeComponent(res[1]);
      } on FormatException {
        // Bytes that are not UTF-8, as from ISO-8859-1: use filename instead.
      } on ArgumentError {
        // A '%' that starts no escape.
      }
    }
  }
  final fileNameKey = parameters.keys.firstWhere(
    (key) => key == 'filename',
    orElse: () => '',
  );
  if (fileNameKey.isEmpty) return null;
  return parameters[fileNameKey];
}
