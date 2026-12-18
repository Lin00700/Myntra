import 'package:fl_clash/common/release_version.dart';

const autoUpdateInterval = Duration(hours: 6);

const autoInstallCountdown = Duration(seconds: 15);
const autoInstallReminder = Duration(seconds: 5);

enum AutoUpdateStep { none, notify, download }

AutoUpdateStep autoUpdateStep({
  required bool enabled,
  required bool selfUpdatable,
}) {
  if (!enabled) return AutoUpdateStep.none;
  return selfUpdatable ? AutoUpdateStep.download : AutoUpdateStep.notify;
}

enum ReadyUpdateStep { ask, installNow, countDown, onExit }

/// [unattended] is false where installing needs the user, such as Windows
/// without the Helper, whose installer asks for elevation.
ReadyUpdateStep readyUpdateStep({
  required bool unattended,
  required bool windowVisible,
  required bool deferred,
}) {
  if (!unattended) return ReadyUpdateStep.ask;
  if (deferred) return ReadyUpdateStep.onExit;
  return windowVisible ? ReadyUpdateStep.countDown : ReadyUpdateStep.installNow;
}

bool skipsRelease(ReleaseVersion release, ReleaseVersion? skipped) {
  return skipped != null && release.compareTo(skipped) <= 0;
}

/// Older releases let any program of the user's drive the core, and on macOS
/// kept it setuid root where the user can write. The Helper holds the same floor.
const rollbackFloor = ReleaseVersion(0, 9, 9);

ReleaseVersion? rollbackTarget({
  required ReleaseVersion installed,
  required ReleaseVersion? retained,
}) {
  if (retained == null ||
      retained.compareTo(installed) >= 0 ||
      !retained.concord && retained < rollbackFloor) {
    return null;
  }
  return retained;
}
