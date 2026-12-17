import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:fl_clash/common/concord_edition.dart';
import 'package:fl_clash/common/system.dart';
import 'package:flutter/foundation.dart';

/// The system's credential store, the only place a secret is written to.
abstract interface class SecretStore {
  Future<String?> read(String account);

  Future<void> write(String account, String secret);

  Future<void> delete(String account);
}

class SecretStoreException implements Exception {
  const SecretStoreException(this.operation, this.status);

  final String operation;
  final int status;

  @override
  String toString() => 'SecretStoreException: $operation failed ($status)';
}

SecretStore? platformSecretStore({String? service}) {
  if (system.isWindows) {
    return WindowsCredentialStore(service: service);
  }
  if (system.isMacOS) {
    return MacosKeychainStore(service: service);
  }
  return null;
}

@visibleForTesting
String windowsCredentialTarget(String account, {String? service}) =>
    '${service ?? secretStoreServiceName()}/$account';

class WindowsCredentialStore implements SecretStore {
  const WindowsCredentialStore({this.service});

  final String? service;

  String get effectiveService => service ?? secretStoreServiceName();

  @override
  Future<String?> read(String account) {
    final targetService = effectiveService;
    return Isolate.run(() => _WindowsCredentials.read(targetService, account));
  }

  @override
  Future<void> write(String account, String secret) {
    final targetService = effectiveService;
    return Isolate.run(
      () => _WindowsCredentials.write(targetService, account, secret),
    );
  }

  @override
  Future<void> delete(String account) {
    final targetService = effectiveService;
    return Isolate.run(
      () => _WindowsCredentials.delete(targetService, account),
    );
  }
}

final class _Credential extends Struct {
  @Uint32()
  external int flags;

  @Uint32()
  external int type;

  external Pointer<Utf16> targetName;

  external Pointer<Utf16> comment;

  @Uint32()
  external int lastWrittenLow;

  @Uint32()
  external int lastWrittenHigh;

  @Uint32()
  external int credentialBlobSize;

  external Pointer<Uint8> credentialBlob;

  @Uint32()
  external int persist;

  @Uint32()
  external int attributeCount;

  external Pointer<Void> attributes;

  external Pointer<Utf16> targetAlias;

  external Pointer<Utf16> userName;
}

abstract final class _WindowsCredentials {
  static const _typeGeneric = 1;
  static const _persistLocalMachine = 2;

  static DynamicLibrary get _advapi32 => DynamicLibrary.open('advapi32.dll');

  static String _target(String service, String account) => '$service/$account';

  static String? read(String service, String account) {
    final credRead = _advapi32
        .lookupFunction<
          Int32 Function(
            Pointer<Utf16>,
            Uint32,
            Uint32,
            Pointer<Pointer<_Credential>>,
          ),
          int Function(Pointer<Utf16>, int, int, Pointer<Pointer<_Credential>>)
        >('CredReadW');
    final credFree = _advapi32
        .lookupFunction<
          Void Function(Pointer<Void>),
          void Function(Pointer<Void>)
        >('CredFree');
    return using((arena) {
      final out = arena<Pointer<_Credential>>();
      final ok = credRead(
        _target(service, account).toNativeUtf16(allocator: arena),
        _typeGeneric,
        0,
        out,
      );
      if (ok == 0) {
        return null;
      }
      try {
        final credential = out.value.ref;
        final bytes = credential.credentialBlob.asTypedList(
          credential.credentialBlobSize,
        );
        return utf8.decode(bytes);
      } finally {
        credFree(out.value.cast());
      }
    });
  }

