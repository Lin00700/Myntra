import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:fl_clash/common/exposure_probe.dart';
import 'package:flutter/foundation.dart';

typedef BrowserCheckTexts = ({
  String title,
  String running,
  String done,
  String failed,
});

/// A part of the fingerprint that contradicts itself or was tampered with, as
/// noise from a privacy extension or an edited value leaves it.
enum BrowserQuirk {
  canvas,
  audio,
  gpu,
  screen,
  hardware,
  userAgent,
  timeZone,
  language,
  automation,
}

/// What the default browser shows every site it opens.
@immutable
class BrowserFingerprint {
  const BrowserFingerprint({
    this.userAgent,
    this.languages = const [],
    this.timeZone,
    this.screen,
    this.cores,
    this.memory,
    this.gpu,
    this.canvas,
    this.audio,
    this.fonts,
    this.macFonts = 0,
    this.windowsFonts = 0,
    this.chinaFonts = 0,
    this.platform,
    this.quirks = const {},
    this.automated = false,
    this.v4,
    this.v6,
    this.webRtc = const [],
    this.resolver,
  });

  /// Reads what the page sent, which any program on this machine could have
  /// sent in its place: every field is checked and cut to a length.
  /// The headers are what the browser told the server, which has to agree with
  /// what it told the page.
  factory BrowserFingerprint.fromJson(
    Map<String, dynamic> json, {
    String? userAgentHeader,
    String? languageHeader,
  }) {
    String? text(String key) => switch (json[key]) {
      final String value when value.trim().isNotEmpty => _clip(value.trim()),
      _ => null,
    };
    num? number(String key) => switch (json[key]) {
      final num value when value.isFinite && value > 0 => value,
      _ => null,
    };
    List<String> list(String key) => [
      if (json[key] case final List<Object?> values)
        for (final value in values.take(_maxItems))
          if (value is String && value.isNotEmpty) _clip(value),
    ];
    String? address(String? value) =>
        value == null ? null : InternetAddress.tryParse(value)?.address;
    final userAgent = text('userAgent');
    final languages = list('languages');
    final named = list('quirks').toSet();
    final sentLanguage = languageHeader?.split(RegExp('[,;]')).first.trim();
    return BrowserFingerprint(
      userAgent: userAgent,
      languages: languages,
      platform: text('platform'),
      macFonts: number('macFonts')?.toInt() ?? 0,
      windowsFonts: number('windowsFonts')?.toInt() ?? 0,
      chinaFonts: number('chinaFonts')?.toInt() ?? 0,
      quirks: {
        for (final quirk in BrowserQuirk.values)
          if (named.contains(quirk.name)) quirk,
        if (userAgent != null &&
            userAgentHeader != null &&
            _clip(userAgentHeader.trim()) != userAgent)
          BrowserQuirk.userAgent,
        if (languages.isNotEmpty &&
            sentLanguage != null &&
            sentLanguage.isNotEmpty &&
            sentLanguage.toLowerCase() != languages.first.toLowerCase())
          BrowserQuirk.language,
      },
      timeZone: text('timeZone'),
      screen: text('screen'),
      cores: number('cores')?.toInt(),
      memory: number('memory'),
      gpu: text('gpu'),
      canvas: text('canvas'),
      audio: text('audio'),
      fonts: number('fonts')?.toInt(),
      automated: json['automated'] == true,
      v4: address(text('v4')),
      v6: address(text('v6')),
      webRtc: [
        for (final value in list('webRtc'))
          if (InternetAddress.tryParse(value) case final parsed?
              when _isPublic(parsed))
            parsed.address,
      ],
      resolver: address(text('resolver')),
    );
  }

  static const _maxItems = 16;
  static const _maxLength = 300;

  final String? userAgent;
  final List<String> languages;
  final String? timeZone;
  final String? screen;
  final int? cores;
  final num? memory;
  final String? gpu;
  final String? canvas;
  final String? audio;
  final int? fonts;

  /// How many of the fonts only that system ships were found.
  final int macFonts;
  final int windowsFonts;

