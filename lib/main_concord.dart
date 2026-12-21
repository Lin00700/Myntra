import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_linux/file_selector_linux.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/concord_update.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/main.dart' show runApplication;
import 'package:fl_clash/models/common.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/connection/concord_connection.dart';
import 'package:fl_clash/views/connection/concord_development_data.dart';
import 'package:fl_clash/views/connection/concord_session_links.dart';
import 'package:fl_clash/views/connection/concord_update_panel.dart';
import 'package:fl_clash/widgets/input.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:rust_api/rust_api.dart';
import 'package:rust_api/window.dart';

Future<void> main(List<String> args) async {
  const release = bool.fromEnvironment('CONCORD_RELEASE');
  if (!isConcordBuildSupported(
    isDesktop: Platform.isLinux || Platform.isWindows || Platform.isMacOS,
    debugMode: kDebugMode,
    safeMode: safeModeBuild,
    releaseMode: kReleaseMode,
    concordRelease: release,
  )) {
    throw UnsupportedError('Use a Concord desktop build target');
  }
  const fixtures = bool.fromEnvironment('CONCORD_FIXTURES');
  const executable = String.fromEnvironment('CONCORD_CORE');
  final corePath = executable.isNotEmpty
      ? executable
      : p.join(
          p.dirname(Platform.resolvedExecutable),
          Platform.isWindows ? 'concord.exe' : 'concord',
        );
  final core = ConcordDesktop(corePath);
  final check = ConcordCheck(core);
  if (!fixtures && args.contains('--check-loopback')) {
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
  if (!fixtures && !args.contains('--preview')) {
    await runApplication(
      concord: (
        core: () => CoreController.concord(corePath),
        root: Directory(concordDataRoot(Platform.environment)),
      ),
    );
    return;
  }
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await desktopWindow.ensureInitialized();
  final window = Platform.isMacOS || Platform.isLinux ? desktopWindow : null;
  final links = fixtures ? null : ConcordSessionLinks(core);
  runApp(
    links == null
        ? ConcordApp.development(window: window)
        : ConcordApp(
            window: window,
            check: Platform.isLinux ? check.run : null,
            load: core.loadContent,
            pick: _pickProfile,
            addLinks: links.addLinks,
            loadLinks: links.connect,
            updates: ConcordUpdates.forBuild(),
          ),
  );
  await desktopWindow.show();
}

@visibleForTesting
bool isConcordBuildSupported({
  required bool isDesktop,
  required bool debugMode,
  required bool safeMode,
  required bool releaseMode,
  required bool concordRelease,
}) => isDesktop && (debugMode && safeMode || releaseMode && concordRelease);

@visibleForTesting
String concordDataRoot(
  Map<String, String> environment, {
  String? operatingSystem,
}) {
  final os = operatingSystem ?? Platform.operatingSystem;
  final paths = os == 'windows' ? p.windows : p.posix;
  final home = environment['HOME'];
  final xdg = environment['XDG_DATA_HOME'];
  final base = switch (os) {
    'windows' => environment['APPDATA'],
    'macos' when home != null && paths.isAbsolute(home) => paths.join(
      home,
      'Library',
      'Application Support',
    ),
    'linux' when xdg != null && paths.isAbsolute(xdg) => xdg,
    'linux' when home != null && paths.isAbsolute(home) => paths.join(
      home,
      '.local',
      'share',
    ),
    _ => null,
  };
  if (base == null || !paths.isAbsolute(base)) {
    throw StateError('Concord application data directory is unavailable');
  }
  return paths.join(base, concordBundleId);
}

void _exitApplication() => exit(0);

Future<ConcordFile?> _pickProfile() async {
  final path = Platform.isLinux
      ? (await FileSelectorLinux().openFile())?.path
      : (await FilePicker.pickFile())?.path;
  return path == null ? null : ConcordFile.read(path);
}

class ConcordApp extends StatelessWidget {
  final Future<int> Function()? check;
  final Future<ConcordFile?> Function()? pick;
  final Future<String> Function(String text)? addLinks;
  final Future<ConcordProfile> Function()? loadLinks;
  final Future<ConcordProfile> Function(String content) load;
  final String? initialPath;
  final bool fixtures;
  final DesktopWindow? window;
  final VoidCallback onExit;
  final ConcordUpdates? updates;

  const ConcordApp({
    super.key,
    this.check,
    required Future<ConcordFile?> Function() this.pick,
    required this.load,
    this.addLinks,
    this.loadLinks,
    this.window,
    this.onExit = _exitApplication,
    this.updates,
  }) : initialPath = null,
       fixtures = false;

  const ConcordApp.development({
    super.key,
    this.window,
    this.onExit = _exitApplication,
  }) : updates = null,
       check = null,
       pick = null,
       addLinks = null,
       loadLinks = null,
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
          source: (
            pick: pick,
            addLinks: addLinks,
            loadLinks: loadLinks,
            load: load,
            initialPath: initialPath,
          ),
          check: check,
          fixtures: fixtures,
          window: window,
          onExit: onExit,
          updates: updates,
        ),
      ),
    );
  }
}

