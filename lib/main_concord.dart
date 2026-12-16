import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_linux/file_selector_linux.dart';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rust_api/rust_api.dart';
import 'package:rust_api/window.dart';

Future<void> main(List<String> args) async {
  if (!(Platform.isLinux || Platform.isMacOS) ||
      !kDebugMode ||
      !safeModeBuild) {
    throw UnsupportedError(
      'Use make run-concord on Linux or make concord-macos',
    );
  }
  final executable = File(
    Platform.resolvedExecutable,
  ).parent.uri.resolve('concord');
  final core = ConcordDesktop(executable.toFilePath());
  final check = ConcordCheck(core);
  if (args.contains('--check-loopback')) {
    try {
      final port = await check.run();
      stdout.writeln(
        'Concord 127.0.0.1:$port: HTTP forwarded, stopped, retry blocked',
      );
    } catch (error) {
      stderr.writeln('Concord check failed: $error');
      exit(1);
    }
    exit(0);
  }
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await desktopWindow.ensureInitialized();
  runApp(
    ConcordApp(
      check: check.run,
      load: core.load,
      pick: () async => Platform.isMacOS
          ? (await FilePicker.pickFile())?.path
          : (await FileSelectorLinux().openFile())?.path,
    ),
  );
  await desktopWindow.show();
}

class ConcordApp extends StatelessWidget {
  final Future<int> Function() check;

  final Future<String?> Function() pick;
  final Future<ConcordProfile> Function(String path) load;

  const ConcordApp({
    super.key,
    required this.check,
    required this.pick,
    required this.load,
  });

  @override
  Widget build(BuildContext context) {
    return PrismApp(
      title: 'Myntra · Concord',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        appLocalizationsDelegate,
        AppUiLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: _DesktopPage(app: this),
    );
  }
}

class _DesktopPage extends StatefulWidget {
  final ConcordApp app;

  const _DesktopPage({required this.app});

  @override
  State<_DesktopPage> createState() => _DesktopPageState();
}

class _DesktopPageState extends State<_DesktopPage> {
  ConcordProfile? _profile;
  String? _error;
  bool _busy = false;

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (_) {
      if (mounted) {
        _error = context.appLocalizations.serviceFailed;
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load() => _perform(() async {
    final path = await widget.app.pick();
    if (path == null || !mounted) return;
    final ConcordProfile profile;
    try {
      profile = await widget.app.load(path);
    } on FormatException {
      if (mounted) _error = context.appLocalizations.importConfigInvalid;
      return;
    }
    if (!mounted) {
      await profile.close();
      return;
    }
    _profile = profile;
    unawaited(
      profile.exitCode.then((_) async {
        if (!mounted || _profile != profile) return;
        setState(() {
          _profile = null;
          _error = context.appLocalizations.disconnected;
        });
        await profile.close();
      }),
    );
  });

  Future<void> _stop() => _perform(() async {
    final profile = _profile;
    _profile = null;
    await profile?.close();
  });

  @override
  void dispose() {
    unawaited(_profile?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.appLocalizations;
    final profile = _profile;
    return Surface(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Myntra · Concord',
                    style: AppTextStyle.title2.of(context, emphasized: true),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(color: context.colorScheme.error),
                    ),
                  if (_busy) Text(labels.loading),
                  if (profile == null) ...[
                    Text('YAML · proxies → ${labels.global}'),
                    const SizedBox(height: 12),
                    if (!_busy)
                      FilledButton(
                        onPressed: _load,
                        child: Text(labels.importFile),
                      ),
                    Expanded(child: _LoopbackPage(check: widget.app.check)),
                  ] else ...[
                    Text('${labels.mixedPort} · 127.0.0.1:${profile.port}'),
                    const SizedBox(height: 12),
                    Text(
                      '${labels.global} · ${profile.selected}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Expanded(
                      child: PrismListView(
                        itemCount: profile.nodes.length,
                        itemBuilder: (context, index) {
                          final node = profile.nodes[index];
                          final selected = node == profile.selected;
                          return ListItem(
                            title: Text(
                              node,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Text(
                              selected ? labels.now : labels.select,
                            ),
                            onTap: selected || _busy
                                ? null
                                : () => _perform(() => profile.select(node)),
                          );
                        },
                      ),
                    ),
                    if (!_busy)
                      FilledButton(onPressed: _stop, child: Text(labels.stop)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoopbackPage extends StatefulWidget {
  final Future<int> Function() check;

  const _LoopbackPage({required this.check});

  @override
  State<_LoopbackPage> createState() => _LoopbackPageState();
}

class _LoopbackPageState extends State<_LoopbackPage> {
  Future<int>? _check;
  bool _busy = false;

  void _start() {
    if (_busy) return;
    _busy = true;
    final check = Future.sync(widget.check).whenComplete(() => _busy = false);
    setState(() {
      _check = check;
    });
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.appLocalizations;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: FutureBuilder<int>(
          future: _check,
          builder: (context, snapshot) {
            final running = snapshot.connectionState == ConnectionState.waiting;
            final port = snapshot.data;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'HTTP · 127.0.0.1${port == null || running ? '' : ':$port'}',
                ),
                const SizedBox(height: 12),
                if (running)
                  Text(labels.loading)
                else if (snapshot.hasError)
                  Text(labels.serviceFailed)
                else if (port != null) ...[
                  Text('Concord ${labels.start} · ${labels.connected}'),
                  Text('Concord ${labels.stop} · ${labels.serviceBlocked}'),
                ] else
                  Text(labels.servicePending),
                const SizedBox(height: 24),
                if (!running)
                  FilledButton(
                    onPressed: _start,
                    child: Text(_check == null ? labels.start : labels.retry),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