  /// How many came with a Chinese system or a Chinese office suite.
  final int chinaFonts;
  final String? platform;
  final Set<BrowserQuirk> quirks;
  final bool automated;
  final String? v4;
  final String? v6;

  /// The public addresses a call from this browser would hand the other side.
  final List<String> webRtc;
  final String? resolver;

  static String _clip(String value) =>
      value.length <= _maxLength ? value : value.substring(0, _maxLength);

  static bool _isPublic(InternetAddress address) {
    final bytes = address.rawAddress;
    if (address.isLoopback || address.isLinkLocal || address.isMulticast) {
      return false;
    }
    if (bytes.length != 4) return bytes[0] & 0xfe != 0xfc;
    return switch (bytes) {
      [0 || 10, ...] => false,
      [172, >= 16 && < 32, ...] => false,
      [192, 168, ...] => false,
      [198, 18 || 19, ...] => false,
      [100, >= 64 && < 128, ...] => false,
      _ => true,
    };
  }
}

/// Serves one page on this machine for the default browser to open; the page
/// reads what a site could and posts it back once.
class BrowserCheck {
  BrowserCheck._(this._server, this._token, this._page);

  static const _maxBodyBytes = 64 * 1024;

  final HttpServer _server;
  final String _token;
  final String _page;
  final _result = Completer<BrowserFingerprint?>();

  Uri get address => Uri(
    scheme: 'http',
    host: InternetAddress.loopbackIPv4.address,
    port: _server.port,
    path: '/$_token',
  );

  /// Null if [close] comes first.
  Future<BrowserFingerprint?> get result => _result.future;

  static Future<BrowserCheck> start(
    BrowserCheckTexts texts, {
    String? script,
    String? resolverProbe,
  }) async {
    final random = Random.secure();
    final token = base64Url
        .encode([for (var i = 0; i < 16; i++) random.nextInt(256)])
        .replaceAll('=', '');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final check = BrowserCheck._(
      server,
      token,
      _pageOf(
        texts,
        script ?? pageScript,
        resolverProbe ?? freshResolverProbe(),
        token,
      ),
    );
    server.listen((request) => check._serve(request), onError: (_) {});
    return check;
  }

  Future<void> close() {
    if (!_result.isCompleted) _result.complete(null);
    return _server.close(force: true);
  }

  void _serve(HttpRequest request) {
    unawaited(
      _handle(request).catchError(
        (Object _) => request.response.close().catchError((Object _) {}),
      ),
    );
  }

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    response.headers
      ..set(HttpHeaders.cacheControlHeader, 'no-store')
      ..set('Referrer-Policy', 'no-referrer')
      ..set('X-Content-Type-Options', 'nosniff')
      ..set(
        'Content-Security-Policy',
        "default-src 'none'; style-src 'nonce-$_token'; "
            "script-src 'nonce-$_token'; "
            "connect-src 'self' https://api4.ipify.org https://api6.ipify.org "
            "https://*.edns.ip-api.com; base-uri 'none'; "
            "form-action 'none'; frame-ancestors 'none'",
      );
    // A site that points its own name at this machine still names itself here.
    final known =
        request.headers.value(HttpHeaders.hostHeader) == address.authority &&
        request.uri.path == '/$_token' &&
        !_result.isCompleted;
    if (!known) {
      response.statusCode = HttpStatus.notFound;
      return response.close();
    }
    switch (request.method) {
      case 'GET':
        response.headers.contentType = ContentType.html;
        response.write(_page);
        return response.close();
      case 'POST':
        final fingerprint = await _read(request);
        response.statusCode = fingerprint == null
            ? HttpStatus.badRequest
            : HttpStatus.noContent;
        await response.close();
        if (fingerprint != null && !_result.isCompleted) {
          _result.complete(fingerprint);
        }
      default:
        response.statusCode = HttpStatus.methodNotAllowed;
        return response.close();
    }
  }

  Future<BrowserFingerprint?> _read(HttpRequest request) async {
    final bytes = <int>[];
    await for (final chunk in request) {
      bytes.addAll(chunk);
      if (bytes.length > _maxBodyBytes) return null;
    }
    try {
      final json = jsonDecode(utf8.decode(bytes));
      return json is Map<String, dynamic>
          ? BrowserFingerprint.fromJson(
              json,
              userAgentHeader: request.headers.value(
                HttpHeaders.userAgentHeader,
              ),
              languageHeader: request.headers.value(
                HttpHeaders.acceptLanguageHeader,
              ),
            )
          : null;
    } on FormatException {
      return null;
    }
  }

  static String _pageOf(
    BrowserCheckTexts texts,
    String script,
    String resolverProbe,
    String nonce,
  ) {
    const escape = HtmlEscape();
    final settings = jsonEncode({
      'resolver': resolverProbe,
      'done': texts.done,
      'failed': texts.failed,
    }).replaceAll('<', r'\u003c');
    return '''
<!doctype html>
<html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escape.convert(texts.title)}</title>
<style nonce="$nonce">
html{height:100%;color-scheme:light dark}
body{height:100%;margin:0;display:grid;place-content:center;justify-items:center;text-align:center;font-family:system-ui,sans-serif;background:light-dark(#e6eff8,#0f1622);color:light-dark(#1b2738,#e8eff8)}
h1{font-size:1.6rem;margin:0 0 .6rem}
p{margin:0;opacity:.8}
</style></head>
<body><h1>${escape.convert(texts.title)}</h1><p id="state" role="status">${escape.convert(texts.running)}</p>
<script nonce="$nonce">const settings = $settings;
$script</script></body></html>''';
  }
}

