import 'dart:io';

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
  if (!Platform.isLinux || !kDebugMode || !safeModeBuild) {
    throw UnsupportedError('Use make run-concord on Linux');
  }
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await desktopWindow.ensureInitialized();
  final executable = File(
    Platform.resolvedExecutable,
  ).parent.uri.resolve('concord');
  final check = ConcordCheck(ConcordDesktop(executable.toFilePath()));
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
  runApp(ConcordApp(check: check.run));
  await desktopWindow.show();
}

class ConcordApp extends StatelessWidget {
  final Future<int> Function() check;

  const ConcordApp({super.key, required this.check});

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
      home: _LoopbackPage(check: check),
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
    return Surface(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: FutureBuilder<int>(
            future: _check,
            builder: (context, snapshot) {
              final running =
                  snapshot.connectionState == ConnectionState.waiting;
              final port = snapshot.data;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Myntra · Concord',
                    style: AppTextStyle.title2.of(context, emphasized: true),
                  ),
                  const SizedBox(height: 24),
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
      ),
    );
  }
}