  static void write(String service, String account, String secret) {
    final credWrite = _advapi32
        .lookupFunction<
          Int32 Function(Pointer<_Credential>, Uint32),
          int Function(Pointer<_Credential>, int)
        >('CredWriteW');
    using((arena) {
      final bytes = utf8.encode(secret);
      final blob = arena<Uint8>(bytes.length);
      blob.asTypedList(bytes.length).setAll(0, bytes);
      final credential = arena<_Credential>();
      credential.ref
        ..type = _typeGeneric
        ..targetName = _target(service, account).toNativeUtf16(allocator: arena)
        ..credentialBlobSize = bytes.length
        ..credentialBlob = blob
        ..persist = _persistLocalMachine
        ..userName = service.toNativeUtf16(allocator: arena);
      final ok = credWrite(credential, 0);
      blob.asTypedList(bytes.length).fillRange(0, bytes.length, 0);
      if (ok == 0) {
        throw const SecretStoreException('CredWrite', 0);
      }
    });
  }

  static void delete(String service, String account) {
    final credDelete = _advapi32
        .lookupFunction<
          Int32 Function(Pointer<Utf16>, Uint32, Uint32),
          int Function(Pointer<Utf16>, int, int)
        >('CredDeleteW');
    using((arena) {
      credDelete(
        _target(service, account).toNativeUtf16(allocator: arena),
        _typeGeneric,
        0,
      );
    });
  }
}

class MacosKeychainStore implements SecretStore {
  const MacosKeychainStore({this.service});

  final String? service;

  String get effectiveService => service ?? secretStoreServiceName();

  @override
  Future<String?> read(String account) {
    final targetService = effectiveService;
    return Isolate.run(() => _Keychain.read(targetService, account));
  }

  @override
  Future<void> write(String account, String secret) {
    final targetService = effectiveService;
    return Isolate.run(() => _Keychain.write(targetService, account, secret));
  }

  @override
  Future<void> delete(String account) {
    final targetService = effectiveService;
    return Isolate.run(() => _Keychain.delete(targetService, account));
  }
}

typedef _CFRef = Pointer<Void>;

abstract final class _Keychain {
  static const _utf8Encoding = 0x08000100;
  static const _itemNotFound = -25300;
  static const _duplicateItem = -25299;

  static final _cf = DynamicLibrary.open(
    '/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation',
  );
  static final _security = DynamicLibrary.open(
    '/System/Library/Frameworks/Security.framework/Security',
  );

  static final _release = _cf
      .lookupFunction<Void Function(_CFRef), void Function(_CFRef)>(
        'CFRelease',
      );
  static final _createString = _cf
      .lookupFunction<
        _CFRef Function(_CFRef, Pointer<Utf8>, Uint32),
        _CFRef Function(_CFRef, Pointer<Utf8>, int)
      >('CFStringCreateWithCString');
  static final _createData = _cf
      .lookupFunction<
        _CFRef Function(_CFRef, Pointer<Uint8>, IntPtr),
        _CFRef Function(_CFRef, Pointer<Uint8>, int)
      >('CFDataCreate');
  static final _dataLength = _cf
      .lookupFunction<IntPtr Function(_CFRef), int Function(_CFRef)>(
        'CFDataGetLength',
      );
  static final _dataBytes = _cf
      .lookupFunction<
        Pointer<Uint8> Function(_CFRef),
        Pointer<Uint8> Function(_CFRef)
      >('CFDataGetBytePtr');
  static final _createDictionary = _cf
      .lookupFunction<
        _CFRef Function(
          _CFRef,
          Pointer<_CFRef>,
          Pointer<_CFRef>,
          IntPtr,
          Pointer<Void>,
          Pointer<Void>,
        ),
        _CFRef Function(
          _CFRef,
          Pointer<_CFRef>,
          Pointer<_CFRef>,
          int,
          Pointer<Void>,
          Pointer<Void>,
        )
      >('CFDictionaryCreate');

  static final _add = _security
      .lookupFunction<
        Int32 Function(_CFRef, Pointer<_CFRef>),
        int Function(_CFRef, Pointer<_CFRef>)
      >('SecItemAdd');
  static final _copyMatching = _security
      .lookupFunction<
        Int32 Function(_CFRef, Pointer<_CFRef>),
        int Function(_CFRef, Pointer<_CFRef>)
      >('SecItemCopyMatching');
  static final _update = _security
      .lookupFunction<
        Int32 Function(_CFRef, _CFRef),
        int Function(_CFRef, _CFRef)
      >('SecItemUpdate');
  static final _delete = _security
      .lookupFunction<Int32 Function(_CFRef), int Function(_CFRef)>(
        'SecItemDelete',
      );

