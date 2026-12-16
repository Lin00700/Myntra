import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_linux/file_selector_linux.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/connection/concord_connection.dart';
import 'package:fl_clash/views/connection/concord_development_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:rust_api/rust_api.dart';
import 'package:rust_api/window.dart';

Future<void> main(List<String> args) async {
  if (!(Platform.isLinux || Platform.isWindows || Platform.isMacOS) ||
      !kDebugMode ||
      !safeModeBuild) {
    throw UnsupportedError('Concord desktop requires a safe mode debug build');
  }
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await desktopWindow.ensureInitialized();
  if (const bool.fromEnvironment('CONCORD_FIXTURES')) {
    runApp(const ConcordApp.development());
    await desktopWindow.show();
    return;
  }
  const executable = String.fromEnvironment('CONCORD_CORE');
  final core = ConcordDesktop(
    executable.isNotEmpty
        ? executable
        : p.join(
            p.dirname(Platform.resolvedExecutable),
            Platform.isWindows ? 'concord.exe' : 'concord',
          ),
  );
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
  runApp(
    ConcordApp(
      check: Platform.isLinux ? check.run : null,
      load: core.load,
      pick: _pickProfile,
    ),
  );
  await desktopWindow.show();
}

Future<String?> _pickProfile() async {
  if (Platform.isLinux) return (await FileSelectorLinux().openFile())?.path;
  return (await FilePicker.pickFile())?.path;
}

class ConcordApp extends StatelessWidget {
  final Future<int> Function()? check;
  final Future<String?> Function()? pick;
  final Future<ConcordProfile> Function(String path) load;
  final String? initialPath;
  final bool fixtures;

  const ConcordApp({
    super.key,
    this.check,
    required Future<String?> Function() this.pick,
    required this.load,
  }) : initialPath = null,
       fixtures = false;

  const ConcordApp.development({super.key})
    : check = null,
      pick = null,
      load = ConcordDevelopmentData.load,
      initialPath = ConcordDevelopmentData.profilePath,
      fixtures = true;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: PrismApp(
        title: 'Myntra · Concord',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          appLocalizationsDelegate,
          AppUiLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: _DesktopPage(
          source: (pick: pick, load: load, initialPath: initialPath),
          check: check,
          fixtures: fixtures,
        ),
      ),
    );
  }
}

class _DesktopPage extends ConsumerWidget {
  final ConcordSource source;
  final Future<int> Function()? check;
  final bool fixtures;

  const _DesktopPage({
    required this.source,
    required this.check,
    required this.fixtures,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = concordConnectionProvider(source);
    final state = ref.watch(provider);
    final connection = ref.read(provider.notifier);
    final labels = context.appLocalizations;
    final profile = state.profile;
    final path = state.path;
    final busy = state.activity != ConcordActivity.idle;
    final canConnect = !busy && path != null;
    final status = switch (state.activity) {
      ConcordActivity.connecting => labels.connecting,
      ConcordActivity.disconnecting => labels.concordDisconnecting,
      _ => profile == null ? labels.disconnected : labels.connected,
    };
    final issue = switch (state.issue) {
      ConcordIssue.invalidProfile => labels.importConfigInvalid,
      ConcordIssue.failed => labels.concordConnectionFailed,
      ConcordIssue.exited => labels.concordSessionEnded,
      null => null,
    };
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
                  if (fixtures) Text(labels.concordFixtureMode),
                  Semantics(liveRegion: true, child: Text(status)),
                  if (issue != null)
                    Text(
                      issue,
                      style: TextStyle(color: context.colorScheme.error),
                    ),
                  if (state.activity == ConcordActivity.picking ||
                      state.activity == ConcordActivity.selecting)
                    Text(labels.loading),
                  if (path != null)
                    Text(
                      '${labels.profile} · ${p.basename(path)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 12),
                  if (profile == null) ...[
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        if (source.pick != null)
                          FilledButton(
                            key: ValueKey(('import', busy)),
                            onPressed: busy ? null : connection.pick,
                            child: Text(labels.importFile),
                          ),
                        FilledButton(
                          key: ValueKey(('connect', canConnect)),
                          onPressed: canConnect ? connection.connect : null,
                          child: Text(labels.connect),
                        ),
                      ],
                    ),
                    if (check case final check?)
                      Expanded(child: _LoopbackPage(check: check)),
                  ] else ...[
                    if (!fixtures) ...[
                      Text('${labels.mixedPort} · 127.0.0.1:${profile.port}'),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      '${labels.global} · ${state.selected}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Expanded(
                      child: PrismListView(
                        itemCount: profile.nodes.length,
                        itemBuilder: (context, index) {
                          final node = profile.nodes[index];
                          final selected = node == state.selected;
                          return ListItem(
                            title: Text(
                              node,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Text(
                              selected ? labels.now : labels.select,
                            ),
                            onTap: selected || busy
                                ? null
                                : () => connection.select(node),
                          );
                        },
                      ),
                    ),
                    FilledButton(
                      key: ValueKey(('disconnect', busy)),
                      onPressed: busy ? null : connection.disconnect,
                      child: Text(labels.disconnect),
                    ),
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