class _DesktopPage extends ConsumerStatefulWidget {
  final ConcordSource source;
  final Future<int> Function()? check;
  final bool fixtures;
  final DesktopWindow? window;
  final VoidCallback onExit;
  final ConcordUpdates? updates;

  const _DesktopPage({
    required this.source,
    required this.check,
    required this.fixtures,
    required this.window,
    required this.onExit,
    required this.updates,
  });

  @override
  ConsumerState<_DesktopPage> createState() => _DesktopPageState();
}

class _DesktopPageState extends ConsumerState<_DesktopPage>
    with WindowListener {
  bool _quitting = false;

  @override
  void initState() {
    super.initState();
    widget.window?.addListener(this);
  }

  @override
  void didUpdateWidget(_DesktopPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.window != widget.window) {
      oldWidget.window?.removeListener(this);
      widget.window?.addListener(this);
    }
  }

  @override
  void dispose() {
    widget.window?.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowActivate() {
    if (!_quitting) unawaited(widget.window?.show());
  }

  @override
  Future<void> onWindowShouldTerminate() async {
    if (_quitting) return;
    _quitting = true;
    final onExit = widget.onExit;
    try {
      await ref
          .read(concordConnectionProvider(widget.source).notifier)
          .shutdown();
    } catch (error) {
      stderr.writeln('Concord shutdown failed: $error');
    } finally {
      onExit();
    }
  }

  Future<void> _importLinks(ConcordConnection connection) async {
    final labels = context.appLocalizations;
    final text = await dialogs.showCommonDialog<String>(
      context: context,
      child: EntryDialog<String>(
        title: labels.importFromLink,
        valueField: Field(label: labels.link, value: ''),
        toEntry: (value) => value,
      ),
    );
    if (mounted && text != null) await connection.addLinks(text);
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final check = widget.check;
    final fixtures = widget.fixtures;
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
      ConcordIssue.invalidLinks => labels.shareLinksInvalid,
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
                  if (widget.updates case final updates?)
                    ConcordUpdatePanel(
                      updates: updates,
                      idle: !busy && profile == null,
                      restart: onWindowShouldTerminate,
                    ),
                  if (fixtures) Text(labels.concordFixtureMode),
                  if (!fixtures)
                    Text(
                      labels.concordManualProxyOnly,
                      textAlign: TextAlign.center,
                    ),
                  Semantics(liveRegion: true, child: Text(status)),
                  if (issue != null)
                    Text(
                      issue,
                      style: TextStyle(color: context.colorScheme.error),
                    ),
                  if (state.activity == ConcordActivity.picking ||
                      state.activity == ConcordActivity.importingLinks ||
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
                        if (source.addLinks != null)
                          FilledButton(
                            key: ValueKey(('links', busy)),
                            onPressed: busy
                                ? null
                                : () => _importLinks(connection),
                            child: Text(labels.importFromLink),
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
