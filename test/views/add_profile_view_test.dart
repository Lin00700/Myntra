import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/add_server.dart';
import 'package:fl_clash/views/profiles/add.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/host_scaffold.dart';
import 'package:prism_ui/prism_ui.dart';

class _ProfileFilePicker extends FilePickerPlatform {
  _ProfileFilePicker([this.file]);

  final PlatformFile? file;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => file ?? _UnreadableProfileFile();
}

final class _LockFile extends PlatformFile {
  _LockFile(this.uri);

  @override
  final Uri uri;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnreadableProfileFile extends PlatformFile {
  @override
  String get name => 'config.yaml';

  @override
  Future<Uint8List> readAsBytes() async {
    throw const FileSystemException('Could not read selected profile');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProviderContainer _containerFor(
  WidgetTester tester, {
  List<Profile> profiles = const [],
  bool concord = false,
}) {
  const size = Size(1400, 1000);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      profilesProvider.overrideWith(() => TestProfiles(profiles)),
      if (concord)
        coreHandlerProvider.overrideWithValue(
          CoreController.concord('concord'),
        ),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).update((_) => size);
  return container;
}

Future<void> _openMenu(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        child: HostScaffold(
          body: Center(
            child: AddProfileMenu(
              builder: (open) =>
                  FilledButton(onPressed: open, child: const Text('add')),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('add'));
  await tester.pumpAndSettle();
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = Directory.systemTemp.createTempSync('add_profile_view_test');
    await useAppPaths(tempDir);
  });

  tearDownAll(() {
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  testWidgets('offers the QR code, file and link entries', (tester) async {
    final container = _containerFor(tester);

    await _openMenu(tester, container);

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.qrcode), findsOne);
    expect(find.text(l10n.file), findsOne);
    expect(find.text(l10n.link), findsOne);
    expect(find.text(l10n.customProfile), findsNothing);
    expect(tester.takeException(), null);
  });

  testWidgets('Concord shows when the QR image reader is unavailable', (
    tester,
  ) async {
    final container = _containerFor(tester, concord: true);
    await _openMenu(tester, container);
    expect(
      find.text(currentAppLocalizations.serviceUnavailable),
      Platform.isWindows || Platform.isLinux ? findsOneWidget : findsNothing,
    );
    expect(find.text(currentAppLocalizations.file), findsOneWidget);
    expect(find.text(currentAppLocalizations.link), findsOneWidget);
    expect(find.text(currentAppLocalizations.customProfile), findsOneWidget);
  });

  testWidgets('the link entry opens the add-server sheet', (tester) async {
    final container = _containerFor(tester);

    await _openMenu(tester, container);
    await tester.tap(find.text(currentAppLocalizations.link));
    await tester.pumpAndSettle();

    expect(find.byType(AddServerForm), findsOne);
    expect(tester.takeException(), null);
  });

  testWidgets('an unreadable file shows an error and adds no profile', (
    tester,
  ) async {
    final previousPicker = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _ProfileFilePicker();
    addTearDown(() => FilePickerPlatform.instance = previousPicker);
    final container = _containerFor(tester);

    await _openMenu(tester, container);
    await tester.tap(find.text(currentAppLocalizations.file));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not read selected profile'), findsOne);
    expect(container.read(profilesProvider), isEmpty);
    // The read fails before the menu hands over to the profiles page.
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
    expect(tester.takeException(), null);
  }, timeout: const Timeout(Duration(seconds: 15)));

  testWidgets('Concord refuses to import its single-instance lock', (
    tester,
  ) async {
    final lock = await tester.runAsync(
      () async => File(await appPath.lockFilePath).create(),
    );
    final previousPicker = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _ProfileFilePicker(_LockFile(lock!.uri));
    addTearDown(() => FilePickerPlatform.instance = previousPicker);
    final container = _containerFor(tester, concord: true);

    await _openMenu(tester, container);
    await tester.runAsync(
      () =>
          container.read(profilesActionProvider.notifier).addProfileFormFile(),
    );
    await tester.pumpAndSettle();

    expect(find.text(currentAppLocalizations.importConfigInvalid), findsOne);
    expect(container.read(profilesProvider), isEmpty);
  }, timeout: const Timeout(Duration(seconds: 15)));
}
