import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xterm2/xterm.dart';

/// One shell, carried by the panel's terminal WebSocket, whose close ends it.
/// It outlives its view, so a window built anew finds it running.
class PanelTerminalSession {
  PanelTerminalSession({this.command = ''}) {
    terminal = Terminal(
      maxLines: 5000,
      onOutput: _sendInput,
      onResize: _resized,
    );
    // Holds back a character split across frames; bad UTF-8 shows as U+FFFD.
    _output = const Utf8Decoder(allowMalformed: true).startChunkedConversion(
      StringConversionSink.fromStringSink(_TerminalSink(terminal)),
    );
  }

  final String command;
  late final Terminal terminal;
  late final ByteConversionSink _output;
  WebSocket? _socket;
  StreamSubscription<Object?>? _subscription;
  final _pendingInput = StringBuffer();
  var _started = false;
  var _connected = false;
  var _ended = false;
  var _disposed = false;
  var _cols = 80;
  var _rows = 24;

  void start(Future<PanelApi> Function() api) {
    if (_started) {
      return;
    }
    _started = true;
    unawaited(_connect(api));
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _ended = true;
    unawaited(_subscription?.cancel() ?? Future.value());
    unawaited(_socket?.close() ?? Future.value());
  }

  void _sendInput(String data) {
    if (_ended) {
      return;
    }
    if (!_connected) {
      _pendingInput.write(data);
      return;
    }
    _send(utf8.encode(data));
  }

  /// The panel may have closed the socket before its end reached [_received].
  void _send(Object data) {
    try {
      _socket?.add(data);
    } on StateError {
      _ended = true;
    }
  }

  void _resized(int cols, int rows, int pixelWidth, int pixelHeight) {
    _cols = cols;
    _rows = rows;
    if (!_connected || _ended) {
      return;
    }
    _send(jsonEncode({'type': 'resize', 'cols': cols, 'rows': rows}));
  }

  Future<void> _connect(Future<PanelApi> Function() openApi) async {
    try {
      final api = await openApi();
      final cols = _cols;
      final rows = _rows;
      final socket = await api.terminal(
        command: command,
        cols: cols,
        rows: rows,
      );
      if (_disposed) {
        unawaited(socket.close());
        return;
      }
      _socket = socket;
      _connected = true;
      if (_cols != cols || _rows != rows) {
        _send(jsonEncode({'type': 'resize', 'cols': _cols, 'rows': _rows}));
      }
      if (_pendingInput.isNotEmpty) {
        _send(utf8.encode(_pendingInput.toString()));
        _pendingInput.clear();
      }
      _subscription = socket.listen(
        _received,
        onError: (Object error) =>
            _closed(userFacingErrorMessage(error, currentAppLocalizations)),
        onDone: () {
          if (!_ended) {
            _closed(currentAppLocalizations.panelTerminalClosed);
          }
        },
      );
    } catch (error) {
      if (!_disposed) {
        _closed(userFacingErrorMessage(error, currentAppLocalizations));
      }
    }
  }

  void _received(Object? event) {
    if (event is String) {
      try {
        final control = jsonDecode(event);
        if (control case {'type': 'exit', 'code': final code}) {
          _ended = true;
          terminal.write(
            '\r\n\x1b[2m${currentAppLocalizations.panelTerminalExited(code is int ? code : -1)}\x1b[0m\r\n',
          );
        }
      } on FormatException {
        // A control message the panel does not recognize is not terminal output.
      }
      return;
    }
    if (event is List<int>) {
      _output.add(event);
    }
  }

  void _closed(String message) {
    if (_ended) {
      return;
    }
    _ended = true;
    terminal.write('\r\n\x1b[31m$message\x1b[0m\r\n');
  }
}

/// Shows [session], or else a shell of its own running [command].
class PanelTerminalView extends ConsumerStatefulWidget {
  const PanelTerminalView({
    super.key,
    required this.serverId,
    this.command = '',
    this.session,
  });

  final String serverId;
  final String command;
  final PanelTerminalSession? session;

  @override
  ConsumerState<PanelTerminalView> createState() => _PanelTerminalViewState();
}

class _PanelTerminalViewState extends ConsumerState<PanelTerminalView> {
  late final PanelTerminalSession _session =
      widget.session ?? PanelTerminalSession(command: widget.command);

  @override
  void initState() {
    super.initState();
    _session.start(() => ref.read(panelApiProvider(widget.serverId).future));
  }

  @override
  void dispose() {
    if (widget.session == null) {
      _session.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: TerminalThemes.defaultTheme.background,
      child: TerminalView(
        _session.terminal,
        theme: TerminalThemes.defaultTheme,
        padding: const EdgeInsets.all(8),
        autofocus: true,
      ),
    );
  }
}

class _TerminalSink implements StringSink {
  _TerminalSink(this._terminal);

  final Terminal _terminal;

  @override
  void write(Object? object) => _terminal.write('$object');

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      write(objects.join(separator));

  @override
  void writeCharCode(int charCode) => write(String.fromCharCode(charCode));

  @override
  void writeln([Object? object = '']) => write('$object\n');
}
