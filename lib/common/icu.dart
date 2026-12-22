import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef _Handle = Pointer<Void>;
typedef _Status = Pointer<Int32>;

const _canonicalLocationZones = 2;
const _gregorianDefault = 0;
const _zoneOffsetField = 15;
const _dstOffsetField = 16;
const _textCapacity = 256;
const _patternStyle = -2;
const _cityPattern = 'VVV';
const _unknownZone = 'Etc/Unknown';

/// The ICU both macOS and Windows 10 1903 and later ship, asked for what the
/// app would otherwise carry tables for: a country's time zones and language,
/// and the Windows name of a zone.
class Icu {
  Icu._(DynamicLibrary library)
    : _openZones = library
          .lookupFunction<
            _Handle Function(Int32, Pointer<Utf8>, Pointer<Int32>, _Status),
            _Handle Function(int, Pointer<Utf8>, Pointer<Int32>, _Status)
          >('ucal_openTimeZoneIDEnumeration'),
      _nextZone = library
          .lookupFunction<
            Pointer<Utf8> Function(_Handle, Pointer<Int32>, _Status),
            Pointer<Utf8> Function(_Handle, Pointer<Int32>, _Status)
          >('uenum_next'),
      _closeZones = library
          .lookupFunction<Void Function(_Handle), void Function(_Handle)>(
            'uenum_close',
          ),
      _windowsZone = library
          .lookupFunction<
            Int32 Function(
              Pointer<Utf16>,
              Int32,
              Pointer<Utf16>,
              Int32,
              _Status,
            ),
            int Function(Pointer<Utf16>, int, Pointer<Utf16>, int, _Status)
          >('ucal_getWindowsTimeZoneID'),
      _zoneForWindows = library
          .lookupFunction<
            Int32 Function(
              Pointer<Utf16>,
              Int32,
              Pointer<Utf8>,
              Pointer<Utf16>,
              Int32,
              _Status,
            ),
            int Function(
              Pointer<Utf16>,
              int,
              Pointer<Utf8>,
              Pointer<Utf16>,
              int,
              _Status,
            )
          >('ucal_getTimeZoneIDForWindowsID'),
      _openCalendar = library
          .lookupFunction<
            _Handle Function(
              Pointer<Utf16>,
              Int32,
              Pointer<Utf8>,
              Int32,
              _Status,
            ),
            _Handle Function(Pointer<Utf16>, int, Pointer<Utf8>, int, _Status)
          >('ucal_open'),
      _setMillis = library
          .lookupFunction<
            Void Function(_Handle, Double, _Status),
            void Function(_Handle, double, _Status)
          >('ucal_setMillis'),
      _getField = library
          .lookupFunction<
            Int32 Function(_Handle, Int32, _Status),
            int Function(_Handle, int, _Status)
          >('ucal_get'),
      _closeCalendar = library
          .lookupFunction<Void Function(_Handle), void Function(_Handle)>(
            'ucal_close',
          ),
      _likelySubtags = library
          .lookupFunction<
            Int32 Function(Pointer<Utf8>, Pointer<Utf8>, Int32, _Status),
            int Function(Pointer<Utf8>, Pointer<Utf8>, int, _Status)
          >('uloc_addLikelySubtags'),
      _displayName = library
          .lookupFunction<
            Int32 Function(
              Pointer<Utf8>,
              Pointer<Utf8>,
              Pointer<Utf16>,
              Int32,
              _Status,
            ),
            int Function(
              Pointer<Utf8>,
              Pointer<Utf8>,
              Pointer<Utf16>,
              int,
              _Status,
            )
          >('uloc_getDisplayName'),
      _openFormat = library
          .lookupFunction<
            _Handle Function(
              Int32,
              Int32,
              Pointer<Utf8>,
              Pointer<Utf16>,
              Int32,
              Pointer<Utf16>,
              Int32,
              _Status,
            ),
            _Handle Function(
              int,
              int,
              Pointer<Utf8>,
              Pointer<Utf16>,
              int,
              Pointer<Utf16>,
              int,
              _Status,
            )
          >('udat_open'),
      _format = library
          .lookupFunction<
            Int32 Function(
              _Handle,
              Double,
              Pointer<Utf16>,
              Int32,
              Pointer<Void>,
              _Status,
            ),
            int Function(
              _Handle,
              double,
              Pointer<Utf16>,
              int,
              Pointer<Void>,
              _Status,
            )
          >('udat_format'),
      _closeFormat = library
          .lookupFunction<Void Function(_Handle), void Function(_Handle)>(
            'udat_close',
          );

  /// Null where the system has none to offer under a fixed name.
  static final Icu? instance = _open();

