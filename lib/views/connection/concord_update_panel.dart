import 'dart:async';

import 'package:fl_clash/common/auto_update.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/concord_update.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';

class ConcordUpdatePanel extends StatefulWidget {
  const ConcordUpdatePanel({
    super.key,
    required this.updates,
    required this.restart,
    required this.idle,
  });

  final ConcordUpdates updates;
  final Future<void> Function() restart;
  final bool idle;

  @override
  State<ConcordUpdatePanel> createState() => _ConcordUpdatePanelState();
}

enum _Status { current, failed, installingFailed, unverified }

class _ConcordUpdatePanelState extends State<ConcordUpdatePanel> {
  UpdateChannel _channel = UpdateChannel.stable;
  String? _tag;
  String? _rollback;
  UpdateReady? _download;
  _Status? _status;
  Timer? _poll;
  Timer? _restart;
  bool _auto = false;
  bool _busy = true;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  @override
  void didUpdateWidget(ConcordUpdatePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleRestart();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _restart?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      final updates = widget.updates;
      final (channel, auto) = await updates.settings();
      final rollback = await updates.rollbackTag();
      final failed = await updates.takeFailure();
      if (!mounted) return;
      setState(() {
        _channel = channel;
        _auto = auto && !failed;
        _rollback = rollback;
        if (failed) _status = _Status.installingFailed;
      });
      if (failed) await updates.saveSettings(channel, false);
    } catch (_) {
      if (mounted) setState(() => _status = _Status.failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted && _auto) {
      _poll = Timer.periodic(
        autoUpdateInterval,
        (_) => unawaited(_check(true)),
      );
      await _check(true);
    }
  }

  Future<void> _settings(UpdateChannel channel, bool auto) async {
    if (_busy || _started) return;
    _poll?.cancel();
    _restart?.cancel();
    await _perform(() async {
      await widget.updates.saveSettings(channel, auto);
      if (!mounted) return;
      setState(() {
        _channel = channel;
        _auto = auto;
        _download = null;
        _tag = null;
      });
    });
    if (mounted && _auto) {
      _poll = Timer.periodic(
        autoUpdateInterval,
        (_) => unawaited(_check(true)),
      );
      await _check(true);
    }
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy || _started) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await action();
    } on ReleaseNotVerifiedException {
      if (mounted) setState(() => _status = _Status.unverified);
    } catch (_) {
      if (mounted) setState(() => _status = _Status.failed);
    } finally {
      if (mounted && !_started) setState(() => _busy = false);
    }
  }

  Future<void> _check(bool automatic) async {
    if (_download != null && automatic) return;
    await _perform(() async {
      final updates = widget.updates;
      final tag = await updates.check(_channel, automatic: automatic);
      if (!mounted) return;
      setState(() {
        _tag = tag;
        if (_download?.tag != tag) _download = null;
        if (tag == null && !automatic) _status = _Status.current;
      });
      if (tag != null && automatic && updates.canInstall) {
        final download = await updates.download(tag);
        if (!mounted) return;
        setState(() => _download = download);
      }
    });
    _scheduleRestart();
  }

  void _scheduleRestart() {
    if (!mounted ||
        !_auto ||
        !widget.idle ||
        !widget.updates.canInstallUnattended ||
        _download == null ||
        _started) {
      _restart?.cancel();
      _restart = null;
      return;
    }
    if (_restart?.isActive ?? false) return;
    _restart = Timer(autoInstallCountdown, () {
      if (_download case final update? when mounted && widget.idle && _auto) {
        unawaited(_install(update.tag));
      }
    });
  }

  Future<void> _openDownload(String tag) async {
    final opened = await openReleasePage(tag).catchError((_) => false);
    if (!opened && mounted) {
      setState(() => _status = _Status.failed);
    }
  }

  Future<void> _install(String tag, {bool rollback = false}) async {
    _restart?.cancel();
    await _perform(() async {
      final updates = widget.updates;
      final ready = rollback
          ? await updates.rollback(tag)
          : _download?.tag == tag
          ? _download!
          : await updates.download(tag);
      if (!mounted) return;
      if (!await updates.install(ready)) {
        if (!mounted) return;
        if (!rollback && !updates.canInstall) {
          await _openDownload(tag);
        } else {
          setState(() => _status = _Status.installingFailed);
        }
        return;
      }
      _started = true;
      await widget.restart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.appLocalizations;
    final tag = _tag;
    final rollback = _rollback;
    final status = switch (_status) {
      _Status.current => labels.checkUpdateError,
      _Status.failed => labels.updateDownloadFailed,
      _Status.installingFailed => labels.updateInstallFailed,
      _Status.unverified => labels.updateNotVerified,
      null => null,
    };
    return Column(
      children: [
        Text(widget.updates.installedTag),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton(
              key: ValueKey(('channel', _busy)),
              onPressed: _busy
                  ? null
                  : () => _settings(
                      _channel == UpdateChannel.stable
                          ? UpdateChannel.pre
                          : UpdateChannel.stable,
                      _auto,
                    ),
              child: Text(
                '${labels.updateChannel} · ${_channel == UpdateChannel.stable ? labels.updateChannelStable : labels.updateChannelPre}',
              ),
            ),
            TextButton(
              key: ValueKey(('auto', _busy)),
              onPressed: _busy ? null : () => _settings(_channel, !_auto),
              child: Text(
                '${labels.autoUpdate} · ${_auto ? labels.enabled : labels.disabled}',
              ),
            ),
            TextButton(
              key: ValueKey(('check', _busy)),
              onPressed: _busy ? null : () => _check(false),
              child: Text(labels.checkUpdate),
            ),
          ],
        ),
        if (status != null) Semantics(liveRegion: true, child: Text(status)),
        if (_download != null &&
            widget.idle &&
            widget.updates.canInstallUnattended)
          Text(labels.updateRestartTip),
        if (_busy && !_started) Text(labels.loading),
        if (tag != null || rollback != null)
          Wrap(
            spacing: 8,
            children: [
              if (tag != null)
                TextButton(
                  key: ValueKey(('install', _busy)),
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          widget.updates.canInstall
                              ? _install(tag)
                              : _openDownload(tag),
                        ),
                  child: Text(
                    '${widget.updates.canInstall ? labels.installUpdate : labels.goDownload} · $tag',
                  ),
                ),
              if (rollback != null)
                TextButton(
                  key: ValueKey(('rollback', _busy)),
                  onPressed: _busy
                      ? null
                      : () => _install(rollback, rollback: true),
                  child: Text(labels.rollbackTo(rollback)),
                ),
            ],
          ),
      ],
    );
  }
}
