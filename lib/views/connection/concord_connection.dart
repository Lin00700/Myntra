import 'dart:io';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class ConcordFile {
  final String path;
  final String content;

  const ConcordFile(this.path, this.content);

  static Future<ConcordFile> read(String path) async =>
      ConcordFile(path, await File(path).readAsString());
}

typedef ConcordSource = ({
  Future<ConcordFile?> Function()? pick,
  Future<String> Function(String text)? addLinks,
  Future<ConcordProfile> Function()? loadLinks,
  Future<ConcordProfile> Function(String content) load,
  String? initialPath,
});

enum ConcordActivity {
  idle,
  picking,
  importingLinks,
  connecting,
  selecting,
  disconnecting,
}

enum ConcordIssue { invalidProfile, invalidLinks, failed, exited }

typedef ConcordConnectionState = ({
  String? path,
  ConcordProfile? profile,
  String? selected,
  ConcordActivity activity,
  ConcordIssue? issue,
});

final concordConnectionProvider = NotifierProvider.autoDispose
    .family<ConcordConnection, ConcordConnectionState, ConcordSource>(
      ConcordConnection.new,
    );

class ConcordConnection extends Notifier<ConcordConnectionState> {
  final ConcordSource source;
  String? _path;
  String? _fileContent;
  bool _fromLinks = false;
  ConcordProfile? _profile;
  ConcordActivity _activity = ConcordActivity.idle;
  ConcordIssue? _issue;
  bool _exited = false;
  bool _shuttingDown = false;
  Future<void>? _pendingOperation;

  ConcordConnection(this.source);

  @override
  ConcordConnectionState build() {
    _path = source.initialPath;
    ref.onDispose(() => _profile?.close().ignore());
    return _snapshot;
  }

  ConcordConnectionState get _snapshot => (
    path: _path,
    profile: _exited ? null : _profile,
    selected: _profile?.selected,
    activity: _activity,
    issue: _issue,
  );

  bool get _idle => !_shuttingDown && _activity == ConcordActivity.idle;

  Future<void> pick() async {
    final pick = source.pick;
    if (!_idle || _profile != null || pick == null) return;
    await _perform(ConcordActivity.picking, () async {
      final file = await pick();
      if (ref.mounted && file != null) {
        _path = file.path;
        _fileContent = file.content;
        _fromLinks = false;
      }
    });
  }

  Future<void> addLinks(String text) async {
    final addLinks = source.addLinks;
    if (!_idle || _profile != null || addLinks == null) return;
    await _perform(ConcordActivity.importingLinks, () async {
      try {
        _path = await addLinks(text);
        _fileContent = null;
        _fromLinks = true;
      } on FormatException {
        _issue = ConcordIssue.invalidLinks;
      }
    });
  }

  Future<void> connect() async {
    final path = _path;
    if (!_idle || _profile != null || path == null) return;
    await _perform(ConcordActivity.connecting, () async {
      final ConcordProfile profile;
      try {
        profile = await (_fromLinks
            ? source.loadLinks!()
            : source.load(_fileContent ?? path));
      } on FormatException {
        _issue = ConcordIssue.invalidProfile;
        return;
      }
      if (!ref.mounted) {
        await profile.close();
        return;
      }
      _profile = profile;
      profile.exitCode.then((_) => _onExit(profile)).ignore();
    });
  }

  Future<void> select(String name) async {
    final profile = _profile;
    if (!_idle || profile == null || profile.selected == name) return;
    await _perform(ConcordActivity.selecting, () => profile.select(name));
  }

  Future<void> disconnect() async {
    if (!_idle || _profile == null) return;
    await _perform(ConcordActivity.disconnecting, _close);
  }

  Future<void> shutdown() async {
    _shuttingDown = true;
    if (_activity != ConcordActivity.picking) await _pendingOperation;
    await _close();
  }

  Future<void> _onExit(ConcordProfile profile) async {
    if (!ref.mounted ||
        _shuttingDown ||
        !identical(_profile, profile) ||
        _activity == ConcordActivity.disconnecting) {
      return;
    }
    _exited = true;
    _issue = ConcordIssue.exited;
    if (_idle) {
      await _perform(ConcordActivity.disconnecting, _close);
    } else {
      state = _snapshot;
    }
  }

  Future<void> _close() async {
    try {
      await _profile?.close();
    } finally {
      _profile = null;
      _exited = false;
    }
  }

  Future<void> _perform(
    ConcordActivity activity,
    Future<void> Function() action,
  ) => _pendingOperation = _run(activity, action);

  Future<void> _run(
    ConcordActivity activity,
    Future<void> Function() action,
  ) async {
    _activity = activity;
    if (!_exited) _issue = null;
    state = _snapshot;
    try {
      try {
        await action();
      } finally {
        if (ref.mounted && _exited) await _close();
      }
    } catch (_) {
      if (_issue != ConcordIssue.exited) _issue = ConcordIssue.failed;
    } finally {
      _activity = ConcordActivity.idle;
      if (ref.mounted) state = _snapshot;
    }
  }
}
