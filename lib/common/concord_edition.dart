import 'package:flutter/foundation.dart';

import 'constant.dart';

const _concordEditionBuild = bool.fromEnvironment('CONCORD_EDITION');
const _concordAppName = 'Myntra Concord';
const _concordDavRootName = 'Myntra-Concord';
const _standardSecretStoreService = 'Myntra panel';
const _concordSecretStoreService = 'Myntra Concord panel';

bool? _concordEditionOverride;

bool get concordEdition => _concordEditionOverride ?? _concordEditionBuild;

void enableConcordEdition() {
  _concordEditionOverride = true;
}

@visibleForTesting
void resetConcordEditionForTest([bool? value]) {
  _concordEditionOverride = value;
}

String appDisplayName({bool? isConcord}) =>
    (isConcord ?? concordEdition) ? _concordAppName : appName;

String autostartEntryId({bool? isConcord}) =>
    appDisplayName(isConcord: isConcord);

bool registersProtocolSchemes({bool? isConcord, bool? isSafeMode}) =>
    !(isConcord ?? concordEdition) && !(isSafeMode ?? safeModeBuild);

String davBackupRoot({bool? isConcord}) =>
    '/${(isConcord ?? concordEdition) ? _concordDavRootName : appName}';

String secretStoreServiceName({bool? isConcord}) =>
    (isConcord ?? concordEdition)
    ? _concordSecretStoreService
    : _standardSecretStoreService;

String pairingInboxAppFolder({bool? isConcord}) =>
    appDisplayName(isConcord: isConcord);