  final _Handle Function(int, Pointer<Utf8>, Pointer<Int32>, _Status)
  _openZones;
  final Pointer<Utf8> Function(_Handle, Pointer<Int32>, _Status) _nextZone;
  final void Function(_Handle) _closeZones;
  final int Function(Pointer<Utf16>, int, Pointer<Utf16>, int, _Status)
  _windowsZone;
  final int Function(
    Pointer<Utf16>,
    int,
    Pointer<Utf8>,
    Pointer<Utf16>,
    int,
    _Status,
  )
  _zoneForWindows;
  final _Handle Function(Pointer<Utf16>, int, Pointer<Utf8>, int, _Status)
  _openCalendar;
  final void Function(_Handle, double, _Status) _setMillis;
  final int Function(_Handle, int, _Status) _getField;
  final void Function(_Handle) _closeCalendar;
  final int Function(Pointer<Utf8>, Pointer<Utf8>, int, _Status) _likelySubtags;
  final int Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf16>, int, _Status)
  _displayName;
  final _Handle Function(
    int,
    int,
    Pointer<Utf8>,
    Pointer<Utf16>,
    int,
    Pointer<Utf16>,
    int,
    _Status,
  )
  _openFormat;
  final int Function(
    _Handle,
    double,
    Pointer<Utf16>,
    int,
    Pointer<Void>,
    _Status,
  )
  _format;
  final void Function(_Handle) _closeFormat;

  static Icu? _open() {
    final name = Platform.isMacOS
        ? '/usr/lib/libicucore.dylib'
        : Platform.isWindows
        ? 'icu.dll'
        : null;
    if (name == null) return null;
    try {
      return Icu._(DynamicLibrary.open(name));
    } on ArgumentError {
      return null;
    }
  }

  List<String> timeZonesOf(String countryCode) => using((arena) {
    final status = arena<Int32>()..value = 0;
    final zones = _openZones(
      _canonicalLocationZones,
      countryCode.toUpperCase().toNativeUtf8(allocator: arena),
      nullptr,
      status,
    );
    if (status.value > 0) return const [];
    try {
      return [
        for (
          var zone = _nextZone(zones, nullptr, status);
          zone != nullptr;
          zone = _nextZone(zones, nullptr, status)
        )
          zone.toDartString(),
      ];
    } finally {
      _closeZones(zones);
    }
  });

  String? windowsTimeZoneOf(String zone) => _text(
    (arena, out, capacity, status) => _windowsZone(
      zone.toNativeUtf16(allocator: arena),
      -1,
      out,
      capacity,
      status,
    ),
  );

  String? timeZoneOfWindows(String windowsZone) => _text(
    (arena, out, capacity, status) => _zoneForWindows(
      windowsZone.toNativeUtf16(allocator: arena),
      -1,
      nullptr,
      out,
      capacity,
      status,
    ),
  );

  /// The tag most of [countryCode] reads, as `en-US` or `zh-Hant-TW`.
  String? languageOf(String countryCode) => using((arena) {
    final status = arena<Int32>()..value = 0;
    final out = arena<Uint8>(_textCapacity).cast<Utf8>();
    final region = countryCode.toUpperCase();
    _likelySubtags(
      'und_$region'.toNativeUtf8(allocator: arena),
      out,
      _textCapacity,
      status,
    );
    if (status.value > 0) return null;
    final [language, script, ...] = '${out.toDartString()}__'.split('_');
    if (language.isEmpty || language == 'und') return null;
    return language == 'zh' ? '$language-$script-$region' : '$language-$region';
  });

  String displayNameOf(String tag, {required String inLanguage}) =>
      _text(
        (arena, out, capacity, status) => _displayName(
          tag.replaceAll('-', '_').toNativeUtf8(allocator: arena),
          inLanguage.toNativeUtf8(allocator: arena),
          out,
          capacity,
          status,
        ),
      ) ??
      tag;

  /// The city [zone] is named for; null for one that names none.
  String? cityOf(String zone, {required String inLanguage}) {
    final city = _cityOf(zone, inLanguage);
    return city == _cityOf(_unknownZone, inLanguage) ? null : city;
  }

  String? _cityOf(String zone, String language) =>
      _text((arena, out, capacity, status) {
        final format = _openFormat(
          _patternStyle,
          _patternStyle,
          language.toNativeUtf8(allocator: arena),
          zone.toNativeUtf16(allocator: arena),
          -1,
          _cityPattern.toNativeUtf16(allocator: arena),
          -1,
          status,
        );
        if (status.value > 0) return 0;
        try {
          return _format(format, 0, out, capacity, nullptr, status);
        } finally {
          _closeFormat(format);
        }
      });

  Duration? offsetOf(String zone, DateTime at) => using((arena) {
    final status = arena<Int32>()..value = 0;
    final calendar = _openCalendar(
      zone.toNativeUtf16(allocator: arena),
      -1,
      nullptr,
      _gregorianDefault,
      status,
    );
    if (status.value > 0) return null;
    try {
      _setMillis(calendar, at.millisecondsSinceEpoch.toDouble(), status);
      final offset =
          _getField(calendar, _zoneOffsetField, status) +
          _getField(calendar, _dstOffsetField, status);
      return status.value > 0 ? null : Duration(milliseconds: offset);
    } finally {
      _closeCalendar(calendar);
    }
  });

  static String? _text(
    int Function(Arena arena, Pointer<Utf16> out, int capacity, _Status status)
    call,
  ) => using((arena) {
    final status = arena<Int32>()..value = 0;
    final out = arena<Uint16>(_textCapacity).cast<Utf16>();
    final length = call(arena, out, _textCapacity, status);
    if (status.value > 0 || length <= 0 || length >= _textCapacity) {
      return null;
    }
    return out.toDartString(length: length);
  });
}