@visibleForTesting
const pageScript = r'''
const quietly = async (read) => {
  try { return await read(); } catch { return null; }
};
const within = (ms, promise) =>
  Promise.race([promise, new Promise((resolve) => setTimeout(resolve, ms, null))]);
const get = (url) =>
  within(7000, quietly(async () => (await fetch(url, {cache: 'no-store'})).text()));
const digest = async (bytes) => {
  const hash = await crypto.subtle.digest('SHA-256', bytes);
  return [...new Uint8Array(hash)].slice(0, 6)
    .map((byte) => byte.toString(16).padStart(2, '0')).join('');
};

// What a script put in a browser function's place shows its own source.
const isNative = (value) =>
  typeof value !== 'function' ||
  /\[native code\]/.test(Function.prototype.toString.call(value));
const isEdited = (type, name) => {
  const found = type && Object.getOwnPropertyDescriptor(type.prototype, name);
  return !!found && !isNative(found.get || found.value);
};
const isOwn = (name) => Object.prototype.hasOwnProperty.call(navigator, name);
const isNavigatorEdited = (...names) =>
  names.some((name) => isOwn(name) || isEdited(window.Navigator, name));

const isCanvasOdd = () => {
  const context = document.createElement('canvas').getContext('2d');
  if (!context) return true;
  context.fillStyle = 'rgb(255, 102, 0)';
  context.fillRect(0, 0, 32, 32);
  const color = [255, 102, 0, 255];
  return context.getImageData(0, 0, 32, 32).data.some((value, i) => value !== color[i % 4]) ||
    isEdited(window.HTMLCanvasElement, 'toDataURL') ||
    isEdited(window.CanvasRenderingContext2D, 'getImageData');
};

const isAudioOdd = () => {
  const buffer = new OfflineAudioContext(1, 256, 44100).createBuffer(1, 256, 44100);
  buffer.getChannelData(0).fill(0.5);
  const copy = new Float32Array(256);
  buffer.copyFromChannel(copy, 0);
  return [...copy, ...buffer.getChannelData(0)].some((value) => value !== 0.5) ||
    isEdited(window.AudioBuffer, 'getChannelData');
};

const isScreenOdd = () =>
  screen.width < 640 || screen.height < 400 || screen.colorDepth < 24 ||
  screen.availWidth > screen.width || screen.availHeight > screen.height ||
  outerWidth > screen.width * 1.1 ||
  isEdited(window.Screen, 'width') || isEdited(window.Screen, 'height');

const isHardwareOdd = () =>
  (navigator.deviceMemory !== undefined && Math.log2(navigator.deviceMemory) % 1 !== 0) ||
  isNavigatorEdited('hardwareConcurrency', 'deviceMemory');

const isUserAgentOdd = () => {
  const told = /Chrome\/(\d+)/.exec(navigator.userAgent);
  const brand = navigator.userAgentData &&
    navigator.userAgentData.brands.find(({brand}) => brand === 'Chromium');
  return !!(told && brand && told[1] !== brand.version) ||
    isNavigatorEdited('userAgent', 'platform', 'userAgentData', 'vendor');
};

const isTimeZoneOdd = () => {
  const now = new Date(Math.floor(Date.now() / 60000) * 60000);
  const zone = Intl.DateTimeFormat().resolvedOptions().timeZone;
  const there = new Date(now.toLocaleString('en-US', {timeZone: zone, hourCycle: 'h23'}) + ' UTC');
  return Math.round((now - there) / 60000) !== now.getTimezoneOffset() ||
    isEdited(window.Date, 'getTimezoneOffset') ||
    isEdited(Intl.DateTimeFormat, 'resolvedOptions');
};

const isLanguageOdd = () =>
  navigator.language !== navigator.languages[0] ||
  isNavigatorEdited('language', 'languages');

const isDriven = () =>
  /Headless/.test(navigator.userAgent) || isNavigatorEdited('webdriver') ||
  [...Object.getOwnPropertyNames(window), ...Object.getOwnPropertyNames(document)]
    .some((name) => /^(\$?cdc_|\$chrome_asyncScriptInfo|__playwright|__pw_|_phantom|callPhantom|__nightmare|__webdriver|__selenium|_selenium|domAutomation)/.test(name));

const quirks = async () => {
  const checks = {
    canvas: isCanvasOdd, audio: isAudioOdd, screen: isScreenOdd,
    hardware: isHardwareOdd, userAgent: isUserAgentOdd, timeZone: isTimeZoneOdd,
    language: isLanguageOdd, automation: isDriven,
    gpu: () => !document.createElement('canvas').getContext('webgl') ||
      isEdited(window.WebGLRenderingContext, 'getParameter'),
  };
  const found = [];
  for (const [name, isOdd] of Object.entries(checks)) {
    if (await quietly(isOdd)) found.push(name);
  }
  return found;
};

const gpu = () => {
  const gl = document.createElement('canvas').getContext('webgl');
  const info = gl.getExtension('WEBGL_debug_renderer_info');
  return gl.getParameter(info ? info.UNMASKED_RENDERER_WEBGL : gl.RENDERER);
};

const canvas = () => {
  const surface = document.createElement('canvas');
  surface.width = 280;
  surface.height = 60;
  const context = surface.getContext('2d');
  context.textBaseline = 'top';
  context.font = '12pt Arial';
  context.fillStyle = '#f60';
  context.fillRect(100, 1, 62, 20);
  context.fillStyle = '#069';
  context.fillText('Myntra \u{1F340} fingerprint', 2, 15);
  context.fillStyle = 'rgba(102, 204, 0, 0.7)';
  context.fillText('Myntra \u{1F340} fingerprint', 4, 17);
  return digest(new TextEncoder().encode(surface.toDataURL()));
};

const audio = async () => {
  const context = new OfflineAudioContext(1, 5000, 44100);
  const source = context.createOscillator();
  source.type = 'triangle';
  source.frequency.value = 10000;
  const compressor = context.createDynamicsCompressor();
  source.connect(compressor);
  compressor.connect(context.destination);
  source.start(0);
  const rendered = await context.startRendering();
  return digest(rendered.getChannelData(0).slice(4000).buffer);
};

const fonts = () => {
  const names = ['Arial', 'Arial Black', 'Avenir', 'Baskerville', 'Bahnschrift',
    'Calibri', 'Cambria', 'Candara', 'Comic Sans MS', 'Consolas', 'Constantia',
    'Corbel', 'Courier New', 'DengXian', 'Didot', 'FangSong', 'Futura', 'Geneva', 'Georgia',
    'Gill Sans', 'Helvetica Neue', 'Hiragino Sans', 'Hiragino Sans GB', 'Impact',
    'KaiTi', 'Lucida Grande', 'Malgun Gothic', 'Menlo', 'Meiryo', 'Microsoft JhengHei',
    'Microsoft YaHei', 'Monaco', 'MS Gothic', 'Optima', 'Palatino', 'PingFang SC',
    'PingFang TC', 'Roboto', 'Segoe UI', 'SimHei', 'SimSun', 'Songti SC', 'STHeiti',
    'Tahoma', 'Times New Roman', 'Trebuchet MS', 'Verdana', 'Yu Gothic'];
  const context = document.createElement('canvas').getContext('2d');
  const widthOf = (family) => {
    context.font = '54pt ' + family;
    return context.measureText('mmmmmmmmmmlli\u4e2d\u6587').width;
  };
  const bases = ['monospace', 'serif'].map((base) => [base, widthOf(base)]);
  const found = names.filter((name) =>
    bases.some(([base, width]) => widthOf('"' + name + '", ' + base) !== width));
  const countOf = (...own) => own.filter((name) => found.includes(name)).length;
  return {
    all: found.length,
    mac: countOf('Geneva', 'Helvetica Neue', 'Lucida Grande', 'Menlo', 'Monaco'),
    china: countOf('DengXian', 'FangSong', 'KaiTi', 'SimHei'),
    windows: countOf('Bahnschrift', 'Consolas', 'Microsoft YaHei', 'MS Gothic', 'Segoe UI'),
  };
};

const webRtc = () => new Promise((resolve) => {
  const found = new Set();
  const peer = new RTCPeerConnection({iceServers: [
    {urls: ['stun:stun.l.google.com:19302', 'stun:stun.cloudflare.com:3478']},
  ]});
  const finish = () => { peer.close(); resolve([...found]); };
  setTimeout(finish, 5000);
  peer.onicecandidate = ({candidate}) => {
    if (!candidate) return finish();
    const address = candidate.address || candidate.candidate.split(' ')[4];
    if (address) found.add(address);
  };
  peer.createDataChannel('');
  peer.createOffer().then((offer) => peer.setLocalDescription(offer)).catch(finish);
});

(async () => {
  const state = document.getElementById('state');
  const [v4, v6, resolver, calls, picture, sound] = await Promise.all([
    get('https://api4.ipify.org'),
    get('https://api6.ipify.org'),
    get(settings.resolver),
    quietly(webRtc),
    quietly(canvas),
    within(4000, quietly(audio)),
  ]);
  const type = await quietly(fonts) || {};
  const ratio = Math.round(devicePixelRatio * 100) / 100;
  const answer = {
    userAgent: navigator.userAgent,
    languages: [...navigator.languages],
    timeZone: Intl.DateTimeFormat().resolvedOptions().timeZone,
    screen: screen.width + '\u00d7' + screen.height + ' @' + ratio + 'x',
    cores: navigator.hardwareConcurrency,
    memory: navigator.deviceMemory,
    automated: navigator.webdriver === true,
    gpu: await quietly(gpu),
    fonts: type.all,
    macFonts: type.mac,
    windowsFonts: type.windows,
    chinaFonts: type.china,
    platform: (navigator.userAgentData && navigator.userAgentData.platform) || navigator.platform,
    quirks: await quirks(),
    canvas: picture,
    audio: sound,
    webRtc: calls,
    resolver: await quietly(() => JSON.parse(resolver).dns.ip),
    v4, v6,
  };
  const sent = await quietly(() => fetch(location.pathname, {
    method: 'POST', body: JSON.stringify(answer),
  }));
  state.textContent = sent && sent.ok ? settings.done : settings.failed;
})();
''';