  static _CFRef _securityConstant(String name) =>
      _security.lookup<_CFRef>(name).value;

  static _CFRef _cfConstant(String name) => _cf.lookup<_CFRef>(name).value;

  static String? read(String service, String account) {
    return _withQuery(
      service,
      account,
      {
        _securityConstant('kSecReturnData'): _cfConstant('kCFBooleanTrue'),
        _securityConstant('kSecMatchLimit'): _securityConstant(
          'kSecMatchLimitOne',
        ),
      },
      (query) {
        return using((arena) {
          final out = arena<_CFRef>();
          final status = _copyMatching(query, out);
          if (status == _itemNotFound) {
            return null;
          }
          if (status != 0) {
            throw SecretStoreException('SecItemCopyMatching', status);
          }
          try {
            final length = _dataLength(out.value);
            return utf8.decode(_dataBytes(out.value).asTypedList(length));
          } finally {
            _release(out.value);
          }
        });
      },
    );
  }

  static void write(String service, String account, String secret) {
    final bytes = utf8.encode(secret);
    final data = using((arena) {
      final buffer = arena<Uint8>(bytes.length);
      buffer.asTypedList(bytes.length).setAll(0, bytes);
      final data = _createData(nullptr, buffer, bytes.length);
      buffer.asTypedList(bytes.length).fillRange(0, bytes.length, 0);
      return data;
    });
    try {
      final valueKey = _securityConstant('kSecValueData');
      final status = _withQuery(service, account, {
        valueKey: data,
      }, (attributes) => _add(attributes, nullptr));
      if (status == _duplicateItem) {
        final updated = _withQuery(
          service,
          account,
          const {},
          (query) => _withDictionary({valueKey: data}, (changes) {
            return _update(query, changes);
          }),
        );
        if (updated != 0) {
          throw SecretStoreException('SecItemUpdate', updated);
        }
      } else if (status != 0) {
        throw SecretStoreException('SecItemAdd', status);
      }
    } finally {
      _release(data);
    }
  }

  static void delete(String service, String account) {
    final status = _withQuery(service, account, const {}, _delete);
    if (status != 0 && status != _itemNotFound) {
      throw SecretStoreException('SecItemDelete', status);
    }
  }

  static T _withQuery<T>(
    String serviceName,
    String account,
    Map<_CFRef, _CFRef> extra,
    T Function(_CFRef query) use,
  ) {
    final service = _string(serviceName);
    final name = _string(account);
    try {
      return _withDictionary({
        _securityConstant('kSecClass'): _securityConstant(
          'kSecClassGenericPassword',
        ),
        _securityConstant('kSecAttrService'): service,
        _securityConstant('kSecAttrAccount'): name,
        ...extra,
      }, use);
    } finally {
      _release(service);
      _release(name);
    }
  }

  static T _withDictionary<T>(
    Map<_CFRef, _CFRef> entries,
    T Function(_CFRef dictionary) use,
  ) {
    final dictionary = using((arena) {
      final keys = arena<_CFRef>(entries.length);
      final values = arena<_CFRef>(entries.length);
      var index = 0;
      for (final MapEntry(:key, :value) in entries.entries) {
        keys[index] = key;
        values[index] = value;
        index++;
      }
      return _createDictionary(
        nullptr,
        keys,
        values,
        entries.length,
        _cf.lookup<Void>('kCFTypeDictionaryKeyCallBacks'),
        _cf.lookup<Void>('kCFTypeDictionaryValueCallBacks'),
      );
    });
    try {
      return use(dictionary);
    } finally {
      _release(dictionary);
    }
  }

  static _CFRef _string(String value) => using(
    (arena) => _createString(
      nullptr,
      value.toNativeUtf8(allocator: arena),
      _utf8Encoding,
    ),
  );
}
