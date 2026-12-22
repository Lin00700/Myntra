// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get rule => 'Rule';

  @override
  String get rules => 'Rules';

  @override
  String get global => 'Global';

  @override
  String get direct => 'Direct';

  @override
  String get dashboard => 'Home';

  @override
  String get proxies => 'Proxies';

  @override
  String get profile => 'Profile';

  @override
  String get profiles => 'Profiles';

  @override
  String get tools => 'Settings';

  @override
  String get logs => 'Logs';

  @override
  String get resources => 'Resources';

  @override
  String get trafficUsage => 'Traffic usage';

  @override
  String get networkSpeed => 'Network speed';

  @override
  String get outboundMode => 'Outbound mode';

  @override
  String get serviceStatus => 'Service status';

  @override
  String get serviceRestricted => 'Access restricted';

  @override
  String get serviceAvailable => 'Available';

  @override
  String get serviceUnavailable => 'Unavailable';

  @override
  String get serviceFailed => 'Check failed';

  @override
  String get serviceDisallowedIsp => 'Disallowed ISP';

  @override
  String get serviceBlocked => 'Blocked';

  @override
  String get serviceUnsupportedRegion => 'Region not supported';

  @override
  String get serviceOriginalsOnly => 'Originals only';

  @override
  String get serviceComingSoon => 'Coming soon';

  @override
  String get servicePending => 'Not checked';

  @override
  String get serviceManage => 'Manage services';

  @override
  String get serviceCheckAll => 'Check all';

  @override
  String get upload => 'Upload';

  @override
  String get download => 'Download';

  @override
  String get usedTraffic => 'Used traffic';

  @override
  String get totalTraffic => 'Total traffic';

  @override
  String get expireTime => 'Expiration time';

  @override
  String get nullProfileDesc => 'Add a profile to get started';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get defaultText => 'Default';

  @override
  String get more => 'More';

  @override
  String get other => 'Other';

  @override
  String get about => 'About';

  @override
  String get en => 'English';

  @override
  String get es => 'Spanish';

  @override
  String get fr => 'French';

  @override
  String get ja => 'Japanese';

  @override
  String get ko => 'Korean';

  @override
  String get ru => 'Russian';

  @override
  String get zhCN => 'Simplified Chinese';

  @override
  String get theme => 'Theme';

  @override
  String get extend => 'Extend';

  @override
  String get runtimeConfig => 'Runtime config';

  @override
  String get allowLan => 'Allow LAN';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => 'TUN works only in administrator mode.';

  @override
  String get minimizeOnExit => 'Minimize on exit';

  @override
  String get autoLaunch => 'Auto launch';

  @override
  String get silentLaunch => 'Silent launch';

  @override
  String get autoRun => 'Auto run';

  @override
  String get autoRunDesc => 'Auto run starts the proxy when the app opens.';

  @override
  String get logcat => 'Logcat';

  @override
  String get logcatDesc => 'Turning off Logcat hides the logs entry.';

  @override
  String get updateChannel => 'Update channel';

  @override
  String get updateChannelStable => 'Stable';

  @override
  String get updateChannelPre => 'Prerelease';

  @override
  String get checkCertificate => 'Verify TLS certificates';

  @override
  String get checkCertificateDesc =>
      'With TLS verification off, subscriptions and backups are open to man-in-the-middle attacks.';

  @override
  String get accessControl => 'Access control';

  @override
  String get edit => 'Edit';

  @override
  String get confirm => 'Confirm';

  @override
  String get update => 'Update';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get seconds => 'seconds';

  @override
  String get qrcode => 'QR code';

  @override
  String get qrcodeDesc => 'Scan a QR code to obtain a profile';

  @override
  String get url => 'URL';

  @override
  String get link => 'Link';

  @override
  String get file => 'File';

  @override
  String get name => 'Name';

  @override
  String get profileNameNullValidationDesc => 'Please enter the profile name';

  @override
  String get rename => 'Rename';

  @override
  String get profileUrlNullValidationDesc => 'Please enter the profile URL';

  @override
  String get profileUrlInvalidValidationDesc =>
      'Please enter a valid profile URL';

  @override
  String get autoUpdate => 'Auto update';

  @override
  String get autoUpdateInterval => 'Auto-update interval';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc =>
      'Please enter the auto-update interval';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      'Please enter a valid interval';

  @override
  String get themeMode => 'Theme mode';

  @override
  String get themeColor => 'Theme color';

  @override
  String get preview => 'Preview';

  @override
  String get auto => 'Auto';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get importFromLink => 'Import from link';

  @override
  String get sendFromPhone => 'Send from phone';

  @override
  String get sendFromPhoneTip =>
      'Scan the code with your phone\'s camera and paste the link on the page that opens. Both devices need to be on the same network.';

  @override
  String get sendFromPhoneNoNetwork =>
      'This device is not connected to a local network';

  @override
  String get sendFromPhonePermissionDenied =>
      'Receiving a link from your phone needs the Nearby devices permission, which lets Myntra reach the local network. Turn it on in the app\'s settings.';

  @override
  String get sendFromPhonePageTitle => 'Send a link to Myntra';

  @override
  String get sendFromPhonePageHint => 'Subscription link or proxy share link';

  @override
  String get send => 'Send';

  @override
  String get sendFromPhonePageSent =>
      'Sent. Confirm the import on the other device.';

  @override
  String get sendFromPhoneConfirmTitle => 'Import the link from your phone?';

  @override
  String get shareQrcodeTip =>
      'Scan with Myntra on another device to import this profile.';

  @override
  String get qrcodeTooLongTip =>
      'This link is too long for a QR code. Use Copy link instead.';

  @override
  String get submit => 'Submit';

  @override
  String createProfileFromUrlTip(Object url) {
    return 'Do you want to create a profile from $url?';
  }

  @override
  String get create => 'Create';

  @override
  String get pleaseUploadValidQrcode => 'Please upload a valid QR code';

  @override
  String get blacklistMode => 'Blacklist mode';

  @override
  String get whitelistMode => 'Whitelist mode';

  @override
  String get selectAll => 'Select all';

  @override
  String get cancelSelectAll => 'Deselect all';

  @override
  String get appAccessControl => 'App access control';

  @override
  String get accessControlAllowDesc => 'Only selected apps go through the VPN';

  @override
  String get accessControlNotAllowDesc =>
      'Selected apps are excluded from the VPN';

  @override
  String get accessControlDisabledDesc => 'App access control is disabled';

  @override
  String accessControlSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String get port => 'Port';

  @override
  String get logLevel => 'Log level';

  @override
  String get show => 'Show';

  @override
  String get exit => 'Exit';

  @override
  String get systemProxy => 'System proxy';

  @override
  String get safeMode => 'Safe mode';

  @override
  String safeModeAppTitle(Object appName) {
    return '$appName (Safe mode)';
  }

  @override
  String get project => 'Project';

  @override
  String get core => 'Core';

  @override
  String get tabAnimation => 'Tab animation';

  @override
  String get desc =>
      'A multi-platform proxy client based on ClashMeta, simple and easy to use, open-source and ad-free.';

  @override
  String get startVpn => 'Starting VPN…';

  @override
  String get stopVpn => 'Stopping VPN…';

  @override
  String get localNetworkDeniedTip =>
      'Local network permission denied: using the gvisor stack, LAN is unreachable.';

  @override
  String get compatible => 'Compatibility mode';

  @override
  String get notSelectedTip => 'The current proxy group cannot be selected';

  @override
  String get changeProxyFailedTip =>
      'Failed to switch proxy; the previous selection has been restored';

  @override
  String get databaseWriteFailedTip =>
      'Failed to save the change; it has been rolled back';

  @override
  String get tip => 'Tip';

  @override
  String get account => 'Account';

  @override
  String get backup => 'Backup';

  @override
  String get backupSuccess => 'Backup successful';

  @override
  String get noInfo => 'No info';

  @override
  String get pleaseBindWebDAV => 'Please bind WebDAV';

  @override
  String get bind => 'Bind';

  @override
  String get connectivity => 'Connectivity: ';

  @override
  String get webDAVConfiguration => 'WebDAV configuration';

  @override
  String get address => 'Address';

  @override
  String get addressTip => 'Please enter a valid WebDAV address';

  @override
  String get password => 'Password';

  @override
  String get authentication => 'Authentication';

  @override
  String get authenticationSystemProxyDesc =>
      'The system proxy is not applied while authentication is on.';

  @override
  String get checkUpdate => 'Check for updates';

  @override
  String get discoverNewVersion => 'New version found';

  @override
  String get checkUpdateError => 'The app is already up to date';

  @override
  String get goDownload => 'Download';

  @override
  String get unknown => 'Unknown';

  @override
  String get country => 'Region';

  @override
  String get search => 'Search';

  @override
  String get allowBypass => 'Allow apps to bypass VPN';

  @override
  String get externalController => 'External controller';

  @override
  String get externalControllerDesc =>
      'The external controller listens on port 9090.';

  @override
  String get externalControllerSecret => 'External controller secret';

  @override
  String get ipv6Desc => 'IPv6 traffic is received only while IPv6 is on.';

  @override
  String get app => 'App';

  @override
  String get general => 'General';

  @override
  String get startupAndBackground => 'Startup and background';

  @override
  String get logsAndDiagnostics => 'Logs and diagnostics';

  @override
  String get userAgent => 'User-Agent';

  @override
  String get unifiedDelay => 'Unified delay';

  @override
  String get tcpConcurrent => 'TCP concurrent';

  @override
  String get geodataLoader => 'Geo low-memory mode';

  @override
  String get requests => 'Requests';

  @override
  String get recentRequests => 'Recent requests';

  @override
  String get alwaysFindProcess => 'Always find process';

  @override
  String get init => 'Init';

  @override
  String get infiniteTime => 'Never expires';

  @override
  String get connections => 'Connections';

  @override
  String get liveConnections => 'Live connections';

  @override
  String get speed => 'Speed';

  @override
  String get closeActiveConnections => 'Close all active connections';

  @override
  String closeActiveConnectionsTip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active connections will close.',
      one: '1 active connection will close.',
    );
    return '$_temp0 Apps using them reconnect on their own, though downloads and calls in progress may drop.';
  }

  @override
  String get connectionsAll => 'All';

  @override
  String get connectionsActive => 'Active';

  @override
  String get connectionsFailed => 'Failed';

  @override
  String get connectionsDecrypted => 'Decrypted';

  @override
  String get connectionRuleGlobal => 'Global mode';

  @override
  String get connectionRuleNone => 'No rule';

  @override
  String get failureRefused => 'Refused';

  @override
  String get failureUnreachable => 'Unreachable';

  @override
  String get failureDns => 'DNS failed';

  @override
  String get dnsNoSuchDomain => 'No such domain';

  @override
  String get dnsServerFailure => 'The upstream failed';

  @override
  String get dnsRefused => 'Refused by the upstream';

  @override
  String get dnsTimedOut => 'Query timed out';

  @override
  String get dnsBlockedByRule => 'Blocked by a rule';

  @override
  String get failureHandshake => 'Handshake failed';

  @override
  String get failureOther => 'Other error';

  @override
  String get connectionClosed => 'Closed';

  @override
  String get timeline => 'Timeline';

  @override
  String get connectionInfo => 'Info';

  @override
  String get decryption => 'Decryption';

  @override
  String connectionRuleIndex(Object number) {
    return '#$number';
  }

  @override
  String get handshake => 'Handshake';

  @override
  String get now => 'Now';

  @override
  String get mitmCertificateRefused => 'Certificate refused';

  @override
  String get connectionEndLocal => 'Closed locally';

  @override
  String get connectionEndRemote => 'Closed by the remote';

  @override
  String get connectionEndFinished => 'Finished';

  @override
  String get connectionEndReset => 'Reset';

  @override
  String get connectionEndCore => 'Closed by the Core';

  @override
  String get fakeIpMapping => 'fake-ip mapping';

  @override
  String get dnsFromHosts => 'From hosts';

  @override
  String get condition => 'Condition';

  @override
  String get addCondition => 'Add condition';

  @override
  String get conditionField => 'Field';

  @override
  String get conditionContains => 'Contains';

  @override
  String get conditionEquals => 'Equals';

  @override
  String get conditionTip =>
      'Conditions on one field match any of them, on different fields all. Search takes the same form, as in host:github.com -app:chrome.';

  @override
  String get conditionNotContains => 'Excludes';

  @override
  String get conditionNotEquals => 'Not equal';

  @override
  String get editCondition => 'Edit condition';

  @override
  String conditionValuesIn(String field) {
    return '$field in the list';
  }

  @override
  String conditionShows(String count) {
    return 'Connections shown: $count';
  }

  @override
  String get conditionRows => 'Any in a row, every row';

  @override
  String get clearAll => 'Clear all';

  @override
  String get conditionOr => 'or';

  @override
  String get selectConnection => 'Select a connection';

  @override
  String get selectConnectionHint =>
      'Its timeline, HTTP requests and connection details appear here';

  @override
  String get selectDnsQuery => 'Select a query';

  @override
  String get selectDnsQueryHint =>
      'Its answers, upstream and related connections appear here';

  @override
  String get relatedConnections => 'Related connections';

  @override
  String get upstream => 'Upstream';

  @override
  String get dnsQueryFields => 'Query';

  @override
  String dnsQueryAskedBy(String initiator) {
    return 'Asked by $initiator';
  }

  @override
  String get dnsConditionTip =>
      'Conditions on one field match any of them, on different fields all.';

  @override
  String dnsConditionValuesIn(String field) {
    return '$field in the list';
  }

  @override
  String dnsConditionShows(String count) {
    return 'Queries shown: $count';
  }

  @override
  String get connectionPath => 'Path';

  @override
  String get processPath => 'Process path';

  @override
  String get proxyNode => 'Node';

  @override
  String get closingTime => 'Closed at';

  @override
  String processUid(int uid) {
    return 'UID $uid';
  }

  @override
  String get onlyThisApp => 'Only this app';

  @override
  String get onlyThisDomain => 'Only this domain';

  @override
  String get hideThisHost => 'Hide this host';

  @override
  String get copySummary => 'Copy summary';

  @override
  String get copyDomain => 'Copy domain';

  @override
  String get copyAnswers => 'Copy answers';

  @override
  String get viewHttp => 'View HTTP';

  @override
  String get inbound => 'Inbound';

  @override
  String get intranetIP => 'Intranet IP';

  @override
  String get view => 'View';

  @override
  String get cut => 'Cut';

  @override
  String get copy => 'Copy';

  @override
  String get clipboardWriteFailed =>
      'Couldn\'t copy to the clipboard. The selection may be too large';

  @override
  String get paste => 'Paste';

  @override
  String get testUrl => 'Test URL';

  @override
  String get delayTestTimeout => 'Delay test timeout';

  @override
  String get sync => 'Sync';

  @override
  String get exclude => 'Hide from recent tasks';

  @override
  String get compact => 'Compact';

  @override
  String get tab => 'Tab';

  @override
  String get list => 'List';

  @override
  String get delay => 'Delay';

  @override
  String get style => 'Style';

  @override
  String get size => 'Size';

  @override
  String get sort => 'Sort';

  @override
  String get columns => 'Columns';

  @override
  String get proxyGroup => 'Proxy group';

  @override
  String get go => 'Go';

  @override
  String get externalLink => 'External link';

  @override
  String get autoCloseConnections => 'Auto close connections';

  @override
  String get onlyStatisticsProxy => 'Only count proxy traffic';

  @override
  String get showNotificationStopAction => 'Stop button in notification';

  @override
  String get pureBlackMode => 'Pure black mode';

  @override
  String get sidebar => 'Sidebar';

  @override
  String get backgroundBlur => 'Background blur';

  @override
  String get liquidGlass => 'Liquid Glass';

  @override
  String get keepAliveIntervalDesc => 'TCP keep-alive interval';

  @override
  String get entries => ' entries';

  @override
  String get local => 'Local';

  @override
  String get remote => 'Remote';

  @override
  String get mode => 'Mode';

  @override
  String get time => 'Time';

  @override
  String get source => 'Source';

  @override
  String get action => 'Action';

  @override
  String get intelligentSelected => 'Smart selection';

  @override
  String get clipboardImport => 'Import from clipboard';

  @override
  String get clipboardNoPackageNames =>
      'No package names found in the clipboard';

  @override
  String get clipboardExport => 'Export to clipboard';

  @override
  String get layout => 'Layout';

  @override
  String get tight => 'Tight';

  @override
  String get standard => 'Standard';

  @override
  String get ultra => 'Ultra';

  @override
  String get loose => 'Loose';

  @override
  String get profilesSort => 'Sort profiles';

  @override
  String get start => 'Start';

  @override
  String get runTime => 'Run time';

  @override
  String get stop => 'Stop';

  @override
  String get key => 'Key';

  @override
  String get value => 'Value';

  @override
  String get options => 'Options';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get loopback => 'UWP loopback exemption';

  @override
  String get providers => 'External resources';

  @override
  String get proxyProviders => 'Proxy providers';

  @override
  String get ruleProviders => 'Rule providers';

  @override
  String get providerUrlTip => 'Only remote providers are supported';

  @override
  String get ruleSetEmptyTip => 'The rule set has no usable entries';

  @override
  String get ruleSetMixedTip =>
      'The rule set mixes domains and IP ranges, so its type cannot be told';

  @override
  String get ruleSetInvalidTip => 'This mrs file cannot be read';

  @override
  String get subscriptionInfo => 'Subscription info';

  @override
  String get server => 'Server';

  @override
  String get ntpInterval => 'Sync interval (minutes)';

  @override
  String get dialerProxy => 'Dialer proxy';

  @override
  String get writeToSystem => 'Write to system';

  @override
  String get writeToSystemDesc => 'Write to system has no effect on Android.';

  @override
  String get sniffer => 'Sniffer';

  @override
  String get overrideDestination => 'Override destination';

  @override
  String get forceDnsMapping => 'Force DNS mapping';

  @override
  String get parsePureIp => 'Parse pure IP';

  @override
  String get forceDomain => 'Force domains';

  @override
  String get forceDomainDesc =>
      'Force domains are sniffed too; other connections that already have a domain are left alone.';

  @override
  String get skipDomain => 'Skip domains';

  @override
  String get skipSrcAddress => 'Skip source addresses';

  @override
  String get skipDstAddress => 'Skip destination addresses';

  @override
  String get sniffProtocols => 'Protocols';

  @override
  String get ports => 'Ports';

  @override
  String get overrideEntries => 'Override entries';

  @override
  String get addOverrideEntry => 'Add override entry';

  @override
  String get dnsOverrideDesc =>
      'Added entries replace the DNS of URL and file profiles.';

  @override
  String get settingEntries => 'settings';

  @override
  String get addSettingEntry => 'Add setting';

  @override
  String get profileSettingsDesc =>
      'Applies to this profile only; anything not added uses its default.';

  @override
  String get healthCheck => 'Health check';

  @override
  String get discardChanges => 'Discard the changes?';

  @override
  String get quickEdit => 'Quick edit';

  @override
  String get status => 'Status';

  @override
  String get statusDesc => 'With DNS off, the system DNS is used.';

  @override
  String get respectRules => 'Respect rules';

  @override
  String get respectRulesDesc =>
      'Respect rules needs a Proxy Server Nameserver.';

  @override
  String get dnsMode => 'DNS mode';

  @override
  String get fakeipRange => 'Fake-IP range';

  @override
  String get fakeipFilter => 'Fake-IP filter';

  @override
  String get useHosts => 'Use hosts';

  @override
  String get useSystemHosts => 'Use system hosts';

  @override
  String get fallbackFilter => 'Fallback filter';

  @override
  String get domain => 'Domain';

  @override
  String get listenRoutingMark => 'Listen routing mark';

  @override
  String get listenRoutingMarkDesc =>
      'Listen routing mark works only on Linux.';

  @override
  String get ipv6Timeout => 'IPv6 timeout (ms)';

  @override
  String get cacheAlgorithm => 'Cache algorithm';

  @override
  String get cacheMaxSize => 'Cache size';

  @override
  String get fakeipRange6 => 'Fake-IP range (IPv6)';

  @override
  String get fakeipFilterMode => 'Fake-IP filter mode';

  @override
  String get fakeipTtl => 'Fake-IP TTL';

  @override
  String get reset => 'Reset';

  @override
  String get actionView => 'Show/Hide';

  @override
  String get actionStart => 'Start/Stop';

  @override
  String get actionMode => 'Switch mode';

  @override
  String get actionProxy => 'System proxy';

  @override
  String get actionTun => 'TUN';

  @override
  String get actionRuleMode => 'Rule mode';

  @override
  String get actionGlobalMode => 'Global mode';

  @override
  String get actionDirectMode => 'Direct mode';

  @override
  String get actionDelayTest => 'Test all delays';

  @override
  String get actionUpdateProfiles => 'Update profiles';

  @override
  String get disclaimer => 'Disclaimer';

  @override
  String get disclaimerDesc =>
      'Before using Myntra (\"the Software\"), please read this statement carefully and make sure you understand it. Tapping \"Agree\" means you have read and understood what follows. If you do not want to continue, tap \"Exit\".';

  @override
  String get disclaimerSoftwareTitle => 'Nature of the software';

  @override
  String get disclaimerSoftwareContent =>
      'The Software is an open-source network proxy client built on the Clash.Meta (mihomo) core. It only provides local tooling such as configuration management, rule-based routing, and traffic forwarding.';

  @override
  String get disclaimerNoServiceStatement =>
      'The Software itself does not provide any proxy server, node, subscription, or network access service, and has no partnership, agency, or guarantee relationship with any provider of such services.';

  @override
  String get disclaimerUsageTitle => 'About use';

  @override
  String get disclaimerUsageContent =>
      'Any commercial activity anyone carries out with the Software, including paid distribution, bundled sales, or use as part of a commercial service, is unrelated to the Software\'s developers, who do not endorse, support, or guarantee it.\n\nYou are responsible for complying with the laws where you live, and you bear the consequences of any unlawful use of the Software.';

  @override
  String get disclaimerResponsibilityTitle => 'Your responsibility';

  @override
  String get disclaimerResponsibilityContent =>
      'You are responsible for making sure that using the Software is lawful where you live, and you alone bear the legal responsibility for everything you do with it and its consequences.\n\nThe subscriptions, nodes, and configurations you import are your own choice. Whether their source is lawful, their content is safe, and their service is reliable is a matter between you and their providers.';

  @override
  String get disclaimerThirdPartyTitle => 'Third-party content';

  @override
  String get disclaimerThirdPartyContent =>
      'Subscription links, configuration files, rule sets, scripts, external resources, and external links are all provided by third parties. The developers cannot and do not review or guarantee their legality, accuracy, security, or availability.\n\nAny data leak, financial loss, account ban, or other loss caused by third-party content is to be settled between you and the third party; the developers bear no responsibility for it.';

  @override
  String get disclaimerWarrantyTitle => 'No warranty';

  @override
  String get disclaimerWarrantyContent =>
      'The Software is provided \"as is\" and \"as available\", without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, non-infringement, uninterrupted availability, freedom from errors, or freedom from security vulnerabilities.\n\nThe developers do not guarantee that the Software will meet your needs or that it will run without interruption or error.';

  @override
  String get disclaimerLiabilityTitle => 'Limitation of liability';

  @override
  String get disclaimerLiabilityContent =>
      'To the maximum extent permitted by applicable law, neither the developers nor any contributor shall be liable for any direct, indirect, incidental, special, punitive, or consequential damages arising from the use of or inability to use the Software, including but not limited to data loss, device damage, network failures, business interruption, lost profits, or any resulting legal dispute, even if advised of the possibility of such damages.';

  @override
  String get disclaimerPrivacyTitle => 'Data collection and privacy';

  @override
  String get disclaimerPrivacyContent =>
      'The Software does not collect or upload your subscription URLs, node details, configuration content, visited websites, connection records, traffic content, or logs. This data stays on your device and the developers have no access to it.\n\nThe Software only reaches the network when you use a feature that needs it, such as fetching the subscription URL you provided when updating a profile, or contacting GitHub when checking for updates.\n\nThe Software includes no analytics or crash reporting service on any platform.';

  @override
  String get disclaimerLicenseTitle => 'Open-source license';

  @override
  String get disclaimerLicenseContent =>
      'The Software is open source under the GPL-3.0 license. Under that license you may run, study, modify, and distribute it; when you distribute the Software or a modified version, you must provide its source code under GPL-3.0 as well and keep the original copyright notices.\n\nThird-party components in the Software, including the Clash.Meta core, follow their own licenses. The original authors are not responsible for any problem arising from versions modified or distributed by others.';

  @override
  String get disclaimerChangesTitle => 'Changes to this statement';

  @override
  String get disclaimerChangesContent =>
      'This statement may be revised in later releases; each release carries the version that applies to it.';

  @override
  String get disclaimerAcceptTitle => 'Relation to the open-source license';

  @override
  String get disclaimerAcceptContent =>
      'This statement explains the nature, risks, and responsibilities of using the Software. It is not an additional term beyond GPL-3.0 and does not limit any right that license grants you, including to run, copy, modify, and distribute the Software. Where the two differ, GPL-3.0 prevails.';

  @override
  String get disclaimerRestateTitle => 'Restate the statement';

  @override
  String get disclaimerRestateTip =>
      'To confirm you understand, enter the following statement in full in the field below:';

  @override
  String get disclaimerRestateHint => 'Enter the statement above';

  @override
  String get disclaimerRestateMismatch => 'Does not match the statement';

  @override
  String get disclaimerAcknowledgeTitle => 'Confirm the statement';

  @override
  String get disclaimerAcknowledgeTip =>
      'To confirm you understand, read the following statement and check the box below:';

  @override
  String get disclaimerAcknowledgeLabel =>
      'I have read and understand this statement';

  @override
  String get agree => 'Agree';

  @override
  String get hotkeyManagement => 'Hotkey management';

  @override
  String get hotkeyDesc =>
      'Global hotkeys work even while the window is hidden. Tap an action to record its key combination.';

  @override
  String get hotkeyNotSet => 'Not set';

  @override
  String get pressKeyboard => 'Press a key combination';

  @override
  String hotkeyNeedsModifier(Object modifiers) {
    return 'Include at least one of $modifiers';
  }

  @override
  String hotkeyConflictWith(Object action) {
    return 'Already used by “$action”. Saving moves it here.';
  }

  @override
  String get hotkeyUnavailable =>
      'Not registered, it may be taken by another app';

  @override
  String get remove => 'Remove';

  @override
  String get noNetwork => 'No network';

  @override
  String get exportLogs => 'Export logs';

  @override
  String get exportDiagnostics => 'Export diagnostics';

  @override
  String get exportDiagnosticsDesc =>
      'Logs and status for a bug report, without subscription links, IPs or passwords; visited domains stay';

  @override
  String get exportSuccess => 'Export successful';

  @override
  String get iconStyle => 'Icon style';

  @override
  String get iconStyleFilled => 'Filled';

  @override
  String get iconStylePlain => 'Plain';

  @override
  String get iconStyleHidden => 'Hidden';

  @override
  String get filter => 'Filter';

  @override
  String get hideTimeoutProxies => 'Hide timed-out proxies';

  @override
  String get stackMode => 'Stack mode';

  @override
  String get network => 'Network';

  @override
  String get bypassDomain => 'Bypass domains';

  @override
  String get pacMode => 'PAC mode';

  @override
  String get pacScript => 'PAC script';

  @override
  String get bypassDomainDesc =>
      'Bypass domains apply only while the system proxy is on.';

  @override
  String get bypassLocalWindowsOnly => 'Windows only: host names without a dot';

  @override
  String get resetTip => 'Are you sure you want to reset?';

  @override
  String get icon => 'Icon';

  @override
  String get noData => 'No data';

  @override
  String get fontFamily => 'Font family';

  @override
  String get installedFonts => 'Installed fonts';

  @override
  String get toggle => 'Toggle';

  @override
  String get system => 'System';

  @override
  String get routeAddress => 'Route addresses';

  @override
  String get interfaceNameMode => 'Outbound interface';

  @override
  String get interfaceNameModeClear => 'Clear';

  @override
  String get interfaceNameModeFollow => 'Follow config';

  @override
  String get interfaceNameModeCustom => 'Custom';

  @override
  String get interfaceName => 'Interface name';

  @override
  String get copyEnvVar => 'Copy environment variables';

  @override
  String get memoryInfo => 'Memory info';

  @override
  String get total => 'Total';

  @override
  String get releaseMemory => 'Release memory';

  @override
  String get memoryCoreHeapInuse => 'Heap in use';

  @override
  String get memoryCoreHeapIdle => 'Heap idle';

  @override
  String get memoryCoreStack => 'Goroutine stacks';

  @override
  String get memoryCoreRuntime => 'Runtime overhead';

  @override
  String get memoryCoreNotRunning => 'Core is not running';

  @override
  String get memoryAppResident => 'Resident memory';

  @override
  String get memoryAppShared => 'App & shared';

  @override
  String get memoryEstimateDesc =>
      'Estimated from process resident memory; it may differ from what the system reports.';

  @override
  String get memoryEstimateSharedDesc =>
      'The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.';

  @override
  String get memoryReleased => 'Memory released';

  @override
  String memoryReleasedSize(Object size) {
    return 'Released $size';
  }

  @override
  String get releaseMemoryFailed => 'Failed to release memory';

  @override
  String get dialog => 'Dialog';

  @override
  String get cancel => 'Cancel';

  @override
  String get fileIsUpdate => 'The file has been modified. Save the changes?';

  @override
  String get profileHasUpdate =>
      'The profile has been modified. Turn off auto update?';

  @override
  String get hasCacheChange => 'Cache the changes?';

  @override
  String get copySuccess => 'Copied successfully';

  @override
  String get copyLink => 'Copy link';

  @override
  String get exportFile => 'Export file';

  @override
  String get cacheCorrupt => 'The cache is corrupted. Clear it?';

  @override
  String get detectionTip => 'Relies on a third-party API; for reference only';

  @override
  String get listen => 'Listen';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get lineWrap => 'Word wrap';

  @override
  String get none => 'None';

  @override
  String get advancedConfig => 'Advanced configuration';

  @override
  String get addRule => 'Add rule';

  @override
  String get content => 'Content';

  @override
  String get ruleTarget => 'Rule target';

  @override
  String get exitDefault => 'Default';

  @override
  String get customExit => 'Custom exit';

  @override
  String get inputExitName => 'Enter the exit name';

  @override
  String get scriptFailed => 'The script failed';

  @override
  String get sourceIp => 'Source IP';

  @override
  String get noResolve => 'Don\'t resolve IP';

  @override
  String get saveChanges => 'Save the changes?';

  @override
  String get applyNow => 'Apply now';

  @override
  String get applied => 'Applied';

  @override
  String get cannotSave => 'Can\'t save';

  @override
  String get navigationBarStyle => 'Bottom bar';

  @override
  String get floating => 'Floating';

  @override
  String get docked => 'Docked';

  @override
  String get slide => 'Slide';

  @override
  String get fade => 'Fade';

  @override
  String get pureBlack => 'Pure black';

  @override
  String get customColor => 'Custom color';

  @override
  String get colorStyle => 'Color style';

  @override
  String get grid => 'Grid';

  @override
  String get spectrum => 'Spectrum';

  @override
  String get sliders => 'Sliders';

  @override
  String get hue => 'Hue';

  @override
  String get saturation => 'Saturation';

  @override
  String get brightness => 'Brightness';

  @override
  String get hex => 'Hex';

  @override
  String get monochromeScheme => 'Monochrome';

  @override
  String get vividStyle => 'Vivid';

  @override
  String get tintedStyle => 'Tinted';

  @override
  String get softStyle => 'Soft';

  @override
  String get developerMode => 'Developer mode';

  @override
  String get developerModeEnableTip => 'Developer mode is enabled.';

  @override
  String get messageTest => 'Message test';

  @override
  String get messageTestTip => 'This is a message.';

  @override
  String get crashTest => 'Crash test';

  @override
  String get crashDetected => 'Crash detected';

  @override
  String crashDetectedTip(Object name) {
    return 'The app failed to finish launching twice in a row. To break the loop, the profile $name has been deselected and automatic setup was skipped. You can select it again at any time.';
  }

  @override
  String get launchInterrupted => 'Launch did not finish';

  @override
  String get launchInterruptedTip =>
      'The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.';

  @override
  String get clearData => 'Clear data';

  @override
  String get textScale => 'Text scaling';

  @override
  String get textScalePreview => 'Text in the app will look like this';

  @override
  String get followSystem => 'Follow system';

  @override
  String get internet => 'Internet';

  @override
  String get systemApp => 'System apps';

  @override
  String get noNetworkApp => 'No-network apps';

  @override
  String get restoreStrategy => 'Restore strategy';

  @override
  String get restoreStrategyOverride => 'Override';

  @override
  String get restoreStrategyCompatible => 'Compatible';

  @override
  String get logsTest => 'Logs test';

  @override
  String emptyTip(Object label) {
    return '$label cannot be empty';
  }

  @override
  String urlTip(Object label) {
    return '$label must be a URL';
  }

  @override
  String get invalidLinkTip => 'Not a subscription link or a proxy share link';

  @override
  String numberTip(Object label) {
    return '$label must be a number';
  }

  @override
  String numberRangeTip(Object label, Object min, Object max) {
    return '$label must be between $min and $max';
  }

  @override
  String get interval => 'Interval';

  @override
  String existsTip(Object label) {
    return '$label already exists';
  }

  @override
  String maxLengthTip(Object label, Object max) {
    return '$label must be at most $max characters';
  }

  @override
  String get singleImport => 'Single import';

  @override
  String get batchImport => 'Batch import';

  @override
  String get batchUrlInputTip => 'One URL per line';

  @override
  String get batchLinkInputTip => 'One link per line';

  @override
  String batchPreviewTip(Object count, Object skipped) {
    return '$count to add, $skipped skipped as existing';
  }

  @override
  String lineIssueTip(Object line, Object message) {
    return 'Line $line: $message';
  }

  @override
  String singleValueTip(Object label) {
    return '$label must be a single item';
  }

  @override
  String deleteTip(Object label) {
    return 'Are you sure you want to delete this $label?';
  }

  @override
  String deleteMultipTip(Object label) {
    return 'Are you sure you want to delete the selected $label?';
  }

  @override
  String nullTip(Object label) {
    return 'No $label yet';
  }

  @override
  String get script => 'Script';

  @override
  String get color => 'Color';

  @override
  String get unnamed => 'Unnamed';

  @override
  String get pleaseEnterScriptName => 'Please enter a script name';

  @override
  String get mixedPort => 'Mixed port';

  @override
  String get socksPort => 'SOCKS port';

  @override
  String get redirPort => 'Redir port';

  @override
  String get tproxyPort => 'TProxy port';

  @override
  String portTip(Object label) {
    return '$label must be between 1024 and 49151';
  }

  @override
  String get portConflictTip => 'Please enter a different port';

  @override
  String get import => 'Import';

  @override
  String get importFile => 'Import from file';

  @override
  String get importUrl => 'Import from URL';

  @override
  String get startFromScratch => 'Start from scratch';

  @override
  String details(Object label) {
    return '$label details';
  }

  @override
  String get creationTime => 'Creation time';

  @override
  String get process => 'Process';

  @override
  String get host => 'Host';

  @override
  String get destination => 'Destination';

  @override
  String get destinationIPASN => 'Destination IP ASN';

  @override
  String get specialProxy => 'Special proxy';

  @override
  String get specialRules => 'Special rules';

  @override
  String get remoteDestination => 'Remote destination';

  @override
  String get networkType => 'Network type';

  @override
  String get proxyChains => 'Proxy chain';

  @override
  String get log => 'Log';

  @override
  String get connection => 'Connection';

  @override
  String get request => 'Request';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connecting => 'Connecting…';

  @override
  String get restartCoreTip => 'Are you sure you want to restart the core?';

  @override
  String get forceRestartCoreTip =>
      'Are you sure you want to force restart the core?';

  @override
  String get dnsHijacking => 'DNS hijacking';

  @override
  String get coreStatus => 'Core status';

  @override
  String get appendSystemDns => 'Append system DNS';

  @override
  String get editRule => 'Edit rule';

  @override
  String get addedRules => 'Added rules';

  @override
  String get addedRulesAfterScript =>
      'Inserted after the script runs, ahead of the profile\'s rules';

  @override
  String get controlGlobalAddedRules => 'Control global added rules';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get rulePresetBlockQuic => 'Block QUIC';

  @override
  String get rulePresetBlockStun => 'Block STUN';

  @override
  String get rulePresetBlockDot => 'Block DNS over TLS';

  @override
  String get rulePresetBlockLoopback => 'Block proxy loopback';

  @override
  String get rulePresetSystemServicesDirect => 'Apple and Microsoft direct';

  @override
  String get rulePresetBittorrentDirect => 'BitTorrent direct';

  @override
  String get rulePresetLanDirect => 'LAN direct';

  @override
  String get extendScript => 'Extend script';

  @override
  String get goToConfigureScript => 'Go to script configuration';

  @override
  String get goToConfigureAddedRules => 'Go to added rules configuration';

  @override
  String get editGlobalRules => 'Edit global rules';

  @override
  String get confirmForceCrashCore =>
      'Are you sure you want to force crash the core?';

  @override
  String get confirmClearAllData => 'Are you sure you want to clear all data?';

  @override
  String get loading => 'Loading…';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get justNow => 'Just now';

  @override
  String yearsAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}y ago',
    );
    return '$_temp0';
  }

  @override
  String monthsAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}mo ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}d ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}h ago',
    );
    return '$_temp0';
  }

  @override
  String minutesAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}m ago',
    );
    return '$_temp0';
  }

  @override
  String get noLongerRemind => 'Don\'t remind me again';

  @override
  String get turnOn => 'Turn on';

  @override
  String get turnOff => 'Turn off';

  @override
  String get vpnConfigChangeDetected => 'VPN settings changed. Tap to restart';

  @override
  String get restart => 'Restart';

  @override
  String get speedStatistics => 'Speed statistics';

  @override
  String get resetPageChangesTip =>
      'This page has changes. Are you sure you want to reset?';

  @override
  String get customProfile => 'Custom';

  @override
  String get customResources => 'Custom';

  @override
  String get unknownNetworkError => 'Unknown network error';

  @override
  String get backupFromNewerVersion =>
      'This backup comes from a newer version of the app. Update the app before restoring it';

  @override
  String get networkTimeoutError =>
      'The request timed out. Check your network or proxy, then try again';

  @override
  String get networkHostLookupError =>
      'Couldn\'t resolve the server address. Check that the URL is correct and DNS is working';

  @override
  String get monochromeIcon => 'Monochrome icon';

  @override
  String get networkConnectionError =>
      'Couldn\'t connect to the server. Check your network connection or proxy settings';

  @override
  String get networkTlsError =>
      'Secure connection failed. The server\'s certificate may be invalid, or the connection is being intercepted';

  @override
  String get networkCancelledError => 'The request was cancelled';

  @override
  String networkAccessDeniedError(Object code) {
    return 'The server denied access (HTTP $code). The link may have expired, or the credentials are wrong';
  }

  @override
  String networkNotFoundError(Object code) {
    return 'Nothing was found at this address (HTTP $code). Check that the URL is correct';
  }

  @override
  String get networkRateLimitedError =>
      'Too many requests (HTTP 429). Wait a moment and try again';

  @override
  String networkServerError(Object code) {
    return 'The server ran into a problem (HTTP $code). Try again later';
  }

  @override
  String networkBadResponseError(Object code) {
    return 'The server rejected the request (HTTP $code)';
  }

  @override
  String networkRequestFailed(Object detail) {
    return 'Network request failed: $detail';
  }

  @override
  String get invalidBackupFile => 'Invalid backup file';

  @override
  String get pruneCache => 'Prune cache';

  @override
  String get backupAndRestore => 'Backup and restore';

  @override
  String get restore => 'Restore';

  @override
  String get restoreSuccess => 'Restore successful';

  @override
  String get restoreOnlyConfig => 'Restore profiles only';

  @override
  String get restoreAllData => 'Restore all data';

  @override
  String get restoreOnlyServers => 'Restore servers only';

  @override
  String get restoreNoServers => 'This backup has no servers';

  @override
  String get backupPanelPairings => 'Include server pairings';

  @override
  String get backupPanelPairingsDesc =>
      'The backup always lists your servers. Turn this on to also put the tokens and keys they connect with into it, sealed with a backup password, so the servers work after a restore without pairing again.';

  @override
  String get backupPassword => 'Backup password';

  @override
  String get backupPasswordRepeat => 'Repeat password';

  @override
  String get backupPasswordRule => 'At least 8 characters';

  @override
  String get backupPasswordShort =>
      'The backup password needs at least 8 characters';

  @override
  String get backupPasswordMismatch => 'The passwords don\'t match';

  @override
  String get backupPasswordNote =>
      'Myntra does not keep this password. Without it, the server pairings in this backup cannot be opened.';

  @override
  String get backupPasswordWrong => 'Wrong backup password';

  @override
  String get restorePanelPairingsDesc =>
      'This backup holds server pairings sealed with a password. Enter it to restore them, or skip to restore the server list only; those servers then need pairing again.';

  @override
  String get restorePanelPairingsSkip => 'Skip';

  @override
  String get addProfile => 'Add profile';

  @override
  String get delayTest => 'Delay test';

  @override
  String get proxyGroupEmpty => 'Proxy group is empty';

  @override
  String get confirmExitWindow =>
      'Are you sure you want to exit the current window?';

  @override
  String get optional => 'Optional';

  @override
  String get maxFailedTimes => 'Max failures';

  @override
  String get testInterval => 'Test interval';

  @override
  String get excludeFilter => 'Exclude filter';

  @override
  String get expectedStatus => 'Expected status';

  @override
  String get strategy => 'Strategy';

  @override
  String get tolerance => 'Tolerance';

  @override
  String get inputProxyGroupName => 'Enter the proxy group name';

  @override
  String get helperCorruptTip =>
      'Helper service unavailable; TUN mode cannot be enabled. Reinstall Myntra to restore it.';

  @override
  String get tunAuthorizationFailed =>
      'Myntra\'s core has no administrator rights, so protection isn\'t working. Tap to authorize it again.';

  @override
  String get sudoPasswordTitle => 'Enter your password for sudo';

  @override
  String coreBlockedByPolicyTip(Object code) {
    return 'Windows refused to run MyntraCore.exe (error $code). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow Myntra in that policy or turn it off, then try again.';
  }

  @override
  String get coreBlockedBySmartAppControlTip =>
      'Windows Smart App Control blocked MyntraCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start Myntra again. Smart App Control cannot be turned back on without reinstalling Windows.';

  @override
  String get hideFromList => 'Hide from list';

  @override
  String get testWhenUsed => 'Test when used';

  @override
  String get disableUDP => 'Disable UDP';

  @override
  String get confirmDeleteProxyGroup =>
      'Are you sure you want to delete this proxy group?';

  @override
  String get ruleEmpty => 'Rule is empty';

  @override
  String get inputRuleContent => 'Enter the rule content';

  @override
  String get ruleSet => 'Rule set';

  @override
  String get selectRuleSet => 'Please select a rule set';

  @override
  String get splitStrategy => 'Split strategy';

  @override
  String get selectSplitStrategy => 'Please select a split strategy';

  @override
  String get noResolveHostname => 'Don\'t resolve hostname';

  @override
  String get matchSourceIp => 'Match source IP';

  @override
  String get basicInfo => 'Basic info';

  @override
  String get additionalParameters => 'Additional parameters';

  @override
  String get proxyType => 'Proxy type';

  @override
  String get basicStrategy => 'Basic strategies';

  @override
  String get editProxy => 'Edit proxy';

  @override
  String get addNodes => 'Add nodes';

  @override
  String get addProxyGroup => 'Add proxy group';

  @override
  String get editProxyGroup => 'Edit proxy group';

  @override
  String get iconUrl => 'Icon URL';

  @override
  String get iconRecords => 'Icon records';

  @override
  String get custom => 'Custom';

  @override
  String get ruleActionDomainDesc => 'Match the full domain';

  @override
  String get ruleActionDomainSuffixDesc => 'Match a domain suffix';

  @override
  String get ruleActionDomainKeywordDesc => 'Match a domain keyword';

  @override
  String get ruleActionDomainRegexDesc => 'Match a domain regex';

  @override
  String get ruleActionDomainWildcardDesc =>
      'Wildcard match; only * and ? are supported';

  @override
  String get ruleActionGeositeDesc => 'Match domains in Geosite';

  @override
  String get ruleActionIpCidrDesc => 'Match an IP address range';

  @override
  String get ruleActionIpCidr6Desc =>
      'Match an IP address range; IP-CIDR6 is just an alias';

  @override
  String get ruleActionIpSuffixDesc => 'Match an IP suffix range';

  @override
  String get ruleActionIpAsnDesc => 'Match the IP\'s ASN';

  @override
  String get ruleActionGeoipDesc => 'Match the IP\'s country code';

  @override
  String get ruleActionSrcGeoipDesc => 'Match the source IP\'s country code';

  @override
  String get ruleActionSrcIpAsnDesc => 'Match the source IP\'s ASN';

  @override
  String get ruleActionSrcIpCidrDesc => 'Match a source IP address range';

  @override
  String get ruleActionSrcIpSuffixDesc => 'Match a source IP suffix range';

  @override
  String get ruleActionDstPortDesc => 'Match the destination port range';

  @override
  String get ruleActionSrcPortDesc => 'Match the source port range';

  @override
  String get ruleActionInPortDesc => 'Match the inbound port';

  @override
  String get ruleActionInTypeDesc => 'Match the inbound type';

  @override
  String get ruleActionInUserDesc =>
      'Match the inbound username; separate multiple usernames with /';

  @override
  String get ruleActionInNameDesc => 'Match the inbound name';

  @override
  String get ruleActionRematchNameDesc =>
      'Match the rematch name; separate multiple names with /';

  @override
  String get ruleActionProcessPathDesc => 'Match by the full process path';

  @override
  String get ruleActionProcessPathRegexDesc => 'Match by process path regex';

  @override
  String get ruleActionProcessPathWildcardDesc =>
      'Match by process path wildcard; only * and ? are supported';

  @override
  String get ruleActionProcessNameDesc =>
      'Match by process name; matches the package name on Android';

  @override
  String get ruleActionProcessNameRegexDesc =>
      'Match by process name regex; matches the package name on Android';

  @override
  String get ruleActionProcessNameWildcardDesc =>
      'Match by process name wildcard; only * and ? are supported';

  @override
  String get ruleActionUidDesc => 'Match the Linux user ID';

  @override
  String get ruleActionNetworkDesc => 'Match TCP or UDP';

  @override
  String get ruleActionDscpDesc =>
      'Match the DSCP mark (tproxy UDP inbound only)';

  @override
  String get ruleActionRuleSetDesc =>
      'Reference a rule set; requires rule-providers';

  @override
  String get ruleActionAndDesc => 'Logical rule AND';

  @override
  String get ruleActionOrDesc => 'Logical rule OR';

  @override
  String get ruleActionNotDesc => 'Logical rule NOT';

  @override
  String get ruleActionSubRuleDesc =>
      'Match into a sub-rule; mind the parentheses';

  @override
  String get ruleActionMatchDesc => 'Match all requests, no conditions needed';

  @override
  String get contentNotEmpty => 'Content cannot be empty';

  @override
  String get splitStrategyNotEmpty => 'Split strategy cannot be empty';

  @override
  String get timeout => 'Timeout';

  @override
  String get delayFailed => 'Failed';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule is an invalid SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target is an invalid policy';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName is an invalid proxy provider';
  }

  @override
  String invalidRuleSet(Object ruleSet) {
    return '$ruleSet is an invalid rule set';
  }

  @override
  String get invalidNetworkContent => 'Only tcp or udp is supported';

  @override
  String get invalidRangeContent =>
      'Enter numbers or ranges such as 80 or 8000-9000, separated by /';

  @override
  String get invalidDscpContent => 'A DSCP mark cannot exceed 63';

  @override
  String get invalidCidrContent =>
      'Enter an IP range in CIDR form such as 192.168.0.0/16';

  @override
  String get invalidPortRangeContent =>
      'Enter a port or a range such as 443 or 8000-9000';

  @override
  String get invalidHostContent => 'Enter a domain or an IP address';

  @override
  String get invalidListenContent =>
      'Enter an address and port such as 0.0.0.0:1053';

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName is an invalid proxy';
  }

  @override
  String get locationPermissionRequired => 'Location permission required';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check $appName in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.';
  }

  @override
  String get prerequisites => 'Prerequisites';

  @override
  String get ignoreBatteryOptimization => 'Ignore battery optimization';

  @override
  String get locationPermission => 'Location permission';

  @override
  String get locationPermissionDesc =>
      'The system requires location permission to read the Wi-Fi name. On Android choose \"Allow all the time\", otherwise the Wi-Fi name cannot be read while the app is in the background.';

  @override
  String get excludeSsids => 'Exclude SSIDs';

  @override
  String get excludeSsidsDesc =>
      'When connected to Wi-Fi with an excluded SSID, the app\'s running state switches automatically.';

  @override
  String get ssidsEmpty => 'SSIDs are empty';

  @override
  String get onDemand => 'On demand';

  @override
  String get locationPermissionDeniedMessage =>
      'Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.';

  @override
  String get addSsid => 'Add SSID';

  @override
  String get editSsid => 'Edit SSID';

  @override
  String get authorized => 'Authorized';

  @override
  String get tapToAuthorize => 'Tap to authorize';

  @override
  String get suspended => 'Suspended…';

  @override
  String get minutes => 'minutes';

  @override
  String secondsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String proxiesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label proxies',
      one: '1 proxy',
    );
    return '$_temp0';
  }

  @override
  String rulesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label rules',
      one: '1 rule',
    );
    return '$_temp0';
  }

  @override
  String proxyGroupsCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label proxy groups',
      one: '1 proxy group',
    );
    return '$_temp0';
  }

  @override
  String get changelogBreaking => 'Breaking changes';

  @override
  String get changelogFeatures => 'New features';

  @override
  String get changelogFixes => 'Bug fixes';

  @override
  String get changelogPerformance => 'Performance';

  @override
  String get changelogReverts => 'Reverts';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get minimize => 'Minimize';

  @override
  String get maximize => 'Maximize';

  @override
  String get unmaximize => 'Restore down';

  @override
  String get pinWindow => 'Pin window';

  @override
  String get unpinWindow => 'Unpin window';

  @override
  String get exitFullScreen => 'Exit full screen';

  @override
  String get torch => 'Flashlight';

  @override
  String get pickFromAlbum => 'Choose from album';

  @override
  String get scrollToSelected => 'Scroll to selected';

  @override
  String get showMore => 'Expand';

  @override
  String get showLess => 'Collapse';

  @override
  String get previousMatch => 'Previous match';

  @override
  String get nextMatch => 'Next match';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noSearchResults => 'No matching results';

  @override
  String get noActiveConnections => 'No active connections';

  @override
  String get noFailedConnections => 'No failed connections';

  @override
  String get noFailedDnsQueries => 'No failed DNS queries';

  @override
  String get noCachedDnsQueries => 'No DNS queries answered from cache';

  @override
  String get noFailedHttpRequests => 'No failed HTTP requests';

  @override
  String get noRewrittenHttpRequests => 'No rewritten HTTP requests';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get authorize => 'Authorize';

  @override
  String get installedAppsPermissionRequired => 'App list permission required';

  @override
  String get installedAppsPermissionDesc =>
      'This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.';

  @override
  String get installedAppsPermissionDeniedMessage =>
      'The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.';

  @override
  String get outboundIp => 'Outbound IP';

  @override
  String get ipAddress => 'IP address';

  @override
  String get ipQualityLevel => 'Level';

  @override
  String get ipQualityGood => 'Good';

  @override
  String get ipQualityNormal => 'Normal';

  @override
  String get ipQualityRisky => 'Risky';

  @override
  String get ipType => 'Type';

  @override
  String get ipTypeResidential => 'Residential';

  @override
  String get ipTypeMobile => 'Mobile network';

  @override
  String get ipTypeBusiness => 'Business';

  @override
  String get ipTypeHosting => 'Data center';

  @override
  String get ipFlags => 'Flags';

  @override
  String get ipFlagProxy => 'Proxy';

  @override
  String get ipFlagVpn => 'VPN';

  @override
  String get ipFlagTor => 'Tor';

  @override
  String get ipFlagAbuser => 'Abuse history';

  @override
  String get ipOrganization => 'Organization';

  @override
  String get ipAsn => 'ASN';

  @override
  String get ipQualitySource => 'Answered by';

  @override
  String get ipQualitySources => 'Sources';

  @override
  String get ipQualityFailed => 'Couldn\'t determine the IP type';

  @override
  String get ipQualityRetry => 'Check again';

  @override
  String get ipSourceNoType => 'No type';

  @override
  String get ipSourceRateLimited => 'Rate limited';

  @override
  String get ipSourceIpMismatch => 'Different outbound IP';

  @override
  String get hideIp => 'Hide IP';

  @override
  String get unsupportedByConcordCore => 'Not supported by Concord core';

  @override
  String get editorUnavailable => 'Editor unavailable';

  @override
  String get replace => 'Replace';

  @override
  String get replaceAll => 'Replace all';

  @override
  String get cameraPermissionRequired => 'Camera permission required';

  @override
  String get cameraPermissionDesc =>
      'Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.';

  @override
  String get cameraUnavailable => 'Camera unavailable';

  @override
  String get retry => 'Retry';

  @override
  String get invalidProfileQrcode =>
      'This QR code doesn\'t contain a profile link';

  @override
  String get dnsQueries => 'DNS queries';

  @override
  String get recordType => 'Record type';

  @override
  String get answers => 'Answers';

  @override
  String get responseCode => 'Response code';

  @override
  String get error => 'Error';

  @override
  String get initiator => 'Initiator';

  @override
  String get cache => 'Cache';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get nonTextProviderFile => 'This external resource is not a text file';

  @override
  String get addCustomProxy => 'Add proxy';

  @override
  String get definitionNotMap =>
      'The configuration must be a YAML mapping with a name and a type';

  @override
  String get ruleTextInvalid =>
      'The rule must start with a supported type, such as DOMAIN,example.com,DIRECT';

  @override
  String get ruleListInvalid =>
      'The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT';

  @override
  String get shareLinksInvalid => 'No proxy could be read from the links';

  @override
  String shareLinkUnreadable(Object link) {
    return 'No proxy could be read from $link';
  }

  @override
  String proxiesProfileLabel(Object name, Object count) {
    return '$name and others ($count proxies)';
  }

  @override
  String get singleShareLinkOnly =>
      'Enter one link here; edit several from the quick edit of the list';

  @override
  String get username => 'Username';

  @override
  String get emptyFallback => 'Empty fallback';

  @override
  String get defaultSelected => 'Default selection';

  @override
  String get hashByInUser => 'Hash by inbound user';

  @override
  String get appProxiesEmpty => 'No local proxies';

  @override
  String get nodes => 'Nodes';

  @override
  String get localProxies => 'Local proxies';

  @override
  String get customIssueEmptyName => 'The name is empty';

  @override
  String customIssueReservedName(Object name) {
    return '$name is a built-in policy name and cannot be used here';
  }

  @override
  String customIssueDuplicateName(Object name) {
    return 'The name $name is already used by another proxy or proxy group';
  }

  @override
  String customIssueCoreRejected(Object message) {
    return 'The core cannot parse this proxy: $message';
  }

  @override
  String customIssueMissingProxies(Object names) {
    return 'These proxies or policies do not exist: $names';
  }

  @override
  String customIssueMissingProviders(Object names) {
    return 'These proxy providers do not exist: $names';
  }

  @override
  String get customIssueNoProxySource =>
      'No proxies or proxy providers are selected, so the core rejects this group';

  @override
  String customIssueGroupLoop(Object path) {
    return 'Proxy groups reference each other in a loop: $path';
  }

  @override
  String customIssueInvalidEmptyFallback(Object name) {
    return 'The empty fallback must be a proxy, but $name does not exist or is a proxy group';
  }

  @override
  String customIssueInvalidFilter(Object name, Object message) {
    return '$name is not a valid regex: $message';
  }

  @override
  String customIssueMissingDialer(Object name) {
    return 'The dialer proxy $name does not exist';
  }

  @override
  String customIssueDialerLoop(Object proxy, Object target) {
    return '$proxy dials through $target, which leads back to $proxy, so the dial loops';
  }

  @override
  String dialerProxyLoopStopped(Object name) {
    return 'Dialing through $name leads back to the proxy that uses it, so the connection was stopped';
  }

  @override
  String customIssuesSummary(Object count) {
    return '$count items have problems, and applying this profile may fail';
  }

  @override
  String providerInUse(Object label, Object profiles) {
    return '$label is still used by $profiles, which will not work properly once it is deleted. Are you sure you want to delete it?';
  }

  @override
  String proxyGroupInUse(Object label) {
    return '$label is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?';
  }

  @override
  String proxiesRemovedTip(Object removed) {
    return 'These proxies will be deleted: $removed. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?';
  }

  @override
  String proxiesReplacedTip(Object removed, Object added) {
    return 'These proxies will be deleted: $removed. These will be added: $added. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?';
  }

  @override
  String get fontSize => 'Size';

  @override
  String get large => 'Large';

  @override
  String get extraLarge => 'Extra large';

  @override
  String get switchProfile => 'Switch profile';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get filters => 'Filters';

  @override
  String get label => 'Label';

  @override
  String get regex => 'Regex';

  @override
  String get matchCase => 'Match case';

  @override
  String get iconSets => 'Icon sets';

  @override
  String get invalidIconSet => 'Not a valid icon set';

  @override
  String get recommendedIcons => 'Suggested';

  @override
  String get localImage => 'Local image';

  @override
  String get iconSetsEmptyTip =>
      'No icon sets yet. Add them in Custom profile resources → Icon sets';

  @override
  String get outbound => 'Outbound';

  @override
  String get strictRoute => 'Strict route';

  @override
  String get congestionController => 'TCP congestion control';

  @override
  String get congestionControllerDesc =>
      'TCP congestion control works only with the mips stack.';

  @override
  String get routeExcludeAddress => 'Route exclude addresses';

  @override
  String get keepAliveIdle => 'TCP keep-alive idle';

  @override
  String get disableKeepAlive => 'Disable TCP keep-alive';

  @override
  String get routingMark => 'Routing mark';

  @override
  String get strictRouteDesc =>
      'With IPv6 off, strict route also blocks this device’s IPv6 connections.';

  @override
  String get initFailed => 'Startup failed';

  @override
  String get initFailedTip =>
      'Myntra ran into an error while starting and can\'t continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.';

  @override
  String get errorDetails => 'Error details';

  @override
  String get stackTrace => 'Stack trace';

  @override
  String get clearDataAndExitTip =>
      'This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.';

  @override
  String clearDataFailed(Object detail) {
    return 'Couldn\'t clear the data: $detail';
  }

  @override
  String get bypassPrivateRoute => 'Bypass private addresses';

  @override
  String get disableIcmpForwarding => 'Disable ICMP forwarding';

  @override
  String get disableIcmpForwardingDesc =>
      'With ICMP forwarding disabled, ping no longer shows the real latency.';

  @override
  String get excludeInterface => 'Excluded interfaces';

  @override
  String get includeInterface => 'Included interfaces';

  @override
  String get includeInterfaceDesc =>
      'Once set, excluded interfaces no longer apply.';

  @override
  String get includeUid => 'Included user IDs';

  @override
  String get excludeUid => 'Excluded user IDs';

  @override
  String get excludeSrcPort => 'Excluded source ports';

  @override
  String get excludeDstPort => 'Excluded destination ports';

  @override
  String get udpTimeout => 'UDP timeout';

  @override
  String get udpTimeoutDesc =>
      'The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.';

  @override
  String get dnsHijackDesc =>
      'Without this entry, TUN hijacks every DNS query to port 53 (any:53).';

  @override
  String get tunOverrideDesc =>
      'Added entries override every profile; a custom profile’s own entries win.';

  @override
  String get generalOverrideDesc =>
      'Added entries replace every profile’s own setting.';

  @override
  String get profileTunSettingsDesc =>
      'For this profile only; wins over the TUN overrides in network settings.';

  @override
  String settingsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settings',
      one: '1 setting',
    );
    return '$_temp0';
  }

  @override
  String sectionsInEffect(Object count) {
    return '$count in effect';
  }

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get additionalPrefix => 'Name prefix';

  @override
  String get additionalSuffix => 'Name suffix';

  @override
  String get skipCertVerify => 'Skip certificate verification';

  @override
  String get ipVersion => 'IP version';

  @override
  String get addFilters => 'Add filters';

  @override
  String failedItem(Object label, Object message) {
    return '$label: $message';
  }

  @override
  String failedCount(Object count) {
    return '$count items failed. Tap to view';
  }

  @override
  String get importConfigInvalid =>
      'This file is not a config that can be imported';

  @override
  String get importConfigReplaceTip =>
      'Importing replaces the proxy groups, rules and settings this profile has now';

  @override
  String get hostname => 'Hostname';

  @override
  String get cipher => 'Cipher';

  @override
  String get protocol => 'Protocol';

  @override
  String get protocolParam => 'Protocol parameter';

  @override
  String get obfs => 'Obfuscation';

  @override
  String get obfsParam => 'Obfuscation parameter';

  @override
  String get obfsPassword => 'Obfuscation password';

  @override
  String get obfsMode => 'Obfuscation mode';

  @override
  String get obfsHost => 'Obfuscation host';

  @override
  String get plugin => 'Plugin';

  @override
  String get pluginMode => 'Plugin mode';

  @override
  String get pluginHost => 'Plugin host';

  @override
  String get pluginPath => 'Plugin path';

  @override
  String get pluginUsername => 'Plugin username';

  @override
  String get pluginPassword => 'Plugin password';

  @override
  String get pluginCipher => 'Plugin cipher';

  @override
  String get privateKey => 'Private key';

  @override
  String get publicKey => 'Public key';

  @override
  String get privateKeyPassphrase => 'Private key passphrase';

  @override
  String get preSharedKey => 'Pre-shared key';

  @override
  String get secretKey => 'Key';

  @override
  String get transport => 'Transport';

  @override
  String get uploadBandwidth => 'Upload bandwidth';

  @override
  String get downloadBandwidth => 'Download bandwidth';

  @override
  String get protocolVersion => 'Protocol version';

  @override
  String get portHopping => 'Port hopping';

  @override
  String get hopInterval => 'Hop interval';

  @override
  String get congestionControl => 'Congestion control';

  @override
  String get udpRelayMode => 'UDP relay mode';

  @override
  String get allowedIps => 'Allowed IPs';

  @override
  String get remoteDnsResolve => 'Remote DNS resolution';

  @override
  String get clientFingerprint => 'Client fingerprint';

  @override
  String get requestHeaders => 'Request headers';

  @override
  String transportHeaders(Object transport) {
    return '$transport Headers';
  }

  @override
  String get required => 'Required';

  @override
  String get ageSecretKey => 'Age secret key';

  @override
  String get ageEncryptedProfile => 'Encrypted profile';

  @override
  String get ageSecretKeyRequiredTip =>
      'This profile is encrypted with age and needs an age secret key to decrypt';

  @override
  String get currentOutboundDesc =>
      'Holds the start button and can\'t be removed';

  @override
  String get running => 'Running';

  @override
  String get root => 'Root';

  @override
  String get notRunning => 'Not running';

  @override
  String trafficPeak(Object value) {
    return 'Peak $value';
  }

  @override
  String trafficTotal(Object value) {
    return 'Total $value';
  }

  @override
  String get ipQualityShort => 'Quality';

  @override
  String get ipTypeUnknown => 'Unknown type';

  @override
  String get tapIconToRetry => 'Tap the icon to retry';

  @override
  String get networkTakeover => 'Traffic takeover';

  @override
  String portValue(Object port) {
    return 'Port $port';
  }

  @override
  String serviceAbnormalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issues',
      one: '1 issue',
    );
    return '$_temp0';
  }

  @override
  String get serviceAllAvailable => 'All available';

  @override
  String get serviceShownOnDashboard => 'Shown on the dashboard';

  @override
  String groupTimeoutCount(Object count) {
    return '$count timed out';
  }

  @override
  String get groupCountUnit => 'groups';

  @override
  String groupCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String get proxyGroupsAfterStart =>
      'Groups show up here once the core starts';

  @override
  String get usedShort => 'used';

  @override
  String profileUpdatedAt(Object time) {
    return 'Updated $time';
  }

  @override
  String profileExpiresIn(Object date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Expires $date, $_temp0 left';
  }

  @override
  String profileDaysLeft(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get target => 'Target';

  @override
  String get outboundExit => 'Exit';

  @override
  String get duration => 'Duration';

  @override
  String get traffic => 'Traffic';

  @override
  String get totalDownload => 'Downloaded';

  @override
  String get totalUpload => 'Uploaded';

  @override
  String get initiatorShort => 'From';

  @override
  String get result => 'Result';

  @override
  String get elapsed => 'Took';

  @override
  String get connectionStats => 'Connection stats';

  @override
  String get connectionStatsDesc =>
      'Live connections, recent requests and DNS queries';

  @override
  String get memoryInfoDesc => 'Memory the app and the core use';

  @override
  String get editDashboard => 'Edit dashboard';

  @override
  String get done => 'Done';

  @override
  String get dashboardAddableSection => 'Available to add';

  @override
  String customImportDroppedSubRules(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$label SUB-RULE rules were dropped, since custom profiles do not support sub-rules',
      one:
          '1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules',
    );
    return '$_temp0';
  }

  @override
  String get autoInclude => 'Auto-include';

  @override
  String get allReferencedProxies => 'All referenced proxies';

  @override
  String get allReferencedProxyProviders => 'All referenced proxy providers';

  @override
  String get clearDnsCache => 'Clear DNS cache';

  @override
  String get dnsCacheCleared => 'DNS cache cleared';

  @override
  String get clearDnsCacheFailed => 'Failed to clear DNS cache';

  @override
  String get select => 'Select';

  @override
  String get preferred => 'Preferred';

  @override
  String get addToLocalProxies => 'Add to local proxies';

  @override
  String addedToLocalProxies(Object name) {
    return 'Added $name to local proxies';
  }

  @override
  String alreadyInLocalProxies(Object name) {
    return '$name is already in local proxies';
  }

  @override
  String get mitm => 'MITM';

  @override
  String get httpsDecryption => 'HTTPS decryption';

  @override
  String get httpCapture => 'HTTP capture';

  @override
  String get httpCaptureNoHosts =>
      'Nothing is recorded until hosts are added under Hostname.';

  @override
  String get httpCaptureLimit => 'Maximum records';

  @override
  String get httpCaptureMemoryOnly => 'Kept in memory only';

  @override
  String get httpRequests => 'HTTP requests';

  @override
  String httpRequestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count HTTP requests',
      one: '1 HTTP request',
    );
    return '$_temp0';
  }

  @override
  String latestHttpRequest(String request) {
    return 'Latest $request';
  }

  @override
  String get httpRequestsMissing =>
      'Requests made before capture was on, or since cleared, are not listed.';

  @override
  String get noHttpRequests => 'No requests yet';

  @override
  String get noHttpRequestsHint =>
      'This connection is decrypted, and the HTTP requests on it will appear here';

  @override
  String get httpRequestCleared => 'This request is no longer kept';

  @override
  String get httpCaptureOff => 'Capture is off';

  @override
  String get inProgress => 'In progress';

  @override
  String get method => 'Method';

  @override
  String get originalUrl => 'Original URL';

  @override
  String get httpTiming => 'Timing';

  @override
  String get httpWaiting => 'Waiting';

  @override
  String get httpReceiving => 'Receiving';

  @override
  String get requestBody => 'Request body';

  @override
  String get response => 'Response';

  @override
  String get responseBody => 'Response body';

  @override
  String get responseHeaders => 'Response headers';

  @override
  String get matchedRules => 'Matched rules';

  @override
  String get overview => 'Overview';

  @override
  String get viewAll => 'View all';

  @override
  String get copyAsBase64 => 'Copy as Base64';

  @override
  String get copyAsCurl => 'Copy as cURL';

  @override
  String get closeConnection => 'Close connection';

  @override
  String get copyHost => 'Copy host';

  @override
  String get copyDestination => 'Copy destination';

  @override
  String get copyRequest => 'Copy request';

  @override
  String get copyResponse => 'Copy response';

  @override
  String get copyResponseBody => 'Copy response body';

  @override
  String get httpBodyProtobufGuess =>
      'Read as Protobuf without its schema: field numbers only, and the types are guesses.';

  @override
  String get exportHar => 'Export HAR';

  @override
  String get mitmAddRejectRule => 'Add a reject rule';

  @override
  String get mitmAddMapLocalRule => 'Add a map local rule';

  @override
  String get httpExportPrivateTitle => 'Contains private data';

  @override
  String get httpExportPrivate =>
      'A request can carry cookies, tokens, passwords and form contents. Check what you share, and with whom.';

  @override
  String get mitmRuleCopiedForStash =>
      'This module is a Stash override, so the rule was copied for you to add by hand.';

  @override
  String get binaryData => 'Binary data';

  @override
  String get httpBodyNotKept => 'Not recorded while memory was short.';

  @override
  String get httpBodyTruncated => 'Only the start of this body was recorded.';

  @override
  String httpBodyUndecoded(Object encoding) {
    return 'Could not decode $encoding, so this is the data as it was sent.';
  }

  @override
  String get mitmEnableTip =>
      'Myntra will be able to read everything sent to the decrypted hosts, cookies and passwords included. Turn this on only for hosts you mean to rewrite.';

  @override
  String get generateCertificate => 'Generate certificate';

  @override
  String get regenerateCertificate => 'Regenerate certificate';

  @override
  String get regenerateCertificateTip =>
      'The new certificate replaces the current one, which Myntra takes out of this device\'s trusted roots where it can. Every other device that trusts the current one has to install the new one.';

  @override
  String get exportCertificate => 'Export certificate';

  @override
  String get installCertificate => 'Install to system';

  @override
  String get installCertificateSuccess => 'Certificate installed';

  @override
  String validUntil(Object date) {
    return 'Valid until $date';
  }

  @override
  String get mitmCertificateExportTip =>
      'Export it and trust it on the devices you want to decrypt.';

  @override
  String get mitmTrustReady => 'Trusted';

  @override
  String get mitmTrustUntrusted => 'Not fully trusted';

  @override
  String get mitmTrustNotInstalled => 'Not installed';

  @override
  String get mitmTrustChecking => 'Checking…';

  @override
  String get mitmCertificateAndroidReadyTip =>
      'Only apps that trust user certificates, mostly browsers, are decrypted.';

  @override
  String get mitmAndroidRootDesc =>
      'Without root, only apps that trust user certificates are decrypted.';

  @override
  String get mitmCertificateLinuxTip =>
      'Flatpak browsers need the exported certificate imported by hand.';

  @override
  String mitmCertutilMissing(Object command) {
    return 'Chrome and Firefox keep their own certificate stores, which need certutil: $command';
  }

  @override
  String mitmMissingStores(Object stores) {
    return 'Not yet in: $stores';
  }

  @override
  String get httpRequestsReadFailed => 'Couldn\'t read the requests';

  @override
  String get requestBodyReadFailed => 'Couldn\'t read the request body';

  @override
  String get responseBodyReadFailed => 'Couldn\'t read the response body';

  @override
  String mitmGrpcOverLimit(Object size) {
    return 'Inflates past $size MB; shown compressed';
  }

  @override
  String mitmUntrustedStores(Object stores) {
    return 'Installed but not trusted in: $stores';
  }

  @override
  String get mitmSystemStoreFailed =>
      'Adding the certificate to the system\'s trusted roots failed';

  @override
  String get mitmRootUntilReboot =>
      'No Magisk, KernelSU or APatch was found to keep the certificate. Install it again after the device restarts.';

  @override
  String get mitmRootPendingReboot =>
      'The certificate takes effect after the device restarts.';

  @override
  String get mitmInstallSystemCaTip =>
      'Root was found, so the certificate goes into the system\'s trusted certificates as a FlClash MITM CA module for Magisk, KernelSU or APatch. Every app on this device will then trust it, and anyone holding its private key could decrypt this device\'s HTTPS traffic. To undo it, regenerate the certificate or remove the module in the root manager and restart. If root is denied, it is installed as a user certificate instead.';

  @override
  String get mitmInstallUserCaTip =>
      'No root was found, so the certificate can only be installed as a user certificate. Only apps that trust user certificates, mostly browsers, are decrypted; other apps fail on the hosts you list, so leave those hosts out. On Android 11 and later you finish the install yourself in system settings.';

  @override
  String mitmCertificateSavedTip(Object fileName) {
    return 'Saved $fileName to Downloads. Install it in Settings under Security › Encryption & credentials › Install a certificate › CA certificate.';
  }

  @override
  String get openSettings => 'Open settings';

  @override
  String mitmRemoveOldCertificateTip(Object name) {
    return 'Remove the old certificate, $name, in Settings under Security › Encryption & credentials › Trusted credentials › User, then install the new one.';
  }

  @override
  String mitmOldCertificateLeftTip(Object name) {
    return 'The old certificate, $name, could not be removed. Remove it from the trusted roots yourself.';
  }

  @override
  String mitmOldSystemCertificateLeftTip(Object name) {
    return 'The old certificate, $name, is still among the system\'s trusted CAs. Allow Myntra root access in your root manager and regenerate, or remove the FlClash MITM CA module there and restart.';
  }

  @override
  String get removeCertificate => 'Remove certificate';

  @override
  String get removeCertificateSuccess => 'Certificate removed';

  @override
  String get mitmSystemStoreRemoveFailed =>
      'Removing the certificate from the system\'s trusted roots failed';

  @override
  String get mitmRemoveInSettings => 'Remove in Settings';

  @override
  String mitmRemoveUserCertificateTip(Object name) {
    return 'Android doesn\'t let apps remove user certificates. Remove $name in Settings under Security › Encryption & credentials › Trusted credentials › User.';
  }

  @override
  String get mitmCannotRemove => 'Can\'t remove';

  @override
  String get mitmRemoveSystemCertificateTip =>
      'The FlClash MITM CA root module added the certificate to the system. Allow Myntra root access in your root manager and try again, or remove the module there and restart.';

  @override
  String get mitmDecryptHost => 'Decrypt this host';

  @override
  String mitmDecryptHostTip(Object host) {
    return 'Add $host to the hostname list? Myntra can then read what is sent to it, cookies and passwords included.';
  }

  @override
  String get mitmClientRefusedCertificate =>
      'The client refused the certificate. Install the CA, or exclude this host if the app pins its certificate.';

  @override
  String get mitmExcludeHost => 'Exclude from decryption';

  @override
  String mitmExcludeHostTip(Object host) {
    return 'Add -$host to the top of the hostname list? The host is then never decrypted.';
  }

  @override
  String get urlRewrite => 'URL rewrite';

  @override
  String get headerRewrite => 'Header rewrite';

  @override
  String get bodyRewrite => 'Body rewrite';

  @override
  String get mapLocal => 'Map local';

  @override
  String get requestBodyMock => 'Request body mock';

  @override
  String get clientSourceAddress => 'Client addresses';

  @override
  String get skipVerifyHostname => 'Hosts without certificate checks';

  @override
  String get mitmModules => 'Modules';

  @override
  String get mitmModule => 'Module';

  @override
  String get mitmModuleInvalid =>
      'This is not a Surge module, a Loon plugin, a Quantumult X snippet or a Stash override';

  @override
  String get arguments => 'Arguments';

  @override
  String get mitmRoutingRules => 'Routing rules';

  @override
  String get mitmIgnoredLines => 'Ignored lines';

  @override
  String get mitmModuleRulesDesc => 'Matched before the profile’s rules.';

  @override
  String get mitmRequestRulesDesc =>
      'URL-REGEX and USER-AGENT rules run as URL rewrites, on HTTPS only for listed hosts.';

  @override
  String mitmModuleSystemTip(Object system) {
    return 'Written for $system; some lines may not match apps on this device.';
  }

  @override
  String mitmModuleRequirementTip(Object requirement) {
    return 'The module requires $requirement, which this device does not meet; it may not work as intended.';
  }

  @override
  String mitmExitModules(Object modules) {
    return 'From modules: $modules';
  }

  @override
  String get mitmModuleRiskTitle => 'Turn on this module?';

  @override
  String get mitmNetworkRisk =>
      'While on, it overrides these network settings.';

  @override
  String mitmSkipVerifyRisk(Object hosts) {
    return 'Turning it on stops checking the certificates of these hosts\' servers, so a server posing as one of them goes unnoticed: $hosts';
  }

  @override
  String mitmClientSourceRisk(Object addresses) {
    return 'It decrypts only for these clients: $addresses. With TUN on, this device\'s apps reach Myntra from the TUN\'s address, so they may be left out.';
  }

  @override
  String get mitmClientSourceTunTip =>
      'With TUN on, include its address to decrypt this device’s apps.';

  @override
  String get mitmNetworkChanges => 'Network settings';

  @override
  String mitmChangeReplace(Object values) {
    return 'Replaced with $values';
  }

  @override
  String mitmChangeInsert(Object values) {
    return 'Adds $values first';
  }

  @override
  String mitmChangeAppend(Object values) {
    return 'Adds $values';
  }

  @override
  String get mitmChangeOverridesYours => 'Goes over your setting';

  @override
  String mitmChangeReplacedBy(Object module) {
    return 'Overridden by the module $module';
  }

  @override
  String mitmSkipSection(Object section) {
    return 'The [$section] section is not supported';
  }

  @override
  String get mitmSkipSetting => 'This setting is not supported';

  @override
  String get mitmSkipScriptType => 'This script type is not supported';

  @override
  String get mitmSkipRule => 'This rule type is not supported';

  @override
  String get mitmSkipHttpRulePolicy =>
      'URL-REGEX and USER-AGENT rules only take a REJECT policy';

  @override
  String get mitmSkipFinalRule =>
      'Module rules go first, so a final rule would hide every rule after it';

  @override
  String get mitmSkipDeviceRule =>
      'This rule needs device or network details Myntra cannot read';

  @override
  String get mitmSkipRequirement =>
      'This line’s requirement is not met on this device';

  @override
  String get mitmSkipManagedCa =>
      'Myntra manages the CA certificate; a module cannot change it';

  @override
  String get mitmSkipProxies =>
      'A module cannot change proxies or proxy groups';

  @override
  String get mitmSkipAppOnly =>
      'A feature of the app this was written for that Myntra does not have';

  @override
  String get mitmSkipReflect =>
      'Myntra cannot send packets back to their sender';

  @override
  String get mitmSkipConditional => 'Conditional rewrites are not supported';

  @override
  String get mitmSkipSkipVerifyAll =>
      'Certificate checks are not turned off for every host';

  @override
  String get mitmSkipRelativeData =>
      'The file this line names is not attached; use a URL or attach it';

  @override
  String get mitmSkipNotDownloaded => 'Its file has not been downloaded';

  @override
  String get mitmSkipUnreadable => 'This line cannot be read';

  @override
  String get mitmAddLocalFile => 'Add a local file';

  @override
  String get mitmNewModule => 'New module';

  @override
  String get mitmAttachments => 'Attachments';

  @override
  String get mitmAttachmentsDesc =>
      'Lines refer to attachments by file name, as in script-path=a.js.';

  @override
  String mitmFileTooLarge(Object size) {
    return 'The file is larger than $size MB';
  }

  @override
  String get mitmSkipDisabled => 'Turned off by an argument';

  @override
  String get mitmSkipEvent => 'This event is not supported';

  @override
  String get mitmRunScript => 'Run now';

  @override
  String get mitmScriptCron => 'Scheduled';

  @override
  String get mitmScriptEvent => 'Event';

  @override
  String get mitmScriptGeneric => 'Generic';

  @override
  String get mitmExcluded => 'Excluded';

  @override
  String get mitmScriptNoOutput => 'The script finished without output';

  @override
  String get mitmScriptRiskTitle => 'Run this module\'s scripts?';

  @override
  String get mitmModulesTurnedOff => 'Modules turned off';

  @override
  String mitmModuleTurnedOffDesc(Object name) {
    return 'An update to $name brought scripts or network changes you have not agreed to';
  }

  @override
  String mitmModulesTurnedOffDesc(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modules got updates with scripts or network changes you have not agreed to',
    );
    return '$_temp0';
  }

  @override
  String get mitmScriptRisk =>
      'Its scripts read and change the traffic of the hosts they match, cookies and tokens included, and can send requests of their own. Turn it on only if you trust where it comes from. Once on, its updates take effect without asking again.';

  @override
  String get mitmModuleUnreadableRisk =>
      'The module file could not be read, so what it changes is unknown. Turn it on only if you trust where it comes from.';

  @override
  String get skipServerCertVerify => 'Skip server certificate verification';

  @override
  String get blockQuic => 'Block QUIC';

  @override
  String get http2 => 'HTTP/2';

  @override
  String get decryptUntrusted => 'Decrypt without local trust';

  @override
  String invalidOfCount(Object invalid, Object total) {
    return '$invalid of $total invalid';
  }

  @override
  String get batchLineInputTip => 'One item per line';

  @override
  String get downloadingUpdate => 'Downloading update';

  @override
  String get updateFailed => 'Update failed';

  @override
  String get updateDownloadTest => 'Update download test';

  @override
  String get liveStatusTest => 'Live status cards test';

  @override
  String get updateDownloadStarted =>
      'Downloading the update. Follow its progress on the dashboard.';

  @override
  String get updateReady => 'Update ready';

  @override
  String get updateReadyTip => 'The update has downloaded. Tap to install it.';

  @override
  String get stopUpdateDownloadTip => 'Stop downloading the update?';

  @override
  String get forceRestartCoreAsk => 'Force restart the core?';

  @override
  String get forceRestartCoreAskDesc => 'Connections in progress will drop';

  @override
  String get stopUpdateDownloadDesc => 'What has downloaded is deleted';

  @override
  String get stopDownload => 'Stop';

  @override
  String get updateInstallFailed =>
      'The update could not be installed. You can download it from the release page instead.';

  @override
  String get updateNotVerified =>
      'The downloaded update could not be verified.';

  @override
  String get updateRestartTip =>
      'Myntra closes to install the update and opens again when it is done.';

  @override
  String get updateDownloadFailed => 'The update could not be downloaded.';

  @override
  String get updateFileMissing =>
      'The update file is not in the release. Download it from the release page.';

  @override
  String updateRestartCountdown(Object version) {
    return '$version is ready. Myntra restarts in a few seconds to install it. Tap to wait until you quit.';
  }

  @override
  String get updateOnExitTip => 'The update installs when you quit Myntra.';

  @override
  String get rollback => 'Roll back';

  @override
  String rollbackTo(Object version) {
    return 'Roll back to $version';
  }

  @override
  String rollbackConfirm(Object version) {
    return 'Myntra closes, puts $version back and opens again. Automatic updates skip the version you leave until a newer one is out.';
  }

  @override
  String get rollbackFailed => 'Could not roll back to the earlier version.';

  @override
  String get defaultNameserverDesc =>
      'Resolves the hostnames of the other DNS servers. Use IP addresses only.';

  @override
  String get nameserverDesc =>
      'The default DNS servers, such as 223.5.5.5, tls://1.1.1.1 or https://dns.google/dns-query.';

  @override
  String get fallbackDesc =>
      'Used instead of Nameserver when the fallback filter treats its answer as polluted.';

  @override
  String get proxyServerNameserverDesc =>
      'Resolves proxy server hostnames only.';

  @override
  String get proxyServerNameserverPolicyDesc =>
      'Matching proxy server hostnames use the DNS server given here instead of Proxy Server Nameserver.';

  @override
  String get directNameserverDesc =>
      'Resolves domains for connections that go direct.';

  @override
  String get nameserverPolicyDesc =>
      'Matching domains use the DNS server given here instead of Nameserver and Fallback.';

  @override
  String get fakeipFilterDesc =>
      'These domains get real IPs instead of Fake-IPs. In whitelist mode, only they get Fake-IPs.';

  @override
  String get fallbackFilterGeositeDesc =>
      'Domains in these GeoSite categories are resolved by Fallback directly.';

  @override
  String get fallbackFilterIpcidrDesc =>
      'When Nameserver returns an IP in these ranges, the Fallback answer is used.';

  @override
  String get fallbackFilterDomainDesc =>
      'These domains are resolved by Fallback directly.';

  @override
  String get liveStatus => 'Live status';

  @override
  String get coreStopped => 'Core stopped';

  @override
  String get coreStoppedDesc => 'The app lost its connection to the core';

  @override
  String coreStoppedWithReason(Object reason) {
    return 'The app lost its connection to the core: $reason';
  }

  @override
  String mixedPortReset(Object value, Object port) {
    return 'The mixed port cannot be $value, so it was set back to $port';
  }

  @override
  String get restartCore => 'Restart core';

  @override
  String get installUpdate => 'Install update';

  @override
  String liveStatusPosition(Object index, Object count) {
    return '$index of $count';
  }

  @override
  String get coreStarting => 'Starting core';

  @override
  String get coreStartingDesc => 'Connecting to the core';

  @override
  String get coreRunning => 'Core running';

  @override
  String get coreRunningDesc => 'The app is connected to the core';

  @override
  String get forceRestartCore => 'Force restart';

  @override
  String get vpnPermissionNotGranted =>
      'VPN permission was not granted, so the VPN did not start. An always-on VPN set for another app also blocks it.';

  @override
  String get vpnServiceStartFailed => 'The VPN service could not start.';

  @override
  String get requestPath => 'Path';

  @override
  String get statusCode => 'Status code';

  @override
  String get contentKind => 'Type';

  @override
  String get httpRewritten => 'Rewritten';

  @override
  String get httpAnswerReject => 'Rejected';

  @override
  String get httpAnswerRedirect => 'Redirected';

  @override
  String get httpAnswerScript => 'Script response';

  @override
  String get httpBodyText => 'Text';

  @override
  String get httpBodyImage => 'Image';

  @override
  String get regexReplace => 'Regex replace';

  @override
  String get owningConnection => 'Connection';

  @override
  String get selectHttpRequest => 'Select a request';

  @override
  String get selectHttpRequestHint =>
      'Its request, response and timing appear here';

  @override
  String httpConditionShows(String count) {
    return 'Requests shown: $count';
  }

  @override
  String httpConditionValuesIn(String field) {
    return '$field in the list';
  }

  @override
  String get httpConditionTip =>
      'Conditions on one field match any of them, on different fields all.';

  @override
  String get guardProtected => 'Protected';

  @override
  String get guardBlocked => 'All traffic blocked';

  @override
  String get guardExposed => 'Protection failed';

  @override
  String get guardOff => 'Not connected';

  @override
  String get protection => 'Protection';

  @override
  String get routing => 'Routing';

  @override
  String get routingGlobal => 'Global';

  @override
  String get routingChinaDirect => 'China direct';

  @override
  String get serverNode => 'Servers';

  @override
  String get noServers => 'No servers yet.';

  @override
  String get mintyxDeploy => 'Deploy with Mintyx';

  @override
  String get mintyxDeployHint =>
      'No server yet? Mintyx deploys one on your own VPS in one click and adds it here when it\'s done. Keep Myntra open while it deploys, as the deployer adds the server on this computer directly.';

  @override
  String get guardProtectedDesc => 'Traffic can only leave through the tunnel.';

  @override
  String get guardBlockedDesc =>
      'The tunnel isn\'t ready, so everything is held back.';

  @override
  String get guardExposedDesc =>
      'The kill switch isn\'t working. Traffic may bypass the tunnel. Programs can see your real IP.';

  @override
  String get localProxyUnprotectedDesc =>
      'No kill switch here: only programs set to use this proxy go through the server. Everything else connects directly and shows your real IP.';

  @override
  String get guardOffDesc =>
      'Once connected, all traffic can only leave through the tunnel.';

  @override
  String get guardOffUnprotectedDesc =>
      'Myntra isn\'t carrying traffic, so it may go out directly, outside the tunnel. Connect to protect it again, or pause protection if you mean to go direct.';

  @override
  String get pauseProtection => 'Pause protection';

  @override
  String get pauseProtectionTitle => 'Pause protection?';

  @override
  String get pauseProtectionDesc =>
      'While paused, Myntra blocks nothing, not even at startup: traffic goes out directly and your real IP shows. Turn it off or connect to resume. Otherwise, after startup only devices on the LAN allowlist are reachable until Myntra takes over.';

  @override
  String get pauseProtectionConfirm =>
      'Myntra disconnects and lifts every block, including the one at startup. All traffic then goes out over your local network, and your real IP may be exposed.';

  @override
  String get pauseProtectionFailed =>
      'The block could not be lifted. Try again; if it still fails, reinstall Myntra and pause again.';

  @override
  String get exitConfirmTitle => 'Quit Myntra?';

  @override
  String get exitConfirmMessage =>
      'Once Myntra quits, traffic goes out directly instead of through the proxy until the computer restarts, and your real IP may be exposed. Keep Myntra running to stay protected.';

  @override
  String get pauseProtectionAdminPrompt =>
      'Myntra needs an administrator password to pause protection.';

  @override
  String get pauseProtectionNeedsAdmin =>
      'Protection is still on: pausing it needs administrator approval.';

  @override
  String get strictMode => 'Strict mode';

  @override
  String get strictModeDesc =>
      'In strict mode, nothing goes online while Myntra isn\'t connected. Only an administrator can let traffic out or turn strict mode off.';

  @override
  String get strictModeTitle => 'Turn on strict mode?';

  @override
  String strictModeConfirm(Object lan) {
    return 'From now on, nothing reaches the internet while Myntra isn\'t connected, after a restart too. Disconnecting or quitting can keep the block without an administrator; letting traffic out without Myntra, or turning strict mode off, needs one. Pausing protection is unavailable. Only these local networks stay reachable, and strict mode never widens them: $lan. On a Mac, turn strict mode off before you delete Myntra.';
  }

  @override
  String get strictModeNoLan => 'none';

  @override
  String get strictModeUnavailable =>
      'Strict mode needs Myntra\'s core to have administrator rights. Tap to authorize it, then turn strict mode on again.';

  @override
  String get strictModeOffAdminPrompt =>
      'Myntra needs an administrator password to turn strict mode off.';

  @override
  String get coreAuthorizePrompt =>
      'Myntra needs an administrator password so its kill switch can protect this Mac.';

  @override
  String get reauthorizeCore => 'Authorize again';

  @override
  String get coreNotAuthorized =>
      'Myntra\'s core doesn\'t have administrator rights. Choose Authorize again and follow the system prompt.';

  @override
  String get coreNeedsAdminAccount =>
      'Protection needs an administrator account. Make this account an administrator or log in as one, then exit Myntra and open it again.';

  @override
  String get coreNeedsApplicationsFolder =>
      'Exit Myntra, move it to the Applications folder, then open it from there so it can protect this Mac.';

  @override
  String get allowDirectAdminPrompt =>
      'Myntra needs an administrator password to let this computer go online without Myntra until Myntra connects or starts again, or the computer restarts.';

  @override
  String get strictNeedsAdmin =>
      'Nothing changed: in strict mode this needs administrator approval.';

  @override
  String get guardHeld => 'Blocked until you connect';

  @override
  String get guardHeldDesc =>
      'Strict mode lets nothing out while Myntra isn\'t connected.';

  @override
  String get allowDirect => 'Allow direct access…';

  @override
  String get guardAllowedUntilRestart => 'Direct access allowed';

  @override
  String get guardAllowedDesc =>
      'An administrator let this computer go online without Myntra until Myntra connects or starts again, or the computer restarts.';

  @override
  String get strictDisconnectTitle => 'Disconnect?';

  @override
  String get strictDisconnectMessage =>
      'Strict mode is on. Once disconnected, this computer stays offline unless an administrator allows direct access.';

  @override
  String get strictDisconnectKeepBlocked => 'Disconnect, stay offline';

  @override
  String get strictDisconnectAllow => 'Disconnect and allow direct access…';

  @override
  String get strictQuitTitle => 'Quit Myntra?';

  @override
  String get strictQuitMessage =>
      'Strict mode is on. Once Myntra quits, this computer stays offline unless an administrator allows direct access.';

  @override
  String get strictQuitKeepBlocked => 'Quit, stay offline';

  @override
  String get strictQuitAllow => 'Quit and allow direct access…';

  @override
  String get allowDirectFailed =>
      'Direct access wasn\'t allowed, so this computer stays offline. Try Allow direct access again.';

  @override
  String get strictPauseBlocked =>
      'Pausing is unavailable in strict mode. Turn strict mode off first.';

  @override
  String strictLanRefused(Object entries) {
    return 'Strict mode reaches only the local networks it was turned on with. Not added: $entries';
  }

  @override
  String get lanAllowList => 'LAN allowlist';

  @override
  String get lanAllowListDesc =>
      'Devices on your local network are blocked too. Add the ones you use, such as a NAS at 192.168.1.10 or a whole subnet like 192.168.1.0/24. Finding screen casting targets, AirPlay devices and printers also needs 224.0.0.251 and 239.255.255.250, and AirDrop needs fe80::/10. Allowing the router, or a subnet that includes it, also lets programs ask it for your real public IP.';

  @override
  String get lanAllowListInvalid =>
      'Enter a local network address or subnet, such as 192.168.1.10 or 192.168.1.0/24';

  @override
  String get allowAnyway => 'Allow anyway';

  @override
  String lanAllowRouterConfirm(String entries, String router) {
    return '$entries includes your router $router. Any program on this computer could then ask the router for your real public IP, outside the protection. Allow it anyway?';
  }

  @override
  String lanAllowSubnetConfirm(String entries) {
    return '$entries is a whole subnet. If it holds a router, here or on a network you join later, any program on this computer could ask that router for your real public IP. Allow it anyway?';
  }

  @override
  String get wslRestart => 'Restart WSL';

  @override
  String get wslRestartMessage =>
      'WSL may still be running with its old networking, which gets around the protection whenever the tunnel is down, such as when Myntra closes unexpectedly. After a restart, Windows carries its traffic and it is protected like any other program. Restarting ends every program running in WSL. If WSL has no network after the restart, update it with wsl --update.';

  @override
  String get wslRestartPending =>
      'WSL is taking a while to stop and keeps its old networking until it restarts. Myntra asks again the next time it connects.';

  @override
  String get wslOutdatedTitle => 'Update WSL';

  @override
  String get wslOutdatedMessage =>
      'The WSL on this computer is too old for Myntra to cover, so programs in WSL 2 can get around the protection and expose your real IP. Run wsl --update to update it, then wsl --shutdown to restart it.';

  @override
  String get protectionPaused => 'Protection paused';

  @override
  String get protectionPausedDesc =>
      'Traffic goes out directly, even after a restart. Connect to resume protection.';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get concordDisconnecting => 'Disconnecting…';

  @override
  String get concordConnectionFailed =>
      'Concord could not complete the operation.';

  @override
  String get concordSessionEnded => 'The Concord session ended unexpectedly.';

  @override
  String get concordFixtureMode =>
      'Synthetic development data — no network traffic';

  @override
  String get concordManualProxyOnly =>
      'Only apps configured to use the proxy manually are supported. Import again after quitting.';

  @override
  String exitAddress(String address) {
    return 'Exit $address';
  }

  @override
  String get exitChecking => 'Checking the exit address';

  @override
  String get exitUnavailable => 'Couldn\'t get the exit address';

  @override
  String currentNode(String name) {
    return 'Node $name';
  }

  @override
  String udpVia(String name) {
    return 'UDP via $name';
  }

  @override
  String get udpBlocked => 'UDP blocked: this server has no hy2';

  @override
  String get udpPairHint =>
      'The hy2 node must use the same server address as naive.';

  @override
  String get addServer => 'Add server';

  @override
  String get addServerHint =>
      'Paste share links (naive+https://, naive+quic://, hysteria2://) or subscription URLs, one per line';

  @override
  String get addServerEmpty => 'Paste a link first';

  @override
  String serverLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count server links',
      one: '1 server link',
    );
    return '$_temp0';
  }

  @override
  String subscriptionUrlsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return '$_temp0';
  }

  @override
  String unreadableLinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines aren\'t links',
      one: '1 line isn\'t a link',
    );
    return '$_temp0';
  }

  @override
  String get protocolAll => 'All';

  @override
  String nodeUsed(String size) {
    return 'Used $size';
  }

  @override
  String get resetNodeUsage => 'Reset used traffic';

  @override
  String get resetAllNodeUsage => 'Reset traffic of all servers';

  @override
  String nodeWarningHint(String service) {
    return 'On this server, $service leaves from the server\'s own IP, not the fixed exit.';
  }

  @override
  String get setTrafficQuota => 'Set traffic quota';

  @override
  String get quotaResetDay => 'Reset day of the month (1–31)';

  @override
  String get quotaLimit => 'Monthly traffic (GB)';

  @override
  String get quotaResetDayInvalid => 'Enter a day from 1 to 31';

  @override
  String get quotaLimitInvalid => 'Enter an amount above 0';

  @override
  String quotaUsed(String used, String limit) {
    return 'Used $used / $limit GB';
  }

  @override
  String quotaResetsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to reset',
      one: '1 day to reset',
    );
    return '$_temp0';
  }

  @override
  String get quotaLocalOnly => 'This device only';

  @override
  String get quotaLocalOnlyDesc =>
      'Counts only what this computer sends through Myntra. Other devices are not counted, and your provider may bill differently: some count both directions, some count double.';

  @override
  String get homeTipPurpose =>
      'Myntra is built for computers that run AI agents: while it is connected, every connection either goes through the proxy or is blocked outright, and neither agents nor other programs can get around it.';

  @override
  String homeTipPurposeLanBlocked(String purpose) {
    return '$purpose Devices on your local network are blocked by default as well: the router\'s admin page, NAS and shared folders, printers, screen casting and AirPlay. To use one, add it to the LAN allowlist in Settings › General, which says what to add.';
  }

  @override
  String homeTipPurposeWithWsl(String purpose) {
    return '$purpose WSL 2 is covered too: Windows carries its traffic, so ping does not work inside WSL.';
  }

  @override
  String homeTipPurposeWslOutdated(String purpose) {
    return '$purpose The WSL on this computer is too old to be covered: programs in WSL 2 can get around the protection until you update it with wsl --update.';
  }

  @override
  String get homeTipRouting =>
      'Global: all traffic is forced through the proxy.\nChina direct: local apps use your local network, such as WeChat, KakaoTalk, Naver, VK and Yandex in Russia, Rubika and Digikala in Iran; everything else goes through the proxy.';

  @override
  String get homeTipServers =>
      'Paste a share link to add a server, or import a subscription in Profiles. Tap a server to switch to it.';

  @override
  String get homeTipNext => 'Next';

  @override
  String get homeTipSkip => 'Skip';

  @override
  String get homeTipDone => 'Got it';

  @override
  String get showHomeTipsAgain => 'Show the tips again';

  @override
  String get panelServers => 'Servers';

  @override
  String get mintyxPanel => 'Mintyx panel';

  @override
  String get addPanelServer => 'Add Mintyx panel';

  @override
  String get addPanelServerHint =>
      'Paste the connection code from the panel, or enter its address and API token.';

  @override
  String get panelNameHint => 'Name (optional)';

  @override
  String get panelAddressHint => 'Address, https://…';

  @override
  String get panelTokenHint => 'API token, mtx_…';

  @override
  String panelPinnedCertificate(String fingerprint) {
    return 'Pinned certificate, SHA-256: $fingerprint';
  }

  @override
  String get panelPlainHttpWarning =>
      'Plain HTTP: the token and everything the panel sends travel unencrypted.';

  @override
  String get panelTrustCertificate => 'Trust this certificate?';

  @override
  String panelTrustCertificateDesc(String host, String fingerprint) {
    return 'The system does not trust the certificate of $host. Trust it only if this SHA-256 fingerprint matches the one on your server:\n\n$fingerprint';
  }

  @override
  String get trust => 'Trust';

  @override
  String get panelReplaceCertificate => 'Replace the certificate?';

  @override
  String panelReplaceCertificateDesc(String name, String current, String next) {
    return 'The panel “$name” was added with another certificate. Replace it only if you changed the panel\'s certificate yourself. Otherwise someone may be trying to intercept the connection.\n\nNow: $current\nNew: $next';
  }

  @override
  String get panelSystemTrust => 'any certificate the system trusts';

  @override
  String get panelLinkNotPanel => 'Not a Mintyx panel connection code';

  @override
  String get panelLinkInvalidUrl =>
      'Enter the panel\'s http:// or https:// address';

  @override
  String get panelLinkInvalidToken => 'The API token starts with mtx_';

  @override
  String get panelLinkInvalidFingerprint =>
      'The certificate fingerprint should be 64 hexadecimal characters';

  @override
  String get panelCertificateChanged =>
      'The panel\'s certificate is not the one it was added with. If it was renewed, add the panel again with a new connection code.';

  @override
  String get panelCertificateUntrusted =>
      'The panel\'s certificate is not trusted';

  @override
  String get panelNotMintyx => 'No Mintyx panel answered at this address';

  @override
  String get panelUnauthorized =>
      'The panel rejected the token; it may have been revoked';

  @override
  String get panelReadOnly => 'This token is read-only';

  @override
  String get panelRateLimited => 'Too many requests; try again shortly';

  @override
  String panelRequestFailed(int status) {
    return 'The panel refused the request (HTTP $status)';
  }

  @override
  String get panelTokenMissing =>
      'This device no longer holds the token for this panel; add it again';

  @override
  String get panelSecretStoreFailed =>
      'The system credential store could not be used';

  @override
  String get panelUnreachable => 'Unreachable';

  @override
  String get panelNeedsPairing => 'Needs pairing again';

  @override
  String panelNeedsPairingSsh(String host, String port) {
    return 'Open the Mintyx deployer, connect to this server (address $host, SSH port $port), choose Myntra as the client, tick “Re-pair only” and click “Deploy”. The accounts and lines on the server stay as they are.';
  }

  @override
  String get mintyxGetDeployer => 'Get the Mintyx deployer';

  @override
  String get panelRepairTerminal =>
      'If you use a terminal, you can run this on this computer instead:';

  @override
  String get panelNeedsPairingDirect =>
      'Create a new connection code in the panel, then add the server again.';

  @override
  String get panelConnectionConnected => 'Connected';

  @override
  String get panelConnectionReconnecting => 'Reconnecting';

  @override
  String get panelConnectionDisconnected => 'Disconnected';

  @override
  String get panelConnectionReconnect => 'Reconnect';

  @override
  String get panelConnectionLastError => 'Last error';

  @override
  String panelRestoreAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers were added back.',
      one: '1 server was added back.',
    );
    return '$_temp0';
  }

  @override
  String panelRestoreRefilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count servers already on this computer got their missing pairings back.',
      one: '1 server already on this computer got its missing pairing back.',
    );
    return '$_temp0';
  }

  @override
  String panelRestoreReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count servers already on this computer had pairings that stopped working, so the ones in the backup replaced them.',
      one:
          '1 server already on this computer had a pairing that stopped working, so the one in the backup replaced it.',
    );
    return '$_temp0';
  }

  @override
  String panelRestoreWorking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them work.',
      one: '1 of them works.',
    );
    return '$_temp0';
  }

  @override
  String panelRestoreKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count servers were already on this computer and were left as they were.',
      one: '1 server was already on this computer and was left as it was.',
    );
    return '$_temp0';
  }

  @override
  String get panelRestoreNewer =>
      'The servers in this backup come from a newer version of Myntra and were not restored. Update Myntra, then restore again.';

  @override
  String get panelRestoreUnreadable =>
      'Part of the server pairings in this backup could not be read and was left out.';

  @override
  String get xrayRunning => 'Xray running';

  @override
  String get xrayStopped => 'Xray stopped';

  @override
  String get panelXrayRestartingOften => 'Xray keeps restarting';

  @override
  String panelServerLinesIssue(String verdict, String lines) {
    return '$verdict: $lines';
  }

  @override
  String panelServersOk(int count) {
    return '$count OK';
  }

  @override
  String panelServersNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count need attention',
      one: '1 needs attention',
    );
    return '$_temp0';
  }

  @override
  String get panelUngrouped => 'Ungrouped';

  @override
  String get panelMoveToGroup => 'Move to group';

  @override
  String get panelNewGroup => 'New group…';

  @override
  String get panelGroupName => 'Group name';

  @override
  String get panelRemoveFromGroup => 'Remove from group';

  @override
  String get panelAllVisitors => 'All visitors';

  @override
  String get panelAllVisitorsEmpty => 'No visitors here';

  @override
  String get panelAllServers => 'All servers';

  @override
  String get panelGroups => 'Groups';

  @override
  String get panelSortLastActive => 'Last active';

  @override
  String get panelSortUsage => 'Data used';

  @override
  String panelVisitorLastActive(String time) {
    return 'Last active: $time';
  }

  @override
  String get panelLastActiveNever => 'never';

  @override
  String get panelHost => 'Host';

  @override
  String get panelHostUptime => 'Uptime';

  @override
  String panelHostUptimeDays(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String panelHostUptimeHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String panelHostUptimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get panelHostLoad => 'Load';

  @override
  String panelHostCpus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cores',
      one: '1 core',
    );
    return '$_temp0';
  }

  @override
  String get panelHostMemory => 'Memory';

  @override
  String panelHostMemoryValue(String available, String total) {
    return '$available available of $total';
  }

  @override
  String panelHostDisk(String mount) {
    return 'Disk $mount';
  }

  @override
  String get panelHostDisks => 'Disk';

  @override
  String panelHostDiskValue(String free, String total) {
    return '$free free of $total';
  }

  @override
  String get panelOverviewAllGood => 'All good';

  @override
  String panelOverviewNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things need attention',
      one: '1 thing needs attention',
    );
    return '$_temp0';
  }

  @override
  String get panelOverviewXrayDown => 'Xray is not running';

  @override
  String get panelOverviewStopped => 'Stopped';

  @override
  String get panelOverviewNotFound => 'Not found';

  @override
  String get panelOverviewXrayStoppedDetail =>
      'No line carries traffic until it runs again.';

  @override
  String get panelOverviewXrayMissingDetail =>
      'Run the deployer again to install it.';

  @override
  String panelOverviewXrayRestarts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restarts',
      one: '1 restart',
    );
    return '$_temp0 in the past hour';
  }

  @override
  String get panelOverviewCaddyMissing => 'Caddy is not installed';

  @override
  String panelOverviewFirewallClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return 'The firewall blocks $_temp0';
  }

  @override
  String panelOverviewFirewallUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines may need their ports opened by hand',
      one: '1 line may need its port opened by hand',
    );
    return '$_temp0';
  }

  @override
  String get panelOverviewSshPassword => 'SSH accepts password logins';

  @override
  String get panelOverviewSshPasswordDetail =>
      'Bots guess passwords around the clock; with a key there is nothing to guess.';

  @override
  String panelOverviewLinesOn(int chained) {
    return 'On · $chained via an exit';
  }

  @override
  String get panelHostUnavailable => 'Unavailable';

  @override
  String panelHostDiskFull(String mount) {
    return 'Disk $mount almost full';
  }

  @override
  String panelHostDiskLow(String mount) {
    return 'Disk $mount running low';
  }

  @override
  String get panelHostMemoryOut => 'Memory almost used up';

  @override
  String get panelHostMemoryLow => 'Memory running low';

  @override
  String get panelHostLoadHigh => 'High load';

  @override
  String get panelHostDiskFullHint =>
      'A disk is almost full. Running journalctl --vacuum-size=100M on the server clears old logs.';

  @override
  String get panelHostMemoryOutHint =>
      'Memory is almost used up. htop from “Apps” shows what is using it; adding swap also helps.';

  @override
  String get panelActivityMonitor => 'Activity Monitor';

  @override
  String panelLinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String panelVisitorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visitors',
      one: '1 visitor',
    );
    return '$_temp0';
  }

  @override
  String get panelLines => 'Lines';

  @override
  String get panelVisitors => 'Visitors';

  @override
  String get restartXray => 'Restart Xray';

  @override
  String get restartXrayTip =>
      'Connections through this server drop while Xray restarts.';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get refresh => 'Refresh';

  @override
  String removePanelServerTip(String name) {
    return 'Remove $name? Its token is deleted from this device; the panel itself is not changed.';
  }

  @override
  String get importAsProfile => 'Import as profile';

  @override
  String importVisitorTip(String name) {
    return 'Add $name\'s subscription to your profiles?';
  }

  @override
  String get profileAlreadyAdded => 'Already in your profiles';

  @override
  String get visitorQuotaReached => 'Over quota';

  @override
  String get visitorExpired => 'Expired';

  @override
  String panelUsage(String used, String quota) {
    return '$used of $quota';
  }

  @override
  String get panelUnsupported =>
      'Mintyx panels can be managed on Windows and macOS';

  @override
  String get panelOutdated =>
      'Update Mintyx on this server to switch its lines from Myntra';

  @override
  String get panelListSaveFailed => 'The server list could not be saved';

  @override
  String get panelLineMissing => 'This line is no longer on the panel';

  @override
  String panelLineRefused(String message) {
    return 'The panel can\'t change this line: $message';
  }

  @override
  String get panelManualConnect => 'Connect to a public panel manually';

  @override
  String panelServerAdded(String name) {
    return 'Added server $name';
  }

  @override
  String get panelSshHostKeyChanged =>
      'The server\'s SSH host key does not match the pinned key. Pair again with mintyx-deploy.';

  @override
  String get panelSshAuthFailed =>
      'SSH key authentication was rejected; pair the server again';

  @override
  String get panelSshChannelFailed =>
      'The SSH tunnel could not reach the panel on the server';

  @override
  String get panelSshConnectFailed =>
      'Could not connect to the server over SSH';

  @override
  String get panelSshKeyInvalid =>
      'The SSH key stored for this server is invalid; pair it again';

  @override
  String get refreshSubscription => 'Refresh subscription';

  @override
  String get refreshSubscriptions => 'Refresh subscriptions';

  @override
  String refreshVisitorTip(String name) {
    return 'Fetch the latest subscription for $name through the tunnel?';
  }

  @override
  String get subscriptionRefreshed => 'Subscription refreshed';

  @override
  String panelNotApplied(String message) {
    return 'Saved, but Xray failed to apply the new configuration: $message';
  }

  @override
  String get panelPortTaken => 'This port is already in use; try another';

  @override
  String get panelNameTaken => 'That name is already taken';

  @override
  String get panelSecretTaken =>
      'Another visitor already has this UUID. If it was generated, please try again.';

  @override
  String get panelHy2SecretTaken =>
      'Another visitor already uses this Hysteria2 password (Hysteria2 tells visitors apart by password alone)';

  @override
  String get panelSubTokenTaken =>
      'The subscription token clashed with another visitor. Please try again.';

  @override
  String get panelNoCaddy =>
      'This server does not have the Caddy that Naive lines need. Run the deployer again to install it.';

  @override
  String get panelCertNoAddress =>
      'The domain has no DNS record yet. Point it at the server\'s IP with your domain provider and try again in a few minutes.';

  @override
  String get panelCertElsewhere =>
      'The domain does not point at this server. Check its DNS record; if a CDN proxy such as Cloudflare\'s is on, turn it off for this name.';

  @override
  String get panelCertPort80Busy =>
      'Another program on the server holds port 80, which getting a certificate needs. Stop it first, such as an Nginx or Caddy you installed.';

  @override
  String get panelCertUnreachable =>
      'Let\'s Encrypt could not reach port 80 of the server from outside. The panel let it in through ufw or firewalld; open 80/tcp in your cloud provider\'s security group as well.';

  @override
  String get panelCertWrongAnswer =>
      'When Let\'s Encrypt asked port 80 for this domain, something other than this panel answered. Check whether the domain still points at another server or sits behind a CDN.';

  @override
  String get panelCertRateLimited =>
      'Too many requests: Let\'s Encrypt will not issue for this domain for now. Try again later, usually after an hour.';

  @override
  String get panelCertCaUnreachable =>
      'The server could not reach Let\'s Encrypt. Try again later.';

  @override
  String panelCertCaRefused(String message) {
    return 'Let\'s Encrypt did not issue a certificate for this domain ($message)';
  }

  @override
  String panelInvalid(String message) {
    return 'Something in the form isn\'t right ($message)';
  }

  @override
  String get panelNotFound => 'That item no longer exists';

  @override
  String get panelInternalError => 'The panel hit an internal error';

  @override
  String get panelManage => 'Manage';

  @override
  String get panelExitsAndRouting => 'Exits & routing';

  @override
  String get panelRules => 'Routing rules';

  @override
  String get panelReach => 'Reachability from mainland China';

  @override
  String get panelAttacks => 'Attacks';

  @override
  String get panelApps => 'Apps';

  @override
  String get panelAudit => 'Activity';

  @override
  String get panelEngineLogs => 'Xray logs';

  @override
  String get panelSettingsTitle => 'Panel settings';

  @override
  String get panelAddLine => 'Add line';

  @override
  String get panelAddVisitor => 'Add visitor';

  @override
  String get panelDesktopWindow => 'Window';

  @override
  String get panelDesktopZoom => 'Zoom';

  @override
  String get panelDesktopNextWindow => 'Next Window';

  @override
  String get panelDesktopTileWindows => 'Show All Windows';

  @override
  String get panelAppCenter => 'App Center';

  @override
  String get panelQuickOpen => 'Quick open';

  @override
  String get panelQuickOpenHint => 'Go to a page, line, visitor or server';

  @override
  String get panelQuickOpenSections => 'Sections';

  @override
  String get panelQuickOpenManagement => 'Management';

  @override
  String get xrayNotFound => 'Xray not found';

  @override
  String get panelCaddyMissing => 'Not installed';

  @override
  String get panelCaddyIdle => 'Idle: no Naive line is on';

  @override
  String panelStartedAt(String time) {
    return 'Panel started $time';
  }

  @override
  String get panelSshPasswordWarning =>
      'SSH on this server still accepts password logins. Bots guess passwords around the clock; with key login there is nothing to guess.';

  @override
  String get panelSshKeyGuide => 'See how to switch';

  @override
  String get panelAccount => 'Account & security';

  @override
  String get panelLoadFailed => 'Couldn\'t load';

  @override
  String get panelFeatureOutdated =>
      'The Mintyx on this server is too old for this. Update Mintyx and try again.';

  @override
  String panelLinesSummary(int total, int enabled, int chained) {
    return '$total · $enabled on · $chained via an exit';
  }

  @override
  String get panelLinesEmpty =>
      'No lines yet. Create one, then share it with your visitors.';

  @override
  String get panelVisitorsEmpty =>
      'No visitors yet. Add one, then send them their subscription.';

  @override
  String panelLinesFirewallUnknown(String rules) {
    return 'The panel found no firewall it knows (no ufw or firewalld running; there may be nftables rules of your own), so it opened no ports. If the server has a firewall, open these yourself: $rules.';
  }

  @override
  String panelLinesFirewallClosed(String rules) {
    return 'The server firewall does not let these ports in: $rules. Opening one may have failed (see Activity), or the line is older than this panel. Open them yourself, or open the line and save it once for the panel to do it.';
  }

  @override
  String get panelLineNew => 'New line';

  @override
  String get panelLineEdit => 'Edit line';

  @override
  String get panelLineType => 'Line type';

  @override
  String get panelLineTypeLocked =>
      'The line type can\'t be changed after creation.';

  @override
  String get panelLineForward => 'Port forward';

  @override
  String get panelLineRealityDesc =>
      'The easy choice: no domain or certificate needed; it looks like a visit to a big website.';

  @override
  String get panelLineXhttpDesc =>
      'Plain HTTPS that can sit behind a CDN. Needs a domain.';

  @override
  String get panelLineHysteria2Desc =>
      'UDP-based and quicker on poor networks. Needs a domain and certificate.';

  @override
  String get panelLineNaiveDesc =>
      'HTTPS through Chrome\'s own network stack, so it looks like browsing. Needs a domain and certificate.';

  @override
  String get panelLineForwardDesc =>
      'Passes whatever reaches this port on to a port on another machine, say to reach a service there through this server\'s public IP. No visitors or subscriptions.';

  @override
  String get panelLineRegion => 'Server region';

  @override
  String get panelLineRegionHelp =>
      'Where this server is. The panel picks the quickest large site of that region as the cover website, which can take up to a minute.';

  @override
  String get panelRegionAuto => 'Not sure (pick automatically)';

  @override
  String get panelRegionJp => 'Japan';

  @override
  String get panelRegionKr => 'South Korea';

  @override
  String get panelRegionHk => 'Hong Kong';

  @override
  String get panelRegionTw => 'Taiwan';

  @override
  String get panelRegionSg => 'Singapore';

  @override
  String get panelRegionUs => 'United States';

  @override
  String get panelRegionEu => 'Europe';

  @override
  String get panelRegionOther => 'Elsewhere';

  @override
  String get panelLinePortInvalid => 'Enter a port from 1 to 65535';

  @override
  String get panelLineHost => 'Connect address';

  @override
  String get panelLineHostHelp =>
      'Leave the connect address empty to use the public address from the panel settings.';

  @override
  String get panelLineAdvanced => 'Advanced';

  @override
  String get panelLineListen => 'Listen address';

  @override
  String get panelLineListenAll => 'All addresses';

  @override
  String get panelLineListenHelp =>
      'A listen address keeps the line to that one IP address of the server, such as its public IPv4 address to keep it off IPv6; it must be an address of a network interface (on a cloud server behind NAT, the private one).';

  @override
  String get panelLineRealityPortHelp =>
      'REALITY uses port 443. If another program holds 443, the panel stops it when you save (a system service is also disabled so it stays off after a reboot) and notes it under Activity.';

  @override
  String get panelLineRealityPortRisk =>
      'Not 443: a TLS server posing as a big website on an unusual port stands out, so it is easier to spot and block. Use another port only when 443 already has a line, or when only your own relays dial this one.';

  @override
  String get panelLineEnabled => 'Line is on';

  @override
  String get panelLineCoverSite => 'Cover website';

  @override
  String get panelLineServerNamesHelp =>
      'Onlookers see your device visit the cover website: a large site close to the server that supports TLS 1.3 and HTTP/2, not necessarily yours. Separate several with commas; share links use the first.';

  @override
  String get panelLineTargetKind => 'Unrecognised connections';

  @override
  String get panelLineTargetSite => 'A website';

  @override
  String panelLineTargetNaive(String name, String domain) {
    return 'Naive line “$name” ($domain)';
  }

  @override
  String get panelLineTargetNaiveHelp =>
      'With a Naive line taking unrecognised connections, the two lines share this port: the Naive line then listens on this server only, its visitors dial this line\'s port, and share links and subscriptions say so. The cover websites must include the Naive line\'s domain.';

  @override
  String get panelLineTarget => 'Forward target';

  @override
  String get panelLineTargetHelp =>
      'Connections that aren\'t from your devices are passed to the forward target unchanged, so the server looks like that site; usually “cover website:443”.';

  @override
  String get panelLineShortIds => 'Short ID';

  @override
  String get panelLineShortIdHelp =>
      'The short ID is generated for you; usually leave it as is. Separate several with commas; share links use the first.';

  @override
  String get panelLineShortIdInvalid =>
      'A short ID is up to 16 hex digits, an even number of them';

  @override
  String get panelLineAllowNoShortId =>
      'Also accept clients that send no short ID';

  @override
  String get panelLineGenerate => 'Generate';

  @override
  String get panelKeepCurrent => 'Unchanged';

  @override
  String get panelLinePrivateKeyHelp =>
      'Left empty, a key pair is made. Moving a line from another panel? Enter its private key as xray x25519 prints it; the public key is worked out from it and clients need no change.';

  @override
  String get panelLinePrivateKeyHelpEdit =>
      'Left empty, the current private key stays. A key entered here replaces it, and the public key with it.';

  @override
  String get panelLinePublicKeyPending => 'Generated when you save';

  @override
  String get panelLineSecurity => 'Encryption';

  @override
  String get panelLineSecurityTls => 'HTTPS on this server';

  @override
  String get panelLineSecurityNone => 'Let the CDN handle it';

  @override
  String get panelLineSecurityHelp =>
      'If the domain is proxied by a CDN such as Cloudflare, let the CDN handle encryption: it does HTTPS and this server receives plain HTTP. Without a CDN, choose HTTPS on this server and fill in the certificate.';

  @override
  String get panelLineCertFile => 'Certificate file path';

  @override
  String get panelLineKeyFile => 'Private key file path';

  @override
  String get panelLinePath => 'Path';

  @override
  String get panelLineObfsPassword => 'Obfuscation password';

  @override
  String get panelLineObfsHelp =>
      'With an obfuscation password, traffic no longer looks like Hysteria2, which helps on networks that block UDP by its fingerprint. Leave it empty for none; share links include it.';

  @override
  String get panelLineCoverHelp =>
      'The cover website is what anyone without a valid account sees, such as someone opening this address in a browser: an https:// address with no path, such as https://www.example.com. Leave it empty for a blank page.';

  @override
  String get panelLineForwardHost => 'Target address';

  @override
  String get panelLineForwardPort => 'Target port';

  @override
  String get panelLineForwardNetwork => 'Network';

  @override
  String get panelLineForwardSources => 'Only from these addresses';

  @override
  String get panelLineForwardHostHelp =>
      'The target address is the target machine\'s IP or domain, one on the server\'s own network included, but never this server itself (127.0.0.1, localhost): that would open services listening only there, Xray\'s API among them, to the internet.';

  @override
  String get panelLineForwardNetworkHelp =>
      'A line forwards one network; to forward both TCP and UDP, make a second line, which may use the same port number.';

  @override
  String get panelLineForwardSourcesHelp =>
      'Only these IP addresses or ranges, such as 203.0.113.0/24, may use the port, up to 64 of them, one per line or separated by commas; anyone else is cut off. Leave it empty to let anyone use the port.';

  @override
  String get panelLineCoverCdn =>
      'The cover site is behind a CDN. Its CDN headers are taken off, so the line does not give away that it proxies the site.';

  @override
  String panelLineCoverCdnNamed(String cdn) {
    return 'The cover site is behind $cdn. The $cdn headers are taken off, so the line does not give away that it proxies the site.';
  }

  @override
  String panelLineDeleteTip(String name) {
    return 'Delete the line “$name”? Visitors lose it from their share links and subscriptions, and devices connected through it are cut off at once.';
  }

  @override
  String panelLineDeleteForwardTip(String name) {
    return 'Delete the port forward “$name”? Its port stops passing traffic on at once, and connections through it are cut off.';
  }

  @override
  String panelLineViaExit(String name) {
    return 'Leaves through “$name”';
  }

  @override
  String panelLineFirewallClosed(String rule) {
    return 'The server firewall does not let $rule in. Open it yourself, or save the line once for the panel to do it.';
  }

  @override
  String panelLineFirewallUnknown(String rule) {
    return 'The panel found no firewall it knows, so it did not open $rule. If the server has a firewall, open it yourself.';
  }

  @override
  String panelLineSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources only',
      one: '1 source only',
    );
    return '$_temp0';
  }

  @override
  String panelLineNaiveFront(String name, String port) {
    return 'Reached through REALITY line “$name” on port $port';
  }

  @override
  String panelLineNaiveFrontOff(String name) {
    return 'REALITY line “$name” is off, so this line can\'t be reached';
  }

  @override
  String get panelLineNameHelp =>
      'The name is just for you, e.g. “Tokyo direct”.';

  @override
  String get panelLinePortHelp =>
      'A free port was picked for you. Make sure the server firewall allows it.';

  @override
  String get panelLinePortHelpNaive =>
      'A free port was picked for you (443 is kept for REALITY). Make sure the server firewall allows this TCP port.';

  @override
  String get panelLinePortHelpForward =>
      'The port on this server that takes the traffic; a free one was picked. The panel opens it in the firewall for the network chosen below.';

  @override
  String get panelLineXhttpDomainHelp =>
      'The domain points at this server (or at your CDN).';

  @override
  String get panelLinePathHelp =>
      'The path is the URL path requests use. It was generated at random; usually leave it as is.';

  @override
  String get panelLineCertHelp =>
      'Give the full paths on the server to the certificate (fullchain) file and its matching private key file.';

  @override
  String get panelLineCertSource => 'Certificate';

  @override
  String get panelLineCertAuto => 'Get automatically';

  @override
  String get panelLineCertFiles => 'Files on the server';

  @override
  String get panelLineCertAutoHelp =>
      'On save the panel checks that the domain points at this server, then gets a certificate from Let\'s Encrypt over port 80, which takes about half a minute, and renews it before it expires. If your cloud provider has a security group, allow TCP 80 there. Choosing this means you accept the Let\'s Encrypt Subscriber Agreement.';

  @override
  String get panelLineHysteria2DomainHelp =>
      'The domain is the one on the certificate; clients use it to verify the server.';

  @override
  String get panelLineNaiveDomainHelp =>
      'The domain points at this server and matches the certificate. Clients connect to it and check the server against it, so these lines have no separate connect address.';

  @override
  String get panelLineCreated => 'Line created';

  @override
  String get panelLineCreatedUseHere =>
      'Line created. Tap to use it on this computer.';

  @override
  String get panelLineUseHere => 'Use this line on this computer';

  @override
  String panelLineUsedHere(String name) {
    return 'Added “$name” to the servers on Home';
  }

  @override
  String panelLineAlreadyHere(String name) {
    return '“$name” is already among the servers on Home';
  }

  @override
  String get panelLineHereNoVisitor =>
      'This server has no visitor named “Myntra” to take the line\'s link from. Add a visitor named Myntra under Visitors, then try again.';

  @override
  String panelLineHereNotAllowed(String name) {
    return 'The visitor “Myntra” can\'t use “$name”, as it isn\'t among its lines. Add the line to its lines under Visitors, then try again.';
  }

  @override
  String panelLineHereNoLink(String name) {
    return '“$name” has no share link Myntra can use. Port forwards and lines that are switched off have none.';
  }

  @override
  String get panelLineSaved => 'Line saved';

  @override
  String get panelLineDeleted => 'Line deleted';

  @override
  String panelLineFrontedDelete(String name) {
    return 'REALITY line “$name” hands the connections it does not recognise to this line. Set its Unrecognised connections to something else first, then delete this line.';
  }

  @override
  String panelLineFrontedDisable(String name) {
    return 'REALITY line “$name” hands the connections it does not recognise to this line. Switch it off or set its Unrecognised connections to something else before switching this line off.';
  }

  @override
  String panelLineFrontedDomain(String name, String domain) {
    return 'REALITY line “$name” hands connections to this line but does not answer to $domain. Add that domain to its cover websites first.';
  }

  @override
  String get panelLineNaiveRecheck => 'Tap to check again.';

  @override
  String get panelLineRegionReplaces =>
      'Picking another region picks again and replaces the cover website and forward target below.';

  @override
  String get panelVisitorActive => 'Active';

  @override
  String get panelVisitorPausedByYou => 'Paused by you';

  @override
  String get panelVisitorOn => 'On';

  @override
  String get panelVisitorNearQuota => 'Almost out of data';

  @override
  String get panelVisitorNearExpiry => 'Ending soon';

  @override
  String get panelVisitorEnableHint =>
      'Visitors paused for running out of data or time resume on their own after you extend them or reset their data.';

  @override
  String panelVisitorUsageUnlimited(String used) {
    return '$used, unlimited';
  }

  @override
  String get panelVisitorResetDay => 'Monthly data reset';

  @override
  String panelVisitorNextReset(String date) {
    return 'Data resets $date';
  }

  @override
  String get panelVisitorResetDayNever => 'Never';

  @override
  String panelVisitorResetDayOption(int day) {
    return 'Day $day of each month';
  }

  @override
  String get panelVisitorExpiry => 'End date';

  @override
  String get panelVisitorNever => 'Never';

  @override
  String get panelVisitorEndsToday => 'Ends today';

  @override
  String get panelVisitorExit => 'Exit';

  @override
  String get panelVisitorExitLine => 'Same as the line (default)';

  @override
  String get panelVisitorExitHelp =>
      'This visitor\'s traffic leaves through this exit on every line, ahead of the line\'s own exit; a matching routing rule still comes first.';

  @override
  String get panelVisitorLines => 'Lines';

  @override
  String get panelVisitorLinesAll => 'Every line (new ones too)';

  @override
  String get panelVisitorLinesSome => 'Only the lines I choose';

  @override
  String get panelVisitorLinesHelp =>
      'With chosen lines, this visitor is let in only on those lines, and its links and subscription carry only them.';

  @override
  String get panelVisitorLinesGone =>
      'The lines it had were all deleted, so it can use none. Choose some again, or every line.';

  @override
  String get panelVisitorNoLines =>
      'Its lines were all deleted; it cannot connect';

  @override
  String get panelVisitorPickLine => 'Pick at least one line';

  @override
  String get panelVisitorCreatedAt => 'Created';

  @override
  String get panelVisitorSubscriptions => 'Subscription URLs';

  @override
  String get panelVisitorSubscriptionsHint =>
      'Subscriptions are best: add one once in the app and it stays up to date when lines change. Tap one to copy it.';

  @override
  String get panelVisitorFormatLinks => 'Universal (most apps)';

  @override
  String get panelVisitorFormatMyntra => 'Myntra (with Naive)';

  @override
  String panelVisitorOmitted(String line, String reason) {
    return 'Leaves out $line: $reason';
  }

  @override
  String get panelVisitorLinks => 'Single-line links';

  @override
  String get panelVisitorLinksHint =>
      'For importing just one line. Tap one to copy it.';

  @override
  String get panelVisitorNoLinks => 'No lines are available right now.';

  @override
  String get panelVisitorRemoteLines => 'Lines on other servers';

  @override
  String get panelVisitorRemoteHint =>
      'Create lines for this visitor in another server\'s panel and paste that panel\'s share links here. The visitor\'s subscription then lists this server\'s lines and these together, so switching servers needs no new import.';

  @override
  String get panelVisitorRemoteBalanceHint =>
      'The Clash Meta / mihomo subscription puts every line in a “Load Balance” group and uses it by default: each website stays on one server, and servers that stop answering are skipped. The universal subscription simply lists them all.';

  @override
  String get panelVisitorRemoteEmpty => 'No lines from other servers yet.';

  @override
  String get panelVisitorRemoteAdd => 'Add a line';

  @override
  String get panelVisitorRemoteEdit => 'Edit line';

  @override
  String get panelVisitorRemoteAdded => 'Added to the subscription';

  @override
  String panelVisitorRemoteDeleteTip(String name) {
    return 'Remove “$name” from the subscription?';
  }

  @override
  String get panelVisitorRemoteDeleted => 'Removed from the subscription';

  @override
  String get panelVisitorRemoteLink => 'Share link';

  @override
  String get panelVisitorRemoteLinkHelp =>
      'VLESS + REALITY, VLESS + XHTTP (TLS) or Hysteria2: the three kinds of line a Mintyx panel makes. When editing, leave it empty to keep the current link.';

  @override
  String get panelVisitorRemoteLinkRequired =>
      'Paste the share link the other server made for this visitor';

  @override
  String get panelVisitorRemoteNameHelp =>
      'Leave the name empty to use the note after # in the link.';

  @override
  String get panelVisitorResetTraffic => 'Reset data usage';

  @override
  String panelVisitorResetTip(String name) {
    return 'Reset the data used by “$name” to zero?';
  }

  @override
  String get panelVisitorResetDone => 'Data usage reset';

  @override
  String get panelVisitorRotate => 'Replace keys';

  @override
  String panelVisitorRotateTitle(String name) {
    return 'Replace the keys for “$name”?';
  }

  @override
  String get panelVisitorRotateTip =>
      'Their current share links and subscription URL stop working immediately, and they will need to import the new ones. Use this if a device is lost or a link has leaked.';

  @override
  String get panelVisitorRotateDone => 'Keys replaced. Send them the new links';

  @override
  String panelVisitorDeleteTip(String name) {
    return 'Delete the visitor “$name”? Their devices will no longer be able to connect.';
  }

  @override
  String get panelVisitorDeleted => 'Visitor deleted';

  @override
  String get panelVisitorNew => 'New visitor';

  @override
  String get panelVisitorEdit => 'Edit visitor';

  @override
  String get panelVisitorCreateDone => 'Visitor created';

  @override
  String get panelVisitorSaved => 'Saved';

  @override
  String get panelVisitorNameHint => 'e.g. Mum\'s phone';

  @override
  String get panelVisitorQuotaGb => 'Data limit (GB)';

  @override
  String get panelVisitorUnlimited => 'Unlimited';

  @override
  String get panelVisitorQuotaHelp =>
      'Empty or 0 means unlimited. The visitor pauses when it runs out.';

  @override
  String get panelVisitorResetDayHelp =>
      'At midnight on this day (in the panel\'s time zone) usage goes back to zero, and a visitor paused for running out resumes. Months without this day use their last day.';

  @override
  String get panelVisitorExpiryHelp =>
      'YYYY-MM-DD. The visitor pauses after this day ends; empty means never.';

  @override
  String get panelVisitorExpiryInvalid => 'Enter a date as YYYY-MM-DD';

  @override
  String get panelVisitorExpiryPast => 'That date has already passed';

  @override
  String get panelVisitorClearExpiry => 'Never ends';

  @override
  String get panelVisitorQuickExpiry => 'Quick picks';

  @override
  String get panelVisitorIn30Days => '30 days from today';

  @override
  String get panelVisitorIn1Year => '1 year from today';

  @override
  String get panelVisitorCredentials =>
      'UUID and Hysteria2 password (for visitors moved from another panel)';

  @override
  String get panelVisitorSecretHelpNew =>
      'Left empty, a random UUID is made. Moving from another panel? Enter the old UUID so devices keep their links and subscriptions.';

  @override
  String get panelVisitorSecretHelpEdit =>
      'Left empty, the UUID stays. A new one stops this visitor\'s old links and subscriptions.';

  @override
  String get panelVisitorSecretInvalid =>
      'Enter a UUID, such as b831381d-6324-4d53-ad4f-8cda48b30811';

  @override
  String get panelVisitorRandom => 'Random';

  @override
  String get panelVisitorHy2Secret => 'Hysteria2 password';

  @override
  String get panelVisitorHy2SecretHelp =>
      'Left empty, the UUID is the Hysteria2 password. Fill this in when the old panel gave Hysteria2 a password of its own.';

  @override
  String get panelVisitorHy2SecretHelpSet =>
      'The Hysteria2 password is set separately; left empty, it stays.';

  @override
  String get panelVisitorHy2SecretInvalid =>
      'The Hysteria2 password takes up to 128 characters, with no spaces';

  @override
  String get panelVisitorHy2SecretRemove => 'Remove it and use the UUID';

  @override
  String panelVisitorExitNote(String name) {
    return '→ exit $name';
  }

  @override
  String panelVisitorLinesNote(String names) {
    return 'Only on: $names';
  }

  @override
  String panelVisitorEndedOn(String date) {
    return 'Ended $date';
  }

  @override
  String get panelVisitorAppsTitle => 'No client app yet?';

  @override
  String get panelVisitorAppsHint =>
      'Pick the device\'s system, install any one of these apps (latest version, please), then import the matching subscription URL.';

  @override
  String get panelVisitorAppsAndroid => 'Android';

  @override
  String panelVisitorAppsUse(String format) {
    return 'Import the “$format” subscription URL';
  }

  @override
  String get panelVisitorAppsGuide =>
      'Where to download and how to import: read the guide';

  @override
  String panelVisitorDeleteProfilesTip(String names) {
    return 'Also delete “$names” from this device\'s profiles? It used this visitor\'s keys and can no longer connect.';
  }

  @override
  String get panelVisitorRotateDoneHere =>
      'Keys replaced, and this device\'s profile now uses the new ones. Send them the new links';

  @override
  String get panelVisitorRotateDoneStale =>
      'Keys replaced, but this device\'s profile still has the old ones: update it, or delete it and import it again';

  @override
  String get panelVisitorRemoteNameHelpEdit =>
      'Left empty, the name comes from the note after # in a new link; with no new link it becomes the protocol and address, such as “VLESS 198.51.100.8”.';

  @override
  String get panelVisitorQuotaInvalid =>
      'Enter the data limit as a number of GB, without thousands separators';

  @override
  String get panelExitList => 'Exits';

  @override
  String get panelExitAdd => 'Add exit';

  @override
  String get panelExitMeasure => 'Measure latency';

  @override
  String get panelExitEmpty =>
      'No exits yet. Add one by pasting another server\'s share link, then choose it for a line.';

  @override
  String get panelExitShareLink => 'Share link';

  @override
  String get panelExitKindFreedom => 'This server';

  @override
  String get panelExitAnyInterface => 'Default route';

  @override
  String get panelExitLatencyUdp => 'UDP, not measured';

  @override
  String get panelExitLatencyLocal => 'Local';

  @override
  String get panelExitLatencyInner => 'Via previous hop';

  @override
  String get panelExitLatencyFailed => 'Unreachable';

  @override
  String get panelExitLatencyMeasuring => 'Measuring';

  @override
  String panelExitLatencyRtt(int ms) {
    return 'TCP handshake from this server: $ms ms';
  }

  @override
  String get panelExitLatencyLocalHelp =>
      'Traffic leaves from this server itself, so there is nothing to measure.';

  @override
  String get panelExitLatencyInnerHelp =>
      'This exit is only used behind another exit; this server never dials it directly, so it is not measured.';

  @override
  String panelExitLatencyError(String error) {
    return 'Unreachable: $error';
  }

  @override
  String get panelExitDuplicate => 'Duplicate';

  @override
  String get panelExitDuplicateHelp =>
      'To use one server both as a last hop and as a middle hop, duplicate it and wire each copy.';

  @override
  String panelExitDuplicated(String name) {
    return 'Duplicated as “$name”';
  }

  @override
  String get panelExitCreated => 'Exit added; choose it for a line to use it';

  @override
  String get panelExitDelete => 'Delete exit';

  @override
  String panelExitDeleteTip(String name) {
    return 'Delete the exit “$name”? Its stored settings go with it; to use it again you have to add it anew.';
  }

  @override
  String get panelExitDeleted => 'Exit deleted';

  @override
  String get panelExitInUse => 'This exit is still in use';

  @override
  String get panelExitUnlinkTip =>
      'Deleting it anyway sends the lines and exits that use it straight out, puts its visitors back on their lines\' exits, sets the fallback back to direct, and turns off the rules that send traffic to it.';

  @override
  String get panelExitDeleteAnyway => 'Delete and unlink';

  @override
  String panelExitEditTitle(String name) {
    return 'Exit: $name';
  }

  @override
  String get panelExitKind => 'Kind';

  @override
  String get panelExitLinkHelp =>
      'vless, trojan, hysteria2, ss, socks and wireguard links work, and so does a whole WireGuard config file. Credentials stay on the server and are never shown again.';

  @override
  String get panelExitLinkKeep =>
      'Leave empty to keep the current link; pasting a new one replaces it.';

  @override
  String get panelExitLinkRequired => 'Paste the exit server\'s share link';

  @override
  String get panelExitPreview => 'What the panel read';

  @override
  String get panelExitNameHelp =>
      'Empty uses the note after # in the link, or a name made up from the exit.';

  @override
  String get panelExitRegion => 'Region';

  @override
  String get panelExitRegionNone => 'Not set';

  @override
  String get panelExitSecurity => 'Encryption';

  @override
  String get panelExitSecurityNone => 'None';

  @override
  String get panelExitPinned => 'certificate pinned';

  @override
  String get panelExitPlaintext =>
      'Traffic between this server and the exit is not encrypted; only use it inside one private network.';

  @override
  String get panelExitUdp =>
      'Over UDP (Hysteria2, WireGuard). A hop in front of it must be able to carry UDP.';

  @override
  String get panelExitWithPsk => 'with pre-shared key';

  @override
  String get panelExitWgPasteHint =>
      'Got a WireGuard config file (starting with [Interface])? Switch to Share link and paste the whole file.';

  @override
  String get panelExitWgEndpoint => 'Server (Endpoint)';

  @override
  String get panelExitWgEndpointHelp =>
      'An IP is best. A name is resolved to an IP when you save: left for Xray to resolve while starting, WARP sometimes fails to connect.';

  @override
  String get panelExitWgEndpointRequired => 'Enter host:port';

  @override
  String get panelExitWgPeerPublicKey => 'Server public key (PublicKey)';

  @override
  String get panelExitWgKeyRequired => 'Enter the key';

  @override
  String get panelExitWgPrivateKey => 'Private key (PrivateKey)';

  @override
  String get panelExitWgPrivateKeyHelp =>
      'Keys stay on the server and are never shown again.';

  @override
  String get panelExitWgPrivateKeyKeep =>
      'Empty keeps the current private key.';

  @override
  String get panelExitWgAddresses => 'Interface addresses (Address)';

  @override
  String get panelExitWgAddressesHelp =>
      'Separate addresses with commas, such as 172.16.0.2/32; IPv4 alone is fine.';

  @override
  String get panelExitWgAddressesRequired => 'Enter at least one address';

  @override
  String get panelExitWgReserved => 'Reserved';

  @override
  String get panelExitWgReservedHelp =>
      'Reserved is needed for Cloudflare WARP: three numbers, or WARP\'s client_id. Empty for other servers.';

  @override
  String get panelExitWgReservedBad =>
      'Three numbers from 0 to 255, such as 12,34,56';

  @override
  String get panelExitWgMtuRange => 'MTU is 576 to 9000; empty uses 1420';

  @override
  String get panelExitWgKeepAlive => 'Keepalive (seconds)';

  @override
  String get panelExitWgKeepAliveRange =>
      'Keepalive is 0 to 65535 seconds; empty sends none';

  @override
  String get panelExitWgPreSharedKey => 'Pre-shared key (PresharedKey)';

  @override
  String get panelExitWgPskKeep => 'Set; empty keeps it';

  @override
  String get panelExitWgRemovePsk => 'Remove the pre-shared key';

  @override
  String get panelExitFreedomHelp =>
      'Leaves from this server another way instead of through another server: another network interface or address, such as a WARP interface installed here.';

  @override
  String get panelExitFreedomInterface => 'Interface';

  @override
  String get panelExitFreedomInterfaceHelp =>
      'An interface name such as warp0 or wg0; empty uses the default route. The source address picks which IP of this server to send from; empty picks one.';

  @override
  String get panelExitFreedomSendThrough => 'Source address';

  @override
  String get panelExitFreedomDomainStrategy => 'Name resolution';

  @override
  String get panelExitFreedomDomainStrategyHelp =>
      'UseIPv4, for example, resolves names to IPv4 on this server first. With “Connect out over IPv4 only” on, the default means ForceIPv4.';

  @override
  String get panelExitFreedomStrategyDefault => 'Default (AsIs)';

  @override
  String get panelExitTcpTitle => 'TCP tuning (optional)';

  @override
  String get panelExitTcpHelp =>
      'Only applies when this server connects to the exit directly, not when the exit is a later hop in a chain. Leave it alone if unsure.';

  @override
  String get panelExitTcpFastOpen => 'TCP Fast Open';

  @override
  String get panelExitTcpKeepAliveIdle => 'Keepalive idle (seconds)';

  @override
  String get panelExitTcpKeepAliveInterval => 'Keepalive interval (seconds)';

  @override
  String get panelExitTcpSystem => 'System default';

  @override
  String get panelExitTcpKeepAliveRange =>
      'Keepalive is 1 to 32767 seconds; empty uses the system\'s setting';

  @override
  String get panelExitTcpCongestion => 'Congestion control';

  @override
  String get panelExitTcpCongestionHelp =>
      'bbr needs kernel support. If the kernel lacks the one chosen, every connection to this exit fails.';

  @override
  String get panelExitRoutingLines => 'Where lines leave';

  @override
  String get panelExitRoutingLinesHelp =>
      'Each line\'s traffic leaves through the exit chosen here, then through that exit\'s next hop, until one goes straight out.';

  @override
  String get panelExitRoutingNext => 'Next hops';

  @override
  String get panelExitRoutingNextHelp =>
      'An exit with a next hop hands its traffic on to it, so one line can pass through up to four exits.';

  @override
  String get panelExitRoutingDirect => 'Straight out';

  @override
  String get panelExitRoutingPending => 'Not applied';

  @override
  String panelExitRoutingApply(int count) {
    return 'Apply changes ($count)';
  }

  @override
  String get panelExitRoutingApplyHint =>
      'Applying restarts Xray once; open connections drop and reconnect.';

  @override
  String get panelExitRoutingApplied =>
      'Applied; Xray restarted with the new routes';

  @override
  String get panelExitRoutingDiscard => 'Discard changes';

  @override
  String panelExitRoutingLoop(String path) {
    return 'That would go round in a loop: $path';
  }

  @override
  String panelExitRoutingTooLong(int count) {
    return 'A line can pass through at most $count exits';
  }

  @override
  String get panelExitRoutingLeaveTip =>
      'These routing changes are not applied yet. Applying restarts Xray once; open connections drop and reconnect.';

  @override
  String get panelExitSaved => 'Exit saved';

  @override
  String get panelExitTcpFastOpenHelp =>
      'TCP Fast Open saves one round trip when connecting. The exit server needs it on too.';

  @override
  String get panelExitTcpKeepAliveHelp =>
      'Keepalive: how long a connection sits idle before keepalives start, and how often they go after that. Empty uses the system\'s setting.';

  @override
  String get panelExitRoutingLive => 'Carries line traffic';

  @override
  String get panelExitRoutingIdle => 'No line passes through';

  @override
  String panelExitRoutingBroken(String names) {
    return 'Exit unreachable: $names';
  }

  @override
  String get panelRuleAdd => 'Add rule';

  @override
  String get panelRuleNew => 'New routing rule';

  @override
  String get panelRuleEdit => 'Edit routing rule';

  @override
  String get panelRuleEmpty =>
      'No rules yet; traffic follows the visitors\' and lines\' exits.';

  @override
  String get panelRuleOrderTip =>
      'From the top down, the first rule whose conditions all hold decides. The traffic blocks in Panel settings (mainland China, BitTorrent, IPv6) and the private-network block always come first.';

  @override
  String get panelRuleAnyVisitor => 'Every visitor';

  @override
  String get panelRuleAnyLine => 'Every line';

  @override
  String get panelRuleVisitorsGone =>
      'Its visitors were all deleted; this rule matches no one';

  @override
  String get panelRuleLinesGone =>
      'Its lines were all deleted; this rule matches nothing';

  @override
  String panelRuleViaLines(String names) {
    return 'via $names';
  }

  @override
  String panelRuleFrom(String list) {
    return 'from $list';
  }

  @override
  String get panelRuleListSeparator => ', ';

  @override
  String get panelRuleDirect => 'Direct';

  @override
  String get panelRuleBlock => 'Block';

  @override
  String panelRuleToExit(String name) {
    return 'Exit $name';
  }

  @override
  String panelRuleDeleteTip(String name) {
    return 'Delete the rule “$name”? The traffic it matches goes on to the rules after it.';
  }

  @override
  String get panelRuleFallbackTitle => 'Traffic no rule matches';

  @override
  String get panelRuleFallback => 'Fallback exit';

  @override
  String get panelRuleFallbackDirect => 'Straight out of this server';

  @override
  String get panelRuleFallbackTip =>
      'A visitor with its own exit leaves through it, and a line wired to an exit leaves through that; everything else takes the fallback exit.';

  @override
  String get panelRuleEnabled => 'On';

  @override
  String get panelRuleVisitors => 'Which visitors';

  @override
  String get panelRuleLines => 'Arriving on which lines';

  @override
  String get panelRuleChosen => 'Chosen';

  @override
  String get panelRulePickVisitor => 'Pick at least one visitor';

  @override
  String get panelRulePickLine => 'Pick at least one line';

  @override
  String get panelRuleDomains => 'Destination domains';

  @override
  String get panelRuleDomainsTip =>
      'One per line. geosite:openai is a list of domains; domain:example.com includes subdomains; full:api.example.com matches only that name; regexp: takes a regular expression. A bare domain means domain:.';

  @override
  String get panelRuleIps => 'Destination IPs';

  @override
  String get panelRuleIpsTip =>
      'One per line: an IP, a range such as 203.0.113.0/24, or a list such as geoip:telegram.';

  @override
  String get panelRuleSources => 'Source IPs';

  @override
  String get panelRuleSourcesTip =>
      'The address or range a visitor connects from, one per line. On Naive lines the source is always this server, so these never match there.';

  @override
  String get panelRuleNetwork => 'Transport';

  @override
  String get panelRuleNetworkAny => 'Any';

  @override
  String get panelRuleNetworkBoth => 'TCP and UDP';

  @override
  String get panelRuleProtocols => 'Protocols';

  @override
  String get panelRuleProtocolsTip => 'Matched on the protocol Xray sniffs.';

  @override
  String get panelRuleSendTo => 'Send to';

  @override
  String get panelRuleChooseExit => 'Choose an exit';

  @override
  String get panelRulePickExit => 'Pick an exit';

  @override
  String get panelRuleNoExits =>
      'No exits yet; add one under Exits & routing first.';

  @override
  String get panelRuleNeedCondition =>
      'Set at least one condition. To send all other traffic through an exit, use the fallback exit on the rules page.';

  @override
  String get panelRuleChooseVisitors => 'Choose visitors';

  @override
  String get panelRuleChooseLines => 'Choose lines';

  @override
  String get panelRuleNameTip => 'For you, e.g. “AI sites via the US”.';

  @override
  String get panelRuleChecked =>
      'Xray checks the rule before it is saved; one it refuses is not saved.';

  @override
  String get panelReachCheckNow => 'Check now';

  @override
  String get panelReachChecking =>
      'Probing from several places; this takes about half a minute…';

  @override
  String get panelReachChecked => 'Check finished';

  @override
  String get panelReachCheckTooSoon =>
      'Reachability checks are temporarily rate limited. Try again later.';

  @override
  String get panelReachCheckBusy =>
      'Can\'t check right now: a round may already be running, or there is no line to check yet';

  @override
  String get panelReachOff =>
      'Not turned on yet. When it is on, the panel regularly tests from networks inside mainland China whether this server can still be reached, and emails you when it gets blocked.';

  @override
  String get panelReachNoHost =>
      'There is no server address to test yet. Fill in the public address in Panel settings.';

  @override
  String get panelReachNoLines =>
      'No line is enabled, so there is nothing to check yet.';

  @override
  String get panelReachErrorRateLimited =>
      'Globalping\'s free allowance ran out, so the last round didn\'t run. It retries by itself when the allowance is back. This doesn\'t mean a line is blocked.';

  @override
  String get panelReachErrorTooManyLines =>
      'There are more lines than one round can cover, so some weren\'t checked this time.';

  @override
  String get panelReachErrorProbeFailed =>
      'The last round couldn\'t finish and will be retried next time. This doesn\'t mean a line is blocked.';

  @override
  String get panelReachAlertError =>
      'An alert email couldn\'t be sent and will be retried on the next round. Check the mail server under Schedule & email alerts.';

  @override
  String get panelReachIpOnly => 'IP only';

  @override
  String get panelReachVerdictOk => 'Reachable';

  @override
  String get panelReachVerdictPortBlocked => 'Port looks blocked';

  @override
  String get panelReachVerdictIpBlocked => 'IP looks blocked';

  @override
  String get panelReachVerdictDown => 'Line is down';

  @override
  String get panelReachVerdictUnknown => 'Can\'t tell yet';

  @override
  String get panelReachNotChecked => 'Not checked yet.';

  @override
  String get panelReachAdvicePortBlocked =>
      'Mainland China can\'t reach this port while other regions can. Try moving the line to another port first; if the new port stops working soon after, the IP itself is probably blocked.';

  @override
  String get panelReachAdviceIpBlocked =>
      'Mainland China can\'t reach this server at all while other regions can. A new port won\'t help; ask your provider for a new IP address.';

  @override
  String get panelReachAdviceDown =>
      'Other regions can\'t reach it either, so this is probably not a block: the server or Xray isn\'t running. Check the engine status and the server firewall first.';

  @override
  String get panelReachAdviceUnknown =>
      'The last round didn\'t return enough data. The next round should settle it.';

  @override
  String panelReachPending(String result) {
    return 'The latest round said “$result”. Later rounds have to agree before that counts, so there is nothing to do yet.';
  }

  @override
  String get panelReachIpOnlyHint =>
      'This line uses UDP, and the probes can\'t test UDP ports. This only tells you whether the server\'s IP is reachable, not whether the port is blocked.';

  @override
  String panelReachProbes(int cn, int cnTotal, int ctl, int ctlTotal) {
    return '$cn of $cnTotal mainland probes got through, $ctl of $ctlTotal elsewhere';
  }

  @override
  String panelReachSince(String time) {
    return 'Since $time';
  }

  @override
  String get panelReachLastCheck => 'Last check';

  @override
  String get panelReachNextCheck => 'Next check';

  @override
  String get panelReachNever => 'Never';

  @override
  String get panelReachSettings => 'Schedule & email alerts';

  @override
  String panelReachEvery(int minutes) {
    return 'Every $minutes minutes';
  }

  @override
  String get panelReachScheduleOff => 'Off';

  @override
  String get panelReachEnabled => 'Check on a schedule';

  @override
  String get panelReachDisclosure =>
      'The check runs through Globalping, a public network measurement service. Once this is on, the panel sends your server\'s address and line ports to Globalping, which will see them. Apart from that the panel only connects to the mail server you enter below: no other third party, and nothing operated by the Mintyx project.';

  @override
  String get panelReachInterval => 'Minutes between checks';

  @override
  String get panelReachIntervalHelp =>
      'Between 10 and 1440; 30 by default. The free allowance is limited, so with many lines the real interval is stretched automatically.';

  @override
  String get panelReachConfirm => 'Rounds in a row before alerting';

  @override
  String get panelReachConfirmHelp =>
      '2 by default, so one network hiccup doesn\'t raise a false alarm. Recovery needs the same number of rounds, so a line that keeps flipping doesn\'t mail you every time.';

  @override
  String panelReachRange(String label, int min, int max) {
    return '$label must be from $min to $max';
  }

  @override
  String get panelReachMail => 'Email alerts';

  @override
  String get panelReachMailHelp =>
      'Mail is sent from your own mailbox. Leave the mail server empty if you don\'t want email; results still show on this page. The account is usually the full email address; leave it empty if the server needs no sign-in. Many mailboxes need a separately generated app password rather than your sign-in password. Separate several recipients with commas.';

  @override
  String get panelReachSmtpHost => 'Mail server (SMTP)';

  @override
  String get panelReachSecurity => 'Encryption';

  @override
  String get panelReachSecurityStarttls => 'STARTTLS (usually port 587)';

  @override
  String get panelReachSecurityTls => 'SSL/TLS (usually port 465)';

  @override
  String get panelReachSecurityNone =>
      'None (only for servers that need no sign-in)';

  @override
  String get panelReachUsername => 'Mailbox account';

  @override
  String get panelReachPassword => 'Password or app password';

  @override
  String get panelReachPasswordKeep => 'Saved. Leave empty to keep it.';

  @override
  String get panelReachFrom => 'From address';

  @override
  String get panelReachTo => 'Send alerts to';

  @override
  String get panelReachNoneSignIn =>
      'Signing in needs encryption. Choose STARTTLS or SSL/TLS, or leave the mailbox account empty.';

  @override
  String get panelReachPasswordAgain =>
      'Enter the password again after changing the mail server or account';

  @override
  String get panelReachTest => 'Send a test email';

  @override
  String get panelReachTestSent =>
      'Test email sent. Check your inbox, and the spam folder too.';

  @override
  String panelReachTestFailed(String error) {
    return 'It wasn\'t sent. The mail server answered: $error';
  }

  @override
  String panelAttackSubtitle(int days) {
    return 'Who is scanning your server, guessing your password and probing your lines. Sources stay for $days days after they were last seen.';
  }

  @override
  String get panelAttackClear => 'Clear records';

  @override
  String panelAttackClearConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded sources and their history are',
      one: '1 recorded source and its history are',
    );
    return 'Clear every attack record? $_temp0 deleted, and recording starts over from now.';
  }

  @override
  String get panelAttackCleared => 'Cleared';

  @override
  String get panelAttackSshUnavailable =>
      'This server has no systemd journal, so SSH login attempts cannot be read. Only probes against your lines are shown.';

  @override
  String get panelAttackSshError =>
      'Reading the SSH log failed last time. The panel will start reading again from now.';

  @override
  String get panelAttackEmpty =>
      'No attacks recorded yet. A server on the public internet is usually scanned within minutes.';

  @override
  String get panelAttackEmptyStarting => 'Reading the logs, one moment…';

  @override
  String get panelAttackStatHits => 'Attacks';

  @override
  String get panelAttackStatSources => 'Source IPs';

  @override
  String get panelAttackKinds => 'Attack types';

  @override
  String get panelAttackKindSshLogin => 'SSH password guessing';

  @override
  String get panelAttackKindSshInvalidUser => 'SSH user name guessing';

  @override
  String get panelAttackKindSshScan => 'SSH scan';

  @override
  String get panelAttackKindLineProbe => 'Line probe';

  @override
  String get panelAttackKindLineBadAuth => 'Invalid line credentials';

  @override
  String get panelAttackKindSshLoginDesc =>
      'Repeated login attempts on accounts that exist, such as root';

  @override
  String get panelAttackKindSshInvalidUserDesc =>
      'Trying names like admin or test that the server does not have';

  @override
  String get panelAttackKindSshScanDesc =>
      'Connected to the SSH port and left without trying to log in';

  @override
  String get panelAttackKindLineProbeDesc =>
      'Reached a line\'s port with the wrong handshake: scanners and active probes';

  @override
  String get panelAttackKindLineBadAuthDesc =>
      'Right protocol, wrong key. May also be a disabled visitor\'s device';

  @override
  String panelAttackIps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString IPs',
      one: '1 IP',
    );
    return '$_temp0';
  }

  @override
  String panelAttackHits(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString attacks',
      one: '1 attack',
    );
    return '$_temp0';
  }

  @override
  String panelAttackTrend(int days) {
    return 'Last $days days';
  }

  @override
  String get panelAttackTrendUtc => 'Counted by UTC date';

  @override
  String get panelAttackOrigins => 'Where they come from';

  @override
  String get panelAttackOriginsOff =>
      'Origin lookup is off, so there are only IP addresses here: no country, network or abuse contact. Turn it on at the bottom of this page.';

  @override
  String panelAttackOriginsPaused(String time) {
    return 'Too many lookups; the registry asked us to wait. Continuing after $time.';
  }

  @override
  String panelAttackOriginsError(String error) {
    return 'The last lookup failed: $error';
  }

  @override
  String get panelAttackOriginsWorking =>
      'Looking up origins. Check back in a little while.';

  @override
  String get panelAttackOriginsNone =>
      'No origin could be found for any source.';

  @override
  String get panelAttackCountries => 'By country or region';

  @override
  String get panelAttackNetworks => 'Networks with the most attacks';

  @override
  String get panelAttackNoAbuse => 'No abuse contact registered';

  @override
  String get panelAttackCopyEmail => 'Copy abuse email';

  @override
  String panelAttackOriginsNote(int done, int pending) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done sources looked up',
      one: '1 source looked up',
    );
    return '$_temp0, $pending waiting. The country is where the address range is registered, which is not always where the machine is.';
  }

  @override
  String get panelAttackSources => 'Sources';

  @override
  String get panelAttackFilterKind => 'Filter by attack type';

  @override
  String get panelAttackFilterAll => 'All types';

  @override
  String get panelAttackClearFilters => 'Clear filters';

  @override
  String get panelAttackEmptyFiltered => 'No source matches the filter';

  @override
  String get panelAttackLookupFailed => 'Not found';

  @override
  String get panelAttackLookupPending => 'Waiting for lookup';

  @override
  String panelAttackLastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String get panelAttackLoadMore => 'Load more';

  @override
  String panelAttackShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
    );
    return '$_temp0';
  }

  @override
  String get panelAttackFirstSeen => 'First seen';

  @override
  String get panelAttackLastSeenTitle => 'Last seen';

  @override
  String get panelAttackDid => 'What it did';

  @override
  String get panelAttackOrigin => 'Origin';

  @override
  String get panelAttackCountry => 'Country or region';

  @override
  String get panelAttackNetwork => 'Network';

  @override
  String get panelAttackNetRange => 'Address range';

  @override
  String get panelAttackRegistry => 'Registry';

  @override
  String get panelAttackAbuseContact => 'Abuse contact';

  @override
  String get panelAttackReport => 'Abuse report';

  @override
  String get panelAttackReportIntro =>
      'This is a complaint to the operator of the source\'s network, in English because abuse desks read English. The panel does not send it: mail it from your own mailbox.';

  @override
  String get panelAttackReportNoAddress =>
      'This address range has no abuse contact registered, or it has not been looked up yet. Try again later, or look for an abuse contact on the network\'s website.';

  @override
  String get panelAttackReportLookupOff =>
      'Origin lookup is off, so there is no one to address this to. Turn it on on the Attacks page and the network\'s abuse contact is filled in here.';

  @override
  String get panelAttackReportTo => 'To';

  @override
  String get panelAttackReportSubject => 'Subject';

  @override
  String get panelAttackReportBody => 'Message';

  @override
  String get panelAttackReportHint =>
      'With webmail such as Gmail, copy the recipient, subject and message over one by one. Sending it shows the recipient your server\'s IP and your email address.';

  @override
  String get panelAttackReportCopyAll => 'Copy everything';

  @override
  String get panelAttackReportOpenMail => 'Open in mail app';

  @override
  String get panelAttackLookupTitle => 'Origin lookup';

  @override
  String get panelAttackLookup =>
      'Look up where attack sources are from and their abuse contacts';

  @override
  String get panelAttackLookupDisclosure =>
      'Attack records come from this server\'s own logs and need no network access. With this on, the panel also finds out which country and network each source belongs to, and where to report it. Lookups use the public RDAP service of the regional internet registries: the panel connects to IANA (data.iana.org) and to registries such as APNIC, ARIN, RIPE NCC, LACNIC and AFRINIC, and sends them the attackers\' IP addresses; they also see this server\'s address. No other third party is involved, and nothing goes through the Mintyx project\'s servers.';

  @override
  String get panelAttackCopyIp => 'Copy IP';

  @override
  String get panelAttackReportNoMailApp =>
      'No mail app opened the report. Copy everything and paste it into your mail instead.';

  @override
  String get panelAppCategoryWeb => 'Web servers';

  @override
  String get panelAppCategoryContainer => 'Containers';

  @override
  String get panelAppCategoryTools => 'Tools';

  @override
  String get panelAppCategoryAi => 'AI agents';

  @override
  String get panelAppDescNginx =>
      'A web server that also works as a reverse proxy. Uses port 80 once installed.';

  @override
  String get panelAppDescCaddy =>
      'An easy-to-configure web server that gets HTTPS certificates by itself. Uses port 80 once installed.';

  @override
  String get panelAppDescDocker => 'Runs ready-made services in containers.';

  @override
  String get panelAppDescVnstat =>
      'Keeps daily and monthly traffic totals for the whole server.';

  @override
  String get panelAppDescIperf3 =>
      'Measures the bandwidth between this server and another machine.';

  @override
  String get panelAppDescHtop =>
      'Shows CPU, memory and process usage in a terminal.';

  @override
  String get panelAppDescFail2ban =>
      'Shuts out addresses that keep guessing SSH passwords: by default, 5 failed logins within 10 minutes keep an address off SSH for 10 minutes. It watches SSH only, not the lines. Get your own password wrong too often and you are shut out as well; wait 10 minutes.';

  @override
  String get panelAppDescClaudeCode =>
      'Anthropic\'s coding agent for the terminal. Once installed, connect to the server over SSH and run claude to sign in.';

  @override
  String get panelAppDescCodex =>
      'OpenAI\'s coding agent for the terminal; it accepts a ChatGPT account. Once installed, connect to the server over SSH and run codex.';

  @override
  String get panelAppDescHermesAgent =>
      'An open-source agent from Nous Research that you can also reach from chat apps like Telegram. Once installed, connect to the server over SSH and run hermes setup to set it up; to keep it running for chat apps, also run hermes gateway install.';

  @override
  String get panelAppDescOpenclaw =>
      'An open-source personal AI assistant you talk to in chat apps like WhatsApp and Telegram. Once installed, connect to the server over SSH and run openclaw onboard --install-daemon to set it up and keep it running.';

  @override
  String get panelAppStatusNotInstalled => 'Not installed';

  @override
  String get panelAppStatusInstalled => 'Installed';

  @override
  String get panelAppStatusStopped => 'Stopped';

  @override
  String get panelAppStatusFailed => 'Failed to start';

  @override
  String get panelAppVersion => 'Version';

  @override
  String get panelAppInstall => 'Install';

  @override
  String get panelAppUninstall => 'Uninstall';

  @override
  String get panelAppStart => 'Start';

  @override
  String get panelAppStop => 'Stop';

  @override
  String get panelAppBusyInstall => 'Installing…';

  @override
  String get panelAppBusyRemove => 'Uninstalling…';

  @override
  String get panelAppBusyStart => 'Starting…';

  @override
  String get panelAppBusyStop => 'Stopping…';

  @override
  String get panelAppBusyRestart => 'Restarting…';

  @override
  String panelAppDoneInstall(String name) {
    return '$name is installed';
  }

  @override
  String panelAppDoneRemove(String name) {
    return '$name was uninstalled';
  }

  @override
  String panelAppDoneStart(String name) {
    return '$name was started';
  }

  @override
  String panelAppDoneStop(String name) {
    return '$name was stopped';
  }

  @override
  String panelAppDoneRestart(String name) {
    return '$name was restarted';
  }

  @override
  String panelAppFailedInstall(String name) {
    return 'Installing $name failed';
  }

  @override
  String panelAppFailedRemove(String name) {
    return 'Uninstalling $name failed';
  }

  @override
  String panelAppFailedStart(String name) {
    return 'Starting $name failed';
  }

  @override
  String panelAppFailedStop(String name) {
    return 'Stopping $name failed';
  }

  @override
  String panelAppFailedRestart(String name) {
    return 'Restarting $name failed';
  }

  @override
  String panelAppStopConfirm(String name) {
    return 'Stop $name? It will not start at boot either, until you start it again.';
  }

  @override
  String panelAppRemoveConfirm(String name) {
    return 'Uninstall $name? The program is removed from the server; its configuration files stay.';
  }

  @override
  String get panelAppUnsupported => 'Apps cannot be managed on this server';

  @override
  String get panelAppUnsupportedOs => 'The panel is not running on Linux.';

  @override
  String get panelAppUnsupportedRoot =>
      'The panel is not running as root, so it cannot install software.';

  @override
  String get panelAppUnsupportedSystemd => 'This server does not use systemd.';

  @override
  String get panelAppUnsupportedApt =>
      'Only apt-based systems (Debian, Ubuntu) are supported for now.';

  @override
  String panelAppPortTaken(int port) {
    return 'Port $port is already in use, perhaps by a line or other software. Free it before installing.';
  }

  @override
  String get panelAppJobBusy =>
      'The previous action is still running. Try again when it finishes.';

  @override
  String get panelAppStateChanged =>
      'The app changed in the meantime. Check its status and try again.';

  @override
  String get panelAppSource =>
      'Packages come from the system\'s own package sources (apt). The server downloads them itself; no third party is involved.';

  @override
  String get panelAppLog => 'Command output';

  @override
  String get panelAppLastAction => 'Last action';

  @override
  String get panelAuditEmpty => 'Nothing recorded yet';

  @override
  String get panelAuditLoadMore => 'Load earlier entries';

  @override
  String get panelAuditNoMore => 'No earlier entries';

  @override
  String panelAuditByToken(String name) {
    return 'Token: $name';
  }

  @override
  String panelAuditByKey(String name) {
    return 'Login key: $name';
  }

  @override
  String panelAuditRepeated(int count, String time) {
    return '$count times, last at $time';
  }

  @override
  String get panelAuditByCli => 'Server command line';

  @override
  String get panelAuditByServer => 'On the server';

  @override
  String get panelAuditActionSetup => 'Admin account created';

  @override
  String get panelAuditActionLoginOk => 'Signed in';

  @override
  String get panelAuditActionLoginFail => 'Failed sign-in';

  @override
  String get panelAuditActionLogout => 'Signed out';

  @override
  String get panelAuditActionPasswordChange => 'Password changed';

  @override
  String get panelAuditActionPasswordReset => 'Password reset on the server';

  @override
  String get panelAuditActionTotpEnable => 'Turned on two-step sign-in';

  @override
  String get panelAuditActionTotpDisable => 'Turned off two-step sign-in';

  @override
  String get panelAuditActionTokenCreate => 'Made an API token';

  @override
  String get panelAuditActionTokenRevoke => 'Revoked an API token';

  @override
  String get panelAuditActionTokenRefused => 'Refused a token\'s call';

  @override
  String get panelAuditActionApiCall => 'API call with a token';

  @override
  String get panelAuditActionFirewallOpen =>
      'Opened a line\'s port in the firewall';

  @override
  String get panelAuditActionFirewallOpenFail =>
      'Could not open a port in the firewall';

  @override
  String get panelAuditActionFirewallClose =>
      'Closed a line\'s port in the firewall';

  @override
  String get panelAuditActionFirewallCloseFail =>
      'Could not close a port in the firewall';

  @override
  String get panelAuditActionLineCreate => 'Line created';

  @override
  String get panelAuditActionLineUpdate => 'Line changed';

  @override
  String get panelAuditActionLineDelete => 'Line deleted';

  @override
  String get panelAuditActionLineEnable => 'Line switched on';

  @override
  String get panelAuditActionLineDisable => 'Line switched off';

  @override
  String get panelAuditActionPortFree => 'Program holding a port stopped';

  @override
  String get panelAuditActionLineCoverSwitch =>
      'Cover site replaced automatically';

  @override
  String get panelAuditActionClientCreate => 'Visitor created';

  @override
  String get panelAuditActionClientUpdate => 'Visitor changed';

  @override
  String get panelAuditActionClientDelete => 'Visitor deleted';

  @override
  String get panelAuditActionClientDisable => 'Visitor paused';

  @override
  String get panelAuditActionClientEnable => 'Visitor resumed';

  @override
  String get panelAuditActionClientResetTraffic => 'Visitor data reset';

  @override
  String get panelAuditActionClientRotate => 'Visitor keys replaced';

  @override
  String get panelAuditActionClientCycleReset =>
      'Visitor data reset for the month';

  @override
  String get panelAuditActionClientRemoteLineCreate =>
      'Line from another server merged';

  @override
  String get panelAuditActionClientRemoteLineUpdate => 'Merged line changed';

  @override
  String get panelAuditActionClientRemoteLineDelete => 'Merged line removed';

  @override
  String get panelAuditActionExitCreate => 'Exit added';

  @override
  String get panelAuditActionExitUpdate => 'Exit changed';

  @override
  String get panelAuditActionExitDelete => 'Exit deleted';

  @override
  String get panelAuditActionRoutingUpdate => 'Routes rewired';

  @override
  String get panelAuditActionRuleCreate => 'Routing rule added';

  @override
  String get panelAuditActionRuleUpdate => 'Routing rule changed';

  @override
  String get panelAuditActionRuleDelete => 'Routing rule deleted';

  @override
  String get panelAuditActionRuleReorder => 'Routing rules reordered';

  @override
  String get panelAuditActionRuleFallback => 'Fallback exit changed';

  @override
  String get panelAuditActionEngineRestart => 'Engine restarted';

  @override
  String get panelAuditActionSettingsUpdate => 'Settings changed';

  @override
  String get panelAuditActionSettingsTraffic => 'Traffic rules changed';

  @override
  String get panelAuditActionSettingsConnection =>
      'Connection timeouts changed';

  @override
  String get panelAuditActionReachConfigure =>
      'Reachability check settings changed';

  @override
  String get panelAuditActionReachCheck => 'Reachability checked by hand';

  @override
  String get panelAuditActionReachTestEmail => 'Test email sent';

  @override
  String get panelAuditActionAttackConfigure => 'Attack origin lookup changed';

  @override
  String get panelAuditActionAttackClear => 'Attack records cleared';

  @override
  String get panelAuditActionAppInstall => 'App installed';

  @override
  String get panelAuditActionAppInstallFail => 'App install failed';

  @override
  String get panelAuditActionAppRemove => 'App uninstalled';

  @override
  String get panelAuditActionAppRemoveFail => 'App uninstall failed';

  @override
  String get panelAuditActionAppStart => 'App started';

  @override
  String get panelAuditActionAppStartFail => 'App start failed';

  @override
  String get panelAuditActionAppStop => 'App stopped';

  @override
  String get panelAuditActionAppStopFail => 'App stop failed';

  @override
  String get panelAuditActionAppRestart => 'App restarted';

  @override
  String get panelAuditActionAppRestartFail => 'App restart failed';

  @override
  String get panelAuditActionLoginKeyAdd => 'Added a login key';

  @override
  String get panelAuditActionLoginKeyExchange =>
      'Traded a token for login keys';

  @override
  String get panelAuditActionLoginKeyUpdate => 'Changed a login key';

  @override
  String get panelAuditActionLoginKeyRevoke => 'Removed a login key';

  @override
  String get panelAuditActionCertIssue => 'Issued a certificate';

  @override
  String get panelAuditActionCertIssueFail => 'Certificate issue failed';

  @override
  String get panelAuditActionCertRenew => 'Renewed a certificate';

  @override
  String get panelAuditActionCertRenewFail => 'Certificate renewal failed';

  @override
  String get panelAuditActionTerminalOpen => 'Opened a terminal';

  @override
  String get panelSettingsGeneral => 'Connection & subscriptions';

  @override
  String get panelSettingsPublicHost => 'Public address';

  @override
  String get panelSettingsPublicHostTip =>
      'The domain or IP clients use to reach this server. It goes into share links.';

  @override
  String get panelSettingsSubscriptionBaseUrl => 'Subscription URL prefix';

  @override
  String get panelSettingsSubscriptionBaseUrlTip =>
      'The start of every subscription URL, such as https://example.com:8443. Leave empty to derive it from the address the panel is reached at.';

  @override
  String get panelSettingsRegion => 'Server location';

  @override
  String get panelSettingsRegionTip =>
      'Used to pick a cover site for new REALITY lines.';

  @override
  String get panelSettingsTimeZone => 'Time zone';

  @override
  String get panelSettingsTimeZoneTip =>
      'Visitors\' monthly data resets happen at midnight in this time zone. Changing it moves each visitor\'s next reset to midnight in the new zone without clearing usage.';

  @override
  String get panelSettingsPublicHostInvalid =>
      'Enter a domain or IP address, without a scheme or port';

  @override
  String get panelSettingsSubscriptionBaseUrlInvalid =>
      'Enter an http:// or https:// address with a host and no query, such as https://example.com:8443';

  @override
  String get panelSettingsTimeZoneInvalid =>
      'Choose a time zone the server recognizes, such as Asia/Shanghai';

  @override
  String get panelSettingsNotSet => 'Not set';

  @override
  String get panelSettingsTraffic => 'Traffic rules';

  @override
  String get panelSettingsTrafficTip =>
      'These apply to every line. Saving restarts Xray with the new rules, which briefly drops open connections.';

  @override
  String get panelSettingsBlockChina => 'Block traffic to mainland China';

  @override
  String get panelSettingsBlockChinaTip =>
      'Matches geosite:cn and geoip:cn, so which sites are blocked depends on the geo files Xray reads.';

  @override
  String get panelSettingsBlockBitTorrent => 'Block BitTorrent';

  @override
  String get panelSettingsBlockBitTorrentTip =>
      'BitTorrent is what most often draws copyright complaints to a server.';

  @override
  String get panelSettingsBlockIpv6 => 'Block IPv6 destinations';

  @override
  String get panelSettingsBlockIpv6Tip => 'No IPv6 address is let through.';

  @override
  String get panelSettingsIpv4Only => 'Connect out over IPv4 only';

  @override
  String get panelSettingsIpv4OnlyTip =>
      'This server and the exits it dials connect over IPv4 only and resolve names to IPv4 addresses. Sites with only IPv6 addresses will not open.';

  @override
  String get panelSettingsDnsServers => 'DNS servers';

  @override
  String get panelSettingsDnsServersTip =>
      'Xray resolves names with these while IPv4 only is on. One per line, such as https+local://1.1.1.1/dns-query, tcp://8.8.8.8:53 or an IP address; up to 8.';

  @override
  String get panelSettingsDnsDefault => 'Use the defaults';

  @override
  String panelSettingsDnsInvalid(String server) {
    return 'Not a valid DNS server address: $server';
  }

  @override
  String panelSettingsDnsDuplicate(String server) {
    return 'Listed twice: $server';
  }

  @override
  String get panelSettingsDnsTooMany => 'Enter at most 8 DNS servers';

  @override
  String get panelSettingsDnsRequired =>
      'Enter at least one DNS server while IPv4 only is on';

  @override
  String panelSettingsDnsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers',
      one: '1 server',
    );
    return '$_temp0';
  }

  @override
  String get panelSettingsConnection => 'Connection timeouts';

  @override
  String get panelSettingsConnectionTip =>
      'These apply to every line. Saving restarts Xray, which briefly drops open connections.';

  @override
  String get panelSettingsConnIdle => 'Idle timeout';

  @override
  String panelSettingsConnIdleTip(int n) {
    return 'How many seconds a connection may carry no data before it is closed. Empty uses the default of $n seconds. Raise it if long-lived chat or game connections keep dropping; lower it to free the server\'s connections sooner. 10 to 86400.';
  }

  @override
  String get panelSettingsHandshake => 'Handshake time limit';

  @override
  String panelSettingsHandshakeTip(int n) {
    return 'How many seconds a new connection has to finish its handshake before it is closed. Empty uses Xray\'s default of $n seconds. Raise it if clients on very poor networks cannot connect. 1 to 60.';
  }

  @override
  String get panelSettingsConnIdleRange =>
      'Enter a number from 10 to 86400, or leave it empty';

  @override
  String get panelSettingsHandshakeRange =>
      'Enter a number from 1 to 60, or leave it empty';

  @override
  String panelSettingsDefaultValue(String value) {
    return 'Default ($value)';
  }

  @override
  String get panelLogEmpty => 'No log lines yet';

  @override
  String get panelLogCopyAll => 'Copy all';

  @override
  String get panelAccountSignIn => 'Sign in';

  @override
  String get panelAccountSignInNote =>
      'Sign in with the panel\'s admin account. Myntra never saves the password.';

  @override
  String get panelAccountCode => 'Code';

  @override
  String get panelAccountCodeNote =>
      'Enter the 6-digit code from your authenticator app.';

  @override
  String get panelAccountCodeSixDigits => 'The code is 6 digits';

  @override
  String get panelAccountPasswordAgain => 'Enter the password again';

  @override
  String get panelAccountWrongLogin => 'Wrong username or password';

  @override
  String get panelAccountWrongCode =>
      'Wrong code. Check that the phone\'s clock is right.';

  @override
  String get panelAccountSignInExpired =>
      'The sign-in timed out. Enter the password again.';

  @override
  String get panelAccountLocked =>
      'Too many failed attempts. Wait 15 minutes and try again.';

  @override
  String get panelAccountSessionEnded =>
      'The panel ended the session. Sign in again.';

  @override
  String get panelAccountSignedIn => 'Signed in to the panel';

  @override
  String get panelAccountSessionNote =>
      'Myntra signs out when you leave this page.';

  @override
  String get panelAccountSignOut => 'Sign out';

  @override
  String get panelAccountChangePassword => 'Change password';

  @override
  String get panelAccountPasswordNote =>
      'Changing it signs out every other browser and device.';

  @override
  String get panelAccountCurrentPassword => 'Current password';

  @override
  String get panelAccountNewPassword => 'New password';

  @override
  String get panelAccountRepeatPassword => 'Repeat password';

  @override
  String get panelAccountPasswordRule => 'At least 10 characters';

  @override
  String get panelAccountPasswordShort =>
      'The new password needs at least 10 characters';

  @override
  String get panelAccountPasswordTooLong =>
      'The new password is too long: at most 72 bytes';

  @override
  String get panelAccountPasswordMismatch => 'The passwords don\'t match';

  @override
  String get panelAccountWrongPassword => 'The password is wrong';

  @override
  String get panelAccountConfirmPassword => 'Confirm with the panel password';

  @override
  String get panelAccountTokenPasswordNote =>
      'A token works until it is revoked, so making one takes the panel password.';

  @override
  String get panelAccountPasswordChanged => 'Password changed';

  @override
  String get panelAccountTotp => 'Two-step sign-in';

  @override
  String get panelAccountTotpTurnOn => 'Turn on two-step sign-in';

  @override
  String get panelAccountTotpTurnOff => 'Turn off two-step sign-in';

  @override
  String get panelAccountTotpOffNote =>
      'With two-step sign-in, signing in also asks for a code from an authenticator app on your phone.';

  @override
  String get panelAccountTotpOnNote =>
      'If you lose the phone, run mintyx reset-password -disable-totp on the server to turn it off.';

  @override
  String get panelAccountTotpScan =>
      'Scan the code with an authenticator app, such as Google Authenticator or 1Password.';

  @override
  String get panelAccountTotpKey => 'Key';

  @override
  String get panelAccountTotpKeyNote => 'Or enter the key in the app by hand.';

  @override
  String get panelAccountTotpConfirmNote =>
      'Enter the password and the code the app shows to confirm. Other browsers and devices will be signed out.';

  @override
  String get panelAccountTotpEnabled => 'Two-step sign-in is on';

  @override
  String get panelAccountTotpDisabled => 'Two-step sign-in is off';

  @override
  String get panelAccountTotpSetupExpired => 'The key expired. Start again.';

  @override
  String get panelAccountTotpDisableNote =>
      'Enter the password and a current code to turn it off.';

  @override
  String get panelAccountTokens => 'API tokens';

  @override
  String get panelAccountTokensNote =>
      'Myntra and scripts reach the panel with these tokens. Hold or right-click a token to revoke it.';

  @override
  String get panelSignInMode => 'Sign-in';

  @override
  String get panelSignInPassword => 'Password';

  @override
  String get panelSignInPasswordNote =>
      'Level 1 · pairing token, panel password for the account';

  @override
  String get panelSignInKey => 'Key pair';

  @override
  String get panelSignInKeyNote =>
      'Level 2 · the private key is kept in this Mac\'s keychain';

  @override
  String get panelSignInHardware => 'Touch ID for changes';

  @override
  String get panelSignInHardwareNote =>
      'Level 3 · changes need Touch ID or this Mac\'s login password';

  @override
  String get panelSignInPasswordFooter =>
      'Level 1: Myntra manages this server with the token it got at pairing, and Account & security asks for the panel password.';

  @override
  String get panelSignInKeyFooter =>
      'Level 2: Myntra signs in with a private key kept in this Mac\'s keychain; the panel holds only the public key. Viewing and changes need no typing, and the pairing token no longer works.';

  @override
  String get panelSignInHardwareFooter =>
      'Level 3: viewing still signs in by itself with the key pair. Changes to lines, visitors or the account need Touch ID or this Mac\'s login password, and one confirmation lasts 5 minutes. The key for changes lives in this Mac\'s Secure Enclave and cannot be copied out.';

  @override
  String get panelSignInNoHardware =>
      'This Mac has no Secure Enclave, so Touch ID for changes is not available.';

  @override
  String get panelSignInChanged => 'Sign-in changed';

  @override
  String get panelSignInOldKeysLeft =>
      'Sign-in changed, but this device\'s old keys are still on the panel. Remove them in Account & security.';

  @override
  String get panelSignInNotPairingToken =>
      'This token was not made for pairing, so it cannot be traded for keys. Pair the server again with the deployer, or sign in with the password in Account & security and pair again with a connection code made there.';

  @override
  String panelSignInTouchIdReason(Object name) {
    return 'change settings on $name';
  }

  @override
  String get panelSignInReadOnly =>
      'This sign-in may only view; changes need Touch ID or this Mac\'s login password';

  @override
  String get panelKeyRejected =>
      'The panel no longer accepts this device\'s login key; it may have been removed elsewhere. Sign in with the password in Account & security to go back to password sign-in, or pair the server again.';

  @override
  String get panelKeyCannotSign =>
      'This Mac can no longer sign with its login key, as happens after moving to a new Mac or restoring another Mac\'s backup. Sign in with the password in Account & security to go back to password sign-in, or pair the server again.';

  @override
  String get loginKeyCancelled => 'Touch ID was cancelled';

  @override
  String get loginKeyDenied => 'Touch ID or the password did not match';

  @override
  String loginKeyFailed(Object message) {
    return 'The login key failed: $message';
  }

  @override
  String get panelAccountKeySignIn => 'Sign in with the key pair';

  @override
  String get panelAccountTouchIdSignIn => 'Sign in with Touch ID';

  @override
  String get panelAccountKeySignInNote =>
      'This server signs in with this Mac\'s key pair; no password needed.';

  @override
  String get panelAccountTouchIdSignInNote =>
      'Account & security needs Touch ID or this Mac\'s login password; one confirmation lasts 5 minutes.';

  @override
  String get panelAccountKeySessionNote =>
      'Signed in with this Mac\'s key pair.';

  @override
  String get panelAccountLoginKeys => 'Login keys';

  @override
  String get panelAccountNoLoginKeys => 'No login keys';

  @override
  String get panelAccountLoginKeysNote =>
      'These devices sign in without the password. Lost one? Hold or right-click its key to remove it.';

  @override
  String get panelAccountThisDevice => 'This device';

  @override
  String get panelLoginKeyHardware => 'Hardware';

  @override
  String get panelLoginKeySoftware => 'Software';

  @override
  String get panelAccountRemoveLoginKey => 'Remove key';

  @override
  String panelAccountRemoveLoginKeyTip(Object name) {
    return 'Remove “$name”? The device that holds it can no longer sign in with it.';
  }

  @override
  String panelAccountLoginKeyRemoved(Object name) {
    return 'Removed “$name”';
  }

  @override
  String get panelAccountNoTokens => 'No tokens yet';

  @override
  String get panelAccountNewToken => 'New token';

  @override
  String get panelAccountTokenScope => 'Access';

  @override
  String get panelAccountTokenRead => 'Read only';

  @override
  String get panelAccountTokenWrite => 'Read and write';

  @override
  String get panelAccountTokenScopeNote =>
      'A read-only token can look but not change anything. No token can manage the account.';

  @override
  String get panelAccountTokenNameNote =>
      'A name that says where the token is used, such as the device or script.';

  @override
  String get panelAccountTokenLimit =>
      'A panel keeps at most 50 tokens. Revoke one first.';

  @override
  String get panelAccountTokenCreated => 'Token created';

  @override
  String get panelAccountTokenOnce =>
      'Copy the token now: the panel keeps only a hash of it and can\'t show it again.';

  @override
  String panelAccountTokenUsed(String created, String used) {
    return 'Created $created, last used $used';
  }

  @override
  String panelAccountTokenUnused(String created) {
    return 'Created $created, never used';
  }

  @override
  String get panelAccountRevoke => 'Revoke';

  @override
  String panelAccountRevokeTip(String name) {
    return 'Revoke “$name”? Whatever uses it can no longer reach the panel. If this Myntra connects with it, Myntra can no longer manage this server until you pair it again.';
  }

  @override
  String panelAccountTokenRevoked(String name) {
    return 'Revoked “$name”';
  }

  @override
  String get panelAccountConnect => 'Connect another device';

  @override
  String get panelAccountCreateCode => 'Create a connection code';

  @override
  String get panelAccountConnectNote =>
      'Makes a new read-and-write token. On the other device, scan the code or paste it into Add Mintyx panel.';

  @override
  String get panelAccountSshOnly =>
      'This panel is reachable only through SSH, so a connection code can\'t carry it. Pair the other device with mintyx-deploy.';

  @override
  String get panelAccountConnectionCode => 'Connection code';

  @override
  String get panelAccountCopyCode => 'Copy code';

  @override
  String panelAccountConnectOnce(String name) {
    return 'The code carries the new token “$name” and is shown only this once. Revoke that token under API tokens to disconnect the device.';
  }

  @override
  String get panelAccountConnectPinned =>
      'The code also carries the panel\'s own certificate, the only one the other device will accept. If an HTTPS reverse proxy with another certificate sits in front of the panel, that device will refuse to connect: have the proxy send an X-Forwarded-Proto header, then make a new code.';

  @override
  String panelAccountConnectLoopback(String host) {
    return 'This panel is paired at a local address ($host), through an SSH tunnel for instance. The code carries that address too, so it works only on this computer while the tunnel is open.';
  }

  @override
  String get panelAccountPlainHttpWarning =>
      'Plain HTTP: the password and the signed-in session travel unencrypted. Pair the panel over HTTPS or SSH instead.';

  @override
  String get panelVisitorSavedHere =>
      'Saved, and this device\'s profile now uses the new settings';

  @override
  String get panelVisitorSavedStale =>
      'Saved, but this device\'s profile still has the old settings: update it';

  @override
  String panelVisitorDeleteProfilesTipMany(String names) {
    return 'Also delete $names from this device\'s profiles? They used this visitor\'s keys and can no longer connect.';
  }

  @override
  String panelQuotedName(String name) {
    return '“$name”';
  }

  @override
  String get panelClock => 'Clock';

  @override
  String get panelClockLocalTime => 'Local time';

  @override
  String get panelClockServerTime => 'Server time';

  @override
  String get panelClockBothTimes => 'Both times';

  @override
  String get panelClockSystemFormat => 'System format';

  @override
  String get panelClock12Hour => '12-hour clock';

  @override
  String get panelClock24Hour => '24-hour clock';

  @override
  String get panelClockAm => 'AM';

  @override
  String get panelClockPm => 'PM';

  @override
  String get closeAllWindows => 'Close All Windows';

  @override
  String get panelTerminal => 'Terminal';

  @override
  String get panelTerminalClosed => 'Terminal connection closed';

  @override
  String panelTerminalExited(int code) {
    return 'Process exited with code $code';
  }

  @override
  String get panelAppOpen => 'Open';

  @override
  String panelAppOpenStartConfirm(String name) {
    return '$name is not running. Start it first?';
  }

  @override
  String get panelAppStatusOthers => 'Installed by other accounts';

  @override
  String get panelAppOthers => 'Other accounts\' copies';

  @override
  String get panelAppOthersTip =>
      'These accounts installed it in their own home folders. The panel lists those copies but never uninstalls them; you can still install one for root.';

  @override
  String get panelHermesAgents => 'Hermes Agents on this server';

  @override
  String get panelHermesAgentsTip =>
      'Each one runs under its own account; the panel runs Hermes\' commands as that account, never as root.';

  @override
  String get panelHermesOutdated =>
      'The Mintyx on this server is older; update it to manage Hermes Agent here.';

  @override
  String panelHermesTitle(String account) {
    return 'Hermes ($account)';
  }

  @override
  String get panelHermesModel => 'Default model';

  @override
  String get panelHermesProvider => 'Provider';

  @override
  String get panelHermesModelTip =>
      'Changes the model only; the provider stays. To switch providers, sign in to the new one first: connect over SSH and run hermes model.';

  @override
  String get panelHermesModelInvalid =>
      'Use letters, digits and . _ : / @ + -, starting with a letter or digit, up to 128 characters.';

  @override
  String get panelHermesSoul => 'Persona';

  @override
  String get panelHermesSoulHint => 'Who Hermes is and how it talks';

  @override
  String get panelHermesSoulTip =>
      'This is Hermes\' SOUL.md, replaced as a whole when you save. The panel keeps the file\'s owner and permissions, so a persona only root may change stays that way.';

  @override
  String get panelHermesSoulTooLong =>
      'The persona must be text of at most 48 KiB.';

  @override
  String get panelHermesSoulRefused =>
      'The persona file is a link, not a regular file, or too large, so the panel leaves it alone. Change it over SSH.';

  @override
  String get panelHermesApplyTip =>
      'Hermes picks up a new model or persona in a new conversation (/new) or after its gateway restarts.';

  @override
  String get panelHermesPause => 'Emergency stop';

  @override
  String get panelHermesResume => 'Resume';

  @override
  String get panelHermesPaused => 'Stopped';

  @override
  String get panelHermesPauseTip =>
      'While stopped, scheduled jobs, the board and the gateways start no new conversations; ones already under way are not cut off. Resume to go back to normal.';

  @override
  String get panelHermesPauseReason => 'Reason';

  @override
  String get panelHermesPauseReasonHint => 'Optional';

  @override
  String get panelHermesPauseReasonInvalid =>
      'The reason is one line of at most 200 characters.';

  @override
  String get panelHermesGateways => 'Gateway';

  @override
  String get panelHermesGatewayMissing => 'No gateway service';

  @override
  String get panelHermesGatewayNone =>
      'The gateway keeps Hermes answering in chat apps. Install it over SSH with hermes gateway install, and it shows up here.';

  @override
  String panelHermesGatewaysUp(int running, int total) {
    return 'Gateways running $running/$total';
  }

  @override
  String get panelHermesGatewayLog => 'Log';

  @override
  String panelHermesGatewayStopConfirm(String unit) {
    return 'Stop $unit? Hermes stops answering in chat apps and the gateway no longer starts at boot, until you start it again.';
  }

  @override
  String get panelHermesGatewayTip =>
      'Starting a gateway also starts it at boot; stopping it also stops that. Its log holds what people sent Hermes, so a read-only sign-in cannot open it.';

  @override
  String panelHermesCommandFailed(String message) {
    return 'Hermes\' command failed: $message';
  }

  @override
  String get panelReachHostAlerts => 'Host resource alerts';

  @override
  String get panelReachHostAlertsHelp =>
      'Get an email when the server\'s disk or memory is running out, and another when it recovers. Checked every 5 minutes; mail goes out after two checks in a row. Independent of the scheduled check, but it needs the mail server below.';

  @override
  String get panelSettingsMore => 'More settings';

  @override
  String get panelSettingsMoreTip =>
      'The rest of the web panel\'s settings live on these pages.';

  @override
  String get panelAuditActionHermesPause => 'Hermes stopped';

  @override
  String get panelAuditActionHermesResume => 'Hermes resumed';

  @override
  String get panelAuditActionHermesModel => 'Hermes model changed';

  @override
  String get panelAuditActionHermesSoul => 'Hermes persona changed';

  @override
  String get panelAuditActionHermesGatewayStart => 'Hermes gateway started';

  @override
  String get panelAuditActionHermesGatewayStartFail =>
      'Hermes gateway start failed';

  @override
  String get panelAuditActionHermesGatewayStop => 'Hermes gateway stopped';

  @override
  String get panelAuditActionHermesGatewayStopFail =>
      'Hermes gateway stop failed';

  @override
  String get panelAuditActionHermesGatewayRestart => 'Hermes gateway restarted';

  @override
  String get panelAuditActionHermesGatewayRestartFail =>
      'Hermes gateway restart failed';

  @override
  String get mintyxDeployGuide => 'Standalone guide';

  @override
  String get mintyxDeployTitle => 'Deploy Mintyx server';

  @override
  String get mintyxDeployAction => 'Deploy';

  @override
  String get mintyxDeploySubtitle =>
      'Connect over SSH once to set up Mintyx, proxy lines, and pair with this device.';

  @override
  String get mintyxServerHostHint => 'Server IP or hostname';

  @override
  String get mintyxSshPortHint => 'SSH port';

  @override
  String get mintyxSshUserHint => 'SSH username (root or sudo)';

  @override
  String get mintyxAuthPrivateKey => 'SSH key';

  @override
  String get mintyxSshPasswordHint => 'SSH / sudo password';

  @override
  String get mintyxPrivateKeyHint => 'Paste OpenSSH or PEM private key';

  @override
  String get mintyxImportKeyFile => 'Import key file';

  @override
  String get mintyxKeyPassphraseHint => 'Key passphrase (if encrypted)';

  @override
  String get mintyxServerNameHint => 'Display name (optional)';

  @override
  String get mintyxDomainHint => 'Domain pointing to this VPS (optional)';

  @override
  String get mintyxDomainTip =>
      'Entering a domain pointing to this server automatically sets up NaiveProxy and Hysteria2 with a Let\'s Encrypt certificate.';

  @override
  String get mintyxAdvancedOptions => 'Advanced options';

  @override
  String get mintyxSkipFirstLine => 'Skip first line for 3x-ui migration';

  @override
  String get mintyxSkipFirstLineTip =>
      'Stops after creating the admin account so port 443 stays free before importing from 3x-ui.';

  @override
  String get mintyxInvalidHost =>
      'Enter a valid server IP address or hostname.';

  @override
  String get mintyxInvalidPort => 'Enter an SSH port between 1 and 65535.';

  @override
  String get mintyxInvalidUser => 'Enter a valid SSH username without spaces.';

  @override
  String get mintyxPasswordRequired => 'Enter the SSH password.';

  @override
  String get mintyxPrivateKeyRequired => 'Paste or import an SSH private key.';

  @override
  String get mintyxHostKeyChangedTitle => 'SSH host key changed';

  @override
  String mintyxHostKeyChangedDesc(
    String endpoint,
    String keyType,
    String previous,
    String presented,
  ) {
    return 'The SSH host key for $endpoint ($keyType) does not match the saved key, for example after reinstalling the VPS.\n\nNow: $previous\nNew: $presented\n\nReplace the saved key and continue?';
  }

  @override
  String get mintyxStepInspect => 'Inspect server';

  @override
  String get mintyxStepPanel => 'Install Mintyx panel';

  @override
  String get mintyxStepXray => 'Install routing engines';

  @override
  String get mintyxStepService => 'Start systemd service';

  @override
  String get mintyxStepSetup => 'Set up admin account';

  @override
  String get mintyxStepLine => 'Create proxy lines';

  @override
  String get mintyxStepFirewall => 'Open firewall ports';

  @override
  String get mintyxStepMyntra => 'Pair with Myntra';

  @override
  String get mintyxDeploySuccessTitle => 'Server deployed';

  @override
  String get mintyxAlreadyDeployedTitle =>
      'Connected to existing Mintyx server';

  @override
  String get mintyxAlreadyDeployedNote =>
      'Mintyx was already configured on this server. Existing admin credentials and lines were kept unchanged.';

  @override
  String get mintyxAdminCredentials => 'Admin credentials';

  @override
  String get mintyxAdminPasswordOnceNote =>
      'Save this admin password now — it is shown only once.';

  @override
  String get mintyxCopyPassword => 'Copy password';

  @override
  String get mintyxPairedStatus => 'Paired with this device';

  @override
  String get mintyxLineSkippedNote =>
      'Initial line creation was skipped for migration.';

  @override
  String get mintyxOpenServer => 'Open server';

  @override
  String get panelRepairServer => 'Re-pair server';

  @override
  String get mintyxRepairSubtitle =>
      'Sign in over SSH once as root or a sudo user to rotate this device\'s restricted tunnel key and panel token. Accounts and lines stay untouched.';

  @override
  String get mintyxRepairAction => 'Re-pair';

  @override
  String get mintyxRepairSuccess => 'Server re-paired';

  @override
  String get panelSettingsMaintenance => 'Server maintenance';

  @override
  String get panelSettingsMaintenanceTip =>
      'Runs directly over root or sudo SSH without storing your admin SSH credentials.';

  @override
  String get mintyxUpgradeTitle => 'Upgrade server components';

  @override
  String get mintyxUpgradeSubtitle =>
      'Updates Mintyx panel, Xray, and Caddy Naive over SSH and restarts the service cleanly.';

  @override
  String get mintyxUpgradeUpdateGeo => 'Refresh GeoIP and GeoSite data';

  @override
  String get mintyxUpgradeAction => 'Upgrade';

  @override
  String get mintyxUpgradeDoneTitle => 'Components updated';

  @override
  String get mintyxComponentCaddy => 'Caddy Naive';

  @override
  String get mintyxResetPasswordTitle => 'Reset admin password';

  @override
  String get mintyxResetPasswordSubtitle =>
      'Generates a new one-time password for the panel admin account over SSH.';

  @override
  String get mintyxResetDisableTotp =>
      'Turn off two-factor authentication (2FA)';

  @override
  String get mintyxResetDisableTotpTip =>
      'Turn this on if you lost access to your authenticator app.';

  @override
  String get mintyxResetPasswordAction => 'Reset password';

  @override
  String get mintyxResetPasswordDoneTitle => 'Admin password reset';

  @override
  String get mintyxResetTotpDisabledDone =>
      'Two-factor authentication has been turned off.';

  @override
  String mintyxErrorInvalidInput(String reason) {
    return 'Invalid deployment input: $reason';
  }

  @override
  String get mintyxErrorUnreachable =>
      'Could not reach the server over SSH. Check the IP address, port, and firewall.';

  @override
  String get mintyxErrorAuthFailed =>
      'SSH authentication failed. Check the username and password or private key.';

  @override
  String get mintyxErrorHostKeyChanged =>
      'The server\'s SSH host key changed and was not accepted.';

  @override
  String get mintyxErrorNeedsRoot =>
      'This SSH user could not run commands with root privileges via sudo.';

  @override
  String get mintyxErrorPassphraseRequired =>
      'This SSH private key is encrypted. Enter its passphrase.';

  @override
  String get mintyxErrorPassphraseWrong =>
      'Incorrect passphrase for the SSH private key.';

  @override
  String get mintyxErrorBadKey =>
      'Could not read the SSH private key. Use a valid OpenSSH or PEM key.';

  @override
  String mintyxErrorUnsupportedServer(String reason) {
    return 'Unsupported server ($reason). Mintyx requires Linux (x86_64 or arm64) with systemd.';
  }

  @override
  String get mintyxErrorNoPayload =>
      'Could not download or locate the Mintyx server binary for this architecture.';

  @override
  String get mintyxErrorUploadCorrupt =>
      'Uploaded binary failed SHA-256 verification. Please try again.';

  @override
  String get mintyxErrorNoCoverSite =>
      'The panel could not find a reachable TLS cover site for REALITY.';

  @override
  String get mintyxErrorPanelNotAnswering =>
      'The Mintyx service started, but its API did not answer in time.';

  @override
  String get mintyxErrorPanelTaken =>
      'Another root session initialized the panel during installation. Verify server access.';

  @override
  String mintyxErrorPanel(String reason) {
    return 'Panel error: $reason';
  }

  @override
  String get mintyxErrorNotDeployed =>
      'Mintyx is not installed on this server yet.';

  @override
  String get mintyxErrorPanelTooOld =>
      'The Mintyx build on this server does not support this operation yet. Upgrade server components first.';

  @override
  String get mintyxErrorTooManyTokens =>
      'This panel has reached its API token limit. Revoke unused tokens first.';

  @override
  String get mintyxErrorPanelServesTls =>
      'The panel listens with TLS rather than plain loopback HTTP required for SSH tunneling.';

  @override
  String get mintyxErrorSshdForwardingDisabled =>
      'The server\'s SSH daemon refused local TCP forwarding. Enable AllowTcpForwarding in sshd_config.';

  @override
  String get mintyxErrorLinkVerifyFailed =>
      'Could not verify the restricted mintyx-link SSH tunnel on the server.';

  @override
  String get mintyxErrorPairingFailed =>
      'Server setup completed, but saving the pairing on this device failed.';

  @override
  String get mintyxErrorTimeout => 'Timed out while waiting for the server.';

  @override
  String get mintyxErrorCanceled => 'Operation canceled.';

  @override
  String get mintyxErrorUnknown => 'Deployment failed.';

  @override
  String get fingerprint => 'My fingerprint';

  @override
  String fingerprintRisk(Object count) {
    return '$count give you away';
  }

  @override
  String fingerprintNotice(Object count) {
    return '$count to look into';
  }

  @override
  String get fingerprintGood => 'Everything matches';

  @override
  String get fingerprintOffline => 'Connect or pick a persona';

  @override
  String get fingerprintMatch => 'Match everything';

  @override
  String fingerprintMatchMessage(Object changes) {
    return 'This changes the settings of the whole computer:\n\n$changes\n\nLog out and back in for every app to use the new language.';
  }

  @override
  String get fingerprintGroupExit => 'Exit';

  @override
  String get fingerprintGroupExposure => 'Leaks';

  @override
  String get fingerprintGroupSystem => 'This computer';

  @override
  String get fingerprintGroupBrowser => 'Browser';

  @override
  String get fingerprintRunCheck => 'Check';

  @override
  String get fingerprintCheckAgain => 'Check again';

  @override
  String get fingerprintChecking => 'Checking…';

  @override
  String get fingerprintExposureIntro =>
      'Sees whether an app that ignores the system proxy shows your own address. It asks ipify.org and ip-api.com, partly without the proxy.';

  @override
  String get fingerprintBrowserIntro =>
      'Opens a page from this computer in your default browser and reads what every site can. The result stays here. It asks ipify.org, ip-api.com and the call servers of Google and Cloudflare which address you show.';

  @override
  String get fingerprintBrowserReopen => 'Open again';

  @override
  String get fingerprintBrowserNoAnswer => 'The browser sent nothing back.';

  @override
  String get fingerprintAddress => 'Address';

  @override
  String get fingerprintCountry => 'Country or region';

  @override
  String get fingerprintOperator => 'Operator';

  @override
  String get fingerprintIpType => 'Address type';

  @override
  String get fingerprintReputation => 'Reputation';

  @override
  String get fingerprintReputationClean => 'Good reputation';

  @override
  String get fingerprintReputationProxy => 'Listed as a proxy or VPN';

  @override
  String get fingerprintReputationAbuse => 'Listed for abuse';

  @override
  String get fingerprintDirectV4 => 'Direct apps';

  @override
  String get fingerprintDirectV6 => 'IPv6';

  @override
  String get fingerprintResolver => 'DNS server';

  @override
  String get fingerprintTimeZone => 'Time zone';

  @override
  String get fingerprintRegion => 'Regional format';

  @override
  String get fingerprintDefaultBrowser => 'Default browser';

  @override
  String get fingerprintSystemVersion => 'System';

  @override
  String get fingerprintWebRtc => 'WebRTC';

  @override
  String get fingerprintUserAgent => 'Browser';

  @override
  String get fingerprintAutomation => 'Automation';

  @override
  String get fingerprintGpu => 'Graphics';

  @override
  String get fingerprintScreen => 'Screen';

  @override
  String get fingerprintHardware => 'Cores and memory';

  @override
  String get fingerprintCanvas => 'Canvas';

  @override
  String get fingerprintAudio => 'Audio';

  @override
  String get fingerprintFonts => 'Fonts';

  @override
  String get fingerprintUnknown => 'Unknown';

  @override
  String get fingerprintNotExposed => 'Not exposed';

  @override
  String get fingerprintNotFound => 'Not detected';

  @override
  String get fingerprintFound => 'Detected';

  @override
  String fingerprintTimeZoneTip(Object zone) {
    return '$zone time is what fits.';
  }

  @override
  String fingerprintLanguageTip(Object language) {
    return '$language is what fits.';
  }

  @override
  String get fingerprintRegionTip => 'Set to another country.';

  @override
  String get fingerprintHostingTip =>
      'Sites can tell this address belongs to a data center.';

  @override
  String get fingerprintReputationTip =>
      'Some sites ask for more proof from such an address.';

  @override
  String get fingerprintDirectTip =>
      'An app that ignores the system proxy shows this address. Turn protection on to route it as well.';

  @override
  String get fingerprintResolverTip =>
      'Names are looked up in another country than your exit.';

  @override
  String get fingerprintBrowserAddressTip =>
      'The browser comes out somewhere else than your exit.';

  @override
  String get fingerprintWebRtcTip =>
      'Any site can read this address, even with the proxy on.';

  @override
  String get fingerprintUserAgentTip =>
      'Names another system than this computer runs.';

  @override
  String get fingerprintAutomationTip =>
      'Sites see a browser that a program is driving.';

  @override
  String get fingerprintGpuTip => 'Looks like a virtual machine.';

  @override
  String get fingerprintSuggested => 'Fits';

  @override
  String get fingerprintCurrent => 'In use';

  @override
  String get fingerprintOthers => 'Others';

  @override
  String get fingerprintTimeZoneAdminPrompt =>
      'Myntra needs an administrator password to change the time zone.';

  @override
  String get fingerprintTimeZoneAutomatic =>
      'Changed, but Windows sets the time zone by location and may change it back.';

  @override
  String fingerprintLanguageMessage(Object language) {
    return 'This sets the language and regional format of the whole computer to $language. Log out and back in for every app to use it.';
  }

  @override
  String get fingerprintChanged => 'Changed';

  @override
  String get fingerprintUnchanged => 'Nothing was changed';

  @override
  String get fingerprintChangeFailed => 'The system did not accept the change';

  @override
  String get fingerprintBrowserHandedOver =>
      'Pick it in the Windows settings that just opened';

  @override
  String get fingerprintPageTitle => 'Myntra browser check';

  @override
  String get fingerprintPageRunning => 'This takes a few seconds…';

  @override
  String get fingerprintPageDone =>
      'Done. You can close this page and go back to Myntra.';

  @override
  String get fingerprintPageFailed =>
      'The result did not reach Myntra. Start the check again there.';

  @override
  String get fingerprintMatched => 'Matched';

  @override
  String get fingerprintExitTip =>
      'The exit is not where this persona lives. Switch to another node.';

  @override
  String get fingerprintPickNode => 'Switch node';

  @override
  String get fingerprintPersonas => 'Pick a persona';

  @override
  String get fingerprintPersonaFollow => 'Follow the exit';

  @override
  String get fingerprintPersonaUsEast => 'East Coast Uncle Sam';

  @override
  String get fingerprintPersonaUsWest => 'Silicon Valley guy';

  @override
  String get fingerprintPersonaUsDesigner => 'LA designer';

  @override
  String get fingerprintPersonaTokyo => 'Tokyo sakura girl';

  @override
  String get fingerprintPersonaSeoul => 'Seoul college girl';

  @override
  String get fingerprintPersonaSingapore => 'Singapore banker';

  @override
  String get fingerprintPersonaBeijing => 'Old Beijing mic hauler';

  @override
  String get fingerprintSalesCountry => 'Sold in';

  @override
  String get fingerprintChineseModel => 'China model';

  @override
  String get fingerprintChineseModelTip =>
      'Made to be sold in mainland China. No site can read this, but every program installed here can.';

  @override
  String get fingerprintChineseBrowserTip => 'This is a Chinese browser.';

  @override
  String get fingerprintChinaTip => 'This points to China.';

  @override
  String get fingerprintOutdatedTip => 'This version is too old. Update it.';

  @override
  String get fingerprintAlteredTip =>
      'Not what a normal computer shows. An extension or a privacy setting may have changed it.';

  @override
  String get fingerprintBrowserLanguageTip =>
      '“Match everything” changes the system only. If the browser does not follow, change its language in its own settings.';

  @override
  String get fingerprintChineseLanguageTip =>
      'Chinese is in the language list, and “Match everything” leaves it there. Remove it in the system settings.';
}
