import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_es.dart';
import 'l10n_fr.dart';
import 'l10n_ja.dart';
import 'l10n_ko.dart';
import 'l10n_ru.dart';
import 'l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('ru'),
    Locale('zh'),
  ];

  /// No description provided for @rule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get rule;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @global.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get global;

  /// No description provided for @direct.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get direct;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get dashboard;

  /// No description provided for @proxies.
  ///
  /// In en, this message translates to:
  /// **'Proxies'**
  String get proxies;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profiles.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profiles;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tools;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @resources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resources;

  /// No description provided for @trafficUsage.
  ///
  /// In en, this message translates to:
  /// **'Traffic usage'**
  String get trafficUsage;

  /// No description provided for @networkSpeed.
  ///
  /// In en, this message translates to:
  /// **'Network speed'**
  String get networkSpeed;

  /// No description provided for @outboundMode.
  ///
  /// In en, this message translates to:
  /// **'Outbound mode'**
  String get outboundMode;

  /// No description provided for @serviceStatus.
  ///
  /// In en, this message translates to:
  /// **'Service status'**
  String get serviceStatus;

  /// No description provided for @serviceRestricted.
  ///
  /// In en, this message translates to:
  /// **'Access restricted'**
  String get serviceRestricted;

  /// No description provided for @serviceAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get serviceAvailable;

  /// No description provided for @serviceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get serviceUnavailable;

  /// No description provided for @serviceFailed.
  ///
  /// In en, this message translates to:
  /// **'Check failed'**
  String get serviceFailed;

  /// No description provided for @serviceDisallowedIsp.
  ///
  /// In en, this message translates to:
  /// **'Disallowed ISP'**
  String get serviceDisallowedIsp;

  /// No description provided for @serviceBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get serviceBlocked;

  /// No description provided for @serviceUnsupportedRegion.
  ///
  /// In en, this message translates to:
  /// **'Region not supported'**
  String get serviceUnsupportedRegion;

  /// No description provided for @serviceOriginalsOnly.
  ///
  /// In en, this message translates to:
  /// **'Originals only'**
  String get serviceOriginalsOnly;

  /// No description provided for @serviceComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get serviceComingSoon;

  /// No description provided for @servicePending.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get servicePending;

  /// No description provided for @serviceManage.
  ///
  /// In en, this message translates to:
  /// **'Manage services'**
  String get serviceManage;

  /// No description provided for @serviceCheckAll.
  ///
  /// In en, this message translates to:
  /// **'Check all'**
  String get serviceCheckAll;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @usedTraffic.
  ///
  /// In en, this message translates to:
  /// **'Used traffic'**
  String get usedTraffic;

  /// No description provided for @totalTraffic.
  ///
  /// In en, this message translates to:
  /// **'Total traffic'**
  String get totalTraffic;

  /// No description provided for @expireTime.
  ///
  /// In en, this message translates to:
  /// **'Expiration time'**
  String get expireTime;

  /// No description provided for @nullProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'Add a profile to get started'**
  String get nullProfileDesc;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @defaultText.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultText;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @en.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get en;

  /// No description provided for @es.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get es;

  /// No description provided for @fr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get fr;

  /// No description provided for @ja.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get ja;

  /// No description provided for @ko.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get ko;

  /// No description provided for @ru.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get ru;

  /// No description provided for @zhCN.
  ///
  /// In en, this message translates to:
  /// **'Simplified Chinese'**
  String get zhCN;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @extend.
  ///
  /// In en, this message translates to:
  /// **'Extend'**
  String get extend;

  /// No description provided for @runtimeConfig.
  ///
  /// In en, this message translates to:
  /// **'Runtime config'**
  String get runtimeConfig;

  /// No description provided for @allowLan.
  ///
  /// In en, this message translates to:
  /// **'Allow LAN'**
  String get allowLan;

  /// No description provided for @tun.
  ///
  /// In en, this message translates to:
  /// **'TUN'**
  String get tun;

  /// No description provided for @tunDesc.
  ///
  /// In en, this message translates to:
  /// **'TUN works only in administrator mode.'**
  String get tunDesc;

  /// No description provided for @minimizeOnExit.
  ///
  /// In en, this message translates to:
  /// **'Minimize on exit'**
  String get minimizeOnExit;

  /// No description provided for @autoLaunch.
  ///
  /// In en, this message translates to:
  /// **'Auto launch'**
  String get autoLaunch;

  /// No description provided for @silentLaunch.
  ///
  /// In en, this message translates to:
  /// **'Silent launch'**
  String get silentLaunch;

  /// No description provided for @autoRun.
  ///
  /// In en, this message translates to:
  /// **'Auto run'**
  String get autoRun;

  /// No description provided for @autoRunDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto run starts the proxy when the app opens.'**
  String get autoRunDesc;

  /// No description provided for @logcat.
  ///
  /// In en, this message translates to:
  /// **'Logcat'**
  String get logcat;

  /// No description provided for @logcatDesc.
  ///
  /// In en, this message translates to:
  /// **'Turning off Logcat hides the logs entry.'**
  String get logcatDesc;

  /// No description provided for @updateChannel.
  ///
  /// In en, this message translates to:
  /// **'Update channel'**
  String get updateChannel;

  /// No description provided for @updateChannelStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get updateChannelStable;

  /// No description provided for @updateChannelPre.
  ///
  /// In en, this message translates to:
  /// **'Prerelease'**
  String get updateChannelPre;

  /// No description provided for @checkCertificate.
  ///
  /// In en, this message translates to:
  /// **'Verify TLS certificates'**
  String get checkCertificate;

  /// No description provided for @checkCertificateDesc.
  ///
  /// In en, this message translates to:
  /// **'With TLS verification off, subscriptions and backups are open to man-in-the-middle attacks.'**
  String get checkCertificateDesc;

  /// No description provided for @accessControl.
  ///
  /// In en, this message translates to:
  /// **'Access control'**
  String get accessControl;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// No description provided for @qrcode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrcode;

  /// No description provided for @qrcodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code to obtain a profile'**
  String get qrcodeDesc;

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @profileNameNullValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the profile name'**
  String get profileNameNullValidationDesc;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @profileUrlNullValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the profile URL'**
  String get profileUrlNullValidationDesc;

  /// No description provided for @profileUrlInvalidValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid profile URL'**
  String get profileUrlInvalidValidationDesc;

  /// No description provided for @autoUpdate.
  ///
  /// In en, this message translates to:
  /// **'Auto update'**
  String get autoUpdate;

  /// No description provided for @autoUpdateInterval.
  ///
  /// In en, this message translates to:
  /// **'Auto-update interval'**
  String get autoUpdateInterval;

  /// No description provided for @profileAutoUpdateIntervalNullValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the auto-update interval'**
  String get profileAutoUpdateIntervalNullValidationDesc;

  /// No description provided for @profileAutoUpdateIntervalInvalidValidationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid interval'**
  String get profileAutoUpdateIntervalInvalidValidationDesc;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme mode'**
  String get themeMode;

  /// No description provided for @themeColor.
  ///
  /// In en, this message translates to:
  /// **'Theme color'**
  String get themeColor;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @importFromLink.
  ///
  /// In en, this message translates to:
  /// **'Import from link'**
  String get importFromLink;

  /// No description provided for @sendFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Send from phone'**
  String get sendFromPhone;

  /// No description provided for @sendFromPhoneTip.
  ///
  /// In en, this message translates to:
  /// **'Scan the code with your phone\'s camera and paste the link on the page that opens. Both devices need to be on the same network.'**
  String get sendFromPhoneTip;

  /// No description provided for @sendFromPhoneNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'This device is not connected to a local network'**
  String get sendFromPhoneNoNetwork;

  /// No description provided for @sendFromPhonePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Receiving a link from your phone needs the Nearby devices permission, which lets Myntra reach the local network. Turn it on in the app\'s settings.'**
  String get sendFromPhonePermissionDenied;

  /// No description provided for @sendFromPhonePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a link to Myntra'**
  String get sendFromPhonePageTitle;

  /// No description provided for @sendFromPhonePageHint.
  ///
  /// In en, this message translates to:
  /// **'Subscription link or proxy share link'**
  String get sendFromPhonePageHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @sendFromPhonePageSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. Confirm the import on the other device.'**
  String get sendFromPhonePageSent;

  /// No description provided for @sendFromPhoneConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import the link from your phone?'**
  String get sendFromPhoneConfirmTitle;

  /// No description provided for @shareQrcodeTip.
  ///
  /// In en, this message translates to:
  /// **'Scan with Myntra on another device to import this profile.'**
  String get shareQrcodeTip;

  /// No description provided for @qrcodeTooLongTip.
  ///
  /// In en, this message translates to:
  /// **'This link is too long for a QR code. Use Copy link instead.'**
  String get qrcodeTooLongTip;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @createProfileFromUrlTip.
  ///
  /// In en, this message translates to:
  /// **'Do you want to create a profile from {url}?'**
  String createProfileFromUrlTip(Object url);

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @pleaseUploadValidQrcode.
  ///
  /// In en, this message translates to:
  /// **'Please upload a valid QR code'**
  String get pleaseUploadValidQrcode;

  /// No description provided for @blacklistMode.
  ///
  /// In en, this message translates to:
  /// **'Blacklist mode'**
  String get blacklistMode;

  /// No description provided for @whitelistMode.
  ///
  /// In en, this message translates to:
  /// **'Whitelist mode'**
  String get whitelistMode;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @cancelSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get cancelSelectAll;

  /// No description provided for @appAccessControl.
  ///
  /// In en, this message translates to:
  /// **'App access control'**
  String get appAccessControl;

  /// No description provided for @accessControlAllowDesc.
  ///
  /// In en, this message translates to:
  /// **'Only selected apps go through the VPN'**
  String get accessControlAllowDesc;

  /// No description provided for @accessControlNotAllowDesc.
  ///
  /// In en, this message translates to:
  /// **'Selected apps are excluded from the VPN'**
  String get accessControlNotAllowDesc;

  /// No description provided for @accessControlDisabledDesc.
  ///
  /// In en, this message translates to:
  /// **'App access control is disabled'**
  String get accessControlDisabledDesc;

  /// No description provided for @accessControlSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} selected}}'**
  String accessControlSelectedCount(num count);

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @logLevel.
  ///
  /// In en, this message translates to:
  /// **'Log level'**
  String get logLevel;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @systemProxy.
  ///
  /// In en, this message translates to:
  /// **'System proxy'**
  String get systemProxy;

  /// No description provided for @safeMode.
  ///
  /// In en, this message translates to:
  /// **'Safe mode'**
  String get safeMode;

  /// No description provided for @safeModeAppTitle.
  ///
  /// In en, this message translates to:
  /// **'{appName} (Safe mode)'**
  String safeModeAppTitle(Object appName);

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @core.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get core;

  /// No description provided for @tabAnimation.
  ///
  /// In en, this message translates to:
  /// **'Tab animation'**
  String get tabAnimation;

  /// No description provided for @desc.
  ///
  /// In en, this message translates to:
  /// **'A multi-platform proxy client based on ClashMeta, simple and easy to use, open-source and ad-free.'**
  String get desc;

  /// No description provided for @startVpn.
  ///
  /// In en, this message translates to:
  /// **'Starting VPN…'**
  String get startVpn;

  /// No description provided for @stopVpn.
  ///
  /// In en, this message translates to:
  /// **'Stopping VPN…'**
  String get stopVpn;

  /// No description provided for @localNetworkDeniedTip.
  ///
  /// In en, this message translates to:
  /// **'Local network permission denied: using the gvisor stack, LAN is unreachable.'**
  String get localNetworkDeniedTip;

  /// No description provided for @compatible.
  ///
  /// In en, this message translates to:
  /// **'Compatibility mode'**
  String get compatible;

  /// No description provided for @notSelectedTip.
  ///
  /// In en, this message translates to:
  /// **'The current proxy group cannot be selected'**
  String get notSelectedTip;

  /// No description provided for @changeProxyFailedTip.
  ///
  /// In en, this message translates to:
  /// **'Failed to switch proxy; the previous selection has been restored'**
  String get changeProxyFailedTip;

  /// No description provided for @databaseWriteFailedTip.
  ///
  /// In en, this message translates to:
  /// **'Failed to save the change; it has been rolled back'**
  String get databaseWriteFailedTip;

  /// No description provided for @tip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tip;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup successful'**
  String get backupSuccess;

  /// No description provided for @noInfo.
  ///
  /// In en, this message translates to:
  /// **'No info'**
  String get noInfo;

  /// No description provided for @pleaseBindWebDAV.
  ///
  /// In en, this message translates to:
  /// **'Please bind WebDAV'**
  String get pleaseBindWebDAV;

  /// No description provided for @bind.
  ///
  /// In en, this message translates to:
  /// **'Bind'**
  String get bind;

  /// No description provided for @connectivity.
  ///
  /// In en, this message translates to:
  /// **'Connectivity: '**
  String get connectivity;

  /// No description provided for @webDAVConfiguration.
  ///
  /// In en, this message translates to:
  /// **'WebDAV configuration'**
  String get webDAVConfiguration;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @addressTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid WebDAV address'**
  String get addressTip;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @authentication.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get authentication;

  /// No description provided for @authenticationSystemProxyDesc.
  ///
  /// In en, this message translates to:
  /// **'The system proxy is not applied while authentication is on.'**
  String get authenticationSystemProxyDesc;

  /// No description provided for @checkUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdate;

  /// No description provided for @discoverNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New version found'**
  String get discoverNewVersion;

  /// No description provided for @checkUpdateError.
  ///
  /// In en, this message translates to:
  /// **'The app is already up to date'**
  String get checkUpdateError;

  /// No description provided for @goDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get goDownload;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get country;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @allowBypass.
  ///
  /// In en, this message translates to:
  /// **'Allow apps to bypass VPN'**
  String get allowBypass;

  /// No description provided for @externalController.
  ///
  /// In en, this message translates to:
  /// **'External controller'**
  String get externalController;

  /// No description provided for @externalControllerDesc.
  ///
  /// In en, this message translates to:
  /// **'The external controller listens on port 9090.'**
  String get externalControllerDesc;

  /// No description provided for @externalControllerSecret.
  ///
  /// In en, this message translates to:
  /// **'External controller secret'**
  String get externalControllerSecret;

  /// No description provided for @ipv6Desc.
  ///
  /// In en, this message translates to:
  /// **'IPv6 traffic is received only while IPv6 is on.'**
  String get ipv6Desc;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @startupAndBackground.
  ///
  /// In en, this message translates to:
  /// **'Startup and background'**
  String get startupAndBackground;

  /// No description provided for @logsAndDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Logs and diagnostics'**
  String get logsAndDiagnostics;

  /// No description provided for @userAgent.
  ///
  /// In en, this message translates to:
  /// **'User-Agent'**
  String get userAgent;

  /// No description provided for @unifiedDelay.
  ///
  /// In en, this message translates to:
  /// **'Unified delay'**
  String get unifiedDelay;

  /// No description provided for @tcpConcurrent.
  ///
  /// In en, this message translates to:
  /// **'TCP concurrent'**
  String get tcpConcurrent;

  /// No description provided for @geodataLoader.
  ///
  /// In en, this message translates to:
  /// **'Geo low-memory mode'**
  String get geodataLoader;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @recentRequests.
  ///
  /// In en, this message translates to:
  /// **'Recent requests'**
  String get recentRequests;

  /// No description provided for @alwaysFindProcess.
  ///
  /// In en, this message translates to:
  /// **'Always find process'**
  String get alwaysFindProcess;

  /// No description provided for @init.
  ///
  /// In en, this message translates to:
  /// **'Init'**
  String get init;

  /// No description provided for @infiniteTime.
  ///
  /// In en, this message translates to:
  /// **'Never expires'**
  String get infiniteTime;

  /// No description provided for @connections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get connections;

  /// No description provided for @liveConnections.
  ///
  /// In en, this message translates to:
  /// **'Live connections'**
  String get liveConnections;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @closeActiveConnections.
  ///
  /// In en, this message translates to:
  /// **'Close all active connections'**
  String get closeActiveConnections;

  /// No description provided for @closeActiveConnectionsTip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active connection will close.} other{{count} active connections will close.}} Apps using them reconnect on their own, though downloads and calls in progress may drop.'**
  String closeActiveConnectionsTip(int count);

  /// No description provided for @connectionsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get connectionsAll;

  /// No description provided for @connectionsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get connectionsActive;

  /// No description provided for @connectionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get connectionsFailed;

  /// No description provided for @connectionsDecrypted.
  ///
  /// In en, this message translates to:
  /// **'Decrypted'**
  String get connectionsDecrypted;

  /// No description provided for @connectionRuleGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global mode'**
  String get connectionRuleGlobal;

  /// No description provided for @connectionRuleNone.
  ///
  /// In en, this message translates to:
  /// **'No rule'**
  String get connectionRuleNone;

  /// No description provided for @failureRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get failureRefused;

  /// No description provided for @failureUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Unreachable'**
  String get failureUnreachable;

  /// No description provided for @failureDns.
  ///
  /// In en, this message translates to:
  /// **'DNS failed'**
  String get failureDns;

  /// No description provided for @dnsNoSuchDomain.
  ///
  /// In en, this message translates to:
  /// **'No such domain'**
  String get dnsNoSuchDomain;

  /// No description provided for @dnsServerFailure.
  ///
  /// In en, this message translates to:
  /// **'The upstream failed'**
  String get dnsServerFailure;

  /// No description provided for @dnsRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused by the upstream'**
  String get dnsRefused;

  /// No description provided for @dnsTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Query timed out'**
  String get dnsTimedOut;

  /// No description provided for @dnsBlockedByRule.
  ///
  /// In en, this message translates to:
  /// **'Blocked by a rule'**
  String get dnsBlockedByRule;

  /// No description provided for @failureHandshake.
  ///
  /// In en, this message translates to:
  /// **'Handshake failed'**
  String get failureHandshake;

  /// No description provided for @failureOther.
  ///
  /// In en, this message translates to:
  /// **'Other error'**
  String get failureOther;

  /// No description provided for @connectionClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get connectionClosed;

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @connectionInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get connectionInfo;

  /// No description provided for @decryption.
  ///
  /// In en, this message translates to:
  /// **'Decryption'**
  String get decryption;

  /// No description provided for @connectionRuleIndex.
  ///
  /// In en, this message translates to:
  /// **'#{number}'**
  String connectionRuleIndex(Object number);

  /// No description provided for @handshake.
  ///
  /// In en, this message translates to:
  /// **'Handshake'**
  String get handshake;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @mitmCertificateRefused.
  ///
  /// In en, this message translates to:
  /// **'Certificate refused'**
  String get mitmCertificateRefused;

  /// No description provided for @connectionEndLocal.
  ///
  /// In en, this message translates to:
  /// **'Closed locally'**
  String get connectionEndLocal;

  /// No description provided for @connectionEndRemote.
  ///
  /// In en, this message translates to:
  /// **'Closed by the remote'**
  String get connectionEndRemote;

  /// No description provided for @connectionEndFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get connectionEndFinished;

  /// No description provided for @connectionEndReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get connectionEndReset;

  /// No description provided for @connectionEndCore.
  ///
  /// In en, this message translates to:
  /// **'Closed by the Core'**
  String get connectionEndCore;

  /// No description provided for @fakeIpMapping.
  ///
  /// In en, this message translates to:
  /// **'fake-ip mapping'**
  String get fakeIpMapping;

  /// No description provided for @dnsFromHosts.
  ///
  /// In en, this message translates to:
  /// **'From hosts'**
  String get dnsFromHosts;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @addCondition.
  ///
  /// In en, this message translates to:
  /// **'Add condition'**
  String get addCondition;

  /// No description provided for @conditionField.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get conditionField;

  /// No description provided for @conditionContains.
  ///
  /// In en, this message translates to:
  /// **'Contains'**
  String get conditionContains;

  /// No description provided for @conditionEquals.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get conditionEquals;

  /// No description provided for @conditionTip.
  ///
  /// In en, this message translates to:
  /// **'Conditions on one field match any of them, on different fields all. Search takes the same form, as in host:github.com -app:chrome.'**
  String get conditionTip;

  /// No description provided for @conditionNotContains.
  ///
  /// In en, this message translates to:
  /// **'Excludes'**
  String get conditionNotContains;

  /// No description provided for @conditionNotEquals.
  ///
  /// In en, this message translates to:
  /// **'Not equal'**
  String get conditionNotEquals;

  /// No description provided for @editCondition.
  ///
  /// In en, this message translates to:
  /// **'Edit condition'**
  String get editCondition;

  /// No description provided for @conditionValuesIn.
  ///
  /// In en, this message translates to:
  /// **'{field} in the list'**
  String conditionValuesIn(String field);

  /// No description provided for @conditionShows.
  ///
  /// In en, this message translates to:
  /// **'Connections shown: {count}'**
  String conditionShows(String count);

  /// No description provided for @conditionRows.
  ///
  /// In en, this message translates to:
  /// **'Any in a row, every row'**
  String get conditionRows;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @conditionOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get conditionOr;

  /// No description provided for @selectConnection.
  ///
  /// In en, this message translates to:
  /// **'Select a connection'**
  String get selectConnection;

  /// No description provided for @selectConnectionHint.
  ///
  /// In en, this message translates to:
  /// **'Its timeline, HTTP requests and connection details appear here'**
  String get selectConnectionHint;

  /// No description provided for @selectDnsQuery.
  ///
  /// In en, this message translates to:
  /// **'Select a query'**
  String get selectDnsQuery;

  /// No description provided for @selectDnsQueryHint.
  ///
  /// In en, this message translates to:
  /// **'Its answers, upstream and related connections appear here'**
  String get selectDnsQueryHint;

  /// No description provided for @relatedConnections.
  ///
  /// In en, this message translates to:
  /// **'Related connections'**
  String get relatedConnections;

  /// No description provided for @upstream.
  ///
  /// In en, this message translates to:
  /// **'Upstream'**
  String get upstream;

  /// No description provided for @dnsQueryFields.
  ///
  /// In en, this message translates to:
  /// **'Query'**
  String get dnsQueryFields;

  /// No description provided for @dnsQueryAskedBy.
  ///
  /// In en, this message translates to:
  /// **'Asked by {initiator}'**
  String dnsQueryAskedBy(String initiator);

  /// No description provided for @dnsConditionTip.
  ///
  /// In en, this message translates to:
  /// **'Conditions on one field match any of them, on different fields all.'**
  String get dnsConditionTip;

  /// No description provided for @dnsConditionValuesIn.
  ///
  /// In en, this message translates to:
  /// **'{field} in the list'**
  String dnsConditionValuesIn(String field);

  /// No description provided for @dnsConditionShows.
  ///
  /// In en, this message translates to:
  /// **'Queries shown: {count}'**
  String dnsConditionShows(String count);

  /// No description provided for @connectionPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get connectionPath;

  /// No description provided for @processPath.
  ///
  /// In en, this message translates to:
  /// **'Process path'**
  String get processPath;

  /// No description provided for @proxyNode.
  ///
  /// In en, this message translates to:
  /// **'Node'**
  String get proxyNode;

  /// No description provided for @closingTime.
  ///
  /// In en, this message translates to:
  /// **'Closed at'**
  String get closingTime;

  /// No description provided for @processUid.
  ///
  /// In en, this message translates to:
  /// **'UID {uid}'**
  String processUid(int uid);

  /// No description provided for @onlyThisApp.
  ///
  /// In en, this message translates to:
  /// **'Only this app'**
  String get onlyThisApp;

  /// No description provided for @onlyThisDomain.
  ///
  /// In en, this message translates to:
  /// **'Only this domain'**
  String get onlyThisDomain;

  /// No description provided for @hideThisHost.
  ///
  /// In en, this message translates to:
  /// **'Hide this host'**
  String get hideThisHost;

  /// No description provided for @copySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy summary'**
  String get copySummary;

  /// No description provided for @copyDomain.
  ///
  /// In en, this message translates to:
  /// **'Copy domain'**
  String get copyDomain;

  /// No description provided for @copyAnswers.
  ///
  /// In en, this message translates to:
  /// **'Copy answers'**
  String get copyAnswers;

  /// No description provided for @viewHttp.
  ///
  /// In en, this message translates to:
  /// **'View HTTP'**
  String get viewHttp;

  /// No description provided for @inbound.
  ///
  /// In en, this message translates to:
  /// **'Inbound'**
  String get inbound;

  /// No description provided for @intranetIP.
  ///
  /// In en, this message translates to:
  /// **'Intranet IP'**
  String get intranetIP;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @clipboardWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy to the clipboard. The selection may be too large'**
  String get clipboardWriteFailed;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @testUrl.
  ///
  /// In en, this message translates to:
  /// **'Test URL'**
  String get testUrl;

  /// No description provided for @delayTestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Delay test timeout'**
  String get delayTestTimeout;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @exclude.
  ///
  /// In en, this message translates to:
  /// **'Hide from recent tasks'**
  String get exclude;

  /// No description provided for @compact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get compact;

  /// No description provided for @tab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get tab;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @delay.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get delay;

  /// No description provided for @style.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get style;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @columns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get columns;

  /// No description provided for @proxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Proxy group'**
  String get proxyGroup;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @externalLink.
  ///
  /// In en, this message translates to:
  /// **'External link'**
  String get externalLink;

  /// No description provided for @autoCloseConnections.
  ///
  /// In en, this message translates to:
  /// **'Auto close connections'**
  String get autoCloseConnections;

  /// No description provided for @onlyStatisticsProxy.
  ///
  /// In en, this message translates to:
  /// **'Only count proxy traffic'**
  String get onlyStatisticsProxy;

  /// No description provided for @showNotificationStopAction.
  ///
  /// In en, this message translates to:
  /// **'Stop button in notification'**
  String get showNotificationStopAction;

  /// No description provided for @pureBlackMode.
  ///
  /// In en, this message translates to:
  /// **'Pure black mode'**
  String get pureBlackMode;

  /// No description provided for @sidebar.
  ///
  /// In en, this message translates to:
  /// **'Sidebar'**
  String get sidebar;

  /// No description provided for @backgroundBlur.
  ///
  /// In en, this message translates to:
  /// **'Background blur'**
  String get backgroundBlur;

  /// No description provided for @liquidGlass.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass'**
  String get liquidGlass;

  /// No description provided for @keepAliveIntervalDesc.
  ///
  /// In en, this message translates to:
  /// **'TCP keep-alive interval'**
  String get keepAliveIntervalDesc;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **' entries'**
  String get entries;

  /// No description provided for @local.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get local;

  /// No description provided for @remote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remote;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get action;

  /// No description provided for @intelligentSelected.
  ///
  /// In en, this message translates to:
  /// **'Smart selection'**
  String get intelligentSelected;

  /// No description provided for @clipboardImport.
  ///
  /// In en, this message translates to:
  /// **'Import from clipboard'**
  String get clipboardImport;

  /// No description provided for @clipboardNoPackageNames.
  ///
  /// In en, this message translates to:
  /// **'No package names found in the clipboard'**
  String get clipboardNoPackageNames;

  /// No description provided for @clipboardExport.
  ///
  /// In en, this message translates to:
  /// **'Export to clipboard'**
  String get clipboardExport;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @tight.
  ///
  /// In en, this message translates to:
  /// **'Tight'**
  String get tight;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @ultra.
  ///
  /// In en, this message translates to:
  /// **'Ultra'**
  String get ultra;

  /// No description provided for @loose.
  ///
  /// In en, this message translates to:
  /// **'Loose'**
  String get loose;

  /// No description provided for @profilesSort.
  ///
  /// In en, this message translates to:
  /// **'Sort profiles'**
  String get profilesSort;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @runTime.
  ///
  /// In en, this message translates to:
  /// **'Run time'**
  String get runTime;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @key.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get key;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @loopback.
  ///
  /// In en, this message translates to:
  /// **'UWP loopback exemption'**
  String get loopback;

  /// No description provided for @providers.
  ///
  /// In en, this message translates to:
  /// **'External resources'**
  String get providers;

  /// No description provided for @proxyProviders.
  ///
  /// In en, this message translates to:
  /// **'Proxy providers'**
  String get proxyProviders;

  /// No description provided for @ruleProviders.
  ///
  /// In en, this message translates to:
  /// **'Rule providers'**
  String get ruleProviders;

  /// No description provided for @providerUrlTip.
  ///
  /// In en, this message translates to:
  /// **'Only remote providers are supported'**
  String get providerUrlTip;

  /// No description provided for @ruleSetEmptyTip.
  ///
  /// In en, this message translates to:
  /// **'The rule set has no usable entries'**
  String get ruleSetEmptyTip;

  /// No description provided for @ruleSetMixedTip.
  ///
  /// In en, this message translates to:
  /// **'The rule set mixes domains and IP ranges, so its type cannot be told'**
  String get ruleSetMixedTip;

  /// No description provided for @ruleSetInvalidTip.
  ///
  /// In en, this message translates to:
  /// **'This mrs file cannot be read'**
  String get ruleSetInvalidTip;

  /// No description provided for @subscriptionInfo.
  ///
  /// In en, this message translates to:
  /// **'Subscription info'**
  String get subscriptionInfo;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @ntpInterval.
  ///
  /// In en, this message translates to:
  /// **'Sync interval (minutes)'**
  String get ntpInterval;

  /// No description provided for @dialerProxy.
  ///
  /// In en, this message translates to:
  /// **'Dialer proxy'**
  String get dialerProxy;

  /// No description provided for @writeToSystem.
  ///
  /// In en, this message translates to:
  /// **'Write to system'**
  String get writeToSystem;

  /// No description provided for @writeToSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'Write to system has no effect on Android.'**
  String get writeToSystemDesc;

  /// No description provided for @sniffer.
  ///
  /// In en, this message translates to:
  /// **'Sniffer'**
  String get sniffer;

  /// No description provided for @overrideDestination.
  ///
  /// In en, this message translates to:
  /// **'Override destination'**
  String get overrideDestination;

  /// No description provided for @forceDnsMapping.
  ///
  /// In en, this message translates to:
  /// **'Force DNS mapping'**
  String get forceDnsMapping;

  /// No description provided for @parsePureIp.
  ///
  /// In en, this message translates to:
  /// **'Parse pure IP'**
  String get parsePureIp;

  /// No description provided for @forceDomain.
  ///
  /// In en, this message translates to:
  /// **'Force domains'**
  String get forceDomain;

  /// No description provided for @forceDomainDesc.
  ///
  /// In en, this message translates to:
  /// **'Force domains are sniffed too; other connections that already have a domain are left alone.'**
  String get forceDomainDesc;

  /// No description provided for @skipDomain.
  ///
  /// In en, this message translates to:
  /// **'Skip domains'**
  String get skipDomain;

  /// No description provided for @skipSrcAddress.
  ///
  /// In en, this message translates to:
  /// **'Skip source addresses'**
  String get skipSrcAddress;

  /// No description provided for @skipDstAddress.
  ///
  /// In en, this message translates to:
  /// **'Skip destination addresses'**
  String get skipDstAddress;

  /// No description provided for @sniffProtocols.
  ///
  /// In en, this message translates to:
  /// **'Protocols'**
  String get sniffProtocols;

  /// No description provided for @ports.
  ///
  /// In en, this message translates to:
  /// **'Ports'**
  String get ports;

  /// No description provided for @overrideEntries.
  ///
  /// In en, this message translates to:
  /// **'Override entries'**
  String get overrideEntries;

  /// No description provided for @addOverrideEntry.
  ///
  /// In en, this message translates to:
  /// **'Add override entry'**
  String get addOverrideEntry;

  /// No description provided for @dnsOverrideDesc.
  ///
  /// In en, this message translates to:
  /// **'Added entries replace the DNS of URL and file profiles.'**
  String get dnsOverrideDesc;

  /// No description provided for @settingEntries.
  ///
  /// In en, this message translates to:
  /// **'settings'**
  String get settingEntries;

  /// No description provided for @addSettingEntry.
  ///
  /// In en, this message translates to:
  /// **'Add setting'**
  String get addSettingEntry;

  /// No description provided for @profileSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Applies to this profile only; anything not added uses its default.'**
  String get profileSettingsDesc;

  /// No description provided for @healthCheck.
  ///
  /// In en, this message translates to:
  /// **'Health check'**
  String get healthCheck;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard the changes?'**
  String get discardChanges;

  /// No description provided for @quickEdit.
  ///
  /// In en, this message translates to:
  /// **'Quick edit'**
  String get quickEdit;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @statusDesc.
  ///
  /// In en, this message translates to:
  /// **'With DNS off, the system DNS is used.'**
  String get statusDesc;

  /// No description provided for @respectRules.
  ///
  /// In en, this message translates to:
  /// **'Respect rules'**
  String get respectRules;

  /// No description provided for @respectRulesDesc.
  ///
  /// In en, this message translates to:
  /// **'Respect rules needs a Proxy Server Nameserver.'**
  String get respectRulesDesc;

  /// No description provided for @dnsMode.
  ///
  /// In en, this message translates to:
  /// **'DNS mode'**
  String get dnsMode;

  /// No description provided for @fakeipRange.
  ///
  /// In en, this message translates to:
  /// **'Fake-IP range'**
  String get fakeipRange;

  /// No description provided for @fakeipFilter.
  ///
  /// In en, this message translates to:
  /// **'Fake-IP filter'**
  String get fakeipFilter;

  /// No description provided for @useHosts.
  ///
  /// In en, this message translates to:
  /// **'Use hosts'**
  String get useHosts;

  /// No description provided for @useSystemHosts.
  ///
  /// In en, this message translates to:
  /// **'Use system hosts'**
  String get useSystemHosts;

  /// No description provided for @fallbackFilter.
  ///
  /// In en, this message translates to:
  /// **'Fallback filter'**
  String get fallbackFilter;

  /// No description provided for @domain.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get domain;

  /// No description provided for @listenRoutingMark.
  ///
  /// In en, this message translates to:
  /// **'Listen routing mark'**
  String get listenRoutingMark;

  /// No description provided for @listenRoutingMarkDesc.
  ///
  /// In en, this message translates to:
  /// **'Listen routing mark works only on Linux.'**
  String get listenRoutingMarkDesc;

  /// No description provided for @ipv6Timeout.
  ///
  /// In en, this message translates to:
  /// **'IPv6 timeout (ms)'**
  String get ipv6Timeout;

  /// No description provided for @cacheAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Cache algorithm'**
  String get cacheAlgorithm;

  /// No description provided for @cacheMaxSize.
  ///
  /// In en, this message translates to:
  /// **'Cache size'**
  String get cacheMaxSize;

  /// No description provided for @fakeipRange6.
  ///
  /// In en, this message translates to:
  /// **'Fake-IP range (IPv6)'**
  String get fakeipRange6;

  /// No description provided for @fakeipFilterMode.
  ///
  /// In en, this message translates to:
  /// **'Fake-IP filter mode'**
  String get fakeipFilterMode;

  /// No description provided for @fakeipTtl.
  ///
  /// In en, this message translates to:
  /// **'Fake-IP TTL'**
  String get fakeipTtl;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @actionView.
  ///
  /// In en, this message translates to:
  /// **'Show/Hide'**
  String get actionView;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start/Stop'**
  String get actionStart;

  /// No description provided for @actionMode.
  ///
  /// In en, this message translates to:
  /// **'Switch mode'**
  String get actionMode;

  /// No description provided for @actionProxy.
  ///
  /// In en, this message translates to:
  /// **'System proxy'**
  String get actionProxy;

  /// No description provided for @actionTun.
  ///
  /// In en, this message translates to:
  /// **'TUN'**
  String get actionTun;

  /// No description provided for @actionRuleMode.
  ///
  /// In en, this message translates to:
  /// **'Rule mode'**
  String get actionRuleMode;

  /// No description provided for @actionGlobalMode.
  ///
  /// In en, this message translates to:
  /// **'Global mode'**
  String get actionGlobalMode;

  /// No description provided for @actionDirectMode.
  ///
  /// In en, this message translates to:
  /// **'Direct mode'**
  String get actionDirectMode;

  /// No description provided for @actionDelayTest.
  ///
  /// In en, this message translates to:
  /// **'Test all delays'**
  String get actionDelayTest;

  /// No description provided for @actionUpdateProfiles.
  ///
  /// In en, this message translates to:
  /// **'Update profiles'**
  String get actionUpdateProfiles;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimer;

  /// No description provided for @disclaimerDesc.
  ///
  /// In en, this message translates to:
  /// **'Before using Myntra (\"the Software\"), please read this statement carefully and make sure you understand it. Tapping \"Agree\" means you have read and understood what follows. If you do not want to continue, tap \"Exit\".'**
  String get disclaimerDesc;

  /// No description provided for @disclaimerSoftwareTitle.
  ///
  /// In en, this message translates to:
  /// **'Nature of the software'**
  String get disclaimerSoftwareTitle;

  /// No description provided for @disclaimerSoftwareContent.
  ///
  /// In en, this message translates to:
  /// **'The Software is an open-source network proxy client built on the Clash.Meta (mihomo) core. It only provides local tooling such as configuration management, rule-based routing, and traffic forwarding.'**
  String get disclaimerSoftwareContent;

  /// No description provided for @disclaimerNoServiceStatement.
  ///
  /// In en, this message translates to:
  /// **'The Software itself does not provide any proxy server, node, subscription, or network access service, and has no partnership, agency, or guarantee relationship with any provider of such services.'**
  String get disclaimerNoServiceStatement;

  /// No description provided for @disclaimerUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'About use'**
  String get disclaimerUsageTitle;

  /// No description provided for @disclaimerUsageContent.
  ///
  /// In en, this message translates to:
  /// **'Any commercial activity anyone carries out with the Software, including paid distribution, bundled sales, or use as part of a commercial service, is unrelated to the Software\'s developers, who do not endorse, support, or guarantee it.\n\nYou are responsible for complying with the laws where you live, and you bear the consequences of any unlawful use of the Software.'**
  String get disclaimerUsageContent;

  /// No description provided for @disclaimerResponsibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your responsibility'**
  String get disclaimerResponsibilityTitle;

  /// No description provided for @disclaimerResponsibilityContent.
  ///
  /// In en, this message translates to:
  /// **'You are responsible for making sure that using the Software is lawful where you live, and you alone bear the legal responsibility for everything you do with it and its consequences.\n\nThe subscriptions, nodes, and configurations you import are your own choice. Whether their source is lawful, their content is safe, and their service is reliable is a matter between you and their providers.'**
  String get disclaimerResponsibilityContent;

  /// No description provided for @disclaimerThirdPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Third-party content'**
  String get disclaimerThirdPartyTitle;

  /// No description provided for @disclaimerThirdPartyContent.
  ///
  /// In en, this message translates to:
  /// **'Subscription links, configuration files, rule sets, scripts, external resources, and external links are all provided by third parties. The developers cannot and do not review or guarantee their legality, accuracy, security, or availability.\n\nAny data leak, financial loss, account ban, or other loss caused by third-party content is to be settled between you and the third party; the developers bear no responsibility for it.'**
  String get disclaimerThirdPartyContent;

  /// No description provided for @disclaimerWarrantyTitle.
  ///
  /// In en, this message translates to:
  /// **'No warranty'**
  String get disclaimerWarrantyTitle;

  /// No description provided for @disclaimerWarrantyContent.
  ///
  /// In en, this message translates to:
  /// **'The Software is provided \"as is\" and \"as available\", without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, non-infringement, uninterrupted availability, freedom from errors, or freedom from security vulnerabilities.\n\nThe developers do not guarantee that the Software will meet your needs or that it will run without interruption or error.'**
  String get disclaimerWarrantyContent;

  /// No description provided for @disclaimerLiabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Limitation of liability'**
  String get disclaimerLiabilityTitle;

  /// No description provided for @disclaimerLiabilityContent.
  ///
  /// In en, this message translates to:
  /// **'To the maximum extent permitted by applicable law, neither the developers nor any contributor shall be liable for any direct, indirect, incidental, special, punitive, or consequential damages arising from the use of or inability to use the Software, including but not limited to data loss, device damage, network failures, business interruption, lost profits, or any resulting legal dispute, even if advised of the possibility of such damages.'**
  String get disclaimerLiabilityContent;

  /// No description provided for @disclaimerPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Data collection and privacy'**
  String get disclaimerPrivacyTitle;

  /// No description provided for @disclaimerPrivacyContent.
  ///
  /// In en, this message translates to:
  /// **'The Software does not collect or upload your subscription URLs, node details, configuration content, visited websites, connection records, traffic content, or logs. This data stays on your device and the developers have no access to it.\n\nThe Software only reaches the network when you use a feature that needs it, such as fetching the subscription URL you provided when updating a profile, or contacting GitHub when checking for updates.\n\nThe Software includes no analytics or crash reporting service on any platform.'**
  String get disclaimerPrivacyContent;

  /// No description provided for @disclaimerLicenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source license'**
  String get disclaimerLicenseTitle;

  /// No description provided for @disclaimerLicenseContent.
  ///
  /// In en, this message translates to:
  /// **'The Software is open source under the GPL-3.0 license. Under that license you may run, study, modify, and distribute it; when you distribute the Software or a modified version, you must provide its source code under GPL-3.0 as well and keep the original copyright notices.\n\nThird-party components in the Software, including the Clash.Meta core, follow their own licenses. The original authors are not responsible for any problem arising from versions modified or distributed by others.'**
  String get disclaimerLicenseContent;

  /// No description provided for @disclaimerChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes to this statement'**
  String get disclaimerChangesTitle;

  /// No description provided for @disclaimerChangesContent.
  ///
  /// In en, this message translates to:
  /// **'This statement may be revised in later releases; each release carries the version that applies to it.'**
  String get disclaimerChangesContent;

  /// No description provided for @disclaimerAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Relation to the open-source license'**
  String get disclaimerAcceptTitle;

  /// No description provided for @disclaimerAcceptContent.
  ///
  /// In en, this message translates to:
  /// **'This statement explains the nature, risks, and responsibilities of using the Software. It is not an additional term beyond GPL-3.0 and does not limit any right that license grants you, including to run, copy, modify, and distribute the Software. Where the two differ, GPL-3.0 prevails.'**
  String get disclaimerAcceptContent;

  /// No description provided for @disclaimerRestateTitle.
  ///
  /// In en, this message translates to:
  /// **'Restate the statement'**
  String get disclaimerRestateTitle;

  /// No description provided for @disclaimerRestateTip.
  ///
  /// In en, this message translates to:
  /// **'To confirm you understand, enter the following statement in full in the field below:'**
  String get disclaimerRestateTip;

  /// No description provided for @disclaimerRestateHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the statement above'**
  String get disclaimerRestateHint;

  /// No description provided for @disclaimerRestateMismatch.
  ///
  /// In en, this message translates to:
  /// **'Does not match the statement'**
  String get disclaimerRestateMismatch;

  /// No description provided for @disclaimerAcknowledgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm the statement'**
  String get disclaimerAcknowledgeTitle;

  /// No description provided for @disclaimerAcknowledgeTip.
  ///
  /// In en, this message translates to:
  /// **'To confirm you understand, read the following statement and check the box below:'**
  String get disclaimerAcknowledgeTip;

  /// No description provided for @disclaimerAcknowledgeLabel.
  ///
  /// In en, this message translates to:
  /// **'I have read and understand this statement'**
  String get disclaimerAcknowledgeLabel;

  /// No description provided for @agree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get agree;

  /// No description provided for @hotkeyManagement.
  ///
  /// In en, this message translates to:
  /// **'Hotkey management'**
  String get hotkeyManagement;

  /// No description provided for @hotkeyDesc.
  ///
  /// In en, this message translates to:
  /// **'Global hotkeys work even while the window is hidden. Tap an action to record its key combination.'**
  String get hotkeyDesc;

  /// No description provided for @hotkeyNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get hotkeyNotSet;

  /// No description provided for @pressKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Press a key combination'**
  String get pressKeyboard;

  /// No description provided for @hotkeyNeedsModifier.
  ///
  /// In en, this message translates to:
  /// **'Include at least one of {modifiers}'**
  String hotkeyNeedsModifier(Object modifiers);

  /// No description provided for @hotkeyConflictWith.
  ///
  /// In en, this message translates to:
  /// **'Already used by “{action}”. Saving moves it here.'**
  String hotkeyConflictWith(Object action);

  /// No description provided for @hotkeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not registered, it may be taken by another app'**
  String get hotkeyUnavailable;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noNetwork.
  ///
  /// In en, this message translates to:
  /// **'No network'**
  String get noNetwork;

  /// No description provided for @exportLogs.
  ///
  /// In en, this message translates to:
  /// **'Export logs'**
  String get exportLogs;

  /// No description provided for @exportDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Export diagnostics'**
  String get exportDiagnostics;

  /// No description provided for @exportDiagnosticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Logs and status for a bug report, without subscription links, IPs or passwords; visited domains stay'**
  String get exportDiagnosticsDesc;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export successful'**
  String get exportSuccess;

  /// No description provided for @iconStyle.
  ///
  /// In en, this message translates to:
  /// **'Icon style'**
  String get iconStyle;

  /// No description provided for @iconStyleFilled.
  ///
  /// In en, this message translates to:
  /// **'Filled'**
  String get iconStyleFilled;

  /// No description provided for @iconStylePlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get iconStylePlain;

  /// No description provided for @iconStyleHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get iconStyleHidden;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @hideTimeoutProxies.
  ///
  /// In en, this message translates to:
  /// **'Hide timed-out proxies'**
  String get hideTimeoutProxies;

  /// No description provided for @stackMode.
  ///
  /// In en, this message translates to:
  /// **'Stack mode'**
  String get stackMode;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @bypassDomain.
  ///
  /// In en, this message translates to:
  /// **'Bypass domains'**
  String get bypassDomain;

  /// No description provided for @pacMode.
  ///
  /// In en, this message translates to:
  /// **'PAC mode'**
  String get pacMode;

  /// No description provided for @pacScript.
  ///
  /// In en, this message translates to:
  /// **'PAC script'**
  String get pacScript;

  /// No description provided for @bypassDomainDesc.
  ///
  /// In en, this message translates to:
  /// **'Bypass domains apply only while the system proxy is on.'**
  String get bypassDomainDesc;

  /// No description provided for @bypassLocalWindowsOnly.
  ///
  /// In en, this message translates to:
  /// **'Windows only: host names without a dot'**
  String get bypassLocalWindowsOnly;

  /// No description provided for @resetTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset?'**
  String get resetTip;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @fontFamily.
  ///
  /// In en, this message translates to:
  /// **'Font family'**
  String get fontFamily;

  /// No description provided for @installedFonts.
  ///
  /// In en, this message translates to:
  /// **'Installed fonts'**
  String get installedFonts;

  /// No description provided for @toggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get toggle;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @routeAddress.
  ///
  /// In en, this message translates to:
  /// **'Route addresses'**
  String get routeAddress;

  /// No description provided for @interfaceNameMode.
  ///
  /// In en, this message translates to:
  /// **'Outbound interface'**
  String get interfaceNameMode;

  /// No description provided for @interfaceNameModeClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get interfaceNameModeClear;

  /// No description provided for @interfaceNameModeFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow config'**
  String get interfaceNameModeFollow;

  /// No description provided for @interfaceNameModeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get interfaceNameModeCustom;

  /// No description provided for @interfaceName.
  ///
  /// In en, this message translates to:
  /// **'Interface name'**
  String get interfaceName;

  /// No description provided for @copyEnvVar.
  ///
  /// In en, this message translates to:
  /// **'Copy environment variables'**
  String get copyEnvVar;

  /// No description provided for @memoryInfo.
  ///
  /// In en, this message translates to:
  /// **'Memory info'**
  String get memoryInfo;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @releaseMemory.
  ///
  /// In en, this message translates to:
  /// **'Release memory'**
  String get releaseMemory;

  /// No description provided for @memoryCoreHeapInuse.
  ///
  /// In en, this message translates to:
  /// **'Heap in use'**
  String get memoryCoreHeapInuse;

  /// No description provided for @memoryCoreHeapIdle.
  ///
  /// In en, this message translates to:
  /// **'Heap idle'**
  String get memoryCoreHeapIdle;

  /// No description provided for @memoryCoreStack.
  ///
  /// In en, this message translates to:
  /// **'Goroutine stacks'**
  String get memoryCoreStack;

  /// No description provided for @memoryCoreRuntime.
  ///
  /// In en, this message translates to:
  /// **'Runtime overhead'**
  String get memoryCoreRuntime;

  /// No description provided for @memoryCoreNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Core is not running'**
  String get memoryCoreNotRunning;

  /// No description provided for @memoryAppResident.
  ///
  /// In en, this message translates to:
  /// **'Resident memory'**
  String get memoryAppResident;

  /// No description provided for @memoryAppShared.
  ///
  /// In en, this message translates to:
  /// **'App & shared'**
  String get memoryAppShared;

  /// No description provided for @memoryEstimateDesc.
  ///
  /// In en, this message translates to:
  /// **'Estimated from process resident memory; it may differ from what the system reports.'**
  String get memoryEstimateDesc;

  /// No description provided for @memoryEstimateSharedDesc.
  ///
  /// In en, this message translates to:
  /// **'The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.'**
  String get memoryEstimateSharedDesc;

  /// No description provided for @memoryReleased.
  ///
  /// In en, this message translates to:
  /// **'Memory released'**
  String get memoryReleased;

  /// No description provided for @memoryReleasedSize.
  ///
  /// In en, this message translates to:
  /// **'Released {size}'**
  String memoryReleasedSize(Object size);

  /// No description provided for @releaseMemoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to release memory'**
  String get releaseMemoryFailed;

  /// No description provided for @dialog.
  ///
  /// In en, this message translates to:
  /// **'Dialog'**
  String get dialog;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @fileIsUpdate.
  ///
  /// In en, this message translates to:
  /// **'The file has been modified. Save the changes?'**
  String get fileIsUpdate;

  /// No description provided for @profileHasUpdate.
  ///
  /// In en, this message translates to:
  /// **'The profile has been modified. Turn off auto update?'**
  String get profileHasUpdate;

  /// No description provided for @hasCacheChange.
  ///
  /// In en, this message translates to:
  /// **'Cache the changes?'**
  String get hasCacheChange;

  /// No description provided for @copySuccess.
  ///
  /// In en, this message translates to:
  /// **'Copied successfully'**
  String get copySuccess;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @exportFile.
  ///
  /// In en, this message translates to:
  /// **'Export file'**
  String get exportFile;

  /// No description provided for @cacheCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The cache is corrupted. Clear it?'**
  String get cacheCorrupt;

  /// No description provided for @detectionTip.
  ///
  /// In en, this message translates to:
  /// **'Relies on a third-party API; for reference only'**
  String get detectionTip;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @lineWrap.
  ///
  /// In en, this message translates to:
  /// **'Word wrap'**
  String get lineWrap;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @advancedConfig.
  ///
  /// In en, this message translates to:
  /// **'Advanced configuration'**
  String get advancedConfig;

  /// No description provided for @addRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get addRule;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @ruleTarget.
  ///
  /// In en, this message translates to:
  /// **'Rule target'**
  String get ruleTarget;

  /// No description provided for @exitDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get exitDefault;

  /// No description provided for @customExit.
  ///
  /// In en, this message translates to:
  /// **'Custom exit'**
  String get customExit;

  /// No description provided for @inputExitName.
  ///
  /// In en, this message translates to:
  /// **'Enter the exit name'**
  String get inputExitName;

  /// No description provided for @scriptFailed.
  ///
  /// In en, this message translates to:
  /// **'The script failed'**
  String get scriptFailed;

  /// No description provided for @sourceIp.
  ///
  /// In en, this message translates to:
  /// **'Source IP'**
  String get sourceIp;

  /// No description provided for @noResolve.
  ///
  /// In en, this message translates to:
  /// **'Don\'t resolve IP'**
  String get noResolve;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save the changes?'**
  String get saveChanges;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply now'**
  String get applyNow;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get applied;

  /// No description provided for @cannotSave.
  ///
  /// In en, this message translates to:
  /// **'Can\'t save'**
  String get cannotSave;

  /// No description provided for @navigationBarStyle.
  ///
  /// In en, this message translates to:
  /// **'Bottom bar'**
  String get navigationBarStyle;

  /// No description provided for @floating.
  ///
  /// In en, this message translates to:
  /// **'Floating'**
  String get floating;

  /// No description provided for @docked.
  ///
  /// In en, this message translates to:
  /// **'Docked'**
  String get docked;

  /// No description provided for @slide.
  ///
  /// In en, this message translates to:
  /// **'Slide'**
  String get slide;

  /// No description provided for @fade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get fade;

  /// No description provided for @pureBlack.
  ///
  /// In en, this message translates to:
  /// **'Pure black'**
  String get pureBlack;

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get customColor;

  /// No description provided for @colorStyle.
  ///
  /// In en, this message translates to:
  /// **'Color style'**
  String get colorStyle;

  /// No description provided for @grid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get grid;

  /// No description provided for @spectrum.
  ///
  /// In en, this message translates to:
  /// **'Spectrum'**
  String get spectrum;

  /// No description provided for @sliders.
  ///
  /// In en, this message translates to:
  /// **'Sliders'**
  String get sliders;

  /// No description provided for @hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get hue;

  /// No description provided for @saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get saturation;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// No description provided for @hex.
  ///
  /// In en, this message translates to:
  /// **'Hex'**
  String get hex;

  /// No description provided for @monochromeScheme.
  ///
  /// In en, this message translates to:
  /// **'Monochrome'**
  String get monochromeScheme;

  /// No description provided for @vividStyle.
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get vividStyle;

  /// No description provided for @tintedStyle.
  ///
  /// In en, this message translates to:
  /// **'Tinted'**
  String get tintedStyle;

  /// No description provided for @softStyle.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get softStyle;

  /// No description provided for @developerMode.
  ///
  /// In en, this message translates to:
  /// **'Developer mode'**
  String get developerMode;

  /// No description provided for @developerModeEnableTip.
  ///
  /// In en, this message translates to:
  /// **'Developer mode is enabled.'**
  String get developerModeEnableTip;

  /// No description provided for @messageTest.
  ///
  /// In en, this message translates to:
  /// **'Message test'**
  String get messageTest;

  /// No description provided for @messageTestTip.
  ///
  /// In en, this message translates to:
  /// **'This is a message.'**
  String get messageTestTip;

  /// No description provided for @crashTest.
  ///
  /// In en, this message translates to:
  /// **'Crash test'**
  String get crashTest;

  /// No description provided for @crashDetected.
  ///
  /// In en, this message translates to:
  /// **'Crash detected'**
  String get crashDetected;

  /// No description provided for @crashDetectedTip.
  ///
  /// In en, this message translates to:
  /// **'The app failed to finish launching twice in a row. To break the loop, the profile {name} has been deselected and automatic setup was skipped. You can select it again at any time.'**
  String crashDetectedTip(Object name);

  /// No description provided for @launchInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Launch did not finish'**
  String get launchInterrupted;

  /// No description provided for @launchInterruptedTip.
  ///
  /// In en, this message translates to:
  /// **'The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.'**
  String get launchInterruptedTip;

  /// No description provided for @clearData.
  ///
  /// In en, this message translates to:
  /// **'Clear data'**
  String get clearData;

  /// No description provided for @textScale.
  ///
  /// In en, this message translates to:
  /// **'Text scaling'**
  String get textScale;

  /// No description provided for @textScalePreview.
  ///
  /// In en, this message translates to:
  /// **'Text in the app will look like this'**
  String get textScalePreview;

  /// No description provided for @followSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get followSystem;

  /// No description provided for @internet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get internet;

  /// No description provided for @systemApp.
  ///
  /// In en, this message translates to:
  /// **'System apps'**
  String get systemApp;

  /// No description provided for @noNetworkApp.
  ///
  /// In en, this message translates to:
  /// **'No-network apps'**
  String get noNetworkApp;

  /// No description provided for @restoreStrategy.
  ///
  /// In en, this message translates to:
  /// **'Restore strategy'**
  String get restoreStrategy;

  /// No description provided for @restoreStrategyOverride.
  ///
  /// In en, this message translates to:
  /// **'Override'**
  String get restoreStrategyOverride;

  /// No description provided for @restoreStrategyCompatible.
  ///
  /// In en, this message translates to:
  /// **'Compatible'**
  String get restoreStrategyCompatible;

  /// No description provided for @logsTest.
  ///
  /// In en, this message translates to:
  /// **'Logs test'**
  String get logsTest;

  /// No description provided for @emptyTip.
  ///
  /// In en, this message translates to:
  /// **'{label} cannot be empty'**
  String emptyTip(Object label);

  /// No description provided for @urlTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be a URL'**
  String urlTip(Object label);

  /// No description provided for @invalidLinkTip.
  ///
  /// In en, this message translates to:
  /// **'Not a subscription link or a proxy share link'**
  String get invalidLinkTip;

  /// No description provided for @numberTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be a number'**
  String numberTip(Object label);

  /// No description provided for @numberRangeTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be between {min} and {max}'**
  String numberRangeTip(Object label, Object min, Object max);

  /// No description provided for @interval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get interval;

  /// No description provided for @existsTip.
  ///
  /// In en, this message translates to:
  /// **'{label} already exists'**
  String existsTip(Object label);

  /// No description provided for @maxLengthTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be at most {max} characters'**
  String maxLengthTip(Object label, Object max);

  /// No description provided for @singleImport.
  ///
  /// In en, this message translates to:
  /// **'Single import'**
  String get singleImport;

  /// No description provided for @batchImport.
  ///
  /// In en, this message translates to:
  /// **'Batch import'**
  String get batchImport;

  /// No description provided for @batchUrlInputTip.
  ///
  /// In en, this message translates to:
  /// **'One URL per line'**
  String get batchUrlInputTip;

  /// No description provided for @batchLinkInputTip.
  ///
  /// In en, this message translates to:
  /// **'One link per line'**
  String get batchLinkInputTip;

  /// No description provided for @batchPreviewTip.
  ///
  /// In en, this message translates to:
  /// **'{count} to add, {skipped} skipped as existing'**
  String batchPreviewTip(Object count, Object skipped);

  /// No description provided for @lineIssueTip.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {message}'**
  String lineIssueTip(Object line, Object message);

  /// No description provided for @singleValueTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be a single item'**
  String singleValueTip(Object label);

  /// No description provided for @deleteTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this {label}?'**
  String deleteTip(Object label);

  /// No description provided for @deleteMultipTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the selected {label}?'**
  String deleteMultipTip(Object label);

  /// No description provided for @nullTip.
  ///
  /// In en, this message translates to:
  /// **'No {label} yet'**
  String nullTip(Object label);

  /// No description provided for @script.
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get script;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @unnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get unnamed;

  /// No description provided for @pleaseEnterScriptName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a script name'**
  String get pleaseEnterScriptName;

  /// No description provided for @mixedPort.
  ///
  /// In en, this message translates to:
  /// **'Mixed port'**
  String get mixedPort;

  /// No description provided for @socksPort.
  ///
  /// In en, this message translates to:
  /// **'SOCKS port'**
  String get socksPort;

  /// No description provided for @redirPort.
  ///
  /// In en, this message translates to:
  /// **'Redir port'**
  String get redirPort;

  /// No description provided for @tproxyPort.
  ///
  /// In en, this message translates to:
  /// **'TProxy port'**
  String get tproxyPort;

  /// No description provided for @portTip.
  ///
  /// In en, this message translates to:
  /// **'{label} must be between 1024 and 49151'**
  String portTip(Object label);

  /// No description provided for @portConflictTip.
  ///
  /// In en, this message translates to:
  /// **'Please enter a different port'**
  String get portConflictTip;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get importFile;

  /// No description provided for @importUrl.
  ///
  /// In en, this message translates to:
  /// **'Import from URL'**
  String get importUrl;

  /// No description provided for @startFromScratch.
  ///
  /// In en, this message translates to:
  /// **'Start from scratch'**
  String get startFromScratch;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'{label} details'**
  String details(Object label);

  /// No description provided for @creationTime.
  ///
  /// In en, this message translates to:
  /// **'Creation time'**
  String get creationTime;

  /// No description provided for @process.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get process;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @destinationIPASN.
  ///
  /// In en, this message translates to:
  /// **'Destination IP ASN'**
  String get destinationIPASN;

  /// No description provided for @specialProxy.
  ///
  /// In en, this message translates to:
  /// **'Special proxy'**
  String get specialProxy;

  /// No description provided for @specialRules.
  ///
  /// In en, this message translates to:
  /// **'Special rules'**
  String get specialRules;

  /// No description provided for @remoteDestination.
  ///
  /// In en, this message translates to:
  /// **'Remote destination'**
  String get remoteDestination;

  /// No description provided for @networkType.
  ///
  /// In en, this message translates to:
  /// **'Network type'**
  String get networkType;

  /// No description provided for @proxyChains.
  ///
  /// In en, this message translates to:
  /// **'Proxy chain'**
  String get proxyChains;

  /// No description provided for @log.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get log;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connection;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @restartCoreTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to restart the core?'**
  String get restartCoreTip;

  /// No description provided for @forceRestartCoreTip.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to force restart the core?'**
  String get forceRestartCoreTip;

  /// No description provided for @dnsHijacking.
  ///
  /// In en, this message translates to:
  /// **'DNS hijacking'**
  String get dnsHijacking;

  /// No description provided for @coreStatus.
  ///
  /// In en, this message translates to:
  /// **'Core status'**
  String get coreStatus;

  /// No description provided for @appendSystemDns.
  ///
  /// In en, this message translates to:
  /// **'Append system DNS'**
  String get appendSystemDns;

  /// No description provided for @editRule.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get editRule;

  /// No description provided for @addedRules.
  ///
  /// In en, this message translates to:
  /// **'Added rules'**
  String get addedRules;

  /// No description provided for @addedRulesAfterScript.
  ///
  /// In en, this message translates to:
  /// **'Inserted after the script runs, ahead of the profile\'s rules'**
  String get addedRulesAfterScript;

  /// No description provided for @controlGlobalAddedRules.
  ///
  /// In en, this message translates to:
  /// **'Control global added rules'**
  String get controlGlobalAddedRules;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @rulePresetBlockQuic.
  ///
  /// In en, this message translates to:
  /// **'Block QUIC'**
  String get rulePresetBlockQuic;

  /// No description provided for @rulePresetBlockStun.
  ///
  /// In en, this message translates to:
  /// **'Block STUN'**
  String get rulePresetBlockStun;

  /// No description provided for @rulePresetBlockDot.
  ///
  /// In en, this message translates to:
  /// **'Block DNS over TLS'**
  String get rulePresetBlockDot;

  /// No description provided for @rulePresetBlockLoopback.
  ///
  /// In en, this message translates to:
  /// **'Block proxy loopback'**
  String get rulePresetBlockLoopback;

  /// No description provided for @rulePresetSystemServicesDirect.
  ///
  /// In en, this message translates to:
  /// **'Apple and Microsoft direct'**
  String get rulePresetSystemServicesDirect;

  /// No description provided for @rulePresetBittorrentDirect.
  ///
  /// In en, this message translates to:
  /// **'BitTorrent direct'**
  String get rulePresetBittorrentDirect;

  /// No description provided for @rulePresetLanDirect.
  ///
  /// In en, this message translates to:
  /// **'LAN direct'**
  String get rulePresetLanDirect;

  /// No description provided for @extendScript.
  ///
  /// In en, this message translates to:
  /// **'Extend script'**
  String get extendScript;

  /// No description provided for @goToConfigureScript.
  ///
  /// In en, this message translates to:
  /// **'Go to script configuration'**
  String get goToConfigureScript;

  /// No description provided for @goToConfigureAddedRules.
  ///
  /// In en, this message translates to:
  /// **'Go to added rules configuration'**
  String get goToConfigureAddedRules;

  /// No description provided for @editGlobalRules.
  ///
  /// In en, this message translates to:
  /// **'Edit global rules'**
  String get editGlobalRules;

  /// No description provided for @confirmForceCrashCore.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to force crash the core?'**
  String get confirmForceCrashCore;

  /// No description provided for @confirmClearAllData.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all data?'**
  String get confirmClearAllData;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @yearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String yearsAgo(num count);

  /// No description provided for @monthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String monthsAgo(num count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(num count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(num count);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(num count);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @yearsAgoShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count}y ago}}'**
  String yearsAgoShort(num count);

  /// No description provided for @monthsAgoShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count}mo ago}}'**
  String monthsAgoShort(num count);

  /// No description provided for @daysAgoShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count}d ago}}'**
  String daysAgoShort(num count);

  /// No description provided for @hoursAgoShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count}h ago}}'**
  String hoursAgoShort(num count);

  /// No description provided for @minutesAgoShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count}m ago}}'**
  String minutesAgoShort(num count);

  /// No description provided for @noLongerRemind.
  ///
  /// In en, this message translates to:
  /// **'Don\'t remind me again'**
  String get noLongerRemind;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @vpnConfigChangeDetected.
  ///
  /// In en, this message translates to:
  /// **'VPN settings changed. Tap to restart'**
  String get vpnConfigChangeDetected;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @speedStatistics.
  ///
  /// In en, this message translates to:
  /// **'Speed statistics'**
  String get speedStatistics;

  /// No description provided for @resetPageChangesTip.
  ///
  /// In en, this message translates to:
  /// **'This page has changes. Are you sure you want to reset?'**
  String get resetPageChangesTip;

  /// No description provided for @customProfile.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customProfile;

  /// No description provided for @customResources.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customResources;

  /// No description provided for @unknownNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Unknown network error'**
  String get unknownNetworkError;

  /// No description provided for @backupFromNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup comes from a newer version of the app. Update the app before restoring it'**
  String get backupFromNewerVersion;

  /// No description provided for @networkTimeoutError.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your network or proxy, then try again'**
  String get networkTimeoutError;

  /// No description provided for @networkHostLookupError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t resolve the server address. Check that the URL is correct and DNS is working'**
  String get networkHostLookupError;

  /// No description provided for @monochromeIcon.
  ///
  /// In en, this message translates to:
  /// **'Monochrome icon'**
  String get monochromeIcon;

  /// No description provided for @networkConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the server. Check your network connection or proxy settings'**
  String get networkConnectionError;

  /// No description provided for @networkTlsError.
  ///
  /// In en, this message translates to:
  /// **'Secure connection failed. The server\'s certificate may be invalid, or the connection is being intercepted'**
  String get networkTlsError;

  /// No description provided for @networkCancelledError.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled'**
  String get networkCancelledError;

  /// No description provided for @networkAccessDeniedError.
  ///
  /// In en, this message translates to:
  /// **'The server denied access (HTTP {code}). The link may have expired, or the credentials are wrong'**
  String networkAccessDeniedError(Object code);

  /// No description provided for @networkNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'Nothing was found at this address (HTTP {code}). Check that the URL is correct'**
  String networkNotFoundError(Object code);

  /// No description provided for @networkRateLimitedError.
  ///
  /// In en, this message translates to:
  /// **'Too many requests (HTTP 429). Wait a moment and try again'**
  String get networkRateLimitedError;

  /// No description provided for @networkServerError.
  ///
  /// In en, this message translates to:
  /// **'The server ran into a problem (HTTP {code}). Try again later'**
  String networkServerError(Object code);

  /// No description provided for @networkBadResponseError.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the request (HTTP {code})'**
  String networkBadResponseError(Object code);

  /// No description provided for @networkRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Network request failed: {detail}'**
  String networkRequestFailed(Object detail);

  /// No description provided for @invalidBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file'**
  String get invalidBackupFile;

  /// No description provided for @pruneCache.
  ///
  /// In en, this message translates to:
  /// **'Prune cache'**
  String get pruneCache;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupAndRestore;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restore successful'**
  String get restoreSuccess;

  /// No description provided for @restoreOnlyConfig.
  ///
  /// In en, this message translates to:
  /// **'Restore profiles only'**
  String get restoreOnlyConfig;

  /// No description provided for @restoreAllData.
  ///
  /// In en, this message translates to:
  /// **'Restore all data'**
  String get restoreAllData;

  /// No description provided for @restoreOnlyServers.
  ///
  /// In en, this message translates to:
  /// **'Restore servers only'**
  String get restoreOnlyServers;

  /// No description provided for @restoreNoServers.
  ///
  /// In en, this message translates to:
  /// **'This backup has no servers'**
  String get restoreNoServers;

  /// No description provided for @backupPanelPairings.
  ///
  /// In en, this message translates to:
  /// **'Include server pairings'**
  String get backupPanelPairings;

  /// No description provided for @backupPanelPairingsDesc.
  ///
  /// In en, this message translates to:
  /// **'The backup always lists your servers. Turn this on to also put the tokens and keys they connect with into it, sealed with a backup password, so the servers work after a restore without pairing again.'**
  String get backupPanelPairingsDesc;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @backupPasswordRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get backupPasswordRepeat;

  /// No description provided for @backupPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get backupPasswordRule;

  /// No description provided for @backupPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'The backup password needs at least 8 characters'**
  String get backupPasswordShort;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get backupPasswordMismatch;

  /// No description provided for @backupPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'Myntra does not keep this password. Without it, the server pairings in this backup cannot be opened.'**
  String get backupPasswordNote;

  /// No description provided for @backupPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong backup password'**
  String get backupPasswordWrong;

  /// No description provided for @restorePanelPairingsDesc.
  ///
  /// In en, this message translates to:
  /// **'This backup holds server pairings sealed with a password. Enter it to restore them, or skip to restore the server list only; those servers then need pairing again.'**
  String get restorePanelPairingsDesc;

  /// No description provided for @restorePanelPairingsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get restorePanelPairingsSkip;

  /// No description provided for @addProfile.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get addProfile;

  /// No description provided for @delayTest.
  ///
  /// In en, this message translates to:
  /// **'Delay test'**
  String get delayTest;

  /// No description provided for @proxyGroupEmpty.
  ///
  /// In en, this message translates to:
  /// **'Proxy group is empty'**
  String get proxyGroupEmpty;

  /// No description provided for @confirmExitWindow.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit the current window?'**
  String get confirmExitWindow;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @maxFailedTimes.
  ///
  /// In en, this message translates to:
  /// **'Max failures'**
  String get maxFailedTimes;

  /// No description provided for @testInterval.
  ///
  /// In en, this message translates to:
  /// **'Test interval'**
  String get testInterval;

  /// No description provided for @excludeFilter.
  ///
  /// In en, this message translates to:
  /// **'Exclude filter'**
  String get excludeFilter;

  /// No description provided for @expectedStatus.
  ///
  /// In en, this message translates to:
  /// **'Expected status'**
  String get expectedStatus;

  /// No description provided for @strategy.
  ///
  /// In en, this message translates to:
  /// **'Strategy'**
  String get strategy;

  /// No description provided for @tolerance.
  ///
  /// In en, this message translates to:
  /// **'Tolerance'**
  String get tolerance;

  /// No description provided for @inputProxyGroupName.
  ///
  /// In en, this message translates to:
  /// **'Enter the proxy group name'**
  String get inputProxyGroupName;

  /// No description provided for @helperCorruptTip.
  ///
  /// In en, this message translates to:
  /// **'Helper service unavailable; TUN mode cannot be enabled. Reinstall Myntra to restore it.'**
  String get helperCorruptTip;

  /// No description provided for @tunAuthorizationFailed.
  ///
  /// In en, this message translates to:
  /// **'Myntra\'s core has no administrator rights, so protection isn\'t working. Tap to authorize it again.'**
  String get tunAuthorizationFailed;

  /// No description provided for @sudoPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your password for sudo'**
  String get sudoPasswordTitle;

  /// No description provided for @coreBlockedByPolicyTip.
  ///
  /// In en, this message translates to:
  /// **'Windows refused to run MyntraCore.exe (error {code}). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow Myntra in that policy or turn it off, then try again.'**
  String coreBlockedByPolicyTip(Object code);

  /// No description provided for @coreBlockedBySmartAppControlTip.
  ///
  /// In en, this message translates to:
  /// **'Windows Smart App Control blocked MyntraCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start Myntra again. Smart App Control cannot be turned back on without reinstalling Windows.'**
  String get coreBlockedBySmartAppControlTip;

  /// No description provided for @hideFromList.
  ///
  /// In en, this message translates to:
  /// **'Hide from list'**
  String get hideFromList;

  /// No description provided for @testWhenUsed.
  ///
  /// In en, this message translates to:
  /// **'Test when used'**
  String get testWhenUsed;

  /// No description provided for @disableUDP.
  ///
  /// In en, this message translates to:
  /// **'Disable UDP'**
  String get disableUDP;

  /// No description provided for @confirmDeleteProxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this proxy group?'**
  String get confirmDeleteProxyGroup;

  /// No description provided for @ruleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Rule is empty'**
  String get ruleEmpty;

  /// No description provided for @inputRuleContent.
  ///
  /// In en, this message translates to:
  /// **'Enter the rule content'**
  String get inputRuleContent;

  /// No description provided for @ruleSet.
  ///
  /// In en, this message translates to:
  /// **'Rule set'**
  String get ruleSet;

  /// No description provided for @selectRuleSet.
  ///
  /// In en, this message translates to:
  /// **'Please select a rule set'**
  String get selectRuleSet;

  /// No description provided for @splitStrategy.
  ///
  /// In en, this message translates to:
  /// **'Split strategy'**
  String get splitStrategy;

  /// No description provided for @selectSplitStrategy.
  ///
  /// In en, this message translates to:
  /// **'Please select a split strategy'**
  String get selectSplitStrategy;

  /// No description provided for @noResolveHostname.
  ///
  /// In en, this message translates to:
  /// **'Don\'t resolve hostname'**
  String get noResolveHostname;

  /// No description provided for @matchSourceIp.
  ///
  /// In en, this message translates to:
  /// **'Match source IP'**
  String get matchSourceIp;

  /// No description provided for @basicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic info'**
  String get basicInfo;

  /// No description provided for @additionalParameters.
  ///
  /// In en, this message translates to:
  /// **'Additional parameters'**
  String get additionalParameters;

  /// No description provided for @proxyType.
  ///
  /// In en, this message translates to:
  /// **'Proxy type'**
  String get proxyType;

  /// No description provided for @basicStrategy.
  ///
  /// In en, this message translates to:
  /// **'Basic strategies'**
  String get basicStrategy;

  /// No description provided for @editProxy.
  ///
  /// In en, this message translates to:
  /// **'Edit proxy'**
  String get editProxy;

  /// No description provided for @addNodes.
  ///
  /// In en, this message translates to:
  /// **'Add nodes'**
  String get addNodes;

  /// No description provided for @addProxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Add proxy group'**
  String get addProxyGroup;

  /// No description provided for @editProxyGroup.
  ///
  /// In en, this message translates to:
  /// **'Edit proxy group'**
  String get editProxyGroup;

  /// No description provided for @iconUrl.
  ///
  /// In en, this message translates to:
  /// **'Icon URL'**
  String get iconUrl;

  /// No description provided for @iconRecords.
  ///
  /// In en, this message translates to:
  /// **'Icon records'**
  String get iconRecords;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @ruleActionDomainDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the full domain'**
  String get ruleActionDomainDesc;

  /// No description provided for @ruleActionDomainSuffixDesc.
  ///
  /// In en, this message translates to:
  /// **'Match a domain suffix'**
  String get ruleActionDomainSuffixDesc;

  /// No description provided for @ruleActionDomainKeywordDesc.
  ///
  /// In en, this message translates to:
  /// **'Match a domain keyword'**
  String get ruleActionDomainKeywordDesc;

  /// No description provided for @ruleActionDomainRegexDesc.
  ///
  /// In en, this message translates to:
  /// **'Match a domain regex'**
  String get ruleActionDomainRegexDesc;

  /// No description provided for @ruleActionDomainWildcardDesc.
  ///
  /// In en, this message translates to:
  /// **'Wildcard match; only * and ? are supported'**
  String get ruleActionDomainWildcardDesc;

  /// No description provided for @ruleActionGeositeDesc.
  ///
  /// In en, this message translates to:
  /// **'Match domains in Geosite'**
  String get ruleActionGeositeDesc;

  /// No description provided for @ruleActionIpCidrDesc.
  ///
  /// In en, this message translates to:
  /// **'Match an IP address range'**
  String get ruleActionIpCidrDesc;

  /// No description provided for @ruleActionIpCidr6Desc.
  ///
  /// In en, this message translates to:
  /// **'Match an IP address range; IP-CIDR6 is just an alias'**
  String get ruleActionIpCidr6Desc;

  /// No description provided for @ruleActionIpSuffixDesc.
  ///
  /// In en, this message translates to:
  /// **'Match an IP suffix range'**
  String get ruleActionIpSuffixDesc;

  /// No description provided for @ruleActionIpAsnDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the IP\'s ASN'**
  String get ruleActionIpAsnDesc;

  /// No description provided for @ruleActionGeoipDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the IP\'s country code'**
  String get ruleActionGeoipDesc;

  /// No description provided for @ruleActionSrcGeoipDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the source IP\'s country code'**
  String get ruleActionSrcGeoipDesc;

  /// No description provided for @ruleActionSrcIpAsnDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the source IP\'s ASN'**
  String get ruleActionSrcIpAsnDesc;

  /// No description provided for @ruleActionSrcIpCidrDesc.
  ///
  /// In en, this message translates to:
  /// **'Match a source IP address range'**
  String get ruleActionSrcIpCidrDesc;

  /// No description provided for @ruleActionSrcIpSuffixDesc.
  ///
  /// In en, this message translates to:
  /// **'Match a source IP suffix range'**
  String get ruleActionSrcIpSuffixDesc;

  /// No description provided for @ruleActionDstPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the destination port range'**
  String get ruleActionDstPortDesc;

  /// No description provided for @ruleActionSrcPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the source port range'**
  String get ruleActionSrcPortDesc;

  /// No description provided for @ruleActionInPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the inbound port'**
  String get ruleActionInPortDesc;

  /// No description provided for @ruleActionInTypeDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the inbound type'**
  String get ruleActionInTypeDesc;

  /// No description provided for @ruleActionInUserDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the inbound username; separate multiple usernames with /'**
  String get ruleActionInUserDesc;

  /// No description provided for @ruleActionInNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the inbound name'**
  String get ruleActionInNameDesc;

  /// No description provided for @ruleActionRematchNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the rematch name; separate multiple names with /'**
  String get ruleActionRematchNameDesc;

  /// No description provided for @ruleActionProcessPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Match by the full process path'**
  String get ruleActionProcessPathDesc;

  /// No description provided for @ruleActionProcessPathRegexDesc.
  ///
  /// In en, this message translates to:
  /// **'Match by process path regex'**
  String get ruleActionProcessPathRegexDesc;

  /// No description provided for @ruleActionProcessPathWildcardDesc.
  ///
  /// In en, this message translates to:
  /// **'Match by process path wildcard; only * and ? are supported'**
  String get ruleActionProcessPathWildcardDesc;

  /// No description provided for @ruleActionProcessNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Match by process name; matches the package name on Android'**
  String get ruleActionProcessNameDesc;

  /// No description provided for @ruleActionProcessNameRegexDesc.
  ///
  /// In en, this message translates to:
  /// **'Match by process name regex; matches the package name on Android'**
  String get ruleActionProcessNameRegexDesc;

  /// No description provided for @ruleActionProcessNameWildcardDesc.
  ///
  /// In en, this message translates to:
  /// **'Match by process name wildcard; only * and ? are supported'**
  String get ruleActionProcessNameWildcardDesc;

  /// No description provided for @ruleActionUidDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the Linux user ID'**
  String get ruleActionUidDesc;

  /// No description provided for @ruleActionNetworkDesc.
  ///
  /// In en, this message translates to:
  /// **'Match TCP or UDP'**
  String get ruleActionNetworkDesc;

  /// No description provided for @ruleActionDscpDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the DSCP mark (tproxy UDP inbound only)'**
  String get ruleActionDscpDesc;

  /// No description provided for @ruleActionRuleSetDesc.
  ///
  /// In en, this message translates to:
  /// **'Reference a rule set; requires rule-providers'**
  String get ruleActionRuleSetDesc;

  /// No description provided for @ruleActionAndDesc.
  ///
  /// In en, this message translates to:
  /// **'Logical rule AND'**
  String get ruleActionAndDesc;

  /// No description provided for @ruleActionOrDesc.
  ///
  /// In en, this message translates to:
  /// **'Logical rule OR'**
  String get ruleActionOrDesc;

  /// No description provided for @ruleActionNotDesc.
  ///
  /// In en, this message translates to:
  /// **'Logical rule NOT'**
  String get ruleActionNotDesc;

  /// No description provided for @ruleActionSubRuleDesc.
  ///
  /// In en, this message translates to:
  /// **'Match into a sub-rule; mind the parentheses'**
  String get ruleActionSubRuleDesc;

  /// No description provided for @ruleActionMatchDesc.
  ///
  /// In en, this message translates to:
  /// **'Match all requests, no conditions needed'**
  String get ruleActionMatchDesc;

  /// No description provided for @contentNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Content cannot be empty'**
  String get contentNotEmpty;

  /// No description provided for @splitStrategyNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Split strategy cannot be empty'**
  String get splitStrategyNotEmpty;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get timeout;

  /// No description provided for @delayFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get delayFailed;

  /// No description provided for @invalidSubRule.
  ///
  /// In en, this message translates to:
  /// **'{subRule} is an invalid SUB_RULE'**
  String invalidSubRule(Object subRule);

  /// No description provided for @invalidPolicy.
  ///
  /// In en, this message translates to:
  /// **'{target} is an invalid policy'**
  String invalidPolicy(Object target);

  /// No description provided for @invalidProxyProvider.
  ///
  /// In en, this message translates to:
  /// **'{providerName} is an invalid proxy provider'**
  String invalidProxyProvider(Object providerName);

  /// No description provided for @invalidRuleSet.
  ///
  /// In en, this message translates to:
  /// **'{ruleSet} is an invalid rule set'**
  String invalidRuleSet(Object ruleSet);

  /// No description provided for @invalidNetworkContent.
  ///
  /// In en, this message translates to:
  /// **'Only tcp or udp is supported'**
  String get invalidNetworkContent;

  /// No description provided for @invalidRangeContent.
  ///
  /// In en, this message translates to:
  /// **'Enter numbers or ranges such as 80 or 8000-9000, separated by /'**
  String get invalidRangeContent;

  /// No description provided for @invalidDscpContent.
  ///
  /// In en, this message translates to:
  /// **'A DSCP mark cannot exceed 63'**
  String get invalidDscpContent;

  /// No description provided for @invalidCidrContent.
  ///
  /// In en, this message translates to:
  /// **'Enter an IP range in CIDR form such as 192.168.0.0/16'**
  String get invalidCidrContent;

  /// No description provided for @invalidPortRangeContent.
  ///
  /// In en, this message translates to:
  /// **'Enter a port or a range such as 443 or 8000-9000'**
  String get invalidPortRangeContent;

  /// No description provided for @invalidHostContent.
  ///
  /// In en, this message translates to:
  /// **'Enter a domain or an IP address'**
  String get invalidHostContent;

  /// No description provided for @invalidListenContent.
  ///
  /// In en, this message translates to:
  /// **'Enter an address and port such as 0.0.0.0:1053'**
  String get invalidListenContent;

  /// No description provided for @invalidProxy.
  ///
  /// In en, this message translates to:
  /// **'{proxyName} is an invalid proxy'**
  String invalidProxy(Object proxyName);

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission required'**
  String get locationPermissionRequired;

  /// No description provided for @locationPermissionGuide.
  ///
  /// In en, this message translates to:
  /// **'1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check {appName} in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.'**
  String locationPermissionGuide(Object appName);

  /// No description provided for @prerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get prerequisites;

  /// No description provided for @ignoreBatteryOptimization.
  ///
  /// In en, this message translates to:
  /// **'Ignore battery optimization'**
  String get ignoreBatteryOptimization;

  /// No description provided for @locationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission'**
  String get locationPermission;

  /// No description provided for @locationPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'The system requires location permission to read the Wi-Fi name. On Android choose \"Allow all the time\", otherwise the Wi-Fi name cannot be read while the app is in the background.'**
  String get locationPermissionDesc;

  /// No description provided for @excludeSsids.
  ///
  /// In en, this message translates to:
  /// **'Exclude SSIDs'**
  String get excludeSsids;

  /// No description provided for @excludeSsidsDesc.
  ///
  /// In en, this message translates to:
  /// **'When connected to Wi-Fi with an excluded SSID, the app\'s running state switches automatically.'**
  String get excludeSsidsDesc;

  /// No description provided for @ssidsEmpty.
  ///
  /// In en, this message translates to:
  /// **'SSIDs are empty'**
  String get ssidsEmpty;

  /// No description provided for @onDemand.
  ///
  /// In en, this message translates to:
  /// **'On demand'**
  String get onDemand;

  /// No description provided for @locationPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.'**
  String get locationPermissionDeniedMessage;

  /// No description provided for @addSsid.
  ///
  /// In en, this message translates to:
  /// **'Add SSID'**
  String get addSsid;

  /// No description provided for @editSsid.
  ///
  /// In en, this message translates to:
  /// **'Edit SSID'**
  String get editSsid;

  /// No description provided for @authorized.
  ///
  /// In en, this message translates to:
  /// **'Authorized'**
  String get authorized;

  /// No description provided for @tapToAuthorize.
  ///
  /// In en, this message translates to:
  /// **'Tap to authorize'**
  String get tapToAuthorize;

  /// No description provided for @suspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended…'**
  String get suspended;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @secondsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String secondsCount(num count);

  /// No description provided for @proxiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 proxy} other{{label} proxies}}'**
  String proxiesCount(num count, Object label);

  /// No description provided for @rulesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rule} other{{label} rules}}'**
  String rulesCount(num count, Object label);

  /// No description provided for @proxyGroupsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 proxy group} other{{label} proxy groups}}'**
  String proxyGroupsCount(num count, Object label);

  /// No description provided for @changelogBreaking.
  ///
  /// In en, this message translates to:
  /// **'Breaking changes'**
  String get changelogBreaking;

  /// No description provided for @changelogFeatures.
  ///
  /// In en, this message translates to:
  /// **'New features'**
  String get changelogFeatures;

  /// No description provided for @changelogFixes.
  ///
  /// In en, this message translates to:
  /// **'Bug fixes'**
  String get changelogFixes;

  /// No description provided for @changelogPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get changelogPerformance;

  /// No description provided for @changelogReverts.
  ///
  /// In en, this message translates to:
  /// **'Reverts'**
  String get changelogReverts;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @minimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get minimize;

  /// No description provided for @maximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get maximize;

  /// No description provided for @unmaximize.
  ///
  /// In en, this message translates to:
  /// **'Restore down'**
  String get unmaximize;

  /// No description provided for @pinWindow.
  ///
  /// In en, this message translates to:
  /// **'Pin window'**
  String get pinWindow;

  /// No description provided for @unpinWindow.
  ///
  /// In en, this message translates to:
  /// **'Unpin window'**
  String get unpinWindow;

  /// No description provided for @exitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullScreen;

  /// No description provided for @torch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get torch;

  /// No description provided for @pickFromAlbum.
  ///
  /// In en, this message translates to:
  /// **'Choose from album'**
  String get pickFromAlbum;

  /// No description provided for @scrollToSelected.
  ///
  /// In en, this message translates to:
  /// **'Scroll to selected'**
  String get scrollToSelected;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get showLess;

  /// No description provided for @previousMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get previousMatch;

  /// No description provided for @nextMatch.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get nextMatch;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get noSearchResults;

  /// No description provided for @noActiveConnections.
  ///
  /// In en, this message translates to:
  /// **'No active connections'**
  String get noActiveConnections;

  /// No description provided for @noFailedConnections.
  ///
  /// In en, this message translates to:
  /// **'No failed connections'**
  String get noFailedConnections;

  /// No description provided for @noFailedDnsQueries.
  ///
  /// In en, this message translates to:
  /// **'No failed DNS queries'**
  String get noFailedDnsQueries;

  /// No description provided for @noCachedDnsQueries.
  ///
  /// In en, this message translates to:
  /// **'No DNS queries answered from cache'**
  String get noCachedDnsQueries;

  /// No description provided for @noFailedHttpRequests.
  ///
  /// In en, this message translates to:
  /// **'No failed HTTP requests'**
  String get noFailedHttpRequests;

  /// No description provided for @noRewrittenHttpRequests.
  ///
  /// In en, this message translates to:
  /// **'No rewritten HTTP requests'**
  String get noRewrittenHttpRequests;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @authorize.
  ///
  /// In en, this message translates to:
  /// **'Authorize'**
  String get authorize;

  /// No description provided for @installedAppsPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'App list permission required'**
  String get installedAppsPermissionRequired;

  /// No description provided for @installedAppsPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.'**
  String get installedAppsPermissionDesc;

  /// No description provided for @installedAppsPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.'**
  String get installedAppsPermissionDeniedMessage;

  /// No description provided for @outboundIp.
  ///
  /// In en, this message translates to:
  /// **'Outbound IP'**
  String get outboundIp;

  /// No description provided for @ipAddress.
  ///
  /// In en, this message translates to:
  /// **'IP address'**
  String get ipAddress;

  /// No description provided for @ipQualityLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get ipQualityLevel;

  /// No description provided for @ipQualityGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ipQualityGood;

  /// No description provided for @ipQualityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get ipQualityNormal;

  /// No description provided for @ipQualityRisky.
  ///
  /// In en, this message translates to:
  /// **'Risky'**
  String get ipQualityRisky;

  /// No description provided for @ipType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get ipType;

  /// No description provided for @ipTypeResidential.
  ///
  /// In en, this message translates to:
  /// **'Residential'**
  String get ipTypeResidential;

  /// No description provided for @ipTypeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile network'**
  String get ipTypeMobile;

  /// No description provided for @ipTypeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get ipTypeBusiness;

  /// No description provided for @ipTypeHosting.
  ///
  /// In en, this message translates to:
  /// **'Data center'**
  String get ipTypeHosting;

  /// No description provided for @ipFlags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get ipFlags;

  /// No description provided for @ipFlagProxy.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get ipFlagProxy;

  /// No description provided for @ipFlagVpn.
  ///
  /// In en, this message translates to:
  /// **'VPN'**
  String get ipFlagVpn;

  /// No description provided for @ipFlagTor.
  ///
  /// In en, this message translates to:
  /// **'Tor'**
  String get ipFlagTor;

  /// No description provided for @ipFlagAbuser.
  ///
  /// In en, this message translates to:
  /// **'Abuse history'**
  String get ipFlagAbuser;

  /// No description provided for @ipOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get ipOrganization;

  /// No description provided for @ipAsn.
  ///
  /// In en, this message translates to:
  /// **'ASN'**
  String get ipAsn;

  /// No description provided for @ipQualitySource.
  ///
  /// In en, this message translates to:
  /// **'Answered by'**
  String get ipQualitySource;

  /// No description provided for @ipQualitySources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get ipQualitySources;

  /// No description provided for @ipQualityFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t determine the IP type'**
  String get ipQualityFailed;

  /// No description provided for @ipQualityRetry.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get ipQualityRetry;

  /// No description provided for @ipSourceNoType.
  ///
  /// In en, this message translates to:
  /// **'No type'**
  String get ipSourceNoType;

  /// No description provided for @ipSourceRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Rate limited'**
  String get ipSourceRateLimited;

  /// No description provided for @ipSourceIpMismatch.
  ///
  /// In en, this message translates to:
  /// **'Different outbound IP'**
  String get ipSourceIpMismatch;

  /// No description provided for @hideIp.
  ///
  /// In en, this message translates to:
  /// **'Hide IP'**
  String get hideIp;

  /// No description provided for @unsupportedByConcordCore.
  ///
  /// In en, this message translates to:
  /// **'Not supported by Concord core'**
  String get unsupportedByConcordCore;

  /// No description provided for @editorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Editor unavailable'**
  String get editorUnavailable;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @replaceAll.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get replaceAll;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get cameraPermissionRequired;

  /// No description provided for @cameraPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.'**
  String get cameraPermissionDesc;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get cameraUnavailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @invalidProfileQrcode.
  ///
  /// In en, this message translates to:
  /// **'This QR code doesn\'t contain a profile link'**
  String get invalidProfileQrcode;

  /// No description provided for @dnsQueries.
  ///
  /// In en, this message translates to:
  /// **'DNS queries'**
  String get dnsQueries;

  /// No description provided for @recordType.
  ///
  /// In en, this message translates to:
  /// **'Record type'**
  String get recordType;

  /// No description provided for @answers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get answers;

  /// No description provided for @responseCode.
  ///
  /// In en, this message translates to:
  /// **'Response code'**
  String get responseCode;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @initiator.
  ///
  /// In en, this message translates to:
  /// **'Initiator'**
  String get initiator;

  /// No description provided for @cache.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get cache;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @nonTextProviderFile.
  ///
  /// In en, this message translates to:
  /// **'This external resource is not a text file'**
  String get nonTextProviderFile;

  /// No description provided for @addCustomProxy.
  ///
  /// In en, this message translates to:
  /// **'Add proxy'**
  String get addCustomProxy;

  /// No description provided for @definitionNotMap.
  ///
  /// In en, this message translates to:
  /// **'The configuration must be a YAML mapping with a name and a type'**
  String get definitionNotMap;

  /// No description provided for @ruleTextInvalid.
  ///
  /// In en, this message translates to:
  /// **'The rule must start with a supported type, such as DOMAIN,example.com,DIRECT'**
  String get ruleTextInvalid;

  /// No description provided for @ruleListInvalid.
  ///
  /// In en, this message translates to:
  /// **'The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT'**
  String get ruleListInvalid;

  /// No description provided for @shareLinksInvalid.
  ///
  /// In en, this message translates to:
  /// **'No proxy could be read from the links'**
  String get shareLinksInvalid;

  /// No description provided for @shareLinkUnreadable.
  ///
  /// In en, this message translates to:
  /// **'No proxy could be read from {link}'**
  String shareLinkUnreadable(Object link);

  /// No description provided for @proxiesProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} and others ({count} proxies)'**
  String proxiesProfileLabel(Object name, Object count);

  /// No description provided for @singleShareLinkOnly.
  ///
  /// In en, this message translates to:
  /// **'Enter one link here; edit several from the quick edit of the list'**
  String get singleShareLinkOnly;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @emptyFallback.
  ///
  /// In en, this message translates to:
  /// **'Empty fallback'**
  String get emptyFallback;

  /// No description provided for @defaultSelected.
  ///
  /// In en, this message translates to:
  /// **'Default selection'**
  String get defaultSelected;

  /// No description provided for @hashByInUser.
  ///
  /// In en, this message translates to:
  /// **'Hash by inbound user'**
  String get hashByInUser;

  /// No description provided for @appProxiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No local proxies'**
  String get appProxiesEmpty;

  /// No description provided for @nodes.
  ///
  /// In en, this message translates to:
  /// **'Nodes'**
  String get nodes;

  /// No description provided for @localProxies.
  ///
  /// In en, this message translates to:
  /// **'Local proxies'**
  String get localProxies;

  /// No description provided for @customIssueEmptyName.
  ///
  /// In en, this message translates to:
  /// **'The name is empty'**
  String get customIssueEmptyName;

  /// No description provided for @customIssueReservedName.
  ///
  /// In en, this message translates to:
  /// **'{name} is a built-in policy name and cannot be used here'**
  String customIssueReservedName(Object name);

  /// No description provided for @customIssueDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'The name {name} is already used by another proxy or proxy group'**
  String customIssueDuplicateName(Object name);

  /// No description provided for @customIssueCoreRejected.
  ///
  /// In en, this message translates to:
  /// **'The core cannot parse this proxy: {message}'**
  String customIssueCoreRejected(Object message);

  /// No description provided for @customIssueMissingProxies.
  ///
  /// In en, this message translates to:
  /// **'These proxies or policies do not exist: {names}'**
  String customIssueMissingProxies(Object names);

  /// No description provided for @customIssueMissingProviders.
  ///
  /// In en, this message translates to:
  /// **'These proxy providers do not exist: {names}'**
  String customIssueMissingProviders(Object names);

  /// No description provided for @customIssueNoProxySource.
  ///
  /// In en, this message translates to:
  /// **'No proxies or proxy providers are selected, so the core rejects this group'**
  String get customIssueNoProxySource;

  /// No description provided for @customIssueGroupLoop.
  ///
  /// In en, this message translates to:
  /// **'Proxy groups reference each other in a loop: {path}'**
  String customIssueGroupLoop(Object path);

  /// No description provided for @customIssueInvalidEmptyFallback.
  ///
  /// In en, this message translates to:
  /// **'The empty fallback must be a proxy, but {name} does not exist or is a proxy group'**
  String customIssueInvalidEmptyFallback(Object name);

  /// No description provided for @customIssueInvalidFilter.
  ///
  /// In en, this message translates to:
  /// **'{name} is not a valid regex: {message}'**
  String customIssueInvalidFilter(Object name, Object message);

  /// No description provided for @customIssueMissingDialer.
  ///
  /// In en, this message translates to:
  /// **'The dialer proxy {name} does not exist'**
  String customIssueMissingDialer(Object name);

  /// No description provided for @customIssueDialerLoop.
  ///
  /// In en, this message translates to:
  /// **'{proxy} dials through {target}, which leads back to {proxy}, so the dial loops'**
  String customIssueDialerLoop(Object proxy, Object target);

  /// No description provided for @dialerProxyLoopStopped.
  ///
  /// In en, this message translates to:
  /// **'Dialing through {name} leads back to the proxy that uses it, so the connection was stopped'**
  String dialerProxyLoopStopped(Object name);

  /// No description provided for @customIssuesSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} items have problems, and applying this profile may fail'**
  String customIssuesSummary(Object count);

  /// No description provided for @providerInUse.
  ///
  /// In en, this message translates to:
  /// **'{label} is still used by {profiles}, which will not work properly once it is deleted. Are you sure you want to delete it?'**
  String providerInUse(Object label, Object profiles);

  /// No description provided for @proxyGroupInUse.
  ///
  /// In en, this message translates to:
  /// **'{label} is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?'**
  String proxyGroupInUse(Object label);

  /// No description provided for @proxiesRemovedTip.
  ///
  /// In en, this message translates to:
  /// **'These proxies will be deleted: {removed}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?'**
  String proxiesRemovedTip(Object removed);

  /// No description provided for @proxiesReplacedTip.
  ///
  /// In en, this message translates to:
  /// **'These proxies will be deleted: {removed}. These will be added: {added}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?'**
  String proxiesReplacedTip(Object removed, Object added);

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get fontSize;

  /// No description provided for @large.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get large;

  /// No description provided for @extraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get extraLarge;

  /// No description provided for @switchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get switchProfile;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @regex.
  ///
  /// In en, this message translates to:
  /// **'Regex'**
  String get regex;

  /// No description provided for @matchCase.
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get matchCase;

  /// No description provided for @iconSets.
  ///
  /// In en, this message translates to:
  /// **'Icon sets'**
  String get iconSets;

  /// No description provided for @invalidIconSet.
  ///
  /// In en, this message translates to:
  /// **'Not a valid icon set'**
  String get invalidIconSet;

  /// No description provided for @recommendedIcons.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get recommendedIcons;

  /// No description provided for @localImage.
  ///
  /// In en, this message translates to:
  /// **'Local image'**
  String get localImage;

  /// No description provided for @iconSetsEmptyTip.
  ///
  /// In en, this message translates to:
  /// **'No icon sets yet. Add them in Custom profile resources → Icon sets'**
  String get iconSetsEmptyTip;

  /// No description provided for @outbound.
  ///
  /// In en, this message translates to:
  /// **'Outbound'**
  String get outbound;

  /// No description provided for @strictRoute.
  ///
  /// In en, this message translates to:
  /// **'Strict route'**
  String get strictRoute;

  /// No description provided for @congestionController.
  ///
  /// In en, this message translates to:
  /// **'TCP congestion control'**
  String get congestionController;

  /// No description provided for @congestionControllerDesc.
  ///
  /// In en, this message translates to:
  /// **'TCP congestion control works only with the mips stack.'**
  String get congestionControllerDesc;

  /// No description provided for @routeExcludeAddress.
  ///
  /// In en, this message translates to:
  /// **'Route exclude addresses'**
  String get routeExcludeAddress;

  /// No description provided for @keepAliveIdle.
  ///
  /// In en, this message translates to:
  /// **'TCP keep-alive idle'**
  String get keepAliveIdle;

  /// No description provided for @disableKeepAlive.
  ///
  /// In en, this message translates to:
  /// **'Disable TCP keep-alive'**
  String get disableKeepAlive;

  /// No description provided for @routingMark.
  ///
  /// In en, this message translates to:
  /// **'Routing mark'**
  String get routingMark;

  /// No description provided for @strictRouteDesc.
  ///
  /// In en, this message translates to:
  /// **'With IPv6 off, strict route also blocks this device’s IPv6 connections.'**
  String get strictRouteDesc;

  /// No description provided for @initFailed.
  ///
  /// In en, this message translates to:
  /// **'Startup failed'**
  String get initFailed;

  /// No description provided for @initFailedTip.
  ///
  /// In en, this message translates to:
  /// **'Myntra ran into an error while starting and can\'t continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.'**
  String get initFailedTip;

  /// No description provided for @errorDetails.
  ///
  /// In en, this message translates to:
  /// **'Error details'**
  String get errorDetails;

  /// No description provided for @stackTrace.
  ///
  /// In en, this message translates to:
  /// **'Stack trace'**
  String get stackTrace;

  /// No description provided for @clearDataAndExitTip.
  ///
  /// In en, this message translates to:
  /// **'This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.'**
  String get clearDataAndExitTip;

  /// No description provided for @clearDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear the data: {detail}'**
  String clearDataFailed(Object detail);

  /// No description provided for @bypassPrivateRoute.
  ///
  /// In en, this message translates to:
  /// **'Bypass private addresses'**
  String get bypassPrivateRoute;

  /// No description provided for @disableIcmpForwarding.
  ///
  /// In en, this message translates to:
  /// **'Disable ICMP forwarding'**
  String get disableIcmpForwarding;

  /// No description provided for @disableIcmpForwardingDesc.
  ///
  /// In en, this message translates to:
  /// **'With ICMP forwarding disabled, ping no longer shows the real latency.'**
  String get disableIcmpForwardingDesc;

  /// No description provided for @excludeInterface.
  ///
  /// In en, this message translates to:
  /// **'Excluded interfaces'**
  String get excludeInterface;

  /// No description provided for @includeInterface.
  ///
  /// In en, this message translates to:
  /// **'Included interfaces'**
  String get includeInterface;

  /// No description provided for @includeInterfaceDesc.
  ///
  /// In en, this message translates to:
  /// **'Once set, excluded interfaces no longer apply.'**
  String get includeInterfaceDesc;

  /// No description provided for @includeUid.
  ///
  /// In en, this message translates to:
  /// **'Included user IDs'**
  String get includeUid;

  /// No description provided for @excludeUid.
  ///
  /// In en, this message translates to:
  /// **'Excluded user IDs'**
  String get excludeUid;

  /// No description provided for @excludeSrcPort.
  ///
  /// In en, this message translates to:
  /// **'Excluded source ports'**
  String get excludeSrcPort;

  /// No description provided for @excludeDstPort.
  ///
  /// In en, this message translates to:
  /// **'Excluded destination ports'**
  String get excludeDstPort;

  /// No description provided for @udpTimeout.
  ///
  /// In en, this message translates to:
  /// **'UDP timeout'**
  String get udpTimeout;

  /// No description provided for @udpTimeoutDesc.
  ///
  /// In en, this message translates to:
  /// **'The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.'**
  String get udpTimeoutDesc;

  /// No description provided for @dnsHijackDesc.
  ///
  /// In en, this message translates to:
  /// **'Without this entry, TUN hijacks every DNS query to port 53 (any:53).'**
  String get dnsHijackDesc;

  /// No description provided for @tunOverrideDesc.
  ///
  /// In en, this message translates to:
  /// **'Added entries override every profile; a custom profile’s own entries win.'**
  String get tunOverrideDesc;

  /// No description provided for @generalOverrideDesc.
  ///
  /// In en, this message translates to:
  /// **'Added entries replace every profile’s own setting.'**
  String get generalOverrideDesc;

  /// No description provided for @profileTunSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'For this profile only; wins over the TUN overrides in network settings.'**
  String get profileTunSettingsDesc;

  /// No description provided for @settingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 setting} other{{count} settings}}'**
  String settingsCount(num count);

  /// No description provided for @sectionsInEffect.
  ///
  /// In en, this message translates to:
  /// **'{count} in effect'**
  String sectionsInEffect(Object count);

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(num count);

  /// No description provided for @additionalPrefix.
  ///
  /// In en, this message translates to:
  /// **'Name prefix'**
  String get additionalPrefix;

  /// No description provided for @additionalSuffix.
  ///
  /// In en, this message translates to:
  /// **'Name suffix'**
  String get additionalSuffix;

  /// No description provided for @skipCertVerify.
  ///
  /// In en, this message translates to:
  /// **'Skip certificate verification'**
  String get skipCertVerify;

  /// No description provided for @ipVersion.
  ///
  /// In en, this message translates to:
  /// **'IP version'**
  String get ipVersion;

  /// No description provided for @addFilters.
  ///
  /// In en, this message translates to:
  /// **'Add filters'**
  String get addFilters;

  /// No description provided for @failedItem.
  ///
  /// In en, this message translates to:
  /// **'{label}: {message}'**
  String failedItem(Object label, Object message);

  /// No description provided for @failedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items failed. Tap to view'**
  String failedCount(Object count);

  /// No description provided for @importConfigInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a config that can be imported'**
  String get importConfigInvalid;

  /// No description provided for @importConfigReplaceTip.
  ///
  /// In en, this message translates to:
  /// **'Importing replaces the proxy groups, rules and settings this profile has now'**
  String get importConfigReplaceTip;

  /// No description provided for @hostname.
  ///
  /// In en, this message translates to:
  /// **'Hostname'**
  String get hostname;

  /// No description provided for @cipher.
  ///
  /// In en, this message translates to:
  /// **'Cipher'**
  String get cipher;

  /// No description provided for @protocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get protocol;

  /// No description provided for @protocolParam.
  ///
  /// In en, this message translates to:
  /// **'Protocol parameter'**
  String get protocolParam;

  /// No description provided for @obfs.
  ///
  /// In en, this message translates to:
  /// **'Obfuscation'**
  String get obfs;

  /// No description provided for @obfsParam.
  ///
  /// In en, this message translates to:
  /// **'Obfuscation parameter'**
  String get obfsParam;

  /// No description provided for @obfsPassword.
  ///
  /// In en, this message translates to:
  /// **'Obfuscation password'**
  String get obfsPassword;

  /// No description provided for @obfsMode.
  ///
  /// In en, this message translates to:
  /// **'Obfuscation mode'**
  String get obfsMode;

  /// No description provided for @obfsHost.
  ///
  /// In en, this message translates to:
  /// **'Obfuscation host'**
  String get obfsHost;

  /// No description provided for @plugin.
  ///
  /// In en, this message translates to:
  /// **'Plugin'**
  String get plugin;

  /// No description provided for @pluginMode.
  ///
  /// In en, this message translates to:
  /// **'Plugin mode'**
  String get pluginMode;

  /// No description provided for @pluginHost.
  ///
  /// In en, this message translates to:
  /// **'Plugin host'**
  String get pluginHost;

  /// No description provided for @pluginPath.
  ///
  /// In en, this message translates to:
  /// **'Plugin path'**
  String get pluginPath;

  /// No description provided for @pluginUsername.
  ///
  /// In en, this message translates to:
  /// **'Plugin username'**
  String get pluginUsername;

  /// No description provided for @pluginPassword.
  ///
  /// In en, this message translates to:
  /// **'Plugin password'**
  String get pluginPassword;

  /// No description provided for @pluginCipher.
  ///
  /// In en, this message translates to:
  /// **'Plugin cipher'**
  String get pluginCipher;

  /// No description provided for @privateKey.
  ///
  /// In en, this message translates to:
  /// **'Private key'**
  String get privateKey;

  /// No description provided for @publicKey.
  ///
  /// In en, this message translates to:
  /// **'Public key'**
  String get publicKey;

  /// No description provided for @privateKeyPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Private key passphrase'**
  String get privateKeyPassphrase;

  /// No description provided for @preSharedKey.
  ///
  /// In en, this message translates to:
  /// **'Pre-shared key'**
  String get preSharedKey;

  /// No description provided for @secretKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get secretKey;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @uploadBandwidth.
  ///
  /// In en, this message translates to:
  /// **'Upload bandwidth'**
  String get uploadBandwidth;

  /// No description provided for @downloadBandwidth.
  ///
  /// In en, this message translates to:
  /// **'Download bandwidth'**
  String get downloadBandwidth;

  /// No description provided for @protocolVersion.
  ///
  /// In en, this message translates to:
  /// **'Protocol version'**
  String get protocolVersion;

  /// No description provided for @portHopping.
  ///
  /// In en, this message translates to:
  /// **'Port hopping'**
  String get portHopping;

  /// No description provided for @hopInterval.
  ///
  /// In en, this message translates to:
  /// **'Hop interval'**
  String get hopInterval;

  /// No description provided for @congestionControl.
  ///
  /// In en, this message translates to:
  /// **'Congestion control'**
  String get congestionControl;

  /// No description provided for @udpRelayMode.
  ///
  /// In en, this message translates to:
  /// **'UDP relay mode'**
  String get udpRelayMode;

  /// No description provided for @allowedIps.
  ///
  /// In en, this message translates to:
  /// **'Allowed IPs'**
  String get allowedIps;

  /// No description provided for @remoteDnsResolve.
  ///
  /// In en, this message translates to:
  /// **'Remote DNS resolution'**
  String get remoteDnsResolve;

  /// No description provided for @clientFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Client fingerprint'**
  String get clientFingerprint;

  /// No description provided for @requestHeaders.
  ///
  /// In en, this message translates to:
  /// **'Request headers'**
  String get requestHeaders;

  /// No description provided for @transportHeaders.
  ///
  /// In en, this message translates to:
  /// **'{transport} Headers'**
  String transportHeaders(Object transport);

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @ageSecretKey.
  ///
  /// In en, this message translates to:
  /// **'Age secret key'**
  String get ageSecretKey;

  /// No description provided for @ageEncryptedProfile.
  ///
  /// In en, this message translates to:
  /// **'Encrypted profile'**
  String get ageEncryptedProfile;

  /// No description provided for @ageSecretKeyRequiredTip.
  ///
  /// In en, this message translates to:
  /// **'This profile is encrypted with age and needs an age secret key to decrypt'**
  String get ageSecretKeyRequiredTip;

  /// No description provided for @currentOutboundDesc.
  ///
  /// In en, this message translates to:
  /// **'Holds the start button and can\'t be removed'**
  String get currentOutboundDesc;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @root.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get root;

  /// No description provided for @notRunning.
  ///
  /// In en, this message translates to:
  /// **'Not running'**
  String get notRunning;

  /// No description provided for @trafficPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak {value}'**
  String trafficPeak(Object value);

  /// No description provided for @trafficTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {value}'**
  String trafficTotal(Object value);

  /// No description provided for @ipQualityShort.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get ipQualityShort;

  /// No description provided for @ipTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown type'**
  String get ipTypeUnknown;

  /// No description provided for @tapIconToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap the icon to retry'**
  String get tapIconToRetry;

  /// No description provided for @networkTakeover.
  ///
  /// In en, this message translates to:
  /// **'Traffic takeover'**
  String get networkTakeover;

  /// No description provided for @portValue.
  ///
  /// In en, this message translates to:
  /// **'Port {port}'**
  String portValue(Object port);

  /// No description provided for @serviceAbnormalCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 issue} other{{count} issues}}'**
  String serviceAbnormalCount(num count);

  /// No description provided for @serviceAllAvailable.
  ///
  /// In en, this message translates to:
  /// **'All available'**
  String get serviceAllAvailable;

  /// No description provided for @serviceShownOnDashboard.
  ///
  /// In en, this message translates to:
  /// **'Shown on the dashboard'**
  String get serviceShownOnDashboard;

  /// No description provided for @groupTimeoutCount.
  ///
  /// In en, this message translates to:
  /// **'{count} timed out'**
  String groupTimeoutCount(Object count);

  /// No description provided for @groupCountUnit.
  ///
  /// In en, this message translates to:
  /// **'groups'**
  String get groupCountUnit;

  /// No description provided for @groupCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}'**
  String groupCount(num count);

  /// No description provided for @proxyGroupsAfterStart.
  ///
  /// In en, this message translates to:
  /// **'Groups show up here once the core starts'**
  String get proxyGroupsAfterStart;

  /// No description provided for @usedShort.
  ///
  /// In en, this message translates to:
  /// **'used'**
  String get usedShort;

  /// No description provided for @profileUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String profileUpdatedAt(Object time);

  /// No description provided for @profileExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}, {days, plural, =1{1 day} other{{days} days}} left'**
  String profileExpiresIn(Object date, num days);

  /// No description provided for @profileDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String profileDaysLeft(num days);

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @outboundExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get outboundExit;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @traffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get traffic;

  /// No description provided for @totalDownload.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get totalDownload;

  /// No description provided for @totalUpload.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get totalUpload;

  /// No description provided for @initiatorShort.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get initiatorShort;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @elapsed.
  ///
  /// In en, this message translates to:
  /// **'Took'**
  String get elapsed;

  /// No description provided for @connectionStats.
  ///
  /// In en, this message translates to:
  /// **'Connection stats'**
  String get connectionStats;

  /// No description provided for @connectionStatsDesc.
  ///
  /// In en, this message translates to:
  /// **'Live connections, recent requests and DNS queries'**
  String get connectionStatsDesc;

  /// No description provided for @memoryInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'Memory the app and the core use'**
  String get memoryInfoDesc;

  /// No description provided for @editDashboard.
  ///
  /// In en, this message translates to:
  /// **'Edit dashboard'**
  String get editDashboard;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @dashboardAddableSection.
  ///
  /// In en, this message translates to:
  /// **'Available to add'**
  String get dashboardAddableSection;

  /// No description provided for @customImportDroppedSubRules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules} other{{label} SUB-RULE rules were dropped, since custom profiles do not support sub-rules}}'**
  String customImportDroppedSubRules(num count, Object label);

  /// No description provided for @autoInclude.
  ///
  /// In en, this message translates to:
  /// **'Auto-include'**
  String get autoInclude;

  /// No description provided for @allReferencedProxies.
  ///
  /// In en, this message translates to:
  /// **'All referenced proxies'**
  String get allReferencedProxies;

  /// No description provided for @allReferencedProxyProviders.
  ///
  /// In en, this message translates to:
  /// **'All referenced proxy providers'**
  String get allReferencedProxyProviders;

  /// No description provided for @clearDnsCache.
  ///
  /// In en, this message translates to:
  /// **'Clear DNS cache'**
  String get clearDnsCache;

  /// No description provided for @dnsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'DNS cache cleared'**
  String get dnsCacheCleared;

  /// No description provided for @clearDnsCacheFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear DNS cache'**
  String get clearDnsCacheFailed;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @preferred.
  ///
  /// In en, this message translates to:
  /// **'Preferred'**
  String get preferred;

  /// No description provided for @addToLocalProxies.
  ///
  /// In en, this message translates to:
  /// **'Add to local proxies'**
  String get addToLocalProxies;

  /// No description provided for @addedToLocalProxies.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to local proxies'**
  String addedToLocalProxies(Object name);

  /// No description provided for @alreadyInLocalProxies.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in local proxies'**
  String alreadyInLocalProxies(Object name);

  /// No description provided for @mitm.
  ///
  /// In en, this message translates to:
  /// **'MITM'**
  String get mitm;

  /// No description provided for @httpsDecryption.
  ///
  /// In en, this message translates to:
  /// **'HTTPS decryption'**
  String get httpsDecryption;

  /// No description provided for @httpCapture.
  ///
  /// In en, this message translates to:
  /// **'HTTP capture'**
  String get httpCapture;

  /// No description provided for @httpCaptureNoHosts.
  ///
  /// In en, this message translates to:
  /// **'Nothing is recorded until hosts are added under Hostname.'**
  String get httpCaptureNoHosts;

  /// No description provided for @httpCaptureLimit.
  ///
  /// In en, this message translates to:
  /// **'Maximum records'**
  String get httpCaptureLimit;

  /// No description provided for @httpCaptureMemoryOnly.
  ///
  /// In en, this message translates to:
  /// **'Kept in memory only'**
  String get httpCaptureMemoryOnly;

  /// No description provided for @httpRequests.
  ///
  /// In en, this message translates to:
  /// **'HTTP requests'**
  String get httpRequests;

  /// No description provided for @httpRequestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 HTTP request} other{{count} HTTP requests}}'**
  String httpRequestCount(int count);

  /// No description provided for @latestHttpRequest.
  ///
  /// In en, this message translates to:
  /// **'Latest {request}'**
  String latestHttpRequest(String request);

  /// No description provided for @httpRequestsMissing.
  ///
  /// In en, this message translates to:
  /// **'Requests made before capture was on, or since cleared, are not listed.'**
  String get httpRequestsMissing;

  /// No description provided for @noHttpRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get noHttpRequests;

  /// No description provided for @noHttpRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'This connection is decrypted, and the HTTP requests on it will appear here'**
  String get noHttpRequestsHint;

  /// No description provided for @httpRequestCleared.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer kept'**
  String get httpRequestCleared;

  /// No description provided for @httpCaptureOff.
  ///
  /// In en, this message translates to:
  /// **'Capture is off'**
  String get httpCaptureOff;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @originalUrl.
  ///
  /// In en, this message translates to:
  /// **'Original URL'**
  String get originalUrl;

  /// No description provided for @httpTiming.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get httpTiming;

  /// No description provided for @httpWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get httpWaiting;

  /// No description provided for @httpReceiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get httpReceiving;

  /// No description provided for @requestBody.
  ///
  /// In en, this message translates to:
  /// **'Request body'**
  String get requestBody;

  /// No description provided for @response.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get response;

  /// No description provided for @responseBody.
  ///
  /// In en, this message translates to:
  /// **'Response body'**
  String get responseBody;

  /// No description provided for @responseHeaders.
  ///
  /// In en, this message translates to:
  /// **'Response headers'**
  String get responseHeaders;

  /// No description provided for @matchedRules.
  ///
  /// In en, this message translates to:
  /// **'Matched rules'**
  String get matchedRules;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @copyAsBase64.
  ///
  /// In en, this message translates to:
  /// **'Copy as Base64'**
  String get copyAsBase64;

  /// No description provided for @copyAsCurl.
  ///
  /// In en, this message translates to:
  /// **'Copy as cURL'**
  String get copyAsCurl;

  /// No description provided for @closeConnection.
  ///
  /// In en, this message translates to:
  /// **'Close connection'**
  String get closeConnection;

  /// No description provided for @copyHost.
  ///
  /// In en, this message translates to:
  /// **'Copy host'**
  String get copyHost;

  /// No description provided for @copyDestination.
  ///
  /// In en, this message translates to:
  /// **'Copy destination'**
  String get copyDestination;

  /// No description provided for @copyRequest.
  ///
  /// In en, this message translates to:
  /// **'Copy request'**
  String get copyRequest;

  /// No description provided for @copyResponse.
  ///
  /// In en, this message translates to:
  /// **'Copy response'**
  String get copyResponse;

  /// No description provided for @copyResponseBody.
  ///
  /// In en, this message translates to:
  /// **'Copy response body'**
  String get copyResponseBody;

  /// No description provided for @httpBodyProtobufGuess.
  ///
  /// In en, this message translates to:
  /// **'Read as Protobuf without its schema: field numbers only, and the types are guesses.'**
  String get httpBodyProtobufGuess;

  /// No description provided for @exportHar.
  ///
  /// In en, this message translates to:
  /// **'Export HAR'**
  String get exportHar;

  /// No description provided for @mitmAddRejectRule.
  ///
  /// In en, this message translates to:
  /// **'Add a reject rule'**
  String get mitmAddRejectRule;

  /// No description provided for @mitmAddMapLocalRule.
  ///
  /// In en, this message translates to:
  /// **'Add a map local rule'**
  String get mitmAddMapLocalRule;

  /// No description provided for @httpExportPrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Contains private data'**
  String get httpExportPrivateTitle;

  /// No description provided for @httpExportPrivate.
  ///
  /// In en, this message translates to:
  /// **'A request can carry cookies, tokens, passwords and form contents. Check what you share, and with whom.'**
  String get httpExportPrivate;

  /// No description provided for @mitmRuleCopiedForStash.
  ///
  /// In en, this message translates to:
  /// **'This module is a Stash override, so the rule was copied for you to add by hand.'**
  String get mitmRuleCopiedForStash;

  /// No description provided for @binaryData.
  ///
  /// In en, this message translates to:
  /// **'Binary data'**
  String get binaryData;

  /// No description provided for @httpBodyNotKept.
  ///
  /// In en, this message translates to:
  /// **'Not recorded while memory was short.'**
  String get httpBodyNotKept;

  /// No description provided for @httpBodyTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the start of this body was recorded.'**
  String get httpBodyTruncated;

  /// No description provided for @httpBodyUndecoded.
  ///
  /// In en, this message translates to:
  /// **'Could not decode {encoding}, so this is the data as it was sent.'**
  String httpBodyUndecoded(Object encoding);

  /// No description provided for @mitmEnableTip.
  ///
  /// In en, this message translates to:
  /// **'Myntra will be able to read everything sent to the decrypted hosts, cookies and passwords included. Turn this on only for hosts you mean to rewrite.'**
  String get mitmEnableTip;

  /// No description provided for @generateCertificate.
  ///
  /// In en, this message translates to:
  /// **'Generate certificate'**
  String get generateCertificate;

  /// No description provided for @regenerateCertificate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate certificate'**
  String get regenerateCertificate;

  /// No description provided for @regenerateCertificateTip.
  ///
  /// In en, this message translates to:
  /// **'The new certificate replaces the current one, which Myntra takes out of this device\'s trusted roots where it can. Every other device that trusts the current one has to install the new one.'**
  String get regenerateCertificateTip;

  /// No description provided for @exportCertificate.
  ///
  /// In en, this message translates to:
  /// **'Export certificate'**
  String get exportCertificate;

  /// No description provided for @installCertificate.
  ///
  /// In en, this message translates to:
  /// **'Install to system'**
  String get installCertificate;

  /// No description provided for @installCertificateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Certificate installed'**
  String get installCertificateSuccess;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String validUntil(Object date);

  /// No description provided for @mitmCertificateExportTip.
  ///
  /// In en, this message translates to:
  /// **'Export it and trust it on the devices you want to decrypt.'**
  String get mitmCertificateExportTip;

  /// No description provided for @mitmTrustReady.
  ///
  /// In en, this message translates to:
  /// **'Trusted'**
  String get mitmTrustReady;

  /// No description provided for @mitmTrustUntrusted.
  ///
  /// In en, this message translates to:
  /// **'Not fully trusted'**
  String get mitmTrustUntrusted;

  /// No description provided for @mitmTrustNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get mitmTrustNotInstalled;

  /// No description provided for @mitmTrustChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get mitmTrustChecking;

  /// No description provided for @mitmCertificateAndroidReadyTip.
  ///
  /// In en, this message translates to:
  /// **'Only apps that trust user certificates, mostly browsers, are decrypted.'**
  String get mitmCertificateAndroidReadyTip;

  /// No description provided for @mitmAndroidRootDesc.
  ///
  /// In en, this message translates to:
  /// **'Without root, only apps that trust user certificates are decrypted.'**
  String get mitmAndroidRootDesc;

  /// No description provided for @mitmCertificateLinuxTip.
  ///
  /// In en, this message translates to:
  /// **'Flatpak browsers need the exported certificate imported by hand.'**
  String get mitmCertificateLinuxTip;

  /// No description provided for @mitmCertutilMissing.
  ///
  /// In en, this message translates to:
  /// **'Chrome and Firefox keep their own certificate stores, which need certutil: {command}'**
  String mitmCertutilMissing(Object command);

  /// No description provided for @mitmMissingStores.
  ///
  /// In en, this message translates to:
  /// **'Not yet in: {stores}'**
  String mitmMissingStores(Object stores);

  /// No description provided for @httpRequestsReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the requests'**
  String get httpRequestsReadFailed;

  /// No description provided for @requestBodyReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the request body'**
  String get requestBodyReadFailed;

  /// No description provided for @responseBodyReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the response body'**
  String get responseBodyReadFailed;

  /// No description provided for @mitmGrpcOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Inflates past {size} MB; shown compressed'**
  String mitmGrpcOverLimit(Object size);

  /// No description provided for @mitmUntrustedStores.
  ///
  /// In en, this message translates to:
  /// **'Installed but not trusted in: {stores}'**
  String mitmUntrustedStores(Object stores);

  /// No description provided for @mitmSystemStoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Adding the certificate to the system\'s trusted roots failed'**
  String get mitmSystemStoreFailed;

  /// No description provided for @mitmRootUntilReboot.
  ///
  /// In en, this message translates to:
  /// **'No Magisk, KernelSU or APatch was found to keep the certificate. Install it again after the device restarts.'**
  String get mitmRootUntilReboot;

  /// No description provided for @mitmRootPendingReboot.
  ///
  /// In en, this message translates to:
  /// **'The certificate takes effect after the device restarts.'**
  String get mitmRootPendingReboot;

  /// No description provided for @mitmInstallSystemCaTip.
  ///
  /// In en, this message translates to:
  /// **'Root was found, so the certificate goes into the system\'s trusted certificates as a FlClash MITM CA module for Magisk, KernelSU or APatch. Every app on this device will then trust it, and anyone holding its private key could decrypt this device\'s HTTPS traffic. To undo it, regenerate the certificate or remove the module in the root manager and restart. If root is denied, it is installed as a user certificate instead.'**
  String get mitmInstallSystemCaTip;

  /// No description provided for @mitmInstallUserCaTip.
  ///
  /// In en, this message translates to:
  /// **'No root was found, so the certificate can only be installed as a user certificate. Only apps that trust user certificates, mostly browsers, are decrypted; other apps fail on the hosts you list, so leave those hosts out. On Android 11 and later you finish the install yourself in system settings.'**
  String get mitmInstallUserCaTip;

  /// No description provided for @mitmCertificateSavedTip.
  ///
  /// In en, this message translates to:
  /// **'Saved {fileName} to Downloads. Install it in Settings under Security › Encryption & credentials › Install a certificate › CA certificate.'**
  String mitmCertificateSavedTip(Object fileName);

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @mitmRemoveOldCertificateTip.
  ///
  /// In en, this message translates to:
  /// **'Remove the old certificate, {name}, in Settings under Security › Encryption & credentials › Trusted credentials › User, then install the new one.'**
  String mitmRemoveOldCertificateTip(Object name);

  /// No description provided for @mitmOldCertificateLeftTip.
  ///
  /// In en, this message translates to:
  /// **'The old certificate, {name}, could not be removed. Remove it from the trusted roots yourself.'**
  String mitmOldCertificateLeftTip(Object name);

  /// No description provided for @mitmOldSystemCertificateLeftTip.
  ///
  /// In en, this message translates to:
  /// **'The old certificate, {name}, is still among the system\'s trusted CAs. Allow Myntra root access in your root manager and regenerate, or remove the FlClash MITM CA module there and restart.'**
  String mitmOldSystemCertificateLeftTip(Object name);

  /// No description provided for @removeCertificate.
  ///
  /// In en, this message translates to:
  /// **'Remove certificate'**
  String get removeCertificate;

  /// No description provided for @removeCertificateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Certificate removed'**
  String get removeCertificateSuccess;

  /// No description provided for @mitmSystemStoreRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Removing the certificate from the system\'s trusted roots failed'**
  String get mitmSystemStoreRemoveFailed;

  /// No description provided for @mitmRemoveInSettings.
  ///
  /// In en, this message translates to:
  /// **'Remove in Settings'**
  String get mitmRemoveInSettings;

  /// No description provided for @mitmRemoveUserCertificateTip.
  ///
  /// In en, this message translates to:
  /// **'Android doesn\'t let apps remove user certificates. Remove {name} in Settings under Security › Encryption & credentials › Trusted credentials › User.'**
  String mitmRemoveUserCertificateTip(Object name);

  /// No description provided for @mitmCannotRemove.
  ///
  /// In en, this message translates to:
  /// **'Can\'t remove'**
  String get mitmCannotRemove;

  /// No description provided for @mitmRemoveSystemCertificateTip.
  ///
  /// In en, this message translates to:
  /// **'The FlClash MITM CA root module added the certificate to the system. Allow Myntra root access in your root manager and try again, or remove the module there and restart.'**
  String get mitmRemoveSystemCertificateTip;

  /// No description provided for @mitmDecryptHost.
  ///
  /// In en, this message translates to:
  /// **'Decrypt this host'**
  String get mitmDecryptHost;

  /// No description provided for @mitmDecryptHostTip.
  ///
  /// In en, this message translates to:
  /// **'Add {host} to the hostname list? Myntra can then read what is sent to it, cookies and passwords included.'**
  String mitmDecryptHostTip(Object host);

  /// No description provided for @mitmClientRefusedCertificate.
  ///
  /// In en, this message translates to:
  /// **'The client refused the certificate. Install the CA, or exclude this host if the app pins its certificate.'**
  String get mitmClientRefusedCertificate;

  /// No description provided for @mitmExcludeHost.
  ///
  /// In en, this message translates to:
  /// **'Exclude from decryption'**
  String get mitmExcludeHost;

  /// No description provided for @mitmExcludeHostTip.
  ///
  /// In en, this message translates to:
  /// **'Add -{host} to the top of the hostname list? The host is then never decrypted.'**
  String mitmExcludeHostTip(Object host);

  /// No description provided for @urlRewrite.
  ///
  /// In en, this message translates to:
  /// **'URL rewrite'**
  String get urlRewrite;

  /// No description provided for @headerRewrite.
  ///
  /// In en, this message translates to:
  /// **'Header rewrite'**
  String get headerRewrite;

  /// No description provided for @bodyRewrite.
  ///
  /// In en, this message translates to:
  /// **'Body rewrite'**
  String get bodyRewrite;

  /// No description provided for @mapLocal.
  ///
  /// In en, this message translates to:
  /// **'Map local'**
  String get mapLocal;

  /// No description provided for @requestBodyMock.
  ///
  /// In en, this message translates to:
  /// **'Request body mock'**
  String get requestBodyMock;

  /// No description provided for @clientSourceAddress.
  ///
  /// In en, this message translates to:
  /// **'Client addresses'**
  String get clientSourceAddress;

  /// No description provided for @skipVerifyHostname.
  ///
  /// In en, this message translates to:
  /// **'Hosts without certificate checks'**
  String get skipVerifyHostname;

  /// No description provided for @mitmModules.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get mitmModules;

  /// No description provided for @mitmModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get mitmModule;

  /// No description provided for @mitmModuleInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a Surge module, a Loon plugin, a Quantumult X snippet or a Stash override'**
  String get mitmModuleInvalid;

  /// No description provided for @arguments.
  ///
  /// In en, this message translates to:
  /// **'Arguments'**
  String get arguments;

  /// No description provided for @mitmRoutingRules.
  ///
  /// In en, this message translates to:
  /// **'Routing rules'**
  String get mitmRoutingRules;

  /// No description provided for @mitmIgnoredLines.
  ///
  /// In en, this message translates to:
  /// **'Ignored lines'**
  String get mitmIgnoredLines;

  /// No description provided for @mitmModuleRulesDesc.
  ///
  /// In en, this message translates to:
  /// **'Matched before the profile’s rules.'**
  String get mitmModuleRulesDesc;

  /// No description provided for @mitmRequestRulesDesc.
  ///
  /// In en, this message translates to:
  /// **'URL-REGEX and USER-AGENT rules run as URL rewrites, on HTTPS only for listed hosts.'**
  String get mitmRequestRulesDesc;

  /// No description provided for @mitmModuleSystemTip.
  ///
  /// In en, this message translates to:
  /// **'Written for {system}; some lines may not match apps on this device.'**
  String mitmModuleSystemTip(Object system);

  /// No description provided for @mitmModuleRequirementTip.
  ///
  /// In en, this message translates to:
  /// **'The module requires {requirement}, which this device does not meet; it may not work as intended.'**
  String mitmModuleRequirementTip(Object requirement);

  /// No description provided for @mitmExitModules.
  ///
  /// In en, this message translates to:
  /// **'From modules: {modules}'**
  String mitmExitModules(Object modules);

  /// No description provided for @mitmModuleRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on this module?'**
  String get mitmModuleRiskTitle;

  /// No description provided for @mitmNetworkRisk.
  ///
  /// In en, this message translates to:
  /// **'While on, it overrides these network settings.'**
  String get mitmNetworkRisk;

  /// No description provided for @mitmSkipVerifyRisk.
  ///
  /// In en, this message translates to:
  /// **'Turning it on stops checking the certificates of these hosts\' servers, so a server posing as one of them goes unnoticed: {hosts}'**
  String mitmSkipVerifyRisk(Object hosts);

  /// No description provided for @mitmClientSourceRisk.
  ///
  /// In en, this message translates to:
  /// **'It decrypts only for these clients: {addresses}. With TUN on, this device\'s apps reach Myntra from the TUN\'s address, so they may be left out.'**
  String mitmClientSourceRisk(Object addresses);

  /// No description provided for @mitmClientSourceTunTip.
  ///
  /// In en, this message translates to:
  /// **'With TUN on, include its address to decrypt this device’s apps.'**
  String get mitmClientSourceTunTip;

  /// No description provided for @mitmNetworkChanges.
  ///
  /// In en, this message translates to:
  /// **'Network settings'**
  String get mitmNetworkChanges;

  /// No description provided for @mitmChangeReplace.
  ///
  /// In en, this message translates to:
  /// **'Replaced with {values}'**
  String mitmChangeReplace(Object values);

  /// No description provided for @mitmChangeInsert.
  ///
  /// In en, this message translates to:
  /// **'Adds {values} first'**
  String mitmChangeInsert(Object values);

  /// No description provided for @mitmChangeAppend.
  ///
  /// In en, this message translates to:
  /// **'Adds {values}'**
  String mitmChangeAppend(Object values);

  /// No description provided for @mitmChangeOverridesYours.
  ///
  /// In en, this message translates to:
  /// **'Goes over your setting'**
  String get mitmChangeOverridesYours;

  /// No description provided for @mitmChangeReplacedBy.
  ///
  /// In en, this message translates to:
  /// **'Overridden by the module {module}'**
  String mitmChangeReplacedBy(Object module);

  /// No description provided for @mitmSkipSection.
  ///
  /// In en, this message translates to:
  /// **'The [{section}] section is not supported'**
  String mitmSkipSection(Object section);

  /// No description provided for @mitmSkipSetting.
  ///
  /// In en, this message translates to:
  /// **'This setting is not supported'**
  String get mitmSkipSetting;

  /// No description provided for @mitmSkipScriptType.
  ///
  /// In en, this message translates to:
  /// **'This script type is not supported'**
  String get mitmSkipScriptType;

  /// No description provided for @mitmSkipRule.
  ///
  /// In en, this message translates to:
  /// **'This rule type is not supported'**
  String get mitmSkipRule;

  /// No description provided for @mitmSkipHttpRulePolicy.
  ///
  /// In en, this message translates to:
  /// **'URL-REGEX and USER-AGENT rules only take a REJECT policy'**
  String get mitmSkipHttpRulePolicy;

  /// No description provided for @mitmSkipFinalRule.
  ///
  /// In en, this message translates to:
  /// **'Module rules go first, so a final rule would hide every rule after it'**
  String get mitmSkipFinalRule;

  /// No description provided for @mitmSkipDeviceRule.
  ///
  /// In en, this message translates to:
  /// **'This rule needs device or network details Myntra cannot read'**
  String get mitmSkipDeviceRule;

  /// No description provided for @mitmSkipRequirement.
  ///
  /// In en, this message translates to:
  /// **'This line’s requirement is not met on this device'**
  String get mitmSkipRequirement;

  /// No description provided for @mitmSkipManagedCa.
  ///
  /// In en, this message translates to:
  /// **'Myntra manages the CA certificate; a module cannot change it'**
  String get mitmSkipManagedCa;

  /// No description provided for @mitmSkipProxies.
  ///
  /// In en, this message translates to:
  /// **'A module cannot change proxies or proxy groups'**
  String get mitmSkipProxies;

  /// No description provided for @mitmSkipAppOnly.
  ///
  /// In en, this message translates to:
  /// **'A feature of the app this was written for that Myntra does not have'**
  String get mitmSkipAppOnly;

  /// No description provided for @mitmSkipReflect.
  ///
  /// In en, this message translates to:
  /// **'Myntra cannot send packets back to their sender'**
  String get mitmSkipReflect;

  /// No description provided for @mitmSkipConditional.
  ///
  /// In en, this message translates to:
  /// **'Conditional rewrites are not supported'**
  String get mitmSkipConditional;

  /// No description provided for @mitmSkipSkipVerifyAll.
  ///
  /// In en, this message translates to:
  /// **'Certificate checks are not turned off for every host'**
  String get mitmSkipSkipVerifyAll;

  /// No description provided for @mitmSkipRelativeData.
  ///
  /// In en, this message translates to:
  /// **'The file this line names is not attached; use a URL or attach it'**
  String get mitmSkipRelativeData;

  /// No description provided for @mitmSkipNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Its file has not been downloaded'**
  String get mitmSkipNotDownloaded;

  /// No description provided for @mitmSkipUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This line cannot be read'**
  String get mitmSkipUnreadable;

  /// No description provided for @mitmAddLocalFile.
  ///
  /// In en, this message translates to:
  /// **'Add a local file'**
  String get mitmAddLocalFile;

  /// No description provided for @mitmNewModule.
  ///
  /// In en, this message translates to:
  /// **'New module'**
  String get mitmNewModule;

  /// No description provided for @mitmAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get mitmAttachments;

  /// No description provided for @mitmAttachmentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Lines refer to attachments by file name, as in script-path=a.js.'**
  String get mitmAttachmentsDesc;

  /// No description provided for @mitmFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than {size} MB'**
  String mitmFileTooLarge(Object size);

  /// No description provided for @mitmSkipDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turned off by an argument'**
  String get mitmSkipDisabled;

  /// No description provided for @mitmSkipEvent.
  ///
  /// In en, this message translates to:
  /// **'This event is not supported'**
  String get mitmSkipEvent;

  /// No description provided for @mitmRunScript.
  ///
  /// In en, this message translates to:
  /// **'Run now'**
  String get mitmRunScript;

  /// No description provided for @mitmScriptCron.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get mitmScriptCron;

  /// No description provided for @mitmScriptEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get mitmScriptEvent;

  /// No description provided for @mitmScriptGeneric.
  ///
  /// In en, this message translates to:
  /// **'Generic'**
  String get mitmScriptGeneric;

  /// No description provided for @mitmExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get mitmExcluded;

  /// No description provided for @mitmScriptNoOutput.
  ///
  /// In en, this message translates to:
  /// **'The script finished without output'**
  String get mitmScriptNoOutput;

  /// No description provided for @mitmScriptRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Run this module\'s scripts?'**
  String get mitmScriptRiskTitle;

  /// No description provided for @mitmModulesTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Modules turned off'**
  String get mitmModulesTurnedOff;

  /// No description provided for @mitmModuleTurnedOffDesc.
  ///
  /// In en, this message translates to:
  /// **'An update to {name} brought scripts or network changes you have not agreed to'**
  String mitmModuleTurnedOffDesc(Object name);

  /// No description provided for @mitmModulesTurnedOffDesc.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} modules got updates with scripts or network changes you have not agreed to}}'**
  String mitmModulesTurnedOffDesc(num count);

  /// No description provided for @mitmScriptRisk.
  ///
  /// In en, this message translates to:
  /// **'Its scripts read and change the traffic of the hosts they match, cookies and tokens included, and can send requests of their own. Turn it on only if you trust where it comes from. Once on, its updates take effect without asking again.'**
  String get mitmScriptRisk;

  /// No description provided for @mitmModuleUnreadableRisk.
  ///
  /// In en, this message translates to:
  /// **'The module file could not be read, so what it changes is unknown. Turn it on only if you trust where it comes from.'**
  String get mitmModuleUnreadableRisk;

  /// No description provided for @skipServerCertVerify.
  ///
  /// In en, this message translates to:
  /// **'Skip server certificate verification'**
  String get skipServerCertVerify;

  /// No description provided for @blockQuic.
  ///
  /// In en, this message translates to:
  /// **'Block QUIC'**
  String get blockQuic;

  /// No description provided for @http2.
  ///
  /// In en, this message translates to:
  /// **'HTTP/2'**
  String get http2;

  /// No description provided for @decryptUntrusted.
  ///
  /// In en, this message translates to:
  /// **'Decrypt without local trust'**
  String get decryptUntrusted;

  /// No description provided for @invalidOfCount.
  ///
  /// In en, this message translates to:
  /// **'{invalid} of {total} invalid'**
  String invalidOfCount(Object invalid, Object total);

  /// No description provided for @batchLineInputTip.
  ///
  /// In en, this message translates to:
  /// **'One item per line'**
  String get batchLineInputTip;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update'**
  String get downloadingUpdate;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get updateFailed;

  /// No description provided for @updateDownloadTest.
  ///
  /// In en, this message translates to:
  /// **'Update download test'**
  String get updateDownloadTest;

  /// No description provided for @liveStatusTest.
  ///
  /// In en, this message translates to:
  /// **'Live status cards test'**
  String get liveStatusTest;

  /// No description provided for @updateDownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Downloading the update. Follow its progress on the dashboard.'**
  String get updateDownloadStarted;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'Update ready'**
  String get updateReady;

  /// No description provided for @updateReadyTip.
  ///
  /// In en, this message translates to:
  /// **'The update has downloaded. Tap to install it.'**
  String get updateReadyTip;

  /// No description provided for @stopUpdateDownloadTip.
  ///
  /// In en, this message translates to:
  /// **'Stop downloading the update?'**
  String get stopUpdateDownloadTip;

  /// No description provided for @forceRestartCoreAsk.
  ///
  /// In en, this message translates to:
  /// **'Force restart the core?'**
  String get forceRestartCoreAsk;

  /// No description provided for @forceRestartCoreAskDesc.
  ///
  /// In en, this message translates to:
  /// **'Connections in progress will drop'**
  String get forceRestartCoreAskDesc;

  /// No description provided for @stopUpdateDownloadDesc.
  ///
  /// In en, this message translates to:
  /// **'What has downloaded is deleted'**
  String get stopUpdateDownloadDesc;

  /// No description provided for @stopDownload.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopDownload;

  /// No description provided for @updateInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed. You can download it from the release page instead.'**
  String get updateInstallFailed;

  /// No description provided for @updateNotVerified.
  ///
  /// In en, this message translates to:
  /// **'The downloaded update could not be verified.'**
  String get updateNotVerified;

  /// No description provided for @updateRestartTip.
  ///
  /// In en, this message translates to:
  /// **'Myntra closes to install the update and opens again when it is done.'**
  String get updateRestartTip;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be downloaded.'**
  String get updateDownloadFailed;

  /// No description provided for @updateFileMissing.
  ///
  /// In en, this message translates to:
  /// **'The update file is not in the release. Download it from the release page.'**
  String get updateFileMissing;

  /// No description provided for @updateRestartCountdown.
  ///
  /// In en, this message translates to:
  /// **'{version} is ready. Myntra restarts in a few seconds to install it. Tap to wait until you quit.'**
  String updateRestartCountdown(Object version);

  /// No description provided for @updateOnExitTip.
  ///
  /// In en, this message translates to:
  /// **'The update installs when you quit Myntra.'**
  String get updateOnExitTip;

  /// No description provided for @rollback.
  ///
  /// In en, this message translates to:
  /// **'Roll back'**
  String get rollback;

  /// No description provided for @rollbackTo.
  ///
  /// In en, this message translates to:
  /// **'Roll back to {version}'**
  String rollbackTo(Object version);

  /// No description provided for @rollbackConfirm.
  ///
  /// In en, this message translates to:
  /// **'Myntra closes, puts {version} back and opens again. Automatic updates skip the version you leave until a newer one is out.'**
  String rollbackConfirm(Object version);

  /// No description provided for @rollbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not roll back to the earlier version.'**
  String get rollbackFailed;

  /// No description provided for @defaultNameserverDesc.
  ///
  /// In en, this message translates to:
  /// **'Resolves the hostnames of the other DNS servers. Use IP addresses only.'**
  String get defaultNameserverDesc;

  /// No description provided for @nameserverDesc.
  ///
  /// In en, this message translates to:
  /// **'The default DNS servers, such as 223.5.5.5, tls://1.1.1.1 or https://dns.google/dns-query.'**
  String get nameserverDesc;

  /// No description provided for @fallbackDesc.
  ///
  /// In en, this message translates to:
  /// **'Used instead of Nameserver when the fallback filter treats its answer as polluted.'**
  String get fallbackDesc;

  /// No description provided for @proxyServerNameserverDesc.
  ///
  /// In en, this message translates to:
  /// **'Resolves proxy server hostnames only.'**
  String get proxyServerNameserverDesc;

  /// No description provided for @proxyServerNameserverPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'Matching proxy server hostnames use the DNS server given here instead of Proxy Server Nameserver.'**
  String get proxyServerNameserverPolicyDesc;

  /// No description provided for @directNameserverDesc.
  ///
  /// In en, this message translates to:
  /// **'Resolves domains for connections that go direct.'**
  String get directNameserverDesc;

  /// No description provided for @nameserverPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'Matching domains use the DNS server given here instead of Nameserver and Fallback.'**
  String get nameserverPolicyDesc;

  /// No description provided for @fakeipFilterDesc.
  ///
  /// In en, this message translates to:
  /// **'These domains get real IPs instead of Fake-IPs. In whitelist mode, only they get Fake-IPs.'**
  String get fakeipFilterDesc;

  /// No description provided for @fallbackFilterGeositeDesc.
  ///
  /// In en, this message translates to:
  /// **'Domains in these GeoSite categories are resolved by Fallback directly.'**
  String get fallbackFilterGeositeDesc;

  /// No description provided for @fallbackFilterIpcidrDesc.
  ///
  /// In en, this message translates to:
  /// **'When Nameserver returns an IP in these ranges, the Fallback answer is used.'**
  String get fallbackFilterIpcidrDesc;

  /// No description provided for @fallbackFilterDomainDesc.
  ///
  /// In en, this message translates to:
  /// **'These domains are resolved by Fallback directly.'**
  String get fallbackFilterDomainDesc;

  /// No description provided for @liveStatus.
  ///
  /// In en, this message translates to:
  /// **'Live status'**
  String get liveStatus;

  /// No description provided for @coreStopped.
  ///
  /// In en, this message translates to:
  /// **'Core stopped'**
  String get coreStopped;

  /// No description provided for @coreStoppedDesc.
  ///
  /// In en, this message translates to:
  /// **'The app lost its connection to the core'**
  String get coreStoppedDesc;

  /// No description provided for @coreStoppedWithReason.
  ///
  /// In en, this message translates to:
  /// **'The app lost its connection to the core: {reason}'**
  String coreStoppedWithReason(Object reason);

  /// No description provided for @mixedPortReset.
  ///
  /// In en, this message translates to:
  /// **'The mixed port cannot be {value}, so it was set back to {port}'**
  String mixedPortReset(Object value, Object port);

  /// No description provided for @restartCore.
  ///
  /// In en, this message translates to:
  /// **'Restart core'**
  String get restartCore;

  /// No description provided for @installUpdate.
  ///
  /// In en, this message translates to:
  /// **'Install update'**
  String get installUpdate;

  /// No description provided for @liveStatusPosition.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String liveStatusPosition(Object index, Object count);

  /// No description provided for @coreStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting core'**
  String get coreStarting;

  /// No description provided for @coreStartingDesc.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the core'**
  String get coreStartingDesc;

  /// No description provided for @coreRunning.
  ///
  /// In en, this message translates to:
  /// **'Core running'**
  String get coreRunning;

  /// No description provided for @coreRunningDesc.
  ///
  /// In en, this message translates to:
  /// **'The app is connected to the core'**
  String get coreRunningDesc;

  /// No description provided for @forceRestartCore.
  ///
  /// In en, this message translates to:
  /// **'Force restart'**
  String get forceRestartCore;

  /// No description provided for @vpnPermissionNotGranted.
  ///
  /// In en, this message translates to:
  /// **'VPN permission was not granted, so the VPN did not start. An always-on VPN set for another app also blocks it.'**
  String get vpnPermissionNotGranted;

  /// No description provided for @vpnServiceStartFailed.
  ///
  /// In en, this message translates to:
  /// **'The VPN service could not start.'**
  String get vpnServiceStartFailed;

  /// No description provided for @requestPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get requestPath;

  /// No description provided for @statusCode.
  ///
  /// In en, this message translates to:
  /// **'Status code'**
  String get statusCode;

  /// No description provided for @contentKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get contentKind;

  /// No description provided for @httpRewritten.
  ///
  /// In en, this message translates to:
  /// **'Rewritten'**
  String get httpRewritten;

  /// No description provided for @httpAnswerReject.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get httpAnswerReject;

  /// No description provided for @httpAnswerRedirect.
  ///
  /// In en, this message translates to:
  /// **'Redirected'**
  String get httpAnswerRedirect;

  /// No description provided for @httpAnswerScript.
  ///
  /// In en, this message translates to:
  /// **'Script response'**
  String get httpAnswerScript;

  /// No description provided for @httpBodyText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get httpBodyText;

  /// No description provided for @httpBodyImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get httpBodyImage;

  /// No description provided for @regexReplace.
  ///
  /// In en, this message translates to:
  /// **'Regex replace'**
  String get regexReplace;

  /// No description provided for @owningConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get owningConnection;

  /// No description provided for @selectHttpRequest.
  ///
  /// In en, this message translates to:
  /// **'Select a request'**
  String get selectHttpRequest;

  /// No description provided for @selectHttpRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Its request, response and timing appear here'**
  String get selectHttpRequestHint;

  /// No description provided for @httpConditionShows.
  ///
  /// In en, this message translates to:
  /// **'Requests shown: {count}'**
  String httpConditionShows(String count);

  /// No description provided for @httpConditionValuesIn.
  ///
  /// In en, this message translates to:
  /// **'{field} in the list'**
  String httpConditionValuesIn(String field);

  /// No description provided for @httpConditionTip.
  ///
  /// In en, this message translates to:
  /// **'Conditions on one field match any of them, on different fields all.'**
  String get httpConditionTip;

  /// No description provided for @guardProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get guardProtected;

  /// No description provided for @guardBlocked.
  ///
  /// In en, this message translates to:
  /// **'All traffic blocked'**
  String get guardBlocked;

  /// No description provided for @guardExposed.
  ///
  /// In en, this message translates to:
  /// **'Protection failed'**
  String get guardExposed;

  /// No description provided for @guardOff.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get guardOff;

  /// No description provided for @protection.
  ///
  /// In en, this message translates to:
  /// **'Protection'**
  String get protection;

  /// No description provided for @routing.
  ///
  /// In en, this message translates to:
  /// **'Routing'**
  String get routing;

  /// No description provided for @routingGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get routingGlobal;

  /// No description provided for @routingChinaDirect.
  ///
  /// In en, this message translates to:
  /// **'China direct'**
  String get routingChinaDirect;

  /// No description provided for @serverNode.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get serverNode;

  /// No description provided for @noServers.
  ///
  /// In en, this message translates to:
  /// **'No servers yet.'**
  String get noServers;

  /// No description provided for @mintyxDeploy.
  ///
  /// In en, this message translates to:
  /// **'Deploy with Mintyx'**
  String get mintyxDeploy;

  /// No description provided for @mintyxDeployHint.
  ///
  /// In en, this message translates to:
  /// **'No server yet? Mintyx deploys one on your own VPS in one click and adds it here when it\'s done. Keep Myntra open while it deploys, as the deployer adds the server on this computer directly.'**
  String get mintyxDeployHint;

  /// No description provided for @guardProtectedDesc.
  ///
  /// In en, this message translates to:
  /// **'Traffic can only leave through the tunnel.'**
  String get guardProtectedDesc;

  /// No description provided for @guardBlockedDesc.
  ///
  /// In en, this message translates to:
  /// **'The tunnel isn\'t ready, so everything is held back.'**
  String get guardBlockedDesc;

  /// No description provided for @guardExposedDesc.
  ///
  /// In en, this message translates to:
  /// **'The kill switch isn\'t working. Traffic may bypass the tunnel. Programs can see your real IP.'**
  String get guardExposedDesc;

  /// No description provided for @localProxyUnprotectedDesc.
  ///
  /// In en, this message translates to:
  /// **'No kill switch here: only programs set to use this proxy go through the server. Everything else connects directly and shows your real IP.'**
  String get localProxyUnprotectedDesc;

  /// No description provided for @guardOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Once connected, all traffic can only leave through the tunnel.'**
  String get guardOffDesc;

  /// No description provided for @guardOffUnprotectedDesc.
  ///
  /// In en, this message translates to:
  /// **'Myntra isn\'t carrying traffic, so it may go out directly, outside the tunnel. Connect to protect it again, or pause protection if you mean to go direct.'**
  String get guardOffUnprotectedDesc;

  /// No description provided for @pauseProtection.
  ///
  /// In en, this message translates to:
  /// **'Pause protection'**
  String get pauseProtection;

  /// No description provided for @pauseProtectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause protection?'**
  String get pauseProtectionTitle;

  /// No description provided for @pauseProtectionDesc.
  ///
  /// In en, this message translates to:
  /// **'While paused, Myntra blocks nothing, not even at startup: traffic goes out directly and your real IP shows. Turn it off or connect to resume. Otherwise, after startup only devices on the LAN allowlist are reachable until Myntra takes over.'**
  String get pauseProtectionDesc;

  /// No description provided for @pauseProtectionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Myntra disconnects and lifts every block, including the one at startup. All traffic then goes out over your local network, and your real IP may be exposed.'**
  String get pauseProtectionConfirm;

  /// No description provided for @pauseProtectionFailed.
  ///
  /// In en, this message translates to:
  /// **'The block could not be lifted. Try again; if it still fails, reinstall Myntra and pause again.'**
  String get pauseProtectionFailed;

  /// No description provided for @exitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit Myntra?'**
  String get exitConfirmTitle;

  /// No description provided for @exitConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Once Myntra quits, traffic goes out directly instead of through the proxy until the computer restarts, and your real IP may be exposed. Keep Myntra running to stay protected.'**
  String get exitConfirmMessage;

  /// No description provided for @pauseProtectionAdminPrompt.
  ///
  /// In en, this message translates to:
  /// **'Myntra needs an administrator password to pause protection.'**
  String get pauseProtectionAdminPrompt;

  /// No description provided for @pauseProtectionNeedsAdmin.
  ///
  /// In en, this message translates to:
  /// **'Protection is still on: pausing it needs administrator approval.'**
  String get pauseProtectionNeedsAdmin;

  /// No description provided for @strictMode.
  ///
  /// In en, this message translates to:
  /// **'Strict mode'**
  String get strictMode;

  /// No description provided for @strictModeDesc.
  ///
  /// In en, this message translates to:
  /// **'In strict mode, nothing goes online while Myntra isn\'t connected. Only an administrator can let traffic out or turn strict mode off.'**
  String get strictModeDesc;

  /// No description provided for @strictModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on strict mode?'**
  String get strictModeTitle;

  /// No description provided for @strictModeConfirm.
  ///
  /// In en, this message translates to:
  /// **'From now on, nothing reaches the internet while Myntra isn\'t connected, after a restart too. Disconnecting or quitting can keep the block without an administrator; letting traffic out without Myntra, or turning strict mode off, needs one. Pausing protection is unavailable. Only these local networks stay reachable, and strict mode never widens them: {lan}. On a Mac, turn strict mode off before you delete Myntra.'**
  String strictModeConfirm(Object lan);

  /// No description provided for @strictModeNoLan.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get strictModeNoLan;

  /// No description provided for @strictModeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Strict mode needs Myntra\'s core to have administrator rights. Tap to authorize it, then turn strict mode on again.'**
  String get strictModeUnavailable;

  /// No description provided for @strictModeOffAdminPrompt.
  ///
  /// In en, this message translates to:
  /// **'Myntra needs an administrator password to turn strict mode off.'**
  String get strictModeOffAdminPrompt;

  /// No description provided for @coreAuthorizePrompt.
  ///
  /// In en, this message translates to:
  /// **'Myntra needs an administrator password so its kill switch can protect this Mac.'**
  String get coreAuthorizePrompt;

  /// No description provided for @reauthorizeCore.
  ///
  /// In en, this message translates to:
  /// **'Authorize again'**
  String get reauthorizeCore;

  /// No description provided for @coreNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'Myntra\'s core doesn\'t have administrator rights. Choose Authorize again and follow the system prompt.'**
  String get coreNotAuthorized;

  /// No description provided for @coreNeedsAdminAccount.
  ///
  /// In en, this message translates to:
  /// **'Protection needs an administrator account. Make this account an administrator or log in as one, then exit Myntra and open it again.'**
  String get coreNeedsAdminAccount;

  /// No description provided for @coreNeedsApplicationsFolder.
  ///
  /// In en, this message translates to:
  /// **'Exit Myntra, move it to the Applications folder, then open it from there so it can protect this Mac.'**
  String get coreNeedsApplicationsFolder;

  /// No description provided for @allowDirectAdminPrompt.
  ///
  /// In en, this message translates to:
  /// **'Myntra needs an administrator password to let this computer go online without Myntra until Myntra connects or starts again, or the computer restarts.'**
  String get allowDirectAdminPrompt;

  /// No description provided for @strictNeedsAdmin.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed: in strict mode this needs administrator approval.'**
  String get strictNeedsAdmin;

  /// No description provided for @guardHeld.
  ///
  /// In en, this message translates to:
  /// **'Blocked until you connect'**
  String get guardHeld;

  /// No description provided for @guardHeldDesc.
  ///
  /// In en, this message translates to:
  /// **'Strict mode lets nothing out while Myntra isn\'t connected.'**
  String get guardHeldDesc;

  /// No description provided for @allowDirect.
  ///
  /// In en, this message translates to:
  /// **'Allow direct access…'**
  String get allowDirect;

  /// No description provided for @guardAllowedUntilRestart.
  ///
  /// In en, this message translates to:
  /// **'Direct access allowed'**
  String get guardAllowedUntilRestart;

  /// No description provided for @guardAllowedDesc.
  ///
  /// In en, this message translates to:
  /// **'An administrator let this computer go online without Myntra until Myntra connects or starts again, or the computer restarts.'**
  String get guardAllowedDesc;

  /// No description provided for @strictDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect?'**
  String get strictDisconnectTitle;

  /// No description provided for @strictDisconnectMessage.
  ///
  /// In en, this message translates to:
  /// **'Strict mode is on. Once disconnected, this computer stays offline unless an administrator allows direct access.'**
  String get strictDisconnectMessage;

  /// No description provided for @strictDisconnectKeepBlocked.
  ///
  /// In en, this message translates to:
  /// **'Disconnect, stay offline'**
  String get strictDisconnectKeepBlocked;

  /// No description provided for @strictDisconnectAllow.
  ///
  /// In en, this message translates to:
  /// **'Disconnect and allow direct access…'**
  String get strictDisconnectAllow;

  /// No description provided for @strictQuitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit Myntra?'**
  String get strictQuitTitle;

  /// No description provided for @strictQuitMessage.
  ///
  /// In en, this message translates to:
  /// **'Strict mode is on. Once Myntra quits, this computer stays offline unless an administrator allows direct access.'**
  String get strictQuitMessage;

  /// No description provided for @strictQuitKeepBlocked.
  ///
  /// In en, this message translates to:
  /// **'Quit, stay offline'**
  String get strictQuitKeepBlocked;

  /// No description provided for @strictQuitAllow.
  ///
  /// In en, this message translates to:
  /// **'Quit and allow direct access…'**
  String get strictQuitAllow;

  /// No description provided for @allowDirectFailed.
  ///
  /// In en, this message translates to:
  /// **'Direct access wasn\'t allowed, so this computer stays offline. Try Allow direct access again.'**
  String get allowDirectFailed;

  /// No description provided for @strictPauseBlocked.
  ///
  /// In en, this message translates to:
  /// **'Pausing is unavailable in strict mode. Turn strict mode off first.'**
  String get strictPauseBlocked;

  /// No description provided for @strictLanRefused.
  ///
  /// In en, this message translates to:
  /// **'Strict mode reaches only the local networks it was turned on with. Not added: {entries}'**
  String strictLanRefused(Object entries);

  /// No description provided for @lanAllowList.
  ///
  /// In en, this message translates to:
  /// **'LAN allowlist'**
  String get lanAllowList;

  /// No description provided for @lanAllowListDesc.
  ///
  /// In en, this message translates to:
  /// **'Devices on your local network are blocked too. Add the ones you use, such as a NAS at 192.168.1.10 or a whole subnet like 192.168.1.0/24. Finding screen casting targets, AirPlay devices and printers also needs 224.0.0.251 and 239.255.255.250, and AirDrop needs fe80::/10. Allowing the router, or a subnet that includes it, also lets programs ask it for your real public IP.'**
  String get lanAllowListDesc;

  /// No description provided for @lanAllowListInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a local network address or subnet, such as 192.168.1.10 or 192.168.1.0/24'**
  String get lanAllowListInvalid;

  /// No description provided for @allowAnyway.
  ///
  /// In en, this message translates to:
  /// **'Allow anyway'**
  String get allowAnyway;

  /// No description provided for @lanAllowRouterConfirm.
  ///
  /// In en, this message translates to:
  /// **'{entries} includes your router {router}. Any program on this computer could then ask the router for your real public IP, outside the protection. Allow it anyway?'**
  String lanAllowRouterConfirm(String entries, String router);

  /// No description provided for @lanAllowSubnetConfirm.
  ///
  /// In en, this message translates to:
  /// **'{entries} is a whole subnet. If it holds a router, here or on a network you join later, any program on this computer could ask that router for your real public IP. Allow it anyway?'**
  String lanAllowSubnetConfirm(String entries);

  /// No description provided for @wslRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart WSL'**
  String get wslRestart;

  /// No description provided for @wslRestartMessage.
  ///
  /// In en, this message translates to:
  /// **'WSL may still be running with its old networking, which gets around the protection whenever the tunnel is down, such as when Myntra closes unexpectedly. After a restart, Windows carries its traffic and it is protected like any other program. Restarting ends every program running in WSL. If WSL has no network after the restart, update it with wsl --update.'**
  String get wslRestartMessage;

  /// No description provided for @wslRestartPending.
  ///
  /// In en, this message translates to:
  /// **'WSL is taking a while to stop and keeps its old networking until it restarts. Myntra asks again the next time it connects.'**
  String get wslRestartPending;

  /// No description provided for @wslOutdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Update WSL'**
  String get wslOutdatedTitle;

  /// No description provided for @wslOutdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'The WSL on this computer is too old for Myntra to cover, so programs in WSL 2 can get around the protection and expose your real IP. Run wsl --update to update it, then wsl --shutdown to restart it.'**
  String get wslOutdatedMessage;

  /// No description provided for @protectionPaused.
  ///
  /// In en, this message translates to:
  /// **'Protection paused'**
  String get protectionPaused;

  /// No description provided for @protectionPausedDesc.
  ///
  /// In en, this message translates to:
  /// **'Traffic goes out directly, even after a restart. Connect to resume protection.'**
  String get protectionPausedDesc;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @concordDisconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting…'**
  String get concordDisconnecting;

  /// No description provided for @concordConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Concord could not complete the operation.'**
  String get concordConnectionFailed;

  /// No description provided for @concordSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'The Concord session ended unexpectedly.'**
  String get concordSessionEnded;

  /// No description provided for @concordFixtureMode.
  ///
  /// In en, this message translates to:
  /// **'Synthetic development data — no network traffic'**
  String get concordFixtureMode;

  /// No description provided for @concordManualProxyOnly.
  ///
  /// In en, this message translates to:
  /// **'Only apps configured to use the proxy manually are supported. Import again after quitting.'**
  String get concordManualProxyOnly;

  /// No description provided for @exitAddress.
  ///
  /// In en, this message translates to:
  /// **'Exit {address}'**
  String exitAddress(String address);

  /// No description provided for @exitChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the exit address'**
  String get exitChecking;

  /// No description provided for @exitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the exit address'**
  String get exitUnavailable;

  /// No description provided for @currentNode.
  ///
  /// In en, this message translates to:
  /// **'Node {name}'**
  String currentNode(String name);

  /// No description provided for @udpVia.
  ///
  /// In en, this message translates to:
  /// **'UDP via {name}'**
  String udpVia(String name);

  /// No description provided for @udpBlocked.
  ///
  /// In en, this message translates to:
  /// **'UDP blocked: this server has no hy2'**
  String get udpBlocked;

  /// No description provided for @udpPairHint.
  ///
  /// In en, this message translates to:
  /// **'The hy2 node must use the same server address as naive.'**
  String get udpPairHint;

  /// No description provided for @addServer.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get addServer;

  /// No description provided for @addServerHint.
  ///
  /// In en, this message translates to:
  /// **'Paste share links (naive+https://, naive+quic://, hysteria2://) or subscription URLs, one per line'**
  String get addServerHint;

  /// No description provided for @addServerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Paste a link first'**
  String get addServerEmpty;

  /// No description provided for @serverLinksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server link} other{{count} server links}}'**
  String serverLinksCount(int count);

  /// No description provided for @subscriptionUrlsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription} other{{count} subscriptions}}'**
  String subscriptionUrlsCount(int count);

  /// No description provided for @unreadableLinesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line isn\'t a link} other{{count} lines aren\'t links}}'**
  String unreadableLinesCount(int count);

  /// No description provided for @protocolAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get protocolAll;

  /// No description provided for @nodeUsed.
  ///
  /// In en, this message translates to:
  /// **'Used {size}'**
  String nodeUsed(String size);

  /// No description provided for @resetNodeUsage.
  ///
  /// In en, this message translates to:
  /// **'Reset used traffic'**
  String get resetNodeUsage;

  /// No description provided for @resetAllNodeUsage.
  ///
  /// In en, this message translates to:
  /// **'Reset traffic of all servers'**
  String get resetAllNodeUsage;

  /// No description provided for @nodeWarningHint.
  ///
  /// In en, this message translates to:
  /// **'On this server, {service} leaves from the server\'s own IP, not the fixed exit.'**
  String nodeWarningHint(String service);

  /// No description provided for @setTrafficQuota.
  ///
  /// In en, this message translates to:
  /// **'Set traffic quota'**
  String get setTrafficQuota;

  /// No description provided for @quotaResetDay.
  ///
  /// In en, this message translates to:
  /// **'Reset day of the month (1–31)'**
  String get quotaResetDay;

  /// No description provided for @quotaLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly traffic (GB)'**
  String get quotaLimit;

  /// No description provided for @quotaResetDayInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a day from 1 to 31'**
  String get quotaResetDayInvalid;

  /// No description provided for @quotaLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above 0'**
  String get quotaLimitInvalid;

  /// No description provided for @quotaUsed.
  ///
  /// In en, this message translates to:
  /// **'Used {used} / {limit} GB'**
  String quotaUsed(String used, String limit);

  /// No description provided for @quotaResetsIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day to reset} other{{days} days to reset}}'**
  String quotaResetsIn(int days);

  /// No description provided for @quotaLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'This device only'**
  String get quotaLocalOnly;

  /// No description provided for @quotaLocalOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Counts only what this computer sends through Myntra. Other devices are not counted, and your provider may bill differently: some count both directions, some count double.'**
  String get quotaLocalOnlyDesc;

  /// No description provided for @homeTipPurpose.
  ///
  /// In en, this message translates to:
  /// **'Myntra is built for computers that run AI agents: while it is connected, every connection either goes through the proxy or is blocked outright, and neither agents nor other programs can get around it.'**
  String get homeTipPurpose;

  /// No description provided for @homeTipPurposeLanBlocked.
  ///
  /// In en, this message translates to:
  /// **'{purpose} Devices on your local network are blocked by default as well: the router\'s admin page, NAS and shared folders, printers, screen casting and AirPlay. To use one, add it to the LAN allowlist in Settings › General, which says what to add.'**
  String homeTipPurposeLanBlocked(String purpose);

  /// No description provided for @homeTipPurposeWithWsl.
  ///
  /// In en, this message translates to:
  /// **'{purpose} WSL 2 is covered too: Windows carries its traffic, so ping does not work inside WSL.'**
  String homeTipPurposeWithWsl(String purpose);

  /// No description provided for @homeTipPurposeWslOutdated.
  ///
  /// In en, this message translates to:
  /// **'{purpose} The WSL on this computer is too old to be covered: programs in WSL 2 can get around the protection until you update it with wsl --update.'**
  String homeTipPurposeWslOutdated(String purpose);

  /// No description provided for @homeTipRouting.
  ///
  /// In en, this message translates to:
  /// **'Global: all traffic is forced through the proxy.\nChina direct: local apps use your local network, such as WeChat, KakaoTalk, Naver, VK and Yandex in Russia, Rubika and Digikala in Iran; everything else goes through the proxy.'**
  String get homeTipRouting;

  /// No description provided for @homeTipServers.
  ///
  /// In en, this message translates to:
  /// **'Paste a share link to add a server, or import a subscription in Profiles. Tap a server to switch to it.'**
  String get homeTipServers;

  /// No description provided for @homeTipNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get homeTipNext;

  /// No description provided for @homeTipSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get homeTipSkip;

  /// No description provided for @homeTipDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get homeTipDone;

  /// No description provided for @showHomeTipsAgain.
  ///
  /// In en, this message translates to:
  /// **'Show the tips again'**
  String get showHomeTipsAgain;

  /// No description provided for @panelServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get panelServers;

  /// No description provided for @mintyxPanel.
  ///
  /// In en, this message translates to:
  /// **'Mintyx panel'**
  String get mintyxPanel;

  /// No description provided for @addPanelServer.
  ///
  /// In en, this message translates to:
  /// **'Add Mintyx panel'**
  String get addPanelServer;

  /// No description provided for @addPanelServerHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the connection code from the panel, or enter its address and API token.'**
  String get addPanelServerHint;

  /// No description provided for @panelNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get panelNameHint;

  /// No description provided for @panelAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Address, https://…'**
  String get panelAddressHint;

  /// No description provided for @panelTokenHint.
  ///
  /// In en, this message translates to:
  /// **'API token, mtx_…'**
  String get panelTokenHint;

  /// No description provided for @panelPinnedCertificate.
  ///
  /// In en, this message translates to:
  /// **'Pinned certificate, SHA-256: {fingerprint}'**
  String panelPinnedCertificate(String fingerprint);

  /// No description provided for @panelPlainHttpWarning.
  ///
  /// In en, this message translates to:
  /// **'Plain HTTP: the token and everything the panel sends travel unencrypted.'**
  String get panelPlainHttpWarning;

  /// No description provided for @panelTrustCertificate.
  ///
  /// In en, this message translates to:
  /// **'Trust this certificate?'**
  String get panelTrustCertificate;

  /// No description provided for @panelTrustCertificateDesc.
  ///
  /// In en, this message translates to:
  /// **'The system does not trust the certificate of {host}. Trust it only if this SHA-256 fingerprint matches the one on your server:\n\n{fingerprint}'**
  String panelTrustCertificateDesc(String host, String fingerprint);

  /// No description provided for @trust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get trust;

  /// No description provided for @panelReplaceCertificate.
  ///
  /// In en, this message translates to:
  /// **'Replace the certificate?'**
  String get panelReplaceCertificate;

  /// No description provided for @panelReplaceCertificateDesc.
  ///
  /// In en, this message translates to:
  /// **'The panel “{name}” was added with another certificate. Replace it only if you changed the panel\'s certificate yourself. Otherwise someone may be trying to intercept the connection.\n\nNow: {current}\nNew: {next}'**
  String panelReplaceCertificateDesc(String name, String current, String next);

  /// No description provided for @panelSystemTrust.
  ///
  /// In en, this message translates to:
  /// **'any certificate the system trusts'**
  String get panelSystemTrust;

  /// No description provided for @panelLinkNotPanel.
  ///
  /// In en, this message translates to:
  /// **'Not a Mintyx panel connection code'**
  String get panelLinkNotPanel;

  /// No description provided for @panelLinkInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter the panel\'s http:// or https:// address'**
  String get panelLinkInvalidUrl;

  /// No description provided for @panelLinkInvalidToken.
  ///
  /// In en, this message translates to:
  /// **'The API token starts with mtx_'**
  String get panelLinkInvalidToken;

  /// No description provided for @panelLinkInvalidFingerprint.
  ///
  /// In en, this message translates to:
  /// **'The certificate fingerprint should be 64 hexadecimal characters'**
  String get panelLinkInvalidFingerprint;

  /// No description provided for @panelCertificateChanged.
  ///
  /// In en, this message translates to:
  /// **'The panel\'s certificate is not the one it was added with. If it was renewed, add the panel again with a new connection code.'**
  String get panelCertificateChanged;

  /// No description provided for @panelCertificateUntrusted.
  ///
  /// In en, this message translates to:
  /// **'The panel\'s certificate is not trusted'**
  String get panelCertificateUntrusted;

  /// No description provided for @panelNotMintyx.
  ///
  /// In en, this message translates to:
  /// **'No Mintyx panel answered at this address'**
  String get panelNotMintyx;

  /// No description provided for @panelUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The panel rejected the token; it may have been revoked'**
  String get panelUnauthorized;

  /// No description provided for @panelReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This token is read-only'**
  String get panelReadOnly;

  /// No description provided for @panelRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests; try again shortly'**
  String get panelRateLimited;

  /// No description provided for @panelRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'The panel refused the request (HTTP {status})'**
  String panelRequestFailed(int status);

  /// No description provided for @panelTokenMissing.
  ///
  /// In en, this message translates to:
  /// **'This device no longer holds the token for this panel; add it again'**
  String get panelTokenMissing;

  /// No description provided for @panelSecretStoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The system credential store could not be used'**
  String get panelSecretStoreFailed;

  /// No description provided for @panelUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Unreachable'**
  String get panelUnreachable;

  /// No description provided for @panelNeedsPairing.
  ///
  /// In en, this message translates to:
  /// **'Needs pairing again'**
  String get panelNeedsPairing;

  /// No description provided for @panelNeedsPairingSsh.
  ///
  /// In en, this message translates to:
  /// **'Open the Mintyx deployer, connect to this server (address {host}, SSH port {port}), choose Myntra as the client, tick “Re-pair only” and click “Deploy”. The accounts and lines on the server stay as they are.'**
  String panelNeedsPairingSsh(String host, String port);

  /// No description provided for @mintyxGetDeployer.
  ///
  /// In en, this message translates to:
  /// **'Get the Mintyx deployer'**
  String get mintyxGetDeployer;

  /// No description provided for @panelRepairTerminal.
  ///
  /// In en, this message translates to:
  /// **'If you use a terminal, you can run this on this computer instead:'**
  String get panelRepairTerminal;

  /// No description provided for @panelNeedsPairingDirect.
  ///
  /// In en, this message translates to:
  /// **'Create a new connection code in the panel, then add the server again.'**
  String get panelNeedsPairingDirect;

  /// No description provided for @panelConnectionConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get panelConnectionConnected;

  /// No description provided for @panelConnectionReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get panelConnectionReconnecting;

  /// No description provided for @panelConnectionDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get panelConnectionDisconnected;

  /// No description provided for @panelConnectionReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get panelConnectionReconnect;

  /// No description provided for @panelConnectionLastError.
  ///
  /// In en, this message translates to:
  /// **'Last error'**
  String get panelConnectionLastError;

  /// No description provided for @panelRestoreAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server was added back.} other{{count} servers were added back.}}'**
  String panelRestoreAdded(int count);

  /// No description provided for @panelRestoreRefilled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server already on this computer got its missing pairing back.} other{{count} servers already on this computer got their missing pairings back.}}'**
  String panelRestoreRefilled(int count);

  /// No description provided for @panelRestoreReplaced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server already on this computer had a pairing that stopped working, so the one in the backup replaced it.} other{{count} servers already on this computer had pairings that stopped working, so the ones in the backup replaced them.}}'**
  String panelRestoreReplaced(int count);

  /// No description provided for @panelRestoreWorking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of them works.} other{{count} of them work.}}'**
  String panelRestoreWorking(int count);

  /// No description provided for @panelRestoreKept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server was already on this computer and was left as it was.} other{{count} servers were already on this computer and were left as they were.}}'**
  String panelRestoreKept(int count);

  /// No description provided for @panelRestoreNewer.
  ///
  /// In en, this message translates to:
  /// **'The servers in this backup come from a newer version of Myntra and were not restored. Update Myntra, then restore again.'**
  String get panelRestoreNewer;

  /// No description provided for @panelRestoreUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Part of the server pairings in this backup could not be read and was left out.'**
  String get panelRestoreUnreadable;

  /// No description provided for @xrayRunning.
  ///
  /// In en, this message translates to:
  /// **'Xray running'**
  String get xrayRunning;

  /// No description provided for @xrayStopped.
  ///
  /// In en, this message translates to:
  /// **'Xray stopped'**
  String get xrayStopped;

  /// No description provided for @panelXrayRestartingOften.
  ///
  /// In en, this message translates to:
  /// **'Xray keeps restarting'**
  String get panelXrayRestartingOften;

  /// No description provided for @panelServerLinesIssue.
  ///
  /// In en, this message translates to:
  /// **'{verdict}: {lines}'**
  String panelServerLinesIssue(String verdict, String lines);

  /// No description provided for @panelServersOk.
  ///
  /// In en, this message translates to:
  /// **'{count} OK'**
  String panelServersOk(int count);

  /// No description provided for @panelServersNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 needs attention} other{{count} need attention}}'**
  String panelServersNeedAttention(int count);

  /// No description provided for @panelUngrouped.
  ///
  /// In en, this message translates to:
  /// **'Ungrouped'**
  String get panelUngrouped;

  /// No description provided for @panelMoveToGroup.
  ///
  /// In en, this message translates to:
  /// **'Move to group'**
  String get panelMoveToGroup;

  /// No description provided for @panelNewGroup.
  ///
  /// In en, this message translates to:
  /// **'New group…'**
  String get panelNewGroup;

  /// No description provided for @panelGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get panelGroupName;

  /// No description provided for @panelRemoveFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get panelRemoveFromGroup;

  /// No description provided for @panelAllVisitors.
  ///
  /// In en, this message translates to:
  /// **'All visitors'**
  String get panelAllVisitors;

  /// No description provided for @panelAllVisitorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visitors here'**
  String get panelAllVisitorsEmpty;

  /// No description provided for @panelAllServers.
  ///
  /// In en, this message translates to:
  /// **'All servers'**
  String get panelAllServers;

  /// No description provided for @panelGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get panelGroups;

  /// No description provided for @panelSortLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get panelSortLastActive;

  /// No description provided for @panelSortUsage.
  ///
  /// In en, this message translates to:
  /// **'Data used'**
  String get panelSortUsage;

  /// No description provided for @panelVisitorLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active: {time}'**
  String panelVisitorLastActive(String time);

  /// No description provided for @panelLastActiveNever.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get panelLastActiveNever;

  /// No description provided for @panelHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get panelHost;

  /// No description provided for @panelHostUptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get panelHostUptime;

  /// No description provided for @panelHostUptimeDays.
  ///
  /// In en, this message translates to:
  /// **'{days} d {hours} h'**
  String panelHostUptimeDays(int days, int hours);

  /// No description provided for @panelHostUptimeHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String panelHostUptimeHours(int hours, int minutes);

  /// No description provided for @panelHostUptimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String panelHostUptimeMinutes(int minutes);

  /// No description provided for @panelHostLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get panelHostLoad;

  /// No description provided for @panelHostCpus.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 core} other{{count} cores}}'**
  String panelHostCpus(int count);

  /// No description provided for @panelHostMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get panelHostMemory;

  /// No description provided for @panelHostMemoryValue.
  ///
  /// In en, this message translates to:
  /// **'{available} available of {total}'**
  String panelHostMemoryValue(String available, String total);

  /// No description provided for @panelHostDisk.
  ///
  /// In en, this message translates to:
  /// **'Disk {mount}'**
  String panelHostDisk(String mount);

  /// No description provided for @panelHostDisks.
  ///
  /// In en, this message translates to:
  /// **'Disk'**
  String get panelHostDisks;

  /// No description provided for @panelHostDiskValue.
  ///
  /// In en, this message translates to:
  /// **'{free} free of {total}'**
  String panelHostDiskValue(String free, String total);

  /// No description provided for @panelOverviewAllGood.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get panelOverviewAllGood;

  /// No description provided for @panelOverviewNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing needs attention} other{{count} things need attention}}'**
  String panelOverviewNeedsAttention(int count);

  /// No description provided for @panelOverviewXrayDown.
  ///
  /// In en, this message translates to:
  /// **'Xray is not running'**
  String get panelOverviewXrayDown;

  /// No description provided for @panelOverviewStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get panelOverviewStopped;

  /// No description provided for @panelOverviewNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get panelOverviewNotFound;

  /// No description provided for @panelOverviewXrayStoppedDetail.
  ///
  /// In en, this message translates to:
  /// **'No line carries traffic until it runs again.'**
  String get panelOverviewXrayStoppedDetail;

  /// No description provided for @panelOverviewXrayMissingDetail.
  ///
  /// In en, this message translates to:
  /// **'Run the deployer again to install it.'**
  String get panelOverviewXrayMissingDetail;

  /// No description provided for @panelOverviewXrayRestarts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 restart} other{{count} restarts}} in the past hour'**
  String panelOverviewXrayRestarts(int count);

  /// No description provided for @panelOverviewCaddyMissing.
  ///
  /// In en, this message translates to:
  /// **'Caddy is not installed'**
  String get panelOverviewCaddyMissing;

  /// No description provided for @panelOverviewFirewallClosed.
  ///
  /// In en, this message translates to:
  /// **'The firewall blocks {count, plural, =1{1 line} other{{count} lines}}'**
  String panelOverviewFirewallClosed(int count);

  /// No description provided for @panelOverviewFirewallUnknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line may need its port opened by hand} other{{count} lines may need their ports opened by hand}}'**
  String panelOverviewFirewallUnknown(int count);

  /// No description provided for @panelOverviewSshPassword.
  ///
  /// In en, this message translates to:
  /// **'SSH accepts password logins'**
  String get panelOverviewSshPassword;

  /// No description provided for @panelOverviewSshPasswordDetail.
  ///
  /// In en, this message translates to:
  /// **'Bots guess passwords around the clock; with a key there is nothing to guess.'**
  String get panelOverviewSshPasswordDetail;

  /// No description provided for @panelOverviewLinesOn.
  ///
  /// In en, this message translates to:
  /// **'On · {chained} via an exit'**
  String panelOverviewLinesOn(int chained);

  /// No description provided for @panelHostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get panelHostUnavailable;

  /// No description provided for @panelHostDiskFull.
  ///
  /// In en, this message translates to:
  /// **'Disk {mount} almost full'**
  String panelHostDiskFull(String mount);

  /// No description provided for @panelHostDiskLow.
  ///
  /// In en, this message translates to:
  /// **'Disk {mount} running low'**
  String panelHostDiskLow(String mount);

  /// No description provided for @panelHostMemoryOut.
  ///
  /// In en, this message translates to:
  /// **'Memory almost used up'**
  String get panelHostMemoryOut;

  /// No description provided for @panelHostMemoryLow.
  ///
  /// In en, this message translates to:
  /// **'Memory running low'**
  String get panelHostMemoryLow;

  /// No description provided for @panelHostLoadHigh.
  ///
  /// In en, this message translates to:
  /// **'High load'**
  String get panelHostLoadHigh;

  /// No description provided for @panelHostDiskFullHint.
  ///
  /// In en, this message translates to:
  /// **'A disk is almost full. Running journalctl --vacuum-size=100M on the server clears old logs.'**
  String get panelHostDiskFullHint;

  /// No description provided for @panelHostMemoryOutHint.
  ///
  /// In en, this message translates to:
  /// **'Memory is almost used up. htop from “Apps” shows what is using it; adding swap also helps.'**
  String get panelHostMemoryOutHint;

  /// No description provided for @panelActivityMonitor.
  ///
  /// In en, this message translates to:
  /// **'Activity Monitor'**
  String get panelActivityMonitor;

  /// No description provided for @panelLinesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String panelLinesCount(int count);

  /// No description provided for @panelVisitorsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 visitor} other{{count} visitors}}'**
  String panelVisitorsCount(int count);

  /// No description provided for @panelLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get panelLines;

  /// No description provided for @panelVisitors.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get panelVisitors;

  /// No description provided for @restartXray.
  ///
  /// In en, this message translates to:
  /// **'Restart Xray'**
  String get restartXray;

  /// No description provided for @restartXrayTip.
  ///
  /// In en, this message translates to:
  /// **'Connections through this server drop while Xray restarts.'**
  String get restartXrayTip;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @removePanelServerTip.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}? Its token is deleted from this device; the panel itself is not changed.'**
  String removePanelServerTip(String name);

  /// No description provided for @importAsProfile.
  ///
  /// In en, this message translates to:
  /// **'Import as profile'**
  String get importAsProfile;

  /// No description provided for @importVisitorTip.
  ///
  /// In en, this message translates to:
  /// **'Add {name}\'s subscription to your profiles?'**
  String importVisitorTip(String name);

  /// No description provided for @profileAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already in your profiles'**
  String get profileAlreadyAdded;

  /// No description provided for @visitorQuotaReached.
  ///
  /// In en, this message translates to:
  /// **'Over quota'**
  String get visitorQuotaReached;

  /// No description provided for @visitorExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get visitorExpired;

  /// No description provided for @panelUsage.
  ///
  /// In en, this message translates to:
  /// **'{used} of {quota}'**
  String panelUsage(String used, String quota);

  /// No description provided for @panelUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Mintyx panels can be managed on Windows and macOS'**
  String get panelUnsupported;

  /// No description provided for @panelOutdated.
  ///
  /// In en, this message translates to:
  /// **'Update Mintyx on this server to switch its lines from Myntra'**
  String get panelOutdated;

  /// No description provided for @panelListSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The server list could not be saved'**
  String get panelListSaveFailed;

  /// No description provided for @panelLineMissing.
  ///
  /// In en, this message translates to:
  /// **'This line is no longer on the panel'**
  String get panelLineMissing;

  /// No description provided for @panelLineRefused.
  ///
  /// In en, this message translates to:
  /// **'The panel can\'t change this line: {message}'**
  String panelLineRefused(String message);

  /// No description provided for @panelManualConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect to a public panel manually'**
  String get panelManualConnect;

  /// No description provided for @panelServerAdded.
  ///
  /// In en, this message translates to:
  /// **'Added server {name}'**
  String panelServerAdded(String name);

  /// No description provided for @panelSshHostKeyChanged.
  ///
  /// In en, this message translates to:
  /// **'The server\'s SSH host key does not match the pinned key. Pair again with mintyx-deploy.'**
  String get panelSshHostKeyChanged;

  /// No description provided for @panelSshAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'SSH key authentication was rejected; pair the server again'**
  String get panelSshAuthFailed;

  /// No description provided for @panelSshChannelFailed.
  ///
  /// In en, this message translates to:
  /// **'The SSH tunnel could not reach the panel on the server'**
  String get panelSshChannelFailed;

  /// No description provided for @panelSshConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server over SSH'**
  String get panelSshConnectFailed;

  /// No description provided for @panelSshKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The SSH key stored for this server is invalid; pair it again'**
  String get panelSshKeyInvalid;

  /// No description provided for @refreshSubscription.
  ///
  /// In en, this message translates to:
  /// **'Refresh subscription'**
  String get refreshSubscription;

  /// No description provided for @refreshSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Refresh subscriptions'**
  String get refreshSubscriptions;

  /// No description provided for @refreshVisitorTip.
  ///
  /// In en, this message translates to:
  /// **'Fetch the latest subscription for {name} through the tunnel?'**
  String refreshVisitorTip(String name);

  /// No description provided for @subscriptionRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Subscription refreshed'**
  String get subscriptionRefreshed;

  /// No description provided for @panelNotApplied.
  ///
  /// In en, this message translates to:
  /// **'Saved, but Xray failed to apply the new configuration: {message}'**
  String panelNotApplied(String message);

  /// No description provided for @panelPortTaken.
  ///
  /// In en, this message translates to:
  /// **'This port is already in use; try another'**
  String get panelPortTaken;

  /// No description provided for @panelNameTaken.
  ///
  /// In en, this message translates to:
  /// **'That name is already taken'**
  String get panelNameTaken;

  /// No description provided for @panelSecretTaken.
  ///
  /// In en, this message translates to:
  /// **'Another visitor already has this UUID. If it was generated, please try again.'**
  String get panelSecretTaken;

  /// No description provided for @panelHy2SecretTaken.
  ///
  /// In en, this message translates to:
  /// **'Another visitor already uses this Hysteria2 password (Hysteria2 tells visitors apart by password alone)'**
  String get panelHy2SecretTaken;

  /// No description provided for @panelSubTokenTaken.
  ///
  /// In en, this message translates to:
  /// **'The subscription token clashed with another visitor. Please try again.'**
  String get panelSubTokenTaken;

  /// No description provided for @panelNoCaddy.
  ///
  /// In en, this message translates to:
  /// **'This server does not have the Caddy that Naive lines need. Run the deployer again to install it.'**
  String get panelNoCaddy;

  /// No description provided for @panelCertNoAddress.
  ///
  /// In en, this message translates to:
  /// **'The domain has no DNS record yet. Point it at the server\'s IP with your domain provider and try again in a few minutes.'**
  String get panelCertNoAddress;

  /// No description provided for @panelCertElsewhere.
  ///
  /// In en, this message translates to:
  /// **'The domain does not point at this server. Check its DNS record; if a CDN proxy such as Cloudflare\'s is on, turn it off for this name.'**
  String get panelCertElsewhere;

  /// No description provided for @panelCertPort80Busy.
  ///
  /// In en, this message translates to:
  /// **'Another program on the server holds port 80, which getting a certificate needs. Stop it first, such as an Nginx or Caddy you installed.'**
  String get panelCertPort80Busy;

  /// No description provided for @panelCertUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Encrypt could not reach port 80 of the server from outside. The panel let it in through ufw or firewalld; open 80/tcp in your cloud provider\'s security group as well.'**
  String get panelCertUnreachable;

  /// No description provided for @panelCertWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'When Let\'s Encrypt asked port 80 for this domain, something other than this panel answered. Check whether the domain still points at another server or sits behind a CDN.'**
  String get panelCertWrongAnswer;

  /// No description provided for @panelCertRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests: Let\'s Encrypt will not issue for this domain for now. Try again later, usually after an hour.'**
  String get panelCertRateLimited;

  /// No description provided for @panelCertCaUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The server could not reach Let\'s Encrypt. Try again later.'**
  String get panelCertCaUnreachable;

  /// No description provided for @panelCertCaRefused.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Encrypt did not issue a certificate for this domain ({message})'**
  String panelCertCaRefused(String message);

  /// No description provided for @panelInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something in the form isn\'t right ({message})'**
  String panelInvalid(String message);

  /// No description provided for @panelNotFound.
  ///
  /// In en, this message translates to:
  /// **'That item no longer exists'**
  String get panelNotFound;

  /// No description provided for @panelInternalError.
  ///
  /// In en, this message translates to:
  /// **'The panel hit an internal error'**
  String get panelInternalError;

  /// No description provided for @panelManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get panelManage;

  /// No description provided for @panelExitsAndRouting.
  ///
  /// In en, this message translates to:
  /// **'Exits & routing'**
  String get panelExitsAndRouting;

  /// No description provided for @panelRules.
  ///
  /// In en, this message translates to:
  /// **'Routing rules'**
  String get panelRules;

  /// No description provided for @panelReach.
  ///
  /// In en, this message translates to:
  /// **'Reachability from mainland China'**
  String get panelReach;

  /// No description provided for @panelAttacks.
  ///
  /// In en, this message translates to:
  /// **'Attacks'**
  String get panelAttacks;

  /// No description provided for @panelApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get panelApps;

  /// No description provided for @panelAudit.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get panelAudit;

  /// No description provided for @panelEngineLogs.
  ///
  /// In en, this message translates to:
  /// **'Xray logs'**
  String get panelEngineLogs;

  /// No description provided for @panelSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Panel settings'**
  String get panelSettingsTitle;

  /// No description provided for @panelAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get panelAddLine;

  /// No description provided for @panelAddVisitor.
  ///
  /// In en, this message translates to:
  /// **'Add visitor'**
  String get panelAddVisitor;

  /// No description provided for @panelDesktopWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get panelDesktopWindow;

  /// No description provided for @panelDesktopZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get panelDesktopZoom;

  /// No description provided for @panelDesktopNextWindow.
  ///
  /// In en, this message translates to:
  /// **'Next Window'**
  String get panelDesktopNextWindow;

  /// No description provided for @panelDesktopTileWindows.
  ///
  /// In en, this message translates to:
  /// **'Show All Windows'**
  String get panelDesktopTileWindows;

  /// No description provided for @panelAppCenter.
  ///
  /// In en, this message translates to:
  /// **'App Center'**
  String get panelAppCenter;

  /// No description provided for @panelQuickOpen.
  ///
  /// In en, this message translates to:
  /// **'Quick open'**
  String get panelQuickOpen;

  /// No description provided for @panelQuickOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Go to a page, line, visitor or server'**
  String get panelQuickOpenHint;

  /// No description provided for @panelQuickOpenSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get panelQuickOpenSections;

  /// No description provided for @panelQuickOpenManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get panelQuickOpenManagement;

  /// No description provided for @xrayNotFound.
  ///
  /// In en, this message translates to:
  /// **'Xray not found'**
  String get xrayNotFound;

  /// No description provided for @panelCaddyMissing.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get panelCaddyMissing;

  /// No description provided for @panelCaddyIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle: no Naive line is on'**
  String get panelCaddyIdle;

  /// No description provided for @panelStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Panel started {time}'**
  String panelStartedAt(String time);

  /// No description provided for @panelSshPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'SSH on this server still accepts password logins. Bots guess passwords around the clock; with key login there is nothing to guess.'**
  String get panelSshPasswordWarning;

  /// No description provided for @panelSshKeyGuide.
  ///
  /// In en, this message translates to:
  /// **'See how to switch'**
  String get panelSshKeyGuide;

  /// No description provided for @panelAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & security'**
  String get panelAccount;

  /// No description provided for @panelLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get panelLoadFailed;

  /// No description provided for @panelFeatureOutdated.
  ///
  /// In en, this message translates to:
  /// **'The Mintyx on this server is too old for this. Update Mintyx and try again.'**
  String get panelFeatureOutdated;

  /// No description provided for @panelLinesSummary.
  ///
  /// In en, this message translates to:
  /// **'{total} · {enabled} on · {chained} via an exit'**
  String panelLinesSummary(int total, int enabled, int chained);

  /// No description provided for @panelLinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No lines yet. Create one, then share it with your visitors.'**
  String get panelLinesEmpty;

  /// No description provided for @panelVisitorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visitors yet. Add one, then send them their subscription.'**
  String get panelVisitorsEmpty;

  /// No description provided for @panelLinesFirewallUnknown.
  ///
  /// In en, this message translates to:
  /// **'The panel found no firewall it knows (no ufw or firewalld running; there may be nftables rules of your own), so it opened no ports. If the server has a firewall, open these yourself: {rules}.'**
  String panelLinesFirewallUnknown(String rules);

  /// No description provided for @panelLinesFirewallClosed.
  ///
  /// In en, this message translates to:
  /// **'The server firewall does not let these ports in: {rules}. Opening one may have failed (see Activity), or the line is older than this panel. Open them yourself, or open the line and save it once for the panel to do it.'**
  String panelLinesFirewallClosed(String rules);

  /// No description provided for @panelLineNew.
  ///
  /// In en, this message translates to:
  /// **'New line'**
  String get panelLineNew;

  /// No description provided for @panelLineEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get panelLineEdit;

  /// No description provided for @panelLineType.
  ///
  /// In en, this message translates to:
  /// **'Line type'**
  String get panelLineType;

  /// No description provided for @panelLineTypeLocked.
  ///
  /// In en, this message translates to:
  /// **'The line type can\'t be changed after creation.'**
  String get panelLineTypeLocked;

  /// No description provided for @panelLineForward.
  ///
  /// In en, this message translates to:
  /// **'Port forward'**
  String get panelLineForward;

  /// No description provided for @panelLineRealityDesc.
  ///
  /// In en, this message translates to:
  /// **'The easy choice: no domain or certificate needed; it looks like a visit to a big website.'**
  String get panelLineRealityDesc;

  /// No description provided for @panelLineXhttpDesc.
  ///
  /// In en, this message translates to:
  /// **'Plain HTTPS that can sit behind a CDN. Needs a domain.'**
  String get panelLineXhttpDesc;

  /// No description provided for @panelLineHysteria2Desc.
  ///
  /// In en, this message translates to:
  /// **'UDP-based and quicker on poor networks. Needs a domain and certificate.'**
  String get panelLineHysteria2Desc;

  /// No description provided for @panelLineNaiveDesc.
  ///
  /// In en, this message translates to:
  /// **'HTTPS through Chrome\'s own network stack, so it looks like browsing. Needs a domain and certificate.'**
  String get panelLineNaiveDesc;

  /// No description provided for @panelLineForwardDesc.
  ///
  /// In en, this message translates to:
  /// **'Passes whatever reaches this port on to a port on another machine, say to reach a service there through this server\'s public IP. No visitors or subscriptions.'**
  String get panelLineForwardDesc;

  /// No description provided for @panelLineRegion.
  ///
  /// In en, this message translates to:
  /// **'Server region'**
  String get panelLineRegion;

  /// No description provided for @panelLineRegionHelp.
  ///
  /// In en, this message translates to:
  /// **'Where this server is. The panel picks the quickest large site of that region as the cover website, which can take up to a minute.'**
  String get panelLineRegionHelp;

  /// No description provided for @panelRegionAuto.
  ///
  /// In en, this message translates to:
  /// **'Not sure (pick automatically)'**
  String get panelRegionAuto;

  /// No description provided for @panelRegionJp.
  ///
  /// In en, this message translates to:
  /// **'Japan'**
  String get panelRegionJp;

  /// No description provided for @panelRegionKr.
  ///
  /// In en, this message translates to:
  /// **'South Korea'**
  String get panelRegionKr;

  /// No description provided for @panelRegionHk.
  ///
  /// In en, this message translates to:
  /// **'Hong Kong'**
  String get panelRegionHk;

  /// No description provided for @panelRegionTw.
  ///
  /// In en, this message translates to:
  /// **'Taiwan'**
  String get panelRegionTw;

  /// No description provided for @panelRegionSg.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get panelRegionSg;

  /// No description provided for @panelRegionUs.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get panelRegionUs;

  /// No description provided for @panelRegionEu.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get panelRegionEu;

  /// No description provided for @panelRegionOther.
  ///
  /// In en, this message translates to:
  /// **'Elsewhere'**
  String get panelRegionOther;

  /// No description provided for @panelLinePortInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a port from 1 to 65535'**
  String get panelLinePortInvalid;

  /// No description provided for @panelLineHost.
  ///
  /// In en, this message translates to:
  /// **'Connect address'**
  String get panelLineHost;

  /// No description provided for @panelLineHostHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave the connect address empty to use the public address from the panel settings.'**
  String get panelLineHostHelp;

  /// No description provided for @panelLineAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get panelLineAdvanced;

  /// No description provided for @panelLineListen.
  ///
  /// In en, this message translates to:
  /// **'Listen address'**
  String get panelLineListen;

  /// No description provided for @panelLineListenAll.
  ///
  /// In en, this message translates to:
  /// **'All addresses'**
  String get panelLineListenAll;

  /// No description provided for @panelLineListenHelp.
  ///
  /// In en, this message translates to:
  /// **'A listen address keeps the line to that one IP address of the server, such as its public IPv4 address to keep it off IPv6; it must be an address of a network interface (on a cloud server behind NAT, the private one).'**
  String get panelLineListenHelp;

  /// No description provided for @panelLineRealityPortHelp.
  ///
  /// In en, this message translates to:
  /// **'REALITY uses port 443. If another program holds 443, the panel stops it when you save (a system service is also disabled so it stays off after a reboot) and notes it under Activity.'**
  String get panelLineRealityPortHelp;

  /// No description provided for @panelLineRealityPortRisk.
  ///
  /// In en, this message translates to:
  /// **'Not 443: a TLS server posing as a big website on an unusual port stands out, so it is easier to spot and block. Use another port only when 443 already has a line, or when only your own relays dial this one.'**
  String get panelLineRealityPortRisk;

  /// No description provided for @panelLineEnabled.
  ///
  /// In en, this message translates to:
  /// **'Line is on'**
  String get panelLineEnabled;

  /// No description provided for @panelLineCoverSite.
  ///
  /// In en, this message translates to:
  /// **'Cover website'**
  String get panelLineCoverSite;

  /// No description provided for @panelLineServerNamesHelp.
  ///
  /// In en, this message translates to:
  /// **'Onlookers see your device visit the cover website: a large site close to the server that supports TLS 1.3 and HTTP/2, not necessarily yours. Separate several with commas; share links use the first.'**
  String get panelLineServerNamesHelp;

  /// No description provided for @panelLineTargetKind.
  ///
  /// In en, this message translates to:
  /// **'Unrecognised connections'**
  String get panelLineTargetKind;

  /// No description provided for @panelLineTargetSite.
  ///
  /// In en, this message translates to:
  /// **'A website'**
  String get panelLineTargetSite;

  /// No description provided for @panelLineTargetNaive.
  ///
  /// In en, this message translates to:
  /// **'Naive line “{name}” ({domain})'**
  String panelLineTargetNaive(String name, String domain);

  /// No description provided for @panelLineTargetNaiveHelp.
  ///
  /// In en, this message translates to:
  /// **'With a Naive line taking unrecognised connections, the two lines share this port: the Naive line then listens on this server only, its visitors dial this line\'s port, and share links and subscriptions say so. The cover websites must include the Naive line\'s domain.'**
  String get panelLineTargetNaiveHelp;

  /// No description provided for @panelLineTarget.
  ///
  /// In en, this message translates to:
  /// **'Forward target'**
  String get panelLineTarget;

  /// No description provided for @panelLineTargetHelp.
  ///
  /// In en, this message translates to:
  /// **'Connections that aren\'t from your devices are passed to the forward target unchanged, so the server looks like that site; usually “cover website:443”.'**
  String get panelLineTargetHelp;

  /// No description provided for @panelLineShortIds.
  ///
  /// In en, this message translates to:
  /// **'Short ID'**
  String get panelLineShortIds;

  /// No description provided for @panelLineShortIdHelp.
  ///
  /// In en, this message translates to:
  /// **'The short ID is generated for you; usually leave it as is. Separate several with commas; share links use the first.'**
  String get panelLineShortIdHelp;

  /// No description provided for @panelLineShortIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'A short ID is up to 16 hex digits, an even number of them'**
  String get panelLineShortIdInvalid;

  /// No description provided for @panelLineAllowNoShortId.
  ///
  /// In en, this message translates to:
  /// **'Also accept clients that send no short ID'**
  String get panelLineAllowNoShortId;

  /// No description provided for @panelLineGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get panelLineGenerate;

  /// No description provided for @panelKeepCurrent.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get panelKeepCurrent;

  /// No description provided for @panelLinePrivateKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Left empty, a key pair is made. Moving a line from another panel? Enter its private key as xray x25519 prints it; the public key is worked out from it and clients need no change.'**
  String get panelLinePrivateKeyHelp;

  /// No description provided for @panelLinePrivateKeyHelpEdit.
  ///
  /// In en, this message translates to:
  /// **'Left empty, the current private key stays. A key entered here replaces it, and the public key with it.'**
  String get panelLinePrivateKeyHelpEdit;

  /// No description provided for @panelLinePublicKeyPending.
  ///
  /// In en, this message translates to:
  /// **'Generated when you save'**
  String get panelLinePublicKeyPending;

  /// No description provided for @panelLineSecurity.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get panelLineSecurity;

  /// No description provided for @panelLineSecurityTls.
  ///
  /// In en, this message translates to:
  /// **'HTTPS on this server'**
  String get panelLineSecurityTls;

  /// No description provided for @panelLineSecurityNone.
  ///
  /// In en, this message translates to:
  /// **'Let the CDN handle it'**
  String get panelLineSecurityNone;

  /// No description provided for @panelLineSecurityHelp.
  ///
  /// In en, this message translates to:
  /// **'If the domain is proxied by a CDN such as Cloudflare, let the CDN handle encryption: it does HTTPS and this server receives plain HTTP. Without a CDN, choose HTTPS on this server and fill in the certificate.'**
  String get panelLineSecurityHelp;

  /// No description provided for @panelLineCertFile.
  ///
  /// In en, this message translates to:
  /// **'Certificate file path'**
  String get panelLineCertFile;

  /// No description provided for @panelLineKeyFile.
  ///
  /// In en, this message translates to:
  /// **'Private key file path'**
  String get panelLineKeyFile;

  /// No description provided for @panelLinePath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get panelLinePath;

  /// No description provided for @panelLineObfsPassword.
  ///
  /// In en, this message translates to:
  /// **'Obfuscation password'**
  String get panelLineObfsPassword;

  /// No description provided for @panelLineObfsHelp.
  ///
  /// In en, this message translates to:
  /// **'With an obfuscation password, traffic no longer looks like Hysteria2, which helps on networks that block UDP by its fingerprint. Leave it empty for none; share links include it.'**
  String get panelLineObfsHelp;

  /// No description provided for @panelLineCoverHelp.
  ///
  /// In en, this message translates to:
  /// **'The cover website is what anyone without a valid account sees, such as someone opening this address in a browser: an https:// address with no path, such as https://www.example.com. Leave it empty for a blank page.'**
  String get panelLineCoverHelp;

  /// No description provided for @panelLineForwardHost.
  ///
  /// In en, this message translates to:
  /// **'Target address'**
  String get panelLineForwardHost;

  /// No description provided for @panelLineForwardPort.
  ///
  /// In en, this message translates to:
  /// **'Target port'**
  String get panelLineForwardPort;

  /// No description provided for @panelLineForwardNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get panelLineForwardNetwork;

  /// No description provided for @panelLineForwardSources.
  ///
  /// In en, this message translates to:
  /// **'Only from these addresses'**
  String get panelLineForwardSources;

  /// No description provided for @panelLineForwardHostHelp.
  ///
  /// In en, this message translates to:
  /// **'The target address is the target machine\'s IP or domain, one on the server\'s own network included, but never this server itself (127.0.0.1, localhost): that would open services listening only there, Xray\'s API among them, to the internet.'**
  String get panelLineForwardHostHelp;

  /// No description provided for @panelLineForwardNetworkHelp.
  ///
  /// In en, this message translates to:
  /// **'A line forwards one network; to forward both TCP and UDP, make a second line, which may use the same port number.'**
  String get panelLineForwardNetworkHelp;

  /// No description provided for @panelLineForwardSourcesHelp.
  ///
  /// In en, this message translates to:
  /// **'Only these IP addresses or ranges, such as 203.0.113.0/24, may use the port, up to 64 of them, one per line or separated by commas; anyone else is cut off. Leave it empty to let anyone use the port.'**
  String get panelLineForwardSourcesHelp;

  /// No description provided for @panelLineCoverCdn.
  ///
  /// In en, this message translates to:
  /// **'The cover site is behind a CDN. Its CDN headers are taken off, so the line does not give away that it proxies the site.'**
  String get panelLineCoverCdn;

  /// No description provided for @panelLineCoverCdnNamed.
  ///
  /// In en, this message translates to:
  /// **'The cover site is behind {cdn}. The {cdn} headers are taken off, so the line does not give away that it proxies the site.'**
  String panelLineCoverCdnNamed(String cdn);

  /// No description provided for @panelLineDeleteTip.
  ///
  /// In en, this message translates to:
  /// **'Delete the line “{name}”? Visitors lose it from their share links and subscriptions, and devices connected through it are cut off at once.'**
  String panelLineDeleteTip(String name);

  /// No description provided for @panelLineDeleteForwardTip.
  ///
  /// In en, this message translates to:
  /// **'Delete the port forward “{name}”? Its port stops passing traffic on at once, and connections through it are cut off.'**
  String panelLineDeleteForwardTip(String name);

  /// No description provided for @panelLineViaExit.
  ///
  /// In en, this message translates to:
  /// **'Leaves through “{name}”'**
  String panelLineViaExit(String name);

  /// No description provided for @panelLineFirewallClosed.
  ///
  /// In en, this message translates to:
  /// **'The server firewall does not let {rule} in. Open it yourself, or save the line once for the panel to do it.'**
  String panelLineFirewallClosed(String rule);

  /// No description provided for @panelLineFirewallUnknown.
  ///
  /// In en, this message translates to:
  /// **'The panel found no firewall it knows, so it did not open {rule}. If the server has a firewall, open it yourself.'**
  String panelLineFirewallUnknown(String rule);

  /// No description provided for @panelLineSources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source only} other{{count} sources only}}'**
  String panelLineSources(int count);

  /// No description provided for @panelLineNaiveFront.
  ///
  /// In en, this message translates to:
  /// **'Reached through REALITY line “{name}” on port {port}'**
  String panelLineNaiveFront(String name, String port);

  /// No description provided for @panelLineNaiveFrontOff.
  ///
  /// In en, this message translates to:
  /// **'REALITY line “{name}” is off, so this line can\'t be reached'**
  String panelLineNaiveFrontOff(String name);

  /// No description provided for @panelLineNameHelp.
  ///
  /// In en, this message translates to:
  /// **'The name is just for you, e.g. “Tokyo direct”.'**
  String get panelLineNameHelp;

  /// No description provided for @panelLinePortHelp.
  ///
  /// In en, this message translates to:
  /// **'A free port was picked for you. Make sure the server firewall allows it.'**
  String get panelLinePortHelp;

  /// No description provided for @panelLinePortHelpNaive.
  ///
  /// In en, this message translates to:
  /// **'A free port was picked for you (443 is kept for REALITY). Make sure the server firewall allows this TCP port.'**
  String get panelLinePortHelpNaive;

  /// No description provided for @panelLinePortHelpForward.
  ///
  /// In en, this message translates to:
  /// **'The port on this server that takes the traffic; a free one was picked. The panel opens it in the firewall for the network chosen below.'**
  String get panelLinePortHelpForward;

  /// No description provided for @panelLineXhttpDomainHelp.
  ///
  /// In en, this message translates to:
  /// **'The domain points at this server (or at your CDN).'**
  String get panelLineXhttpDomainHelp;

  /// No description provided for @panelLinePathHelp.
  ///
  /// In en, this message translates to:
  /// **'The path is the URL path requests use. It was generated at random; usually leave it as is.'**
  String get panelLinePathHelp;

  /// No description provided for @panelLineCertHelp.
  ///
  /// In en, this message translates to:
  /// **'Give the full paths on the server to the certificate (fullchain) file and its matching private key file.'**
  String get panelLineCertHelp;

  /// No description provided for @panelLineCertSource.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get panelLineCertSource;

  /// No description provided for @panelLineCertAuto.
  ///
  /// In en, this message translates to:
  /// **'Get automatically'**
  String get panelLineCertAuto;

  /// No description provided for @panelLineCertFiles.
  ///
  /// In en, this message translates to:
  /// **'Files on the server'**
  String get panelLineCertFiles;

  /// No description provided for @panelLineCertAutoHelp.
  ///
  /// In en, this message translates to:
  /// **'On save the panel checks that the domain points at this server, then gets a certificate from Let\'s Encrypt over port 80, which takes about half a minute, and renews it before it expires. If your cloud provider has a security group, allow TCP 80 there. Choosing this means you accept the Let\'s Encrypt Subscriber Agreement.'**
  String get panelLineCertAutoHelp;

  /// No description provided for @panelLineHysteria2DomainHelp.
  ///
  /// In en, this message translates to:
  /// **'The domain is the one on the certificate; clients use it to verify the server.'**
  String get panelLineHysteria2DomainHelp;

  /// No description provided for @panelLineNaiveDomainHelp.
  ///
  /// In en, this message translates to:
  /// **'The domain points at this server and matches the certificate. Clients connect to it and check the server against it, so these lines have no separate connect address.'**
  String get panelLineNaiveDomainHelp;

  /// No description provided for @panelLineCreated.
  ///
  /// In en, this message translates to:
  /// **'Line created'**
  String get panelLineCreated;

  /// No description provided for @panelLineCreatedUseHere.
  ///
  /// In en, this message translates to:
  /// **'Line created. Tap to use it on this computer.'**
  String get panelLineCreatedUseHere;

  /// No description provided for @panelLineUseHere.
  ///
  /// In en, this message translates to:
  /// **'Use this line on this computer'**
  String get panelLineUseHere;

  /// No description provided for @panelLineUsedHere.
  ///
  /// In en, this message translates to:
  /// **'Added “{name}” to the servers on Home'**
  String panelLineUsedHere(String name);

  /// No description provided for @panelLineAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is already among the servers on Home'**
  String panelLineAlreadyHere(String name);

  /// No description provided for @panelLineHereNoVisitor.
  ///
  /// In en, this message translates to:
  /// **'This server has no visitor named “Myntra” to take the line\'s link from. Add a visitor named Myntra under Visitors, then try again.'**
  String get panelLineHereNoVisitor;

  /// No description provided for @panelLineHereNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'The visitor “Myntra” can\'t use “{name}”, as it isn\'t among its lines. Add the line to its lines under Visitors, then try again.'**
  String panelLineHereNotAllowed(String name);

  /// No description provided for @panelLineHereNoLink.
  ///
  /// In en, this message translates to:
  /// **'“{name}” has no share link Myntra can use. Port forwards and lines that are switched off have none.'**
  String panelLineHereNoLink(String name);

  /// No description provided for @panelLineSaved.
  ///
  /// In en, this message translates to:
  /// **'Line saved'**
  String get panelLineSaved;

  /// No description provided for @panelLineDeleted.
  ///
  /// In en, this message translates to:
  /// **'Line deleted'**
  String get panelLineDeleted;

  /// No description provided for @panelLineFrontedDelete.
  ///
  /// In en, this message translates to:
  /// **'REALITY line “{name}” hands the connections it does not recognise to this line. Set its Unrecognised connections to something else first, then delete this line.'**
  String panelLineFrontedDelete(String name);

  /// No description provided for @panelLineFrontedDisable.
  ///
  /// In en, this message translates to:
  /// **'REALITY line “{name}” hands the connections it does not recognise to this line. Switch it off or set its Unrecognised connections to something else before switching this line off.'**
  String panelLineFrontedDisable(String name);

  /// No description provided for @panelLineFrontedDomain.
  ///
  /// In en, this message translates to:
  /// **'REALITY line “{name}” hands connections to this line but does not answer to {domain}. Add that domain to its cover websites first.'**
  String panelLineFrontedDomain(String name, String domain);

  /// No description provided for @panelLineNaiveRecheck.
  ///
  /// In en, this message translates to:
  /// **'Tap to check again.'**
  String get panelLineNaiveRecheck;

  /// No description provided for @panelLineRegionReplaces.
  ///
  /// In en, this message translates to:
  /// **'Picking another region picks again and replaces the cover website and forward target below.'**
  String get panelLineRegionReplaces;

  /// No description provided for @panelVisitorActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get panelVisitorActive;

  /// No description provided for @panelVisitorPausedByYou.
  ///
  /// In en, this message translates to:
  /// **'Paused by you'**
  String get panelVisitorPausedByYou;

  /// No description provided for @panelVisitorOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get panelVisitorOn;

  /// No description provided for @panelVisitorNearQuota.
  ///
  /// In en, this message translates to:
  /// **'Almost out of data'**
  String get panelVisitorNearQuota;

  /// No description provided for @panelVisitorNearExpiry.
  ///
  /// In en, this message translates to:
  /// **'Ending soon'**
  String get panelVisitorNearExpiry;

  /// No description provided for @panelVisitorEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Visitors paused for running out of data or time resume on their own after you extend them or reset their data.'**
  String get panelVisitorEnableHint;

  /// No description provided for @panelVisitorUsageUnlimited.
  ///
  /// In en, this message translates to:
  /// **'{used}, unlimited'**
  String panelVisitorUsageUnlimited(String used);

  /// No description provided for @panelVisitorResetDay.
  ///
  /// In en, this message translates to:
  /// **'Monthly data reset'**
  String get panelVisitorResetDay;

  /// No description provided for @panelVisitorNextReset.
  ///
  /// In en, this message translates to:
  /// **'Data resets {date}'**
  String panelVisitorNextReset(String date);

  /// No description provided for @panelVisitorResetDayNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get panelVisitorResetDayNever;

  /// No description provided for @panelVisitorResetDayOption.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of each month'**
  String panelVisitorResetDayOption(int day);

  /// No description provided for @panelVisitorExpiry.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get panelVisitorExpiry;

  /// No description provided for @panelVisitorNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get panelVisitorNever;

  /// No description provided for @panelVisitorEndsToday.
  ///
  /// In en, this message translates to:
  /// **'Ends today'**
  String get panelVisitorEndsToday;

  /// No description provided for @panelVisitorExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get panelVisitorExit;

  /// No description provided for @panelVisitorExitLine.
  ///
  /// In en, this message translates to:
  /// **'Same as the line (default)'**
  String get panelVisitorExitLine;

  /// No description provided for @panelVisitorExitHelp.
  ///
  /// In en, this message translates to:
  /// **'This visitor\'s traffic leaves through this exit on every line, ahead of the line\'s own exit; a matching routing rule still comes first.'**
  String get panelVisitorExitHelp;

  /// No description provided for @panelVisitorLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get panelVisitorLines;

  /// No description provided for @panelVisitorLinesAll.
  ///
  /// In en, this message translates to:
  /// **'Every line (new ones too)'**
  String get panelVisitorLinesAll;

  /// No description provided for @panelVisitorLinesSome.
  ///
  /// In en, this message translates to:
  /// **'Only the lines I choose'**
  String get panelVisitorLinesSome;

  /// No description provided for @panelVisitorLinesHelp.
  ///
  /// In en, this message translates to:
  /// **'With chosen lines, this visitor is let in only on those lines, and its links and subscription carry only them.'**
  String get panelVisitorLinesHelp;

  /// No description provided for @panelVisitorLinesGone.
  ///
  /// In en, this message translates to:
  /// **'The lines it had were all deleted, so it can use none. Choose some again, or every line.'**
  String get panelVisitorLinesGone;

  /// No description provided for @panelVisitorNoLines.
  ///
  /// In en, this message translates to:
  /// **'Its lines were all deleted; it cannot connect'**
  String get panelVisitorNoLines;

  /// No description provided for @panelVisitorPickLine.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one line'**
  String get panelVisitorPickLine;

  /// No description provided for @panelVisitorCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get panelVisitorCreatedAt;

  /// No description provided for @panelVisitorSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscription URLs'**
  String get panelVisitorSubscriptions;

  /// No description provided for @panelVisitorSubscriptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions are best: add one once in the app and it stays up to date when lines change. Tap one to copy it.'**
  String get panelVisitorSubscriptionsHint;

  /// No description provided for @panelVisitorFormatLinks.
  ///
  /// In en, this message translates to:
  /// **'Universal (most apps)'**
  String get panelVisitorFormatLinks;

  /// No description provided for @panelVisitorFormatMyntra.
  ///
  /// In en, this message translates to:
  /// **'Myntra (with Naive)'**
  String get panelVisitorFormatMyntra;

  /// No description provided for @panelVisitorOmitted.
  ///
  /// In en, this message translates to:
  /// **'Leaves out {line}: {reason}'**
  String panelVisitorOmitted(String line, String reason);

  /// No description provided for @panelVisitorLinks.
  ///
  /// In en, this message translates to:
  /// **'Single-line links'**
  String get panelVisitorLinks;

  /// No description provided for @panelVisitorLinksHint.
  ///
  /// In en, this message translates to:
  /// **'For importing just one line. Tap one to copy it.'**
  String get panelVisitorLinksHint;

  /// No description provided for @panelVisitorNoLinks.
  ///
  /// In en, this message translates to:
  /// **'No lines are available right now.'**
  String get panelVisitorNoLinks;

  /// No description provided for @panelVisitorRemoteLines.
  ///
  /// In en, this message translates to:
  /// **'Lines on other servers'**
  String get panelVisitorRemoteLines;

  /// No description provided for @panelVisitorRemoteHint.
  ///
  /// In en, this message translates to:
  /// **'Create lines for this visitor in another server\'s panel and paste that panel\'s share links here. The visitor\'s subscription then lists this server\'s lines and these together, so switching servers needs no new import.'**
  String get panelVisitorRemoteHint;

  /// No description provided for @panelVisitorRemoteBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'The Clash Meta / mihomo subscription puts every line in a “Load Balance” group and uses it by default: each website stays on one server, and servers that stop answering are skipped. The universal subscription simply lists them all.'**
  String get panelVisitorRemoteBalanceHint;

  /// No description provided for @panelVisitorRemoteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No lines from other servers yet.'**
  String get panelVisitorRemoteEmpty;

  /// No description provided for @panelVisitorRemoteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get panelVisitorRemoteAdd;

  /// No description provided for @panelVisitorRemoteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get panelVisitorRemoteEdit;

  /// No description provided for @panelVisitorRemoteAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to the subscription'**
  String get panelVisitorRemoteAdded;

  /// No description provided for @panelVisitorRemoteDeleteTip.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}” from the subscription?'**
  String panelVisitorRemoteDeleteTip(String name);

  /// No description provided for @panelVisitorRemoteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Removed from the subscription'**
  String get panelVisitorRemoteDeleted;

  /// No description provided for @panelVisitorRemoteLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get panelVisitorRemoteLink;

  /// No description provided for @panelVisitorRemoteLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'VLESS + REALITY, VLESS + XHTTP (TLS) or Hysteria2: the three kinds of line a Mintyx panel makes. When editing, leave it empty to keep the current link.'**
  String get panelVisitorRemoteLinkHelp;

  /// No description provided for @panelVisitorRemoteLinkRequired.
  ///
  /// In en, this message translates to:
  /// **'Paste the share link the other server made for this visitor'**
  String get panelVisitorRemoteLinkRequired;

  /// No description provided for @panelVisitorRemoteNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave the name empty to use the note after # in the link.'**
  String get panelVisitorRemoteNameHelp;

  /// No description provided for @panelVisitorResetTraffic.
  ///
  /// In en, this message translates to:
  /// **'Reset data usage'**
  String get panelVisitorResetTraffic;

  /// No description provided for @panelVisitorResetTip.
  ///
  /// In en, this message translates to:
  /// **'Reset the data used by “{name}” to zero?'**
  String panelVisitorResetTip(String name);

  /// No description provided for @panelVisitorResetDone.
  ///
  /// In en, this message translates to:
  /// **'Data usage reset'**
  String get panelVisitorResetDone;

  /// No description provided for @panelVisitorRotate.
  ///
  /// In en, this message translates to:
  /// **'Replace keys'**
  String get panelVisitorRotate;

  /// No description provided for @panelVisitorRotateTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the keys for “{name}”?'**
  String panelVisitorRotateTitle(String name);

  /// No description provided for @panelVisitorRotateTip.
  ///
  /// In en, this message translates to:
  /// **'Their current share links and subscription URL stop working immediately, and they will need to import the new ones. Use this if a device is lost or a link has leaked.'**
  String get panelVisitorRotateTip;

  /// No description provided for @panelVisitorRotateDone.
  ///
  /// In en, this message translates to:
  /// **'Keys replaced. Send them the new links'**
  String get panelVisitorRotateDone;

  /// No description provided for @panelVisitorDeleteTip.
  ///
  /// In en, this message translates to:
  /// **'Delete the visitor “{name}”? Their devices will no longer be able to connect.'**
  String panelVisitorDeleteTip(String name);

  /// No description provided for @panelVisitorDeleted.
  ///
  /// In en, this message translates to:
  /// **'Visitor deleted'**
  String get panelVisitorDeleted;

  /// No description provided for @panelVisitorNew.
  ///
  /// In en, this message translates to:
  /// **'New visitor'**
  String get panelVisitorNew;

  /// No description provided for @panelVisitorEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit visitor'**
  String get panelVisitorEdit;

  /// No description provided for @panelVisitorCreateDone.
  ///
  /// In en, this message translates to:
  /// **'Visitor created'**
  String get panelVisitorCreateDone;

  /// No description provided for @panelVisitorSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get panelVisitorSaved;

  /// No description provided for @panelVisitorNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mum\'s phone'**
  String get panelVisitorNameHint;

  /// No description provided for @panelVisitorQuotaGb.
  ///
  /// In en, this message translates to:
  /// **'Data limit (GB)'**
  String get panelVisitorQuotaGb;

  /// No description provided for @panelVisitorUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get panelVisitorUnlimited;

  /// No description provided for @panelVisitorQuotaHelp.
  ///
  /// In en, this message translates to:
  /// **'Empty or 0 means unlimited. The visitor pauses when it runs out.'**
  String get panelVisitorQuotaHelp;

  /// No description provided for @panelVisitorResetDayHelp.
  ///
  /// In en, this message translates to:
  /// **'At midnight on this day (in the panel\'s time zone) usage goes back to zero, and a visitor paused for running out resumes. Months without this day use their last day.'**
  String get panelVisitorResetDayHelp;

  /// No description provided for @panelVisitorExpiryHelp.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD. The visitor pauses after this day ends; empty means never.'**
  String get panelVisitorExpiryHelp;

  /// No description provided for @panelVisitorExpiryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a date as YYYY-MM-DD'**
  String get panelVisitorExpiryInvalid;

  /// No description provided for @panelVisitorExpiryPast.
  ///
  /// In en, this message translates to:
  /// **'That date has already passed'**
  String get panelVisitorExpiryPast;

  /// No description provided for @panelVisitorClearExpiry.
  ///
  /// In en, this message translates to:
  /// **'Never ends'**
  String get panelVisitorClearExpiry;

  /// No description provided for @panelVisitorQuickExpiry.
  ///
  /// In en, this message translates to:
  /// **'Quick picks'**
  String get panelVisitorQuickExpiry;

  /// No description provided for @panelVisitorIn30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days from today'**
  String get panelVisitorIn30Days;

  /// No description provided for @panelVisitorIn1Year.
  ///
  /// In en, this message translates to:
  /// **'1 year from today'**
  String get panelVisitorIn1Year;

  /// No description provided for @panelVisitorCredentials.
  ///
  /// In en, this message translates to:
  /// **'UUID and Hysteria2 password (for visitors moved from another panel)'**
  String get panelVisitorCredentials;

  /// No description provided for @panelVisitorSecretHelpNew.
  ///
  /// In en, this message translates to:
  /// **'Left empty, a random UUID is made. Moving from another panel? Enter the old UUID so devices keep their links and subscriptions.'**
  String get panelVisitorSecretHelpNew;

  /// No description provided for @panelVisitorSecretHelpEdit.
  ///
  /// In en, this message translates to:
  /// **'Left empty, the UUID stays. A new one stops this visitor\'s old links and subscriptions.'**
  String get panelVisitorSecretHelpEdit;

  /// No description provided for @panelVisitorSecretInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a UUID, such as b831381d-6324-4d53-ad4f-8cda48b30811'**
  String get panelVisitorSecretInvalid;

  /// No description provided for @panelVisitorRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get panelVisitorRandom;

  /// No description provided for @panelVisitorHy2Secret.
  ///
  /// In en, this message translates to:
  /// **'Hysteria2 password'**
  String get panelVisitorHy2Secret;

  /// No description provided for @panelVisitorHy2SecretHelp.
  ///
  /// In en, this message translates to:
  /// **'Left empty, the UUID is the Hysteria2 password. Fill this in when the old panel gave Hysteria2 a password of its own.'**
  String get panelVisitorHy2SecretHelp;

  /// No description provided for @panelVisitorHy2SecretHelpSet.
  ///
  /// In en, this message translates to:
  /// **'The Hysteria2 password is set separately; left empty, it stays.'**
  String get panelVisitorHy2SecretHelpSet;

  /// No description provided for @panelVisitorHy2SecretInvalid.
  ///
  /// In en, this message translates to:
  /// **'The Hysteria2 password takes up to 128 characters, with no spaces'**
  String get panelVisitorHy2SecretInvalid;

  /// No description provided for @panelVisitorHy2SecretRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove it and use the UUID'**
  String get panelVisitorHy2SecretRemove;

  /// No description provided for @panelVisitorExitNote.
  ///
  /// In en, this message translates to:
  /// **'→ exit {name}'**
  String panelVisitorExitNote(String name);

  /// No description provided for @panelVisitorLinesNote.
  ///
  /// In en, this message translates to:
  /// **'Only on: {names}'**
  String panelVisitorLinesNote(String names);

  /// No description provided for @panelVisitorEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String panelVisitorEndedOn(String date);

  /// No description provided for @panelVisitorAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'No client app yet?'**
  String get panelVisitorAppsTitle;

  /// No description provided for @panelVisitorAppsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the device\'s system, install any one of these apps (latest version, please), then import the matching subscription URL.'**
  String get panelVisitorAppsHint;

  /// No description provided for @panelVisitorAppsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get panelVisitorAppsAndroid;

  /// No description provided for @panelVisitorAppsUse.
  ///
  /// In en, this message translates to:
  /// **'Import the “{format}” subscription URL'**
  String panelVisitorAppsUse(String format);

  /// No description provided for @panelVisitorAppsGuide.
  ///
  /// In en, this message translates to:
  /// **'Where to download and how to import: read the guide'**
  String get panelVisitorAppsGuide;

  /// No description provided for @panelVisitorDeleteProfilesTip.
  ///
  /// In en, this message translates to:
  /// **'Also delete “{names}” from this device\'s profiles? It used this visitor\'s keys and can no longer connect.'**
  String panelVisitorDeleteProfilesTip(String names);

  /// No description provided for @panelVisitorRotateDoneHere.
  ///
  /// In en, this message translates to:
  /// **'Keys replaced, and this device\'s profile now uses the new ones. Send them the new links'**
  String get panelVisitorRotateDoneHere;

  /// No description provided for @panelVisitorRotateDoneStale.
  ///
  /// In en, this message translates to:
  /// **'Keys replaced, but this device\'s profile still has the old ones: update it, or delete it and import it again'**
  String get panelVisitorRotateDoneStale;

  /// No description provided for @panelVisitorRemoteNameHelpEdit.
  ///
  /// In en, this message translates to:
  /// **'Left empty, the name comes from the note after # in a new link; with no new link it becomes the protocol and address, such as “VLESS 198.51.100.8”.'**
  String get panelVisitorRemoteNameHelpEdit;

  /// No description provided for @panelVisitorQuotaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the data limit as a number of GB, without thousands separators'**
  String get panelVisitorQuotaInvalid;

  /// No description provided for @panelExitList.
  ///
  /// In en, this message translates to:
  /// **'Exits'**
  String get panelExitList;

  /// No description provided for @panelExitAdd.
  ///
  /// In en, this message translates to:
  /// **'Add exit'**
  String get panelExitAdd;

  /// No description provided for @panelExitMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure latency'**
  String get panelExitMeasure;

  /// No description provided for @panelExitEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exits yet. Add one by pasting another server\'s share link, then choose it for a line.'**
  String get panelExitEmpty;

  /// No description provided for @panelExitShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get panelExitShareLink;

  /// No description provided for @panelExitKindFreedom.
  ///
  /// In en, this message translates to:
  /// **'This server'**
  String get panelExitKindFreedom;

  /// No description provided for @panelExitAnyInterface.
  ///
  /// In en, this message translates to:
  /// **'Default route'**
  String get panelExitAnyInterface;

  /// No description provided for @panelExitLatencyUdp.
  ///
  /// In en, this message translates to:
  /// **'UDP, not measured'**
  String get panelExitLatencyUdp;

  /// No description provided for @panelExitLatencyLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get panelExitLatencyLocal;

  /// No description provided for @panelExitLatencyInner.
  ///
  /// In en, this message translates to:
  /// **'Via previous hop'**
  String get panelExitLatencyInner;

  /// No description provided for @panelExitLatencyFailed.
  ///
  /// In en, this message translates to:
  /// **'Unreachable'**
  String get panelExitLatencyFailed;

  /// No description provided for @panelExitLatencyMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring'**
  String get panelExitLatencyMeasuring;

  /// No description provided for @panelExitLatencyRtt.
  ///
  /// In en, this message translates to:
  /// **'TCP handshake from this server: {ms} ms'**
  String panelExitLatencyRtt(int ms);

  /// No description provided for @panelExitLatencyLocalHelp.
  ///
  /// In en, this message translates to:
  /// **'Traffic leaves from this server itself, so there is nothing to measure.'**
  String get panelExitLatencyLocalHelp;

  /// No description provided for @panelExitLatencyInnerHelp.
  ///
  /// In en, this message translates to:
  /// **'This exit is only used behind another exit; this server never dials it directly, so it is not measured.'**
  String get panelExitLatencyInnerHelp;

  /// No description provided for @panelExitLatencyError.
  ///
  /// In en, this message translates to:
  /// **'Unreachable: {error}'**
  String panelExitLatencyError(String error);

  /// No description provided for @panelExitDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get panelExitDuplicate;

  /// No description provided for @panelExitDuplicateHelp.
  ///
  /// In en, this message translates to:
  /// **'To use one server both as a last hop and as a middle hop, duplicate it and wire each copy.'**
  String get panelExitDuplicateHelp;

  /// No description provided for @panelExitDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Duplicated as “{name}”'**
  String panelExitDuplicated(String name);

  /// No description provided for @panelExitCreated.
  ///
  /// In en, this message translates to:
  /// **'Exit added; choose it for a line to use it'**
  String get panelExitCreated;

  /// No description provided for @panelExitDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete exit'**
  String get panelExitDelete;

  /// No description provided for @panelExitDeleteTip.
  ///
  /// In en, this message translates to:
  /// **'Delete the exit “{name}”? Its stored settings go with it; to use it again you have to add it anew.'**
  String panelExitDeleteTip(String name);

  /// No description provided for @panelExitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Exit deleted'**
  String get panelExitDeleted;

  /// No description provided for @panelExitInUse.
  ///
  /// In en, this message translates to:
  /// **'This exit is still in use'**
  String get panelExitInUse;

  /// No description provided for @panelExitUnlinkTip.
  ///
  /// In en, this message translates to:
  /// **'Deleting it anyway sends the lines and exits that use it straight out, puts its visitors back on their lines\' exits, sets the fallback back to direct, and turns off the rules that send traffic to it.'**
  String get panelExitUnlinkTip;

  /// No description provided for @panelExitDeleteAnyway.
  ///
  /// In en, this message translates to:
  /// **'Delete and unlink'**
  String get panelExitDeleteAnyway;

  /// No description provided for @panelExitEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit: {name}'**
  String panelExitEditTitle(String name);

  /// No description provided for @panelExitKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get panelExitKind;

  /// No description provided for @panelExitLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'vless, trojan, hysteria2, ss, socks and wireguard links work, and so does a whole WireGuard config file. Credentials stay on the server and are never shown again.'**
  String get panelExitLinkHelp;

  /// No description provided for @panelExitLinkKeep.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current link; pasting a new one replaces it.'**
  String get panelExitLinkKeep;

  /// No description provided for @panelExitLinkRequired.
  ///
  /// In en, this message translates to:
  /// **'Paste the exit server\'s share link'**
  String get panelExitLinkRequired;

  /// No description provided for @panelExitPreview.
  ///
  /// In en, this message translates to:
  /// **'What the panel read'**
  String get panelExitPreview;

  /// No description provided for @panelExitNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Empty uses the note after # in the link, or a name made up from the exit.'**
  String get panelExitNameHelp;

  /// No description provided for @panelExitRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get panelExitRegion;

  /// No description provided for @panelExitRegionNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get panelExitRegionNone;

  /// No description provided for @panelExitSecurity.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get panelExitSecurity;

  /// No description provided for @panelExitSecurityNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get panelExitSecurityNone;

  /// No description provided for @panelExitPinned.
  ///
  /// In en, this message translates to:
  /// **'certificate pinned'**
  String get panelExitPinned;

  /// No description provided for @panelExitPlaintext.
  ///
  /// In en, this message translates to:
  /// **'Traffic between this server and the exit is not encrypted; only use it inside one private network.'**
  String get panelExitPlaintext;

  /// No description provided for @panelExitUdp.
  ///
  /// In en, this message translates to:
  /// **'Over UDP (Hysteria2, WireGuard). A hop in front of it must be able to carry UDP.'**
  String get panelExitUdp;

  /// No description provided for @panelExitWithPsk.
  ///
  /// In en, this message translates to:
  /// **'with pre-shared key'**
  String get panelExitWithPsk;

  /// No description provided for @panelExitWgPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Got a WireGuard config file (starting with [Interface])? Switch to Share link and paste the whole file.'**
  String get panelExitWgPasteHint;

  /// No description provided for @panelExitWgEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Server (Endpoint)'**
  String get panelExitWgEndpoint;

  /// No description provided for @panelExitWgEndpointHelp.
  ///
  /// In en, this message translates to:
  /// **'An IP is best. A name is resolved to an IP when you save: left for Xray to resolve while starting, WARP sometimes fails to connect.'**
  String get panelExitWgEndpointHelp;

  /// No description provided for @panelExitWgEndpointRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter host:port'**
  String get panelExitWgEndpointRequired;

  /// No description provided for @panelExitWgPeerPublicKey.
  ///
  /// In en, this message translates to:
  /// **'Server public key (PublicKey)'**
  String get panelExitWgPeerPublicKey;

  /// No description provided for @panelExitWgKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the key'**
  String get panelExitWgKeyRequired;

  /// No description provided for @panelExitWgPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Private key (PrivateKey)'**
  String get panelExitWgPrivateKey;

  /// No description provided for @panelExitWgPrivateKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Keys stay on the server and are never shown again.'**
  String get panelExitWgPrivateKeyHelp;

  /// No description provided for @panelExitWgPrivateKeyKeep.
  ///
  /// In en, this message translates to:
  /// **'Empty keeps the current private key.'**
  String get panelExitWgPrivateKeyKeep;

  /// No description provided for @panelExitWgAddresses.
  ///
  /// In en, this message translates to:
  /// **'Interface addresses (Address)'**
  String get panelExitWgAddresses;

  /// No description provided for @panelExitWgAddressesHelp.
  ///
  /// In en, this message translates to:
  /// **'Separate addresses with commas, such as 172.16.0.2/32; IPv4 alone is fine.'**
  String get panelExitWgAddressesHelp;

  /// No description provided for @panelExitWgAddressesRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one address'**
  String get panelExitWgAddressesRequired;

  /// No description provided for @panelExitWgReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get panelExitWgReserved;

  /// No description provided for @panelExitWgReservedHelp.
  ///
  /// In en, this message translates to:
  /// **'Reserved is needed for Cloudflare WARP: three numbers, or WARP\'s client_id. Empty for other servers.'**
  String get panelExitWgReservedHelp;

  /// No description provided for @panelExitWgReservedBad.
  ///
  /// In en, this message translates to:
  /// **'Three numbers from 0 to 255, such as 12,34,56'**
  String get panelExitWgReservedBad;

  /// No description provided for @panelExitWgMtuRange.
  ///
  /// In en, this message translates to:
  /// **'MTU is 576 to 9000; empty uses 1420'**
  String get panelExitWgMtuRange;

  /// No description provided for @panelExitWgKeepAlive.
  ///
  /// In en, this message translates to:
  /// **'Keepalive (seconds)'**
  String get panelExitWgKeepAlive;

  /// No description provided for @panelExitWgKeepAliveRange.
  ///
  /// In en, this message translates to:
  /// **'Keepalive is 0 to 65535 seconds; empty sends none'**
  String get panelExitWgKeepAliveRange;

  /// No description provided for @panelExitWgPreSharedKey.
  ///
  /// In en, this message translates to:
  /// **'Pre-shared key (PresharedKey)'**
  String get panelExitWgPreSharedKey;

  /// No description provided for @panelExitWgPskKeep.
  ///
  /// In en, this message translates to:
  /// **'Set; empty keeps it'**
  String get panelExitWgPskKeep;

  /// No description provided for @panelExitWgRemovePsk.
  ///
  /// In en, this message translates to:
  /// **'Remove the pre-shared key'**
  String get panelExitWgRemovePsk;

  /// No description provided for @panelExitFreedomHelp.
  ///
  /// In en, this message translates to:
  /// **'Leaves from this server another way instead of through another server: another network interface or address, such as a WARP interface installed here.'**
  String get panelExitFreedomHelp;

  /// No description provided for @panelExitFreedomInterface.
  ///
  /// In en, this message translates to:
  /// **'Interface'**
  String get panelExitFreedomInterface;

  /// No description provided for @panelExitFreedomInterfaceHelp.
  ///
  /// In en, this message translates to:
  /// **'An interface name such as warp0 or wg0; empty uses the default route. The source address picks which IP of this server to send from; empty picks one.'**
  String get panelExitFreedomInterfaceHelp;

  /// No description provided for @panelExitFreedomSendThrough.
  ///
  /// In en, this message translates to:
  /// **'Source address'**
  String get panelExitFreedomSendThrough;

  /// No description provided for @panelExitFreedomDomainStrategy.
  ///
  /// In en, this message translates to:
  /// **'Name resolution'**
  String get panelExitFreedomDomainStrategy;

  /// No description provided for @panelExitFreedomDomainStrategyHelp.
  ///
  /// In en, this message translates to:
  /// **'UseIPv4, for example, resolves names to IPv4 on this server first. With “Connect out over IPv4 only” on, the default means ForceIPv4.'**
  String get panelExitFreedomDomainStrategyHelp;

  /// No description provided for @panelExitFreedomStrategyDefault.
  ///
  /// In en, this message translates to:
  /// **'Default (AsIs)'**
  String get panelExitFreedomStrategyDefault;

  /// No description provided for @panelExitTcpTitle.
  ///
  /// In en, this message translates to:
  /// **'TCP tuning (optional)'**
  String get panelExitTcpTitle;

  /// No description provided for @panelExitTcpHelp.
  ///
  /// In en, this message translates to:
  /// **'Only applies when this server connects to the exit directly, not when the exit is a later hop in a chain. Leave it alone if unsure.'**
  String get panelExitTcpHelp;

  /// No description provided for @panelExitTcpFastOpen.
  ///
  /// In en, this message translates to:
  /// **'TCP Fast Open'**
  String get panelExitTcpFastOpen;

  /// No description provided for @panelExitTcpKeepAliveIdle.
  ///
  /// In en, this message translates to:
  /// **'Keepalive idle (seconds)'**
  String get panelExitTcpKeepAliveIdle;

  /// No description provided for @panelExitTcpKeepAliveInterval.
  ///
  /// In en, this message translates to:
  /// **'Keepalive interval (seconds)'**
  String get panelExitTcpKeepAliveInterval;

  /// No description provided for @panelExitTcpSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get panelExitTcpSystem;

  /// No description provided for @panelExitTcpKeepAliveRange.
  ///
  /// In en, this message translates to:
  /// **'Keepalive is 1 to 32767 seconds; empty uses the system\'s setting'**
  String get panelExitTcpKeepAliveRange;

  /// No description provided for @panelExitTcpCongestion.
  ///
  /// In en, this message translates to:
  /// **'Congestion control'**
  String get panelExitTcpCongestion;

  /// No description provided for @panelExitTcpCongestionHelp.
  ///
  /// In en, this message translates to:
  /// **'bbr needs kernel support. If the kernel lacks the one chosen, every connection to this exit fails.'**
  String get panelExitTcpCongestionHelp;

  /// No description provided for @panelExitRoutingLines.
  ///
  /// In en, this message translates to:
  /// **'Where lines leave'**
  String get panelExitRoutingLines;

  /// No description provided for @panelExitRoutingLinesHelp.
  ///
  /// In en, this message translates to:
  /// **'Each line\'s traffic leaves through the exit chosen here, then through that exit\'s next hop, until one goes straight out.'**
  String get panelExitRoutingLinesHelp;

  /// No description provided for @panelExitRoutingNext.
  ///
  /// In en, this message translates to:
  /// **'Next hops'**
  String get panelExitRoutingNext;

  /// No description provided for @panelExitRoutingNextHelp.
  ///
  /// In en, this message translates to:
  /// **'An exit with a next hop hands its traffic on to it, so one line can pass through up to four exits.'**
  String get panelExitRoutingNextHelp;

  /// No description provided for @panelExitRoutingDirect.
  ///
  /// In en, this message translates to:
  /// **'Straight out'**
  String get panelExitRoutingDirect;

  /// No description provided for @panelExitRoutingPending.
  ///
  /// In en, this message translates to:
  /// **'Not applied'**
  String get panelExitRoutingPending;

  /// No description provided for @panelExitRoutingApply.
  ///
  /// In en, this message translates to:
  /// **'Apply changes ({count})'**
  String panelExitRoutingApply(int count);

  /// No description provided for @panelExitRoutingApplyHint.
  ///
  /// In en, this message translates to:
  /// **'Applying restarts Xray once; open connections drop and reconnect.'**
  String get panelExitRoutingApplyHint;

  /// No description provided for @panelExitRoutingApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied; Xray restarted with the new routes'**
  String get panelExitRoutingApplied;

  /// No description provided for @panelExitRoutingDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get panelExitRoutingDiscard;

  /// No description provided for @panelExitRoutingLoop.
  ///
  /// In en, this message translates to:
  /// **'That would go round in a loop: {path}'**
  String panelExitRoutingLoop(String path);

  /// No description provided for @panelExitRoutingTooLong.
  ///
  /// In en, this message translates to:
  /// **'A line can pass through at most {count} exits'**
  String panelExitRoutingTooLong(int count);

  /// No description provided for @panelExitRoutingLeaveTip.
  ///
  /// In en, this message translates to:
  /// **'These routing changes are not applied yet. Applying restarts Xray once; open connections drop and reconnect.'**
  String get panelExitRoutingLeaveTip;

  /// No description provided for @panelExitSaved.
  ///
  /// In en, this message translates to:
  /// **'Exit saved'**
  String get panelExitSaved;

  /// No description provided for @panelExitTcpFastOpenHelp.
  ///
  /// In en, this message translates to:
  /// **'TCP Fast Open saves one round trip when connecting. The exit server needs it on too.'**
  String get panelExitTcpFastOpenHelp;

  /// No description provided for @panelExitTcpKeepAliveHelp.
  ///
  /// In en, this message translates to:
  /// **'Keepalive: how long a connection sits idle before keepalives start, and how often they go after that. Empty uses the system\'s setting.'**
  String get panelExitTcpKeepAliveHelp;

  /// No description provided for @panelExitRoutingLive.
  ///
  /// In en, this message translates to:
  /// **'Carries line traffic'**
  String get panelExitRoutingLive;

  /// No description provided for @panelExitRoutingIdle.
  ///
  /// In en, this message translates to:
  /// **'No line passes through'**
  String get panelExitRoutingIdle;

  /// No description provided for @panelExitRoutingBroken.
  ///
  /// In en, this message translates to:
  /// **'Exit unreachable: {names}'**
  String panelExitRoutingBroken(String names);

  /// No description provided for @panelRuleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get panelRuleAdd;

  /// No description provided for @panelRuleNew.
  ///
  /// In en, this message translates to:
  /// **'New routing rule'**
  String get panelRuleNew;

  /// No description provided for @panelRuleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit routing rule'**
  String get panelRuleEdit;

  /// No description provided for @panelRuleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rules yet; traffic follows the visitors\' and lines\' exits.'**
  String get panelRuleEmpty;

  /// No description provided for @panelRuleOrderTip.
  ///
  /// In en, this message translates to:
  /// **'From the top down, the first rule whose conditions all hold decides. The traffic blocks in Panel settings (mainland China, BitTorrent, IPv6) and the private-network block always come first.'**
  String get panelRuleOrderTip;

  /// No description provided for @panelRuleAnyVisitor.
  ///
  /// In en, this message translates to:
  /// **'Every visitor'**
  String get panelRuleAnyVisitor;

  /// No description provided for @panelRuleAnyLine.
  ///
  /// In en, this message translates to:
  /// **'Every line'**
  String get panelRuleAnyLine;

  /// No description provided for @panelRuleVisitorsGone.
  ///
  /// In en, this message translates to:
  /// **'Its visitors were all deleted; this rule matches no one'**
  String get panelRuleVisitorsGone;

  /// No description provided for @panelRuleLinesGone.
  ///
  /// In en, this message translates to:
  /// **'Its lines were all deleted; this rule matches nothing'**
  String get panelRuleLinesGone;

  /// No description provided for @panelRuleViaLines.
  ///
  /// In en, this message translates to:
  /// **'via {names}'**
  String panelRuleViaLines(String names);

  /// No description provided for @panelRuleFrom.
  ///
  /// In en, this message translates to:
  /// **'from {list}'**
  String panelRuleFrom(String list);

  /// No description provided for @panelRuleListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get panelRuleListSeparator;

  /// No description provided for @panelRuleDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get panelRuleDirect;

  /// No description provided for @panelRuleBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get panelRuleBlock;

  /// No description provided for @panelRuleToExit.
  ///
  /// In en, this message translates to:
  /// **'Exit {name}'**
  String panelRuleToExit(String name);

  /// No description provided for @panelRuleDeleteTip.
  ///
  /// In en, this message translates to:
  /// **'Delete the rule “{name}”? The traffic it matches goes on to the rules after it.'**
  String panelRuleDeleteTip(String name);

  /// No description provided for @panelRuleFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Traffic no rule matches'**
  String get panelRuleFallbackTitle;

  /// No description provided for @panelRuleFallback.
  ///
  /// In en, this message translates to:
  /// **'Fallback exit'**
  String get panelRuleFallback;

  /// No description provided for @panelRuleFallbackDirect.
  ///
  /// In en, this message translates to:
  /// **'Straight out of this server'**
  String get panelRuleFallbackDirect;

  /// No description provided for @panelRuleFallbackTip.
  ///
  /// In en, this message translates to:
  /// **'A visitor with its own exit leaves through it, and a line wired to an exit leaves through that; everything else takes the fallback exit.'**
  String get panelRuleFallbackTip;

  /// No description provided for @panelRuleEnabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get panelRuleEnabled;

  /// No description provided for @panelRuleVisitors.
  ///
  /// In en, this message translates to:
  /// **'Which visitors'**
  String get panelRuleVisitors;

  /// No description provided for @panelRuleLines.
  ///
  /// In en, this message translates to:
  /// **'Arriving on which lines'**
  String get panelRuleLines;

  /// No description provided for @panelRuleChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen'**
  String get panelRuleChosen;

  /// No description provided for @panelRulePickVisitor.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one visitor'**
  String get panelRulePickVisitor;

  /// No description provided for @panelRulePickLine.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one line'**
  String get panelRulePickLine;

  /// No description provided for @panelRuleDomains.
  ///
  /// In en, this message translates to:
  /// **'Destination domains'**
  String get panelRuleDomains;

  /// No description provided for @panelRuleDomainsTip.
  ///
  /// In en, this message translates to:
  /// **'One per line. geosite:openai is a list of domains; domain:example.com includes subdomains; full:api.example.com matches only that name; regexp: takes a regular expression. A bare domain means domain:.'**
  String get panelRuleDomainsTip;

  /// No description provided for @panelRuleIps.
  ///
  /// In en, this message translates to:
  /// **'Destination IPs'**
  String get panelRuleIps;

  /// No description provided for @panelRuleIpsTip.
  ///
  /// In en, this message translates to:
  /// **'One per line: an IP, a range such as 203.0.113.0/24, or a list such as geoip:telegram.'**
  String get panelRuleIpsTip;

  /// No description provided for @panelRuleSources.
  ///
  /// In en, this message translates to:
  /// **'Source IPs'**
  String get panelRuleSources;

  /// No description provided for @panelRuleSourcesTip.
  ///
  /// In en, this message translates to:
  /// **'The address or range a visitor connects from, one per line. On Naive lines the source is always this server, so these never match there.'**
  String get panelRuleSourcesTip;

  /// No description provided for @panelRuleNetwork.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get panelRuleNetwork;

  /// No description provided for @panelRuleNetworkAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get panelRuleNetworkAny;

  /// No description provided for @panelRuleNetworkBoth.
  ///
  /// In en, this message translates to:
  /// **'TCP and UDP'**
  String get panelRuleNetworkBoth;

  /// No description provided for @panelRuleProtocols.
  ///
  /// In en, this message translates to:
  /// **'Protocols'**
  String get panelRuleProtocols;

  /// No description provided for @panelRuleProtocolsTip.
  ///
  /// In en, this message translates to:
  /// **'Matched on the protocol Xray sniffs.'**
  String get panelRuleProtocolsTip;

  /// No description provided for @panelRuleSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get panelRuleSendTo;

  /// No description provided for @panelRuleChooseExit.
  ///
  /// In en, this message translates to:
  /// **'Choose an exit'**
  String get panelRuleChooseExit;

  /// No description provided for @panelRulePickExit.
  ///
  /// In en, this message translates to:
  /// **'Pick an exit'**
  String get panelRulePickExit;

  /// No description provided for @panelRuleNoExits.
  ///
  /// In en, this message translates to:
  /// **'No exits yet; add one under Exits & routing first.'**
  String get panelRuleNoExits;

  /// No description provided for @panelRuleNeedCondition.
  ///
  /// In en, this message translates to:
  /// **'Set at least one condition. To send all other traffic through an exit, use the fallback exit on the rules page.'**
  String get panelRuleNeedCondition;

  /// No description provided for @panelRuleChooseVisitors.
  ///
  /// In en, this message translates to:
  /// **'Choose visitors'**
  String get panelRuleChooseVisitors;

  /// No description provided for @panelRuleChooseLines.
  ///
  /// In en, this message translates to:
  /// **'Choose lines'**
  String get panelRuleChooseLines;

  /// No description provided for @panelRuleNameTip.
  ///
  /// In en, this message translates to:
  /// **'For you, e.g. “AI sites via the US”.'**
  String get panelRuleNameTip;

  /// No description provided for @panelRuleChecked.
  ///
  /// In en, this message translates to:
  /// **'Xray checks the rule before it is saved; one it refuses is not saved.'**
  String get panelRuleChecked;

  /// No description provided for @panelReachCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get panelReachCheckNow;

  /// No description provided for @panelReachChecking.
  ///
  /// In en, this message translates to:
  /// **'Probing from several places; this takes about half a minute…'**
  String get panelReachChecking;

  /// No description provided for @panelReachChecked.
  ///
  /// In en, this message translates to:
  /// **'Check finished'**
  String get panelReachChecked;

  /// No description provided for @panelReachCheckTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Reachability checks are temporarily rate limited. Try again later.'**
  String get panelReachCheckTooSoon;

  /// No description provided for @panelReachCheckBusy.
  ///
  /// In en, this message translates to:
  /// **'Can\'t check right now: a round may already be running, or there is no line to check yet'**
  String get panelReachCheckBusy;

  /// No description provided for @panelReachOff.
  ///
  /// In en, this message translates to:
  /// **'Not turned on yet. When it is on, the panel regularly tests from networks inside mainland China whether this server can still be reached, and emails you when it gets blocked.'**
  String get panelReachOff;

  /// No description provided for @panelReachNoHost.
  ///
  /// In en, this message translates to:
  /// **'There is no server address to test yet. Fill in the public address in Panel settings.'**
  String get panelReachNoHost;

  /// No description provided for @panelReachNoLines.
  ///
  /// In en, this message translates to:
  /// **'No line is enabled, so there is nothing to check yet.'**
  String get panelReachNoLines;

  /// No description provided for @panelReachErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Globalping\'s free allowance ran out, so the last round didn\'t run. It retries by itself when the allowance is back. This doesn\'t mean a line is blocked.'**
  String get panelReachErrorRateLimited;

  /// No description provided for @panelReachErrorTooManyLines.
  ///
  /// In en, this message translates to:
  /// **'There are more lines than one round can cover, so some weren\'t checked this time.'**
  String get panelReachErrorTooManyLines;

  /// No description provided for @panelReachErrorProbeFailed.
  ///
  /// In en, this message translates to:
  /// **'The last round couldn\'t finish and will be retried next time. This doesn\'t mean a line is blocked.'**
  String get panelReachErrorProbeFailed;

  /// No description provided for @panelReachAlertError.
  ///
  /// In en, this message translates to:
  /// **'An alert email couldn\'t be sent and will be retried on the next round. Check the mail server under Schedule & email alerts.'**
  String get panelReachAlertError;

  /// No description provided for @panelReachIpOnly.
  ///
  /// In en, this message translates to:
  /// **'IP only'**
  String get panelReachIpOnly;

  /// No description provided for @panelReachVerdictOk.
  ///
  /// In en, this message translates to:
  /// **'Reachable'**
  String get panelReachVerdictOk;

  /// No description provided for @panelReachVerdictPortBlocked.
  ///
  /// In en, this message translates to:
  /// **'Port looks blocked'**
  String get panelReachVerdictPortBlocked;

  /// No description provided for @panelReachVerdictIpBlocked.
  ///
  /// In en, this message translates to:
  /// **'IP looks blocked'**
  String get panelReachVerdictIpBlocked;

  /// No description provided for @panelReachVerdictDown.
  ///
  /// In en, this message translates to:
  /// **'Line is down'**
  String get panelReachVerdictDown;

  /// No description provided for @panelReachVerdictUnknown.
  ///
  /// In en, this message translates to:
  /// **'Can\'t tell yet'**
  String get panelReachVerdictUnknown;

  /// No description provided for @panelReachNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet.'**
  String get panelReachNotChecked;

  /// No description provided for @panelReachAdvicePortBlocked.
  ///
  /// In en, this message translates to:
  /// **'Mainland China can\'t reach this port while other regions can. Try moving the line to another port first; if the new port stops working soon after, the IP itself is probably blocked.'**
  String get panelReachAdvicePortBlocked;

  /// No description provided for @panelReachAdviceIpBlocked.
  ///
  /// In en, this message translates to:
  /// **'Mainland China can\'t reach this server at all while other regions can. A new port won\'t help; ask your provider for a new IP address.'**
  String get panelReachAdviceIpBlocked;

  /// No description provided for @panelReachAdviceDown.
  ///
  /// In en, this message translates to:
  /// **'Other regions can\'t reach it either, so this is probably not a block: the server or Xray isn\'t running. Check the engine status and the server firewall first.'**
  String get panelReachAdviceDown;

  /// No description provided for @panelReachAdviceUnknown.
  ///
  /// In en, this message translates to:
  /// **'The last round didn\'t return enough data. The next round should settle it.'**
  String get panelReachAdviceUnknown;

  /// No description provided for @panelReachPending.
  ///
  /// In en, this message translates to:
  /// **'The latest round said “{result}”. Later rounds have to agree before that counts, so there is nothing to do yet.'**
  String panelReachPending(String result);

  /// No description provided for @panelReachIpOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'This line uses UDP, and the probes can\'t test UDP ports. This only tells you whether the server\'s IP is reachable, not whether the port is blocked.'**
  String get panelReachIpOnlyHint;

  /// No description provided for @panelReachProbes.
  ///
  /// In en, this message translates to:
  /// **'{cn} of {cnTotal} mainland probes got through, {ctl} of {ctlTotal} elsewhere'**
  String panelReachProbes(int cn, int cnTotal, int ctl, int ctlTotal);

  /// No description provided for @panelReachSince.
  ///
  /// In en, this message translates to:
  /// **'Since {time}'**
  String panelReachSince(String time);

  /// No description provided for @panelReachLastCheck.
  ///
  /// In en, this message translates to:
  /// **'Last check'**
  String get panelReachLastCheck;

  /// No description provided for @panelReachNextCheck.
  ///
  /// In en, this message translates to:
  /// **'Next check'**
  String get panelReachNextCheck;

  /// No description provided for @panelReachNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get panelReachNever;

  /// No description provided for @panelReachSettings.
  ///
  /// In en, this message translates to:
  /// **'Schedule & email alerts'**
  String get panelReachSettings;

  /// No description provided for @panelReachEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} minutes'**
  String panelReachEvery(int minutes);

  /// No description provided for @panelReachScheduleOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get panelReachScheduleOff;

  /// No description provided for @panelReachEnabled.
  ///
  /// In en, this message translates to:
  /// **'Check on a schedule'**
  String get panelReachEnabled;

  /// No description provided for @panelReachDisclosure.
  ///
  /// In en, this message translates to:
  /// **'The check runs through Globalping, a public network measurement service. Once this is on, the panel sends your server\'s address and line ports to Globalping, which will see them. Apart from that the panel only connects to the mail server you enter below: no other third party, and nothing operated by the Mintyx project.'**
  String get panelReachDisclosure;

  /// No description provided for @panelReachInterval.
  ///
  /// In en, this message translates to:
  /// **'Minutes between checks'**
  String get panelReachInterval;

  /// No description provided for @panelReachIntervalHelp.
  ///
  /// In en, this message translates to:
  /// **'Between 10 and 1440; 30 by default. The free allowance is limited, so with many lines the real interval is stretched automatically.'**
  String get panelReachIntervalHelp;

  /// No description provided for @panelReachConfirm.
  ///
  /// In en, this message translates to:
  /// **'Rounds in a row before alerting'**
  String get panelReachConfirm;

  /// No description provided for @panelReachConfirmHelp.
  ///
  /// In en, this message translates to:
  /// **'2 by default, so one network hiccup doesn\'t raise a false alarm. Recovery needs the same number of rounds, so a line that keeps flipping doesn\'t mail you every time.'**
  String get panelReachConfirmHelp;

  /// No description provided for @panelReachRange.
  ///
  /// In en, this message translates to:
  /// **'{label} must be from {min} to {max}'**
  String panelReachRange(String label, int min, int max);

  /// No description provided for @panelReachMail.
  ///
  /// In en, this message translates to:
  /// **'Email alerts'**
  String get panelReachMail;

  /// No description provided for @panelReachMailHelp.
  ///
  /// In en, this message translates to:
  /// **'Mail is sent from your own mailbox. Leave the mail server empty if you don\'t want email; results still show on this page. The account is usually the full email address; leave it empty if the server needs no sign-in. Many mailboxes need a separately generated app password rather than your sign-in password. Separate several recipients with commas.'**
  String get panelReachMailHelp;

  /// No description provided for @panelReachSmtpHost.
  ///
  /// In en, this message translates to:
  /// **'Mail server (SMTP)'**
  String get panelReachSmtpHost;

  /// No description provided for @panelReachSecurity.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get panelReachSecurity;

  /// No description provided for @panelReachSecurityStarttls.
  ///
  /// In en, this message translates to:
  /// **'STARTTLS (usually port 587)'**
  String get panelReachSecurityStarttls;

  /// No description provided for @panelReachSecurityTls.
  ///
  /// In en, this message translates to:
  /// **'SSL/TLS (usually port 465)'**
  String get panelReachSecurityTls;

  /// No description provided for @panelReachSecurityNone.
  ///
  /// In en, this message translates to:
  /// **'None (only for servers that need no sign-in)'**
  String get panelReachSecurityNone;

  /// No description provided for @panelReachUsername.
  ///
  /// In en, this message translates to:
  /// **'Mailbox account'**
  String get panelReachUsername;

  /// No description provided for @panelReachPassword.
  ///
  /// In en, this message translates to:
  /// **'Password or app password'**
  String get panelReachPassword;

  /// No description provided for @panelReachPasswordKeep.
  ///
  /// In en, this message translates to:
  /// **'Saved. Leave empty to keep it.'**
  String get panelReachPasswordKeep;

  /// No description provided for @panelReachFrom.
  ///
  /// In en, this message translates to:
  /// **'From address'**
  String get panelReachFrom;

  /// No description provided for @panelReachTo.
  ///
  /// In en, this message translates to:
  /// **'Send alerts to'**
  String get panelReachTo;

  /// No description provided for @panelReachNoneSignIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in needs encryption. Choose STARTTLS or SSL/TLS, or leave the mailbox account empty.'**
  String get panelReachNoneSignIn;

  /// No description provided for @panelReachPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter the password again after changing the mail server or account'**
  String get panelReachPasswordAgain;

  /// No description provided for @panelReachTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test email'**
  String get panelReachTest;

  /// No description provided for @panelReachTestSent.
  ///
  /// In en, this message translates to:
  /// **'Test email sent. Check your inbox, and the spam folder too.'**
  String get panelReachTestSent;

  /// No description provided for @panelReachTestFailed.
  ///
  /// In en, this message translates to:
  /// **'It wasn\'t sent. The mail server answered: {error}'**
  String panelReachTestFailed(String error);

  /// No description provided for @panelAttackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who is scanning your server, guessing your password and probing your lines. Sources stay for {days} days after they were last seen.'**
  String panelAttackSubtitle(int days);

  /// No description provided for @panelAttackClear.
  ///
  /// In en, this message translates to:
  /// **'Clear records'**
  String get panelAttackClear;

  /// No description provided for @panelAttackClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear every attack record? {count, plural, =1{1 recorded source and its history are} other{{count} recorded sources and their history are}} deleted, and recording starts over from now.'**
  String panelAttackClearConfirm(int count);

  /// No description provided for @panelAttackCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get panelAttackCleared;

  /// No description provided for @panelAttackSshUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server has no systemd journal, so SSH login attempts cannot be read. Only probes against your lines are shown.'**
  String get panelAttackSshUnavailable;

  /// No description provided for @panelAttackSshError.
  ///
  /// In en, this message translates to:
  /// **'Reading the SSH log failed last time. The panel will start reading again from now.'**
  String get panelAttackSshError;

  /// No description provided for @panelAttackEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attacks recorded yet. A server on the public internet is usually scanned within minutes.'**
  String get panelAttackEmpty;

  /// No description provided for @panelAttackEmptyStarting.
  ///
  /// In en, this message translates to:
  /// **'Reading the logs, one moment…'**
  String get panelAttackEmptyStarting;

  /// No description provided for @panelAttackStatHits.
  ///
  /// In en, this message translates to:
  /// **'Attacks'**
  String get panelAttackStatHits;

  /// No description provided for @panelAttackStatSources.
  ///
  /// In en, this message translates to:
  /// **'Source IPs'**
  String get panelAttackStatSources;

  /// No description provided for @panelAttackKinds.
  ///
  /// In en, this message translates to:
  /// **'Attack types'**
  String get panelAttackKinds;

  /// No description provided for @panelAttackKindSshLogin.
  ///
  /// In en, this message translates to:
  /// **'SSH password guessing'**
  String get panelAttackKindSshLogin;

  /// No description provided for @panelAttackKindSshInvalidUser.
  ///
  /// In en, this message translates to:
  /// **'SSH user name guessing'**
  String get panelAttackKindSshInvalidUser;

  /// No description provided for @panelAttackKindSshScan.
  ///
  /// In en, this message translates to:
  /// **'SSH scan'**
  String get panelAttackKindSshScan;

  /// No description provided for @panelAttackKindLineProbe.
  ///
  /// In en, this message translates to:
  /// **'Line probe'**
  String get panelAttackKindLineProbe;

  /// No description provided for @panelAttackKindLineBadAuth.
  ///
  /// In en, this message translates to:
  /// **'Invalid line credentials'**
  String get panelAttackKindLineBadAuth;

  /// No description provided for @panelAttackKindSshLoginDesc.
  ///
  /// In en, this message translates to:
  /// **'Repeated login attempts on accounts that exist, such as root'**
  String get panelAttackKindSshLoginDesc;

  /// No description provided for @panelAttackKindSshInvalidUserDesc.
  ///
  /// In en, this message translates to:
  /// **'Trying names like admin or test that the server does not have'**
  String get panelAttackKindSshInvalidUserDesc;

  /// No description provided for @panelAttackKindSshScanDesc.
  ///
  /// In en, this message translates to:
  /// **'Connected to the SSH port and left without trying to log in'**
  String get panelAttackKindSshScanDesc;

  /// No description provided for @panelAttackKindLineProbeDesc.
  ///
  /// In en, this message translates to:
  /// **'Reached a line\'s port with the wrong handshake: scanners and active probes'**
  String get panelAttackKindLineProbeDesc;

  /// No description provided for @panelAttackKindLineBadAuthDesc.
  ///
  /// In en, this message translates to:
  /// **'Right protocol, wrong key. May also be a disabled visitor\'s device'**
  String get panelAttackKindLineBadAuthDesc;

  /// No description provided for @panelAttackIps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 IP} other{{count} IPs}}'**
  String panelAttackIps(int count);

  /// No description provided for @panelAttackHits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attack} other{{count} attacks}}'**
  String panelAttackHits(int count);

  /// No description provided for @panelAttackTrend.
  ///
  /// In en, this message translates to:
  /// **'Last {days} days'**
  String panelAttackTrend(int days);

  /// No description provided for @panelAttackTrendUtc.
  ///
  /// In en, this message translates to:
  /// **'Counted by UTC date'**
  String get panelAttackTrendUtc;

  /// No description provided for @panelAttackOrigins.
  ///
  /// In en, this message translates to:
  /// **'Where they come from'**
  String get panelAttackOrigins;

  /// No description provided for @panelAttackOriginsOff.
  ///
  /// In en, this message translates to:
  /// **'Origin lookup is off, so there are only IP addresses here: no country, network or abuse contact. Turn it on at the bottom of this page.'**
  String get panelAttackOriginsOff;

  /// No description provided for @panelAttackOriginsPaused.
  ///
  /// In en, this message translates to:
  /// **'Too many lookups; the registry asked us to wait. Continuing after {time}.'**
  String panelAttackOriginsPaused(String time);

  /// No description provided for @panelAttackOriginsError.
  ///
  /// In en, this message translates to:
  /// **'The last lookup failed: {error}'**
  String panelAttackOriginsError(String error);

  /// No description provided for @panelAttackOriginsWorking.
  ///
  /// In en, this message translates to:
  /// **'Looking up origins. Check back in a little while.'**
  String get panelAttackOriginsWorking;

  /// No description provided for @panelAttackOriginsNone.
  ///
  /// In en, this message translates to:
  /// **'No origin could be found for any source.'**
  String get panelAttackOriginsNone;

  /// No description provided for @panelAttackCountries.
  ///
  /// In en, this message translates to:
  /// **'By country or region'**
  String get panelAttackCountries;

  /// No description provided for @panelAttackNetworks.
  ///
  /// In en, this message translates to:
  /// **'Networks with the most attacks'**
  String get panelAttackNetworks;

  /// No description provided for @panelAttackNoAbuse.
  ///
  /// In en, this message translates to:
  /// **'No abuse contact registered'**
  String get panelAttackNoAbuse;

  /// No description provided for @panelAttackCopyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy abuse email'**
  String get panelAttackCopyEmail;

  /// No description provided for @panelAttackOriginsNote.
  ///
  /// In en, this message translates to:
  /// **'{done, plural, =1{1 source looked up} other{{done} sources looked up}}, {pending} waiting. The country is where the address range is registered, which is not always where the machine is.'**
  String panelAttackOriginsNote(int done, int pending);

  /// No description provided for @panelAttackSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get panelAttackSources;

  /// No description provided for @panelAttackFilterKind.
  ///
  /// In en, this message translates to:
  /// **'Filter by attack type'**
  String get panelAttackFilterKind;

  /// No description provided for @panelAttackFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get panelAttackFilterAll;

  /// No description provided for @panelAttackClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get panelAttackClearFilters;

  /// No description provided for @panelAttackEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No source matches the filter'**
  String get panelAttackEmptyFiltered;

  /// No description provided for @panelAttackLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get panelAttackLookupFailed;

  /// No description provided for @panelAttackLookupPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for lookup'**
  String get panelAttackLookupPending;

  /// No description provided for @panelAttackLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String panelAttackLastSeen(String time);

  /// No description provided for @panelAttackLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get panelAttackLoadMore;

  /// No description provided for @panelAttackShown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 source} other{{count} sources}}'**
  String panelAttackShown(int count);

  /// No description provided for @panelAttackFirstSeen.
  ///
  /// In en, this message translates to:
  /// **'First seen'**
  String get panelAttackFirstSeen;

  /// No description provided for @panelAttackLastSeenTitle.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get panelAttackLastSeenTitle;

  /// No description provided for @panelAttackDid.
  ///
  /// In en, this message translates to:
  /// **'What it did'**
  String get panelAttackDid;

  /// No description provided for @panelAttackOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get panelAttackOrigin;

  /// No description provided for @panelAttackCountry.
  ///
  /// In en, this message translates to:
  /// **'Country or region'**
  String get panelAttackCountry;

  /// No description provided for @panelAttackNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get panelAttackNetwork;

  /// No description provided for @panelAttackNetRange.
  ///
  /// In en, this message translates to:
  /// **'Address range'**
  String get panelAttackNetRange;

  /// No description provided for @panelAttackRegistry.
  ///
  /// In en, this message translates to:
  /// **'Registry'**
  String get panelAttackRegistry;

  /// No description provided for @panelAttackAbuseContact.
  ///
  /// In en, this message translates to:
  /// **'Abuse contact'**
  String get panelAttackAbuseContact;

  /// No description provided for @panelAttackReport.
  ///
  /// In en, this message translates to:
  /// **'Abuse report'**
  String get panelAttackReport;

  /// No description provided for @panelAttackReportIntro.
  ///
  /// In en, this message translates to:
  /// **'This is a complaint to the operator of the source\'s network, in English because abuse desks read English. The panel does not send it: mail it from your own mailbox.'**
  String get panelAttackReportIntro;

  /// No description provided for @panelAttackReportNoAddress.
  ///
  /// In en, this message translates to:
  /// **'This address range has no abuse contact registered, or it has not been looked up yet. Try again later, or look for an abuse contact on the network\'s website.'**
  String get panelAttackReportNoAddress;

  /// No description provided for @panelAttackReportLookupOff.
  ///
  /// In en, this message translates to:
  /// **'Origin lookup is off, so there is no one to address this to. Turn it on on the Attacks page and the network\'s abuse contact is filled in here.'**
  String get panelAttackReportLookupOff;

  /// No description provided for @panelAttackReportTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get panelAttackReportTo;

  /// No description provided for @panelAttackReportSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get panelAttackReportSubject;

  /// No description provided for @panelAttackReportBody.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get panelAttackReportBody;

  /// No description provided for @panelAttackReportHint.
  ///
  /// In en, this message translates to:
  /// **'With webmail such as Gmail, copy the recipient, subject and message over one by one. Sending it shows the recipient your server\'s IP and your email address.'**
  String get panelAttackReportHint;

  /// No description provided for @panelAttackReportCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy everything'**
  String get panelAttackReportCopyAll;

  /// No description provided for @panelAttackReportOpenMail.
  ///
  /// In en, this message translates to:
  /// **'Open in mail app'**
  String get panelAttackReportOpenMail;

  /// No description provided for @panelAttackLookupTitle.
  ///
  /// In en, this message translates to:
  /// **'Origin lookup'**
  String get panelAttackLookupTitle;

  /// No description provided for @panelAttackLookup.
  ///
  /// In en, this message translates to:
  /// **'Look up where attack sources are from and their abuse contacts'**
  String get panelAttackLookup;

  /// No description provided for @panelAttackLookupDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Attack records come from this server\'s own logs and need no network access. With this on, the panel also finds out which country and network each source belongs to, and where to report it. Lookups use the public RDAP service of the regional internet registries: the panel connects to IANA (data.iana.org) and to registries such as APNIC, ARIN, RIPE NCC, LACNIC and AFRINIC, and sends them the attackers\' IP addresses; they also see this server\'s address. No other third party is involved, and nothing goes through the Mintyx project\'s servers.'**
  String get panelAttackLookupDisclosure;

  /// No description provided for @panelAttackCopyIp.
  ///
  /// In en, this message translates to:
  /// **'Copy IP'**
  String get panelAttackCopyIp;

  /// No description provided for @panelAttackReportNoMailApp.
  ///
  /// In en, this message translates to:
  /// **'No mail app opened the report. Copy everything and paste it into your mail instead.'**
  String get panelAttackReportNoMailApp;

  /// No description provided for @panelAppCategoryWeb.
  ///
  /// In en, this message translates to:
  /// **'Web servers'**
  String get panelAppCategoryWeb;

  /// No description provided for @panelAppCategoryContainer.
  ///
  /// In en, this message translates to:
  /// **'Containers'**
  String get panelAppCategoryContainer;

  /// No description provided for @panelAppCategoryTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get panelAppCategoryTools;

  /// No description provided for @panelAppCategoryAi.
  ///
  /// In en, this message translates to:
  /// **'AI agents'**
  String get panelAppCategoryAi;

  /// No description provided for @panelAppDescNginx.
  ///
  /// In en, this message translates to:
  /// **'A web server that also works as a reverse proxy. Uses port 80 once installed.'**
  String get panelAppDescNginx;

  /// No description provided for @panelAppDescCaddy.
  ///
  /// In en, this message translates to:
  /// **'An easy-to-configure web server that gets HTTPS certificates by itself. Uses port 80 once installed.'**
  String get panelAppDescCaddy;

  /// No description provided for @panelAppDescDocker.
  ///
  /// In en, this message translates to:
  /// **'Runs ready-made services in containers.'**
  String get panelAppDescDocker;

  /// No description provided for @panelAppDescVnstat.
  ///
  /// In en, this message translates to:
  /// **'Keeps daily and monthly traffic totals for the whole server.'**
  String get panelAppDescVnstat;

  /// No description provided for @panelAppDescIperf3.
  ///
  /// In en, this message translates to:
  /// **'Measures the bandwidth between this server and another machine.'**
  String get panelAppDescIperf3;

  /// No description provided for @panelAppDescHtop.
  ///
  /// In en, this message translates to:
  /// **'Shows CPU, memory and process usage in a terminal.'**
  String get panelAppDescHtop;

  /// No description provided for @panelAppDescFail2ban.
  ///
  /// In en, this message translates to:
  /// **'Shuts out addresses that keep guessing SSH passwords: by default, 5 failed logins within 10 minutes keep an address off SSH for 10 minutes. It watches SSH only, not the lines. Get your own password wrong too often and you are shut out as well; wait 10 minutes.'**
  String get panelAppDescFail2ban;

  /// No description provided for @panelAppDescClaudeCode.
  ///
  /// In en, this message translates to:
  /// **'Anthropic\'s coding agent for the terminal. Once installed, connect to the server over SSH and run claude to sign in.'**
  String get panelAppDescClaudeCode;

  /// No description provided for @panelAppDescCodex.
  ///
  /// In en, this message translates to:
  /// **'OpenAI\'s coding agent for the terminal; it accepts a ChatGPT account. Once installed, connect to the server over SSH and run codex.'**
  String get panelAppDescCodex;

  /// No description provided for @panelAppDescHermesAgent.
  ///
  /// In en, this message translates to:
  /// **'An open-source agent from Nous Research that you can also reach from chat apps like Telegram. Once installed, connect to the server over SSH and run hermes setup to set it up; to keep it running for chat apps, also run hermes gateway install.'**
  String get panelAppDescHermesAgent;

  /// No description provided for @panelAppDescOpenclaw.
  ///
  /// In en, this message translates to:
  /// **'An open-source personal AI assistant you talk to in chat apps like WhatsApp and Telegram. Once installed, connect to the server over SSH and run openclaw onboard --install-daemon to set it up and keep it running.'**
  String get panelAppDescOpenclaw;

  /// No description provided for @panelAppStatusNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get panelAppStatusNotInstalled;

  /// No description provided for @panelAppStatusInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get panelAppStatusInstalled;

  /// No description provided for @panelAppStatusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get panelAppStatusStopped;

  /// No description provided for @panelAppStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start'**
  String get panelAppStatusFailed;

  /// No description provided for @panelAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get panelAppVersion;

  /// No description provided for @panelAppInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get panelAppInstall;

  /// No description provided for @panelAppUninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get panelAppUninstall;

  /// No description provided for @panelAppStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get panelAppStart;

  /// No description provided for @panelAppStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get panelAppStop;

  /// No description provided for @panelAppBusyInstall.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get panelAppBusyInstall;

  /// No description provided for @panelAppBusyRemove.
  ///
  /// In en, this message translates to:
  /// **'Uninstalling…'**
  String get panelAppBusyRemove;

  /// No description provided for @panelAppBusyStart.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get panelAppBusyStart;

  /// No description provided for @panelAppBusyStop.
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get panelAppBusyStop;

  /// No description provided for @panelAppBusyRestart.
  ///
  /// In en, this message translates to:
  /// **'Restarting…'**
  String get panelAppBusyRestart;

  /// No description provided for @panelAppDoneInstall.
  ///
  /// In en, this message translates to:
  /// **'{name} is installed'**
  String panelAppDoneInstall(String name);

  /// No description provided for @panelAppDoneRemove.
  ///
  /// In en, this message translates to:
  /// **'{name} was uninstalled'**
  String panelAppDoneRemove(String name);

  /// No description provided for @panelAppDoneStart.
  ///
  /// In en, this message translates to:
  /// **'{name} was started'**
  String panelAppDoneStart(String name);

  /// No description provided for @panelAppDoneStop.
  ///
  /// In en, this message translates to:
  /// **'{name} was stopped'**
  String panelAppDoneStop(String name);

  /// No description provided for @panelAppDoneRestart.
  ///
  /// In en, this message translates to:
  /// **'{name} was restarted'**
  String panelAppDoneRestart(String name);

  /// No description provided for @panelAppFailedInstall.
  ///
  /// In en, this message translates to:
  /// **'Installing {name} failed'**
  String panelAppFailedInstall(String name);

  /// No description provided for @panelAppFailedRemove.
  ///
  /// In en, this message translates to:
  /// **'Uninstalling {name} failed'**
  String panelAppFailedRemove(String name);

  /// No description provided for @panelAppFailedStart.
  ///
  /// In en, this message translates to:
  /// **'Starting {name} failed'**
  String panelAppFailedStart(String name);

  /// No description provided for @panelAppFailedStop.
  ///
  /// In en, this message translates to:
  /// **'Stopping {name} failed'**
  String panelAppFailedStop(String name);

  /// No description provided for @panelAppFailedRestart.
  ///
  /// In en, this message translates to:
  /// **'Restarting {name} failed'**
  String panelAppFailedRestart(String name);

  /// No description provided for @panelAppStopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop {name}? It will not start at boot either, until you start it again.'**
  String panelAppStopConfirm(String name);

  /// No description provided for @panelAppRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Uninstall {name}? The program is removed from the server; its configuration files stay.'**
  String panelAppRemoveConfirm(String name);

  /// No description provided for @panelAppUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Apps cannot be managed on this server'**
  String get panelAppUnsupported;

  /// No description provided for @panelAppUnsupportedOs.
  ///
  /// In en, this message translates to:
  /// **'The panel is not running on Linux.'**
  String get panelAppUnsupportedOs;

  /// No description provided for @panelAppUnsupportedRoot.
  ///
  /// In en, this message translates to:
  /// **'The panel is not running as root, so it cannot install software.'**
  String get panelAppUnsupportedRoot;

  /// No description provided for @panelAppUnsupportedSystemd.
  ///
  /// In en, this message translates to:
  /// **'This server does not use systemd.'**
  String get panelAppUnsupportedSystemd;

  /// No description provided for @panelAppUnsupportedApt.
  ///
  /// In en, this message translates to:
  /// **'Only apt-based systems (Debian, Ubuntu) are supported for now.'**
  String get panelAppUnsupportedApt;

  /// No description provided for @panelAppPortTaken.
  ///
  /// In en, this message translates to:
  /// **'Port {port} is already in use, perhaps by a line or other software. Free it before installing.'**
  String panelAppPortTaken(int port);

  /// No description provided for @panelAppJobBusy.
  ///
  /// In en, this message translates to:
  /// **'The previous action is still running. Try again when it finishes.'**
  String get panelAppJobBusy;

  /// No description provided for @panelAppStateChanged.
  ///
  /// In en, this message translates to:
  /// **'The app changed in the meantime. Check its status and try again.'**
  String get panelAppStateChanged;

  /// No description provided for @panelAppSource.
  ///
  /// In en, this message translates to:
  /// **'Packages come from the system\'s own package sources (apt). The server downloads them itself; no third party is involved.'**
  String get panelAppSource;

  /// No description provided for @panelAppLog.
  ///
  /// In en, this message translates to:
  /// **'Command output'**
  String get panelAppLog;

  /// No description provided for @panelAppLastAction.
  ///
  /// In en, this message translates to:
  /// **'Last action'**
  String get panelAppLastAction;

  /// No description provided for @panelAuditEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get panelAuditEmpty;

  /// No description provided for @panelAuditLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load earlier entries'**
  String get panelAuditLoadMore;

  /// No description provided for @panelAuditNoMore.
  ///
  /// In en, this message translates to:
  /// **'No earlier entries'**
  String get panelAuditNoMore;

  /// No description provided for @panelAuditByToken.
  ///
  /// In en, this message translates to:
  /// **'Token: {name}'**
  String panelAuditByToken(String name);

  /// No description provided for @panelAuditByKey.
  ///
  /// In en, this message translates to:
  /// **'Login key: {name}'**
  String panelAuditByKey(String name);

  /// No description provided for @panelAuditRepeated.
  ///
  /// In en, this message translates to:
  /// **'{count} times, last at {time}'**
  String panelAuditRepeated(int count, String time);

  /// No description provided for @panelAuditByCli.
  ///
  /// In en, this message translates to:
  /// **'Server command line'**
  String get panelAuditByCli;

  /// No description provided for @panelAuditByServer.
  ///
  /// In en, this message translates to:
  /// **'On the server'**
  String get panelAuditByServer;

  /// No description provided for @panelAuditActionSetup.
  ///
  /// In en, this message translates to:
  /// **'Admin account created'**
  String get panelAuditActionSetup;

  /// No description provided for @panelAuditActionLoginOk.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get panelAuditActionLoginOk;

  /// No description provided for @panelAuditActionLoginFail.
  ///
  /// In en, this message translates to:
  /// **'Failed sign-in'**
  String get panelAuditActionLoginFail;

  /// No description provided for @panelAuditActionLogout.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get panelAuditActionLogout;

  /// No description provided for @panelAuditActionPasswordChange.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get panelAuditActionPasswordChange;

  /// No description provided for @panelAuditActionPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset on the server'**
  String get panelAuditActionPasswordReset;

  /// No description provided for @panelAuditActionTotpEnable.
  ///
  /// In en, this message translates to:
  /// **'Turned on two-step sign-in'**
  String get panelAuditActionTotpEnable;

  /// No description provided for @panelAuditActionTotpDisable.
  ///
  /// In en, this message translates to:
  /// **'Turned off two-step sign-in'**
  String get panelAuditActionTotpDisable;

  /// No description provided for @panelAuditActionTokenCreate.
  ///
  /// In en, this message translates to:
  /// **'Made an API token'**
  String get panelAuditActionTokenCreate;

  /// No description provided for @panelAuditActionTokenRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoked an API token'**
  String get panelAuditActionTokenRevoke;

  /// No description provided for @panelAuditActionTokenRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused a token\'s call'**
  String get panelAuditActionTokenRefused;

  /// No description provided for @panelAuditActionApiCall.
  ///
  /// In en, this message translates to:
  /// **'API call with a token'**
  String get panelAuditActionApiCall;

  /// No description provided for @panelAuditActionFirewallOpen.
  ///
  /// In en, this message translates to:
  /// **'Opened a line\'s port in the firewall'**
  String get panelAuditActionFirewallOpen;

  /// No description provided for @panelAuditActionFirewallOpenFail.
  ///
  /// In en, this message translates to:
  /// **'Could not open a port in the firewall'**
  String get panelAuditActionFirewallOpenFail;

  /// No description provided for @panelAuditActionFirewallClose.
  ///
  /// In en, this message translates to:
  /// **'Closed a line\'s port in the firewall'**
  String get panelAuditActionFirewallClose;

  /// No description provided for @panelAuditActionFirewallCloseFail.
  ///
  /// In en, this message translates to:
  /// **'Could not close a port in the firewall'**
  String get panelAuditActionFirewallCloseFail;

  /// No description provided for @panelAuditActionLineCreate.
  ///
  /// In en, this message translates to:
  /// **'Line created'**
  String get panelAuditActionLineCreate;

  /// No description provided for @panelAuditActionLineUpdate.
  ///
  /// In en, this message translates to:
  /// **'Line changed'**
  String get panelAuditActionLineUpdate;

  /// No description provided for @panelAuditActionLineDelete.
  ///
  /// In en, this message translates to:
  /// **'Line deleted'**
  String get panelAuditActionLineDelete;

  /// No description provided for @panelAuditActionLineEnable.
  ///
  /// In en, this message translates to:
  /// **'Line switched on'**
  String get panelAuditActionLineEnable;

  /// No description provided for @panelAuditActionLineDisable.
  ///
  /// In en, this message translates to:
  /// **'Line switched off'**
  String get panelAuditActionLineDisable;

  /// No description provided for @panelAuditActionPortFree.
  ///
  /// In en, this message translates to:
  /// **'Program holding a port stopped'**
  String get panelAuditActionPortFree;

  /// No description provided for @panelAuditActionLineCoverSwitch.
  ///
  /// In en, this message translates to:
  /// **'Cover site replaced automatically'**
  String get panelAuditActionLineCoverSwitch;

  /// No description provided for @panelAuditActionClientCreate.
  ///
  /// In en, this message translates to:
  /// **'Visitor created'**
  String get panelAuditActionClientCreate;

  /// No description provided for @panelAuditActionClientUpdate.
  ///
  /// In en, this message translates to:
  /// **'Visitor changed'**
  String get panelAuditActionClientUpdate;

  /// No description provided for @panelAuditActionClientDelete.
  ///
  /// In en, this message translates to:
  /// **'Visitor deleted'**
  String get panelAuditActionClientDelete;

  /// No description provided for @panelAuditActionClientDisable.
  ///
  /// In en, this message translates to:
  /// **'Visitor paused'**
  String get panelAuditActionClientDisable;

  /// No description provided for @panelAuditActionClientEnable.
  ///
  /// In en, this message translates to:
  /// **'Visitor resumed'**
  String get panelAuditActionClientEnable;

  /// No description provided for @panelAuditActionClientResetTraffic.
  ///
  /// In en, this message translates to:
  /// **'Visitor data reset'**
  String get panelAuditActionClientResetTraffic;

  /// No description provided for @panelAuditActionClientRotate.
  ///
  /// In en, this message translates to:
  /// **'Visitor keys replaced'**
  String get panelAuditActionClientRotate;

  /// No description provided for @panelAuditActionClientCycleReset.
  ///
  /// In en, this message translates to:
  /// **'Visitor data reset for the month'**
  String get panelAuditActionClientCycleReset;

  /// No description provided for @panelAuditActionClientRemoteLineCreate.
  ///
  /// In en, this message translates to:
  /// **'Line from another server merged'**
  String get panelAuditActionClientRemoteLineCreate;

  /// No description provided for @panelAuditActionClientRemoteLineUpdate.
  ///
  /// In en, this message translates to:
  /// **'Merged line changed'**
  String get panelAuditActionClientRemoteLineUpdate;

  /// No description provided for @panelAuditActionClientRemoteLineDelete.
  ///
  /// In en, this message translates to:
  /// **'Merged line removed'**
  String get panelAuditActionClientRemoteLineDelete;

  /// No description provided for @panelAuditActionExitCreate.
  ///
  /// In en, this message translates to:
  /// **'Exit added'**
  String get panelAuditActionExitCreate;

  /// No description provided for @panelAuditActionExitUpdate.
  ///
  /// In en, this message translates to:
  /// **'Exit changed'**
  String get panelAuditActionExitUpdate;

  /// No description provided for @panelAuditActionExitDelete.
  ///
  /// In en, this message translates to:
  /// **'Exit deleted'**
  String get panelAuditActionExitDelete;

  /// No description provided for @panelAuditActionRoutingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Routes rewired'**
  String get panelAuditActionRoutingUpdate;

  /// No description provided for @panelAuditActionRuleCreate.
  ///
  /// In en, this message translates to:
  /// **'Routing rule added'**
  String get panelAuditActionRuleCreate;

  /// No description provided for @panelAuditActionRuleUpdate.
  ///
  /// In en, this message translates to:
  /// **'Routing rule changed'**
  String get panelAuditActionRuleUpdate;

  /// No description provided for @panelAuditActionRuleDelete.
  ///
  /// In en, this message translates to:
  /// **'Routing rule deleted'**
  String get panelAuditActionRuleDelete;

  /// No description provided for @panelAuditActionRuleReorder.
  ///
  /// In en, this message translates to:
  /// **'Routing rules reordered'**
  String get panelAuditActionRuleReorder;

  /// No description provided for @panelAuditActionRuleFallback.
  ///
  /// In en, this message translates to:
  /// **'Fallback exit changed'**
  String get panelAuditActionRuleFallback;

  /// No description provided for @panelAuditActionEngineRestart.
  ///
  /// In en, this message translates to:
  /// **'Engine restarted'**
  String get panelAuditActionEngineRestart;

  /// No description provided for @panelAuditActionSettingsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Settings changed'**
  String get panelAuditActionSettingsUpdate;

  /// No description provided for @panelAuditActionSettingsTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic rules changed'**
  String get panelAuditActionSettingsTraffic;

  /// No description provided for @panelAuditActionSettingsConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection timeouts changed'**
  String get panelAuditActionSettingsConnection;

  /// No description provided for @panelAuditActionReachConfigure.
  ///
  /// In en, this message translates to:
  /// **'Reachability check settings changed'**
  String get panelAuditActionReachConfigure;

  /// No description provided for @panelAuditActionReachCheck.
  ///
  /// In en, this message translates to:
  /// **'Reachability checked by hand'**
  String get panelAuditActionReachCheck;

  /// No description provided for @panelAuditActionReachTestEmail.
  ///
  /// In en, this message translates to:
  /// **'Test email sent'**
  String get panelAuditActionReachTestEmail;

  /// No description provided for @panelAuditActionAttackConfigure.
  ///
  /// In en, this message translates to:
  /// **'Attack origin lookup changed'**
  String get panelAuditActionAttackConfigure;

  /// No description provided for @panelAuditActionAttackClear.
  ///
  /// In en, this message translates to:
  /// **'Attack records cleared'**
  String get panelAuditActionAttackClear;

  /// No description provided for @panelAuditActionAppInstall.
  ///
  /// In en, this message translates to:
  /// **'App installed'**
  String get panelAuditActionAppInstall;

  /// No description provided for @panelAuditActionAppInstallFail.
  ///
  /// In en, this message translates to:
  /// **'App install failed'**
  String get panelAuditActionAppInstallFail;

  /// No description provided for @panelAuditActionAppRemove.
  ///
  /// In en, this message translates to:
  /// **'App uninstalled'**
  String get panelAuditActionAppRemove;

  /// No description provided for @panelAuditActionAppRemoveFail.
  ///
  /// In en, this message translates to:
  /// **'App uninstall failed'**
  String get panelAuditActionAppRemoveFail;

  /// No description provided for @panelAuditActionAppStart.
  ///
  /// In en, this message translates to:
  /// **'App started'**
  String get panelAuditActionAppStart;

  /// No description provided for @panelAuditActionAppStartFail.
  ///
  /// In en, this message translates to:
  /// **'App start failed'**
  String get panelAuditActionAppStartFail;

  /// No description provided for @panelAuditActionAppStop.
  ///
  /// In en, this message translates to:
  /// **'App stopped'**
  String get panelAuditActionAppStop;

  /// No description provided for @panelAuditActionAppStopFail.
  ///
  /// In en, this message translates to:
  /// **'App stop failed'**
  String get panelAuditActionAppStopFail;

  /// No description provided for @panelAuditActionAppRestart.
  ///
  /// In en, this message translates to:
  /// **'App restarted'**
  String get panelAuditActionAppRestart;

  /// No description provided for @panelAuditActionAppRestartFail.
  ///
  /// In en, this message translates to:
  /// **'App restart failed'**
  String get panelAuditActionAppRestartFail;

  /// No description provided for @panelAuditActionLoginKeyAdd.
  ///
  /// In en, this message translates to:
  /// **'Added a login key'**
  String get panelAuditActionLoginKeyAdd;

  /// No description provided for @panelAuditActionLoginKeyExchange.
  ///
  /// In en, this message translates to:
  /// **'Traded a token for login keys'**
  String get panelAuditActionLoginKeyExchange;

  /// No description provided for @panelAuditActionLoginKeyUpdate.
  ///
  /// In en, this message translates to:
  /// **'Changed a login key'**
  String get panelAuditActionLoginKeyUpdate;

  /// No description provided for @panelAuditActionLoginKeyRevoke.
  ///
  /// In en, this message translates to:
  /// **'Removed a login key'**
  String get panelAuditActionLoginKeyRevoke;

  /// No description provided for @panelAuditActionCertIssue.
  ///
  /// In en, this message translates to:
  /// **'Issued a certificate'**
  String get panelAuditActionCertIssue;

  /// No description provided for @panelAuditActionCertIssueFail.
  ///
  /// In en, this message translates to:
  /// **'Certificate issue failed'**
  String get panelAuditActionCertIssueFail;

  /// No description provided for @panelAuditActionCertRenew.
  ///
  /// In en, this message translates to:
  /// **'Renewed a certificate'**
  String get panelAuditActionCertRenew;

  /// No description provided for @panelAuditActionCertRenewFail.
  ///
  /// In en, this message translates to:
  /// **'Certificate renewal failed'**
  String get panelAuditActionCertRenewFail;

  /// No description provided for @panelAuditActionTerminalOpen.
  ///
  /// In en, this message translates to:
  /// **'Opened a terminal'**
  String get panelAuditActionTerminalOpen;

  /// No description provided for @panelSettingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'Connection & subscriptions'**
  String get panelSettingsGeneral;

  /// No description provided for @panelSettingsPublicHost.
  ///
  /// In en, this message translates to:
  /// **'Public address'**
  String get panelSettingsPublicHost;

  /// No description provided for @panelSettingsPublicHostTip.
  ///
  /// In en, this message translates to:
  /// **'The domain or IP clients use to reach this server. It goes into share links.'**
  String get panelSettingsPublicHostTip;

  /// No description provided for @panelSettingsSubscriptionBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Subscription URL prefix'**
  String get panelSettingsSubscriptionBaseUrl;

  /// No description provided for @panelSettingsSubscriptionBaseUrlTip.
  ///
  /// In en, this message translates to:
  /// **'The start of every subscription URL, such as https://example.com:8443. Leave empty to derive it from the address the panel is reached at.'**
  String get panelSettingsSubscriptionBaseUrlTip;

  /// No description provided for @panelSettingsRegion.
  ///
  /// In en, this message translates to:
  /// **'Server location'**
  String get panelSettingsRegion;

  /// No description provided for @panelSettingsRegionTip.
  ///
  /// In en, this message translates to:
  /// **'Used to pick a cover site for new REALITY lines.'**
  String get panelSettingsRegionTip;

  /// No description provided for @panelSettingsTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get panelSettingsTimeZone;

  /// No description provided for @panelSettingsTimeZoneTip.
  ///
  /// In en, this message translates to:
  /// **'Visitors\' monthly data resets happen at midnight in this time zone. Changing it moves each visitor\'s next reset to midnight in the new zone without clearing usage.'**
  String get panelSettingsTimeZoneTip;

  /// No description provided for @panelSettingsPublicHostInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a domain or IP address, without a scheme or port'**
  String get panelSettingsPublicHostInvalid;

  /// No description provided for @panelSettingsSubscriptionBaseUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an http:// or https:// address with a host and no query, such as https://example.com:8443'**
  String get panelSettingsSubscriptionBaseUrlInvalid;

  /// No description provided for @panelSettingsTimeZoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a time zone the server recognizes, such as Asia/Shanghai'**
  String get panelSettingsTimeZoneInvalid;

  /// No description provided for @panelSettingsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get panelSettingsNotSet;

  /// No description provided for @panelSettingsTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic rules'**
  String get panelSettingsTraffic;

  /// No description provided for @panelSettingsTrafficTip.
  ///
  /// In en, this message translates to:
  /// **'These apply to every line. Saving restarts Xray with the new rules, which briefly drops open connections.'**
  String get panelSettingsTrafficTip;

  /// No description provided for @panelSettingsBlockChina.
  ///
  /// In en, this message translates to:
  /// **'Block traffic to mainland China'**
  String get panelSettingsBlockChina;

  /// No description provided for @panelSettingsBlockChinaTip.
  ///
  /// In en, this message translates to:
  /// **'Matches geosite:cn and geoip:cn, so which sites are blocked depends on the geo files Xray reads.'**
  String get panelSettingsBlockChinaTip;

  /// No description provided for @panelSettingsBlockBitTorrent.
  ///
  /// In en, this message translates to:
  /// **'Block BitTorrent'**
  String get panelSettingsBlockBitTorrent;

  /// No description provided for @panelSettingsBlockBitTorrentTip.
  ///
  /// In en, this message translates to:
  /// **'BitTorrent is what most often draws copyright complaints to a server.'**
  String get panelSettingsBlockBitTorrentTip;

  /// No description provided for @panelSettingsBlockIpv6.
  ///
  /// In en, this message translates to:
  /// **'Block IPv6 destinations'**
  String get panelSettingsBlockIpv6;

  /// No description provided for @panelSettingsBlockIpv6Tip.
  ///
  /// In en, this message translates to:
  /// **'No IPv6 address is let through.'**
  String get panelSettingsBlockIpv6Tip;

  /// No description provided for @panelSettingsIpv4Only.
  ///
  /// In en, this message translates to:
  /// **'Connect out over IPv4 only'**
  String get panelSettingsIpv4Only;

  /// No description provided for @panelSettingsIpv4OnlyTip.
  ///
  /// In en, this message translates to:
  /// **'This server and the exits it dials connect over IPv4 only and resolve names to IPv4 addresses. Sites with only IPv6 addresses will not open.'**
  String get panelSettingsIpv4OnlyTip;

  /// No description provided for @panelSettingsDnsServers.
  ///
  /// In en, this message translates to:
  /// **'DNS servers'**
  String get panelSettingsDnsServers;

  /// No description provided for @panelSettingsDnsServersTip.
  ///
  /// In en, this message translates to:
  /// **'Xray resolves names with these while IPv4 only is on. One per line, such as https+local://1.1.1.1/dns-query, tcp://8.8.8.8:53 or an IP address; up to 8.'**
  String get panelSettingsDnsServersTip;

  /// No description provided for @panelSettingsDnsDefault.
  ///
  /// In en, this message translates to:
  /// **'Use the defaults'**
  String get panelSettingsDnsDefault;

  /// No description provided for @panelSettingsDnsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Not a valid DNS server address: {server}'**
  String panelSettingsDnsInvalid(String server);

  /// No description provided for @panelSettingsDnsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Listed twice: {server}'**
  String panelSettingsDnsDuplicate(String server);

  /// No description provided for @panelSettingsDnsTooMany.
  ///
  /// In en, this message translates to:
  /// **'Enter at most 8 DNS servers'**
  String get panelSettingsDnsTooMany;

  /// No description provided for @panelSettingsDnsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one DNS server while IPv4 only is on'**
  String get panelSettingsDnsRequired;

  /// No description provided for @panelSettingsDnsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server} other{{count} servers}}'**
  String panelSettingsDnsCount(int count);

  /// No description provided for @panelSettingsConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection timeouts'**
  String get panelSettingsConnection;

  /// No description provided for @panelSettingsConnectionTip.
  ///
  /// In en, this message translates to:
  /// **'These apply to every line. Saving restarts Xray, which briefly drops open connections.'**
  String get panelSettingsConnectionTip;

  /// No description provided for @panelSettingsConnIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle timeout'**
  String get panelSettingsConnIdle;

  /// No description provided for @panelSettingsConnIdleTip.
  ///
  /// In en, this message translates to:
  /// **'How many seconds a connection may carry no data before it is closed. Empty uses the default of {n} seconds. Raise it if long-lived chat or game connections keep dropping; lower it to free the server\'s connections sooner. 10 to 86400.'**
  String panelSettingsConnIdleTip(int n);

  /// No description provided for @panelSettingsHandshake.
  ///
  /// In en, this message translates to:
  /// **'Handshake time limit'**
  String get panelSettingsHandshake;

  /// No description provided for @panelSettingsHandshakeTip.
  ///
  /// In en, this message translates to:
  /// **'How many seconds a new connection has to finish its handshake before it is closed. Empty uses Xray\'s default of {n} seconds. Raise it if clients on very poor networks cannot connect. 1 to 60.'**
  String panelSettingsHandshakeTip(int n);

  /// No description provided for @panelSettingsConnIdleRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 10 to 86400, or leave it empty'**
  String get panelSettingsConnIdleRange;

  /// No description provided for @panelSettingsHandshakeRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to 60, or leave it empty'**
  String get panelSettingsHandshakeRange;

  /// No description provided for @panelSettingsDefaultValue.
  ///
  /// In en, this message translates to:
  /// **'Default ({value})'**
  String panelSettingsDefaultValue(String value);

  /// No description provided for @panelLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No log lines yet'**
  String get panelLogEmpty;

  /// No description provided for @panelLogCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get panelLogCopyAll;

  /// No description provided for @panelAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get panelAccountSignIn;

  /// No description provided for @panelAccountSignInNote.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the panel\'s admin account. Myntra never saves the password.'**
  String get panelAccountSignInNote;

  /// No description provided for @panelAccountCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get panelAccountCode;

  /// No description provided for @panelAccountCodeNote.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app.'**
  String get panelAccountCodeNote;

  /// No description provided for @panelAccountCodeSixDigits.
  ///
  /// In en, this message translates to:
  /// **'The code is 6 digits'**
  String get panelAccountCodeSixDigits;

  /// No description provided for @panelAccountPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter the password again'**
  String get panelAccountPasswordAgain;

  /// No description provided for @panelAccountWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password'**
  String get panelAccountWrongLogin;

  /// No description provided for @panelAccountWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. Check that the phone\'s clock is right.'**
  String get panelAccountWrongCode;

  /// No description provided for @panelAccountSignInExpired.
  ///
  /// In en, this message translates to:
  /// **'The sign-in timed out. Enter the password again.'**
  String get panelAccountSignInExpired;

  /// No description provided for @panelAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Wait 15 minutes and try again.'**
  String get panelAccountLocked;

  /// No description provided for @panelAccountSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'The panel ended the session. Sign in again.'**
  String get panelAccountSessionEnded;

  /// No description provided for @panelAccountSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in to the panel'**
  String get panelAccountSignedIn;

  /// No description provided for @panelAccountSessionNote.
  ///
  /// In en, this message translates to:
  /// **'Myntra signs out when you leave this page.'**
  String get panelAccountSessionNote;

  /// No description provided for @panelAccountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get panelAccountSignOut;

  /// No description provided for @panelAccountChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get panelAccountChangePassword;

  /// No description provided for @panelAccountPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'Changing it signs out every other browser and device.'**
  String get panelAccountPasswordNote;

  /// No description provided for @panelAccountCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get panelAccountCurrentPassword;

  /// No description provided for @panelAccountNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get panelAccountNewPassword;

  /// No description provided for @panelAccountRepeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get panelAccountRepeatPassword;

  /// No description provided for @panelAccountPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get panelAccountPasswordRule;

  /// No description provided for @panelAccountPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'The new password needs at least 10 characters'**
  String get panelAccountPasswordShort;

  /// No description provided for @panelAccountPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'The new password is too long: at most 72 bytes'**
  String get panelAccountPasswordTooLong;

  /// No description provided for @panelAccountPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get panelAccountPasswordMismatch;

  /// No description provided for @panelAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is wrong'**
  String get panelAccountWrongPassword;

  /// No description provided for @panelAccountConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm with the panel password'**
  String get panelAccountConfirmPassword;

  /// No description provided for @panelAccountTokenPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'A token works until it is revoked, so making one takes the panel password.'**
  String get panelAccountTokenPasswordNote;

  /// No description provided for @panelAccountPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get panelAccountPasswordChanged;

  /// No description provided for @panelAccountTotp.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in'**
  String get panelAccountTotp;

  /// No description provided for @panelAccountTotpTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on two-step sign-in'**
  String get panelAccountTotpTurnOn;

  /// No description provided for @panelAccountTotpTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off two-step sign-in'**
  String get panelAccountTotpTurnOff;

  /// No description provided for @panelAccountTotpOffNote.
  ///
  /// In en, this message translates to:
  /// **'With two-step sign-in, signing in also asks for a code from an authenticator app on your phone.'**
  String get panelAccountTotpOffNote;

  /// No description provided for @panelAccountTotpOnNote.
  ///
  /// In en, this message translates to:
  /// **'If you lose the phone, run mintyx reset-password -disable-totp on the server to turn it off.'**
  String get panelAccountTotpOnNote;

  /// No description provided for @panelAccountTotpScan.
  ///
  /// In en, this message translates to:
  /// **'Scan the code with an authenticator app, such as Google Authenticator or 1Password.'**
  String get panelAccountTotpScan;

  /// No description provided for @panelAccountTotpKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get panelAccountTotpKey;

  /// No description provided for @panelAccountTotpKeyNote.
  ///
  /// In en, this message translates to:
  /// **'Or enter the key in the app by hand.'**
  String get panelAccountTotpKeyNote;

  /// No description provided for @panelAccountTotpConfirmNote.
  ///
  /// In en, this message translates to:
  /// **'Enter the password and the code the app shows to confirm. Other browsers and devices will be signed out.'**
  String get panelAccountTotpConfirmNote;

  /// No description provided for @panelAccountTotpEnabled.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in is on'**
  String get panelAccountTotpEnabled;

  /// No description provided for @panelAccountTotpDisabled.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in is off'**
  String get panelAccountTotpDisabled;

  /// No description provided for @panelAccountTotpSetupExpired.
  ///
  /// In en, this message translates to:
  /// **'The key expired. Start again.'**
  String get panelAccountTotpSetupExpired;

  /// No description provided for @panelAccountTotpDisableNote.
  ///
  /// In en, this message translates to:
  /// **'Enter the password and a current code to turn it off.'**
  String get panelAccountTotpDisableNote;

  /// No description provided for @panelAccountTokens.
  ///
  /// In en, this message translates to:
  /// **'API tokens'**
  String get panelAccountTokens;

  /// No description provided for @panelAccountTokensNote.
  ///
  /// In en, this message translates to:
  /// **'Myntra and scripts reach the panel with these tokens. Hold or right-click a token to revoke it.'**
  String get panelAccountTokensNote;

  /// No description provided for @panelSignInMode.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get panelSignInMode;

  /// No description provided for @panelSignInPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get panelSignInPassword;

  /// No description provided for @panelSignInPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'Level 1 · pairing token, panel password for the account'**
  String get panelSignInPasswordNote;

  /// No description provided for @panelSignInKey.
  ///
  /// In en, this message translates to:
  /// **'Key pair'**
  String get panelSignInKey;

  /// No description provided for @panelSignInKeyNote.
  ///
  /// In en, this message translates to:
  /// **'Level 2 · the private key is kept in this Mac\'s keychain'**
  String get panelSignInKeyNote;

  /// No description provided for @panelSignInHardware.
  ///
  /// In en, this message translates to:
  /// **'Touch ID for changes'**
  String get panelSignInHardware;

  /// No description provided for @panelSignInHardwareNote.
  ///
  /// In en, this message translates to:
  /// **'Level 3 · changes need Touch ID or this Mac\'s login password'**
  String get panelSignInHardwareNote;

  /// No description provided for @panelSignInPasswordFooter.
  ///
  /// In en, this message translates to:
  /// **'Level 1: Myntra manages this server with the token it got at pairing, and Account & security asks for the panel password.'**
  String get panelSignInPasswordFooter;

  /// No description provided for @panelSignInKeyFooter.
  ///
  /// In en, this message translates to:
  /// **'Level 2: Myntra signs in with a private key kept in this Mac\'s keychain; the panel holds only the public key. Viewing and changes need no typing, and the pairing token no longer works.'**
  String get panelSignInKeyFooter;

  /// No description provided for @panelSignInHardwareFooter.
  ///
  /// In en, this message translates to:
  /// **'Level 3: viewing still signs in by itself with the key pair. Changes to lines, visitors or the account need Touch ID or this Mac\'s login password, and one confirmation lasts 5 minutes. The key for changes lives in this Mac\'s Secure Enclave and cannot be copied out.'**
  String get panelSignInHardwareFooter;

  /// No description provided for @panelSignInNoHardware.
  ///
  /// In en, this message translates to:
  /// **'This Mac has no Secure Enclave, so Touch ID for changes is not available.'**
  String get panelSignInNoHardware;

  /// No description provided for @panelSignInChanged.
  ///
  /// In en, this message translates to:
  /// **'Sign-in changed'**
  String get panelSignInChanged;

  /// No description provided for @panelSignInOldKeysLeft.
  ///
  /// In en, this message translates to:
  /// **'Sign-in changed, but this device\'s old keys are still on the panel. Remove them in Account & security.'**
  String get panelSignInOldKeysLeft;

  /// No description provided for @panelSignInNotPairingToken.
  ///
  /// In en, this message translates to:
  /// **'This token was not made for pairing, so it cannot be traded for keys. Pair the server again with the deployer, or sign in with the password in Account & security and pair again with a connection code made there.'**
  String get panelSignInNotPairingToken;

  /// No description provided for @panelSignInTouchIdReason.
  ///
  /// In en, this message translates to:
  /// **'change settings on {name}'**
  String panelSignInTouchIdReason(Object name);

  /// No description provided for @panelSignInReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This sign-in may only view; changes need Touch ID or this Mac\'s login password'**
  String get panelSignInReadOnly;

  /// No description provided for @panelKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'The panel no longer accepts this device\'s login key; it may have been removed elsewhere. Sign in with the password in Account & security to go back to password sign-in, or pair the server again.'**
  String get panelKeyRejected;

  /// No description provided for @panelKeyCannotSign.
  ///
  /// In en, this message translates to:
  /// **'This Mac can no longer sign with its login key, as happens after moving to a new Mac or restoring another Mac\'s backup. Sign in with the password in Account & security to go back to password sign-in, or pair the server again.'**
  String get panelKeyCannotSign;

  /// No description provided for @loginKeyCancelled.
  ///
  /// In en, this message translates to:
  /// **'Touch ID was cancelled'**
  String get loginKeyCancelled;

  /// No description provided for @loginKeyDenied.
  ///
  /// In en, this message translates to:
  /// **'Touch ID or the password did not match'**
  String get loginKeyDenied;

  /// No description provided for @loginKeyFailed.
  ///
  /// In en, this message translates to:
  /// **'The login key failed: {message}'**
  String loginKeyFailed(Object message);

  /// No description provided for @panelAccountKeySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the key pair'**
  String get panelAccountKeySignIn;

  /// No description provided for @panelAccountTouchIdSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Touch ID'**
  String get panelAccountTouchIdSignIn;

  /// No description provided for @panelAccountKeySignInNote.
  ///
  /// In en, this message translates to:
  /// **'This server signs in with this Mac\'s key pair; no password needed.'**
  String get panelAccountKeySignInNote;

  /// No description provided for @panelAccountTouchIdSignInNote.
  ///
  /// In en, this message translates to:
  /// **'Account & security needs Touch ID or this Mac\'s login password; one confirmation lasts 5 minutes.'**
  String get panelAccountTouchIdSignInNote;

  /// No description provided for @panelAccountKeySessionNote.
  ///
  /// In en, this message translates to:
  /// **'Signed in with this Mac\'s key pair.'**
  String get panelAccountKeySessionNote;

  /// No description provided for @panelAccountLoginKeys.
  ///
  /// In en, this message translates to:
  /// **'Login keys'**
  String get panelAccountLoginKeys;

  /// No description provided for @panelAccountNoLoginKeys.
  ///
  /// In en, this message translates to:
  /// **'No login keys'**
  String get panelAccountNoLoginKeys;

  /// No description provided for @panelAccountLoginKeysNote.
  ///
  /// In en, this message translates to:
  /// **'These devices sign in without the password. Lost one? Hold or right-click its key to remove it.'**
  String get panelAccountLoginKeysNote;

  /// No description provided for @panelAccountThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get panelAccountThisDevice;

  /// No description provided for @panelLoginKeyHardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware'**
  String get panelLoginKeyHardware;

  /// No description provided for @panelLoginKeySoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get panelLoginKeySoftware;

  /// No description provided for @panelAccountRemoveLoginKey.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get panelAccountRemoveLoginKey;

  /// No description provided for @panelAccountRemoveLoginKeyTip.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”? The device that holds it can no longer sign in with it.'**
  String panelAccountRemoveLoginKeyTip(Object name);

  /// No description provided for @panelAccountLoginKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed “{name}”'**
  String panelAccountLoginKeyRemoved(Object name);

  /// No description provided for @panelAccountNoTokens.
  ///
  /// In en, this message translates to:
  /// **'No tokens yet'**
  String get panelAccountNoTokens;

  /// No description provided for @panelAccountNewToken.
  ///
  /// In en, this message translates to:
  /// **'New token'**
  String get panelAccountNewToken;

  /// No description provided for @panelAccountTokenScope.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get panelAccountTokenScope;

  /// No description provided for @panelAccountTokenRead.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get panelAccountTokenRead;

  /// No description provided for @panelAccountTokenWrite.
  ///
  /// In en, this message translates to:
  /// **'Read and write'**
  String get panelAccountTokenWrite;

  /// No description provided for @panelAccountTokenScopeNote.
  ///
  /// In en, this message translates to:
  /// **'A read-only token can look but not change anything. No token can manage the account.'**
  String get panelAccountTokenScopeNote;

  /// No description provided for @panelAccountTokenNameNote.
  ///
  /// In en, this message translates to:
  /// **'A name that says where the token is used, such as the device or script.'**
  String get panelAccountTokenNameNote;

  /// No description provided for @panelAccountTokenLimit.
  ///
  /// In en, this message translates to:
  /// **'A panel keeps at most 50 tokens. Revoke one first.'**
  String get panelAccountTokenLimit;

  /// No description provided for @panelAccountTokenCreated.
  ///
  /// In en, this message translates to:
  /// **'Token created'**
  String get panelAccountTokenCreated;

  /// No description provided for @panelAccountTokenOnce.
  ///
  /// In en, this message translates to:
  /// **'Copy the token now: the panel keeps only a hash of it and can\'t show it again.'**
  String get panelAccountTokenOnce;

  /// No description provided for @panelAccountTokenUsed.
  ///
  /// In en, this message translates to:
  /// **'Created {created}, last used {used}'**
  String panelAccountTokenUsed(String created, String used);

  /// No description provided for @panelAccountTokenUnused.
  ///
  /// In en, this message translates to:
  /// **'Created {created}, never used'**
  String panelAccountTokenUnused(String created);

  /// No description provided for @panelAccountRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get panelAccountRevoke;

  /// No description provided for @panelAccountRevokeTip.
  ///
  /// In en, this message translates to:
  /// **'Revoke “{name}”? Whatever uses it can no longer reach the panel. If this Myntra connects with it, Myntra can no longer manage this server until you pair it again.'**
  String panelAccountRevokeTip(String name);

  /// No description provided for @panelAccountTokenRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked “{name}”'**
  String panelAccountTokenRevoked(String name);

  /// No description provided for @panelAccountConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect another device'**
  String get panelAccountConnect;

  /// No description provided for @panelAccountCreateCode.
  ///
  /// In en, this message translates to:
  /// **'Create a connection code'**
  String get panelAccountCreateCode;

  /// No description provided for @panelAccountConnectNote.
  ///
  /// In en, this message translates to:
  /// **'Makes a new read-and-write token. On the other device, scan the code or paste it into Add Mintyx panel.'**
  String get panelAccountConnectNote;

  /// No description provided for @panelAccountSshOnly.
  ///
  /// In en, this message translates to:
  /// **'This panel is reachable only through SSH, so a connection code can\'t carry it. Pair the other device with mintyx-deploy.'**
  String get panelAccountSshOnly;

  /// No description provided for @panelAccountConnectionCode.
  ///
  /// In en, this message translates to:
  /// **'Connection code'**
  String get panelAccountConnectionCode;

  /// No description provided for @panelAccountCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get panelAccountCopyCode;

  /// No description provided for @panelAccountConnectOnce.
  ///
  /// In en, this message translates to:
  /// **'The code carries the new token “{name}” and is shown only this once. Revoke that token under API tokens to disconnect the device.'**
  String panelAccountConnectOnce(String name);

  /// No description provided for @panelAccountConnectPinned.
  ///
  /// In en, this message translates to:
  /// **'The code also carries the panel\'s own certificate, the only one the other device will accept. If an HTTPS reverse proxy with another certificate sits in front of the panel, that device will refuse to connect: have the proxy send an X-Forwarded-Proto header, then make a new code.'**
  String get panelAccountConnectPinned;

  /// No description provided for @panelAccountConnectLoopback.
  ///
  /// In en, this message translates to:
  /// **'This panel is paired at a local address ({host}), through an SSH tunnel for instance. The code carries that address too, so it works only on this computer while the tunnel is open.'**
  String panelAccountConnectLoopback(String host);

  /// No description provided for @panelAccountPlainHttpWarning.
  ///
  /// In en, this message translates to:
  /// **'Plain HTTP: the password and the signed-in session travel unencrypted. Pair the panel over HTTPS or SSH instead.'**
  String get panelAccountPlainHttpWarning;

  /// No description provided for @panelVisitorSavedHere.
  ///
  /// In en, this message translates to:
  /// **'Saved, and this device\'s profile now uses the new settings'**
  String get panelVisitorSavedHere;

  /// No description provided for @panelVisitorSavedStale.
  ///
  /// In en, this message translates to:
  /// **'Saved, but this device\'s profile still has the old settings: update it'**
  String get panelVisitorSavedStale;

  /// No description provided for @panelVisitorDeleteProfilesTipMany.
  ///
  /// In en, this message translates to:
  /// **'Also delete {names} from this device\'s profiles? They used this visitor\'s keys and can no longer connect.'**
  String panelVisitorDeleteProfilesTipMany(String names);

  /// No description provided for @panelQuotedName.
  ///
  /// In en, this message translates to:
  /// **'“{name}”'**
  String panelQuotedName(String name);

  /// No description provided for @panelClock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get panelClock;

  /// No description provided for @panelClockLocalTime.
  ///
  /// In en, this message translates to:
  /// **'Local time'**
  String get panelClockLocalTime;

  /// No description provided for @panelClockServerTime.
  ///
  /// In en, this message translates to:
  /// **'Server time'**
  String get panelClockServerTime;

  /// No description provided for @panelClockBothTimes.
  ///
  /// In en, this message translates to:
  /// **'Both times'**
  String get panelClockBothTimes;

  /// No description provided for @panelClockSystemFormat.
  ///
  /// In en, this message translates to:
  /// **'System format'**
  String get panelClockSystemFormat;

  /// No description provided for @panelClock12Hour.
  ///
  /// In en, this message translates to:
  /// **'12-hour clock'**
  String get panelClock12Hour;

  /// No description provided for @panelClock24Hour.
  ///
  /// In en, this message translates to:
  /// **'24-hour clock'**
  String get panelClock24Hour;

  /// No description provided for @panelClockAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get panelClockAm;

  /// No description provided for @panelClockPm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get panelClockPm;

  /// No description provided for @closeAllWindows.
  ///
  /// In en, this message translates to:
  /// **'Close All Windows'**
  String get closeAllWindows;

  /// No description provided for @panelTerminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get panelTerminal;

  /// No description provided for @panelTerminalClosed.
  ///
  /// In en, this message translates to:
  /// **'Terminal connection closed'**
  String get panelTerminalClosed;

  /// No description provided for @panelTerminalExited.
  ///
  /// In en, this message translates to:
  /// **'Process exited with code {code}'**
  String panelTerminalExited(int code);

  /// No description provided for @panelAppOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get panelAppOpen;

  /// No description provided for @panelAppOpenStartConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} is not running. Start it first?'**
  String panelAppOpenStartConfirm(String name);

  /// No description provided for @panelAppStatusOthers.
  ///
  /// In en, this message translates to:
  /// **'Installed by other accounts'**
  String get panelAppStatusOthers;

  /// No description provided for @panelAppOthers.
  ///
  /// In en, this message translates to:
  /// **'Other accounts\' copies'**
  String get panelAppOthers;

  /// No description provided for @panelAppOthersTip.
  ///
  /// In en, this message translates to:
  /// **'These accounts installed it in their own home folders. The panel lists those copies but never uninstalls them; you can still install one for root.'**
  String get panelAppOthersTip;

  /// No description provided for @panelHermesAgents.
  ///
  /// In en, this message translates to:
  /// **'Hermes Agents on this server'**
  String get panelHermesAgents;

  /// No description provided for @panelHermesAgentsTip.
  ///
  /// In en, this message translates to:
  /// **'Each one runs under its own account; the panel runs Hermes\' commands as that account, never as root.'**
  String get panelHermesAgentsTip;

  /// No description provided for @panelHermesOutdated.
  ///
  /// In en, this message translates to:
  /// **'The Mintyx on this server is older; update it to manage Hermes Agent here.'**
  String get panelHermesOutdated;

  /// No description provided for @panelHermesTitle.
  ///
  /// In en, this message translates to:
  /// **'Hermes ({account})'**
  String panelHermesTitle(String account);

  /// No description provided for @panelHermesModel.
  ///
  /// In en, this message translates to:
  /// **'Default model'**
  String get panelHermesModel;

  /// No description provided for @panelHermesProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get panelHermesProvider;

  /// No description provided for @panelHermesModelTip.
  ///
  /// In en, this message translates to:
  /// **'Changes the model only; the provider stays. To switch providers, sign in to the new one first: connect over SSH and run hermes model.'**
  String get panelHermesModelTip;

  /// No description provided for @panelHermesModelInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use letters, digits and . _ : / @ + -, starting with a letter or digit, up to 128 characters.'**
  String get panelHermesModelInvalid;

  /// No description provided for @panelHermesSoul.
  ///
  /// In en, this message translates to:
  /// **'Persona'**
  String get panelHermesSoul;

  /// No description provided for @panelHermesSoulHint.
  ///
  /// In en, this message translates to:
  /// **'Who Hermes is and how it talks'**
  String get panelHermesSoulHint;

  /// No description provided for @panelHermesSoulTip.
  ///
  /// In en, this message translates to:
  /// **'This is Hermes\' SOUL.md, replaced as a whole when you save. The panel keeps the file\'s owner and permissions, so a persona only root may change stays that way.'**
  String get panelHermesSoulTip;

  /// No description provided for @panelHermesSoulTooLong.
  ///
  /// In en, this message translates to:
  /// **'The persona must be text of at most 48 KiB.'**
  String get panelHermesSoulTooLong;

  /// No description provided for @panelHermesSoulRefused.
  ///
  /// In en, this message translates to:
  /// **'The persona file is a link, not a regular file, or too large, so the panel leaves it alone. Change it over SSH.'**
  String get panelHermesSoulRefused;

  /// No description provided for @panelHermesApplyTip.
  ///
  /// In en, this message translates to:
  /// **'Hermes picks up a new model or persona in a new conversation (/new) or after its gateway restarts.'**
  String get panelHermesApplyTip;

  /// No description provided for @panelHermesPause.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop'**
  String get panelHermesPause;

  /// No description provided for @panelHermesResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get panelHermesResume;

  /// No description provided for @panelHermesPaused.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get panelHermesPaused;

  /// No description provided for @panelHermesPauseTip.
  ///
  /// In en, this message translates to:
  /// **'While stopped, scheduled jobs, the board and the gateways start no new conversations; ones already under way are not cut off. Resume to go back to normal.'**
  String get panelHermesPauseTip;

  /// No description provided for @panelHermesPauseReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get panelHermesPauseReason;

  /// No description provided for @panelHermesPauseReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get panelHermesPauseReasonHint;

  /// No description provided for @panelHermesPauseReasonInvalid.
  ///
  /// In en, this message translates to:
  /// **'The reason is one line of at most 200 characters.'**
  String get panelHermesPauseReasonInvalid;

  /// No description provided for @panelHermesGateways.
  ///
  /// In en, this message translates to:
  /// **'Gateway'**
  String get panelHermesGateways;

  /// No description provided for @panelHermesGatewayMissing.
  ///
  /// In en, this message translates to:
  /// **'No gateway service'**
  String get panelHermesGatewayMissing;

  /// No description provided for @panelHermesGatewayNone.
  ///
  /// In en, this message translates to:
  /// **'The gateway keeps Hermes answering in chat apps. Install it over SSH with hermes gateway install, and it shows up here.'**
  String get panelHermesGatewayNone;

  /// No description provided for @panelHermesGatewaysUp.
  ///
  /// In en, this message translates to:
  /// **'Gateways running {running}/{total}'**
  String panelHermesGatewaysUp(int running, int total);

  /// No description provided for @panelHermesGatewayLog.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get panelHermesGatewayLog;

  /// No description provided for @panelHermesGatewayStopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop {unit}? Hermes stops answering in chat apps and the gateway no longer starts at boot, until you start it again.'**
  String panelHermesGatewayStopConfirm(String unit);

  /// No description provided for @panelHermesGatewayTip.
  ///
  /// In en, this message translates to:
  /// **'Starting a gateway also starts it at boot; stopping it also stops that. Its log holds what people sent Hermes, so a read-only sign-in cannot open it.'**
  String get panelHermesGatewayTip;

  /// No description provided for @panelHermesCommandFailed.
  ///
  /// In en, this message translates to:
  /// **'Hermes\' command failed: {message}'**
  String panelHermesCommandFailed(String message);

  /// No description provided for @panelReachHostAlerts.
  ///
  /// In en, this message translates to:
  /// **'Host resource alerts'**
  String get panelReachHostAlerts;

  /// No description provided for @panelReachHostAlertsHelp.
  ///
  /// In en, this message translates to:
  /// **'Get an email when the server\'s disk or memory is running out, and another when it recovers. Checked every 5 minutes; mail goes out after two checks in a row. Independent of the scheduled check, but it needs the mail server below.'**
  String get panelReachHostAlertsHelp;

  /// No description provided for @panelSettingsMore.
  ///
  /// In en, this message translates to:
  /// **'More settings'**
  String get panelSettingsMore;

  /// No description provided for @panelSettingsMoreTip.
  ///
  /// In en, this message translates to:
  /// **'The rest of the web panel\'s settings live on these pages.'**
  String get panelSettingsMoreTip;

  /// No description provided for @panelAuditActionHermesPause.
  ///
  /// In en, this message translates to:
  /// **'Hermes stopped'**
  String get panelAuditActionHermesPause;

  /// No description provided for @panelAuditActionHermesResume.
  ///
  /// In en, this message translates to:
  /// **'Hermes resumed'**
  String get panelAuditActionHermesResume;

  /// No description provided for @panelAuditActionHermesModel.
  ///
  /// In en, this message translates to:
  /// **'Hermes model changed'**
  String get panelAuditActionHermesModel;

  /// No description provided for @panelAuditActionHermesSoul.
  ///
  /// In en, this message translates to:
  /// **'Hermes persona changed'**
  String get panelAuditActionHermesSoul;

  /// No description provided for @panelAuditActionHermesGatewayStart.
  ///
  /// In en, this message translates to:
  /// **'Hermes gateway started'**
  String get panelAuditActionHermesGatewayStart;

  /// No description provided for @panelAuditActionHermesGatewayStartFail.
  ///
  /// In en, this message translates to:
  /// **'Hermes gateway start failed'**
  String get panelAuditActionHermesGatewayStartFail;

  /// No description provided for @panelAuditActionHermesGatewayStop.
  ///
  /// In en, this message translates to:
  /// **'Hermes gateway stopped'**
  String get panelAuditActionHermesGatewayStop;

  /// No description provided for @panelAuditActionHermesGatewayStopFail.
  ///
  /// In en, this message translates to:
  /// **'Hermes gateway stop failed'**
  String get panelAuditActionHermesGatewayStopFail;

  /// No description provided for @panelAuditActionHermesGatewayRestart.
  ///
  /// In en, this message translates to:
  /// **'Hermes gateway restarted'**
  String get panelAuditActionHermesGatewayRestart;

  /// No description provided for @panelAuditActionHermesGatewayRestartFail.
  ///
  /// In en, this message translates to:
  /// **'Hermes gateway restart failed'**
  String get panelAuditActionHermesGatewayRestartFail;

  /// No description provided for @mintyxDeployGuide.
  ///
  /// In en, this message translates to:
  /// **'Standalone guide'**
  String get mintyxDeployGuide;

  /// No description provided for @mintyxDeployTitle.
  ///
  /// In en, this message translates to:
  /// **'Deploy Mintyx server'**
  String get mintyxDeployTitle;

  /// No description provided for @mintyxDeployAction.
  ///
  /// In en, this message translates to:
  /// **'Deploy'**
  String get mintyxDeployAction;

  /// No description provided for @mintyxDeploySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect over SSH once to set up Mintyx, proxy lines, and pair with this device.'**
  String get mintyxDeploySubtitle;

  /// No description provided for @mintyxServerHostHint.
  ///
  /// In en, this message translates to:
  /// **'Server IP or hostname'**
  String get mintyxServerHostHint;

  /// No description provided for @mintyxSshPortHint.
  ///
  /// In en, this message translates to:
  /// **'SSH port'**
  String get mintyxSshPortHint;

  /// No description provided for @mintyxSshUserHint.
  ///
  /// In en, this message translates to:
  /// **'SSH username (root or sudo)'**
  String get mintyxSshUserHint;

  /// No description provided for @mintyxAuthPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'SSH key'**
  String get mintyxAuthPrivateKey;

  /// No description provided for @mintyxSshPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'SSH / sudo password'**
  String get mintyxSshPasswordHint;

  /// No description provided for @mintyxPrivateKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste OpenSSH or PEM private key'**
  String get mintyxPrivateKeyHint;

  /// No description provided for @mintyxImportKeyFile.
  ///
  /// In en, this message translates to:
  /// **'Import key file'**
  String get mintyxImportKeyFile;

  /// No description provided for @mintyxKeyPassphraseHint.
  ///
  /// In en, this message translates to:
  /// **'Key passphrase (if encrypted)'**
  String get mintyxKeyPassphraseHint;

  /// No description provided for @mintyxServerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Display name (optional)'**
  String get mintyxServerNameHint;

  /// No description provided for @mintyxDomainHint.
  ///
  /// In en, this message translates to:
  /// **'Domain pointing to this VPS (optional)'**
  String get mintyxDomainHint;

  /// No description provided for @mintyxDomainTip.
  ///
  /// In en, this message translates to:
  /// **'Entering a domain pointing to this server automatically sets up NaiveProxy and Hysteria2 with a Let\'s Encrypt certificate.'**
  String get mintyxDomainTip;

  /// No description provided for @mintyxAdvancedOptions.
  ///
  /// In en, this message translates to:
  /// **'Advanced options'**
  String get mintyxAdvancedOptions;

  /// No description provided for @mintyxSkipFirstLine.
  ///
  /// In en, this message translates to:
  /// **'Skip first line for 3x-ui migration'**
  String get mintyxSkipFirstLine;

  /// No description provided for @mintyxSkipFirstLineTip.
  ///
  /// In en, this message translates to:
  /// **'Stops after creating the admin account so port 443 stays free before importing from 3x-ui.'**
  String get mintyxSkipFirstLineTip;

  /// No description provided for @mintyxInvalidHost.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid server IP address or hostname.'**
  String get mintyxInvalidHost;

  /// No description provided for @mintyxInvalidPort.
  ///
  /// In en, this message translates to:
  /// **'Enter an SSH port between 1 and 65535.'**
  String get mintyxInvalidPort;

  /// No description provided for @mintyxInvalidUser.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid SSH username without spaces.'**
  String get mintyxInvalidUser;

  /// No description provided for @mintyxPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the SSH password.'**
  String get mintyxPasswordRequired;

  /// No description provided for @mintyxPrivateKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Paste or import an SSH private key.'**
  String get mintyxPrivateKeyRequired;

  /// No description provided for @mintyxHostKeyChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'SSH host key changed'**
  String get mintyxHostKeyChangedTitle;

  /// No description provided for @mintyxHostKeyChangedDesc.
  ///
  /// In en, this message translates to:
  /// **'The SSH host key for {endpoint} ({keyType}) does not match the saved key, for example after reinstalling the VPS.\n\nNow: {previous}\nNew: {presented}\n\nReplace the saved key and continue?'**
  String mintyxHostKeyChangedDesc(
    String endpoint,
    String keyType,
    String previous,
    String presented,
  );

  /// No description provided for @mintyxStepInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect server'**
  String get mintyxStepInspect;

  /// No description provided for @mintyxStepPanel.
  ///
  /// In en, this message translates to:
  /// **'Install Mintyx panel'**
  String get mintyxStepPanel;

  /// No description provided for @mintyxStepXray.
  ///
  /// In en, this message translates to:
  /// **'Install routing engines'**
  String get mintyxStepXray;

  /// No description provided for @mintyxStepService.
  ///
  /// In en, this message translates to:
  /// **'Start systemd service'**
  String get mintyxStepService;

  /// No description provided for @mintyxStepSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up admin account'**
  String get mintyxStepSetup;

  /// No description provided for @mintyxStepLine.
  ///
  /// In en, this message translates to:
  /// **'Create proxy lines'**
  String get mintyxStepLine;

  /// No description provided for @mintyxStepFirewall.
  ///
  /// In en, this message translates to:
  /// **'Open firewall ports'**
  String get mintyxStepFirewall;

  /// No description provided for @mintyxStepMyntra.
  ///
  /// In en, this message translates to:
  /// **'Pair with Myntra'**
  String get mintyxStepMyntra;

  /// No description provided for @mintyxDeploySuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Server deployed'**
  String get mintyxDeploySuccessTitle;

  /// No description provided for @mintyxAlreadyDeployedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected to existing Mintyx server'**
  String get mintyxAlreadyDeployedTitle;

  /// No description provided for @mintyxAlreadyDeployedNote.
  ///
  /// In en, this message translates to:
  /// **'Mintyx was already configured on this server. Existing admin credentials and lines were kept unchanged.'**
  String get mintyxAlreadyDeployedNote;

  /// No description provided for @mintyxAdminCredentials.
  ///
  /// In en, this message translates to:
  /// **'Admin credentials'**
  String get mintyxAdminCredentials;

  /// No description provided for @mintyxAdminPasswordOnceNote.
  ///
  /// In en, this message translates to:
  /// **'Save this admin password now — it is shown only once.'**
  String get mintyxAdminPasswordOnceNote;

  /// No description provided for @mintyxCopyPassword.
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get mintyxCopyPassword;

  /// No description provided for @mintyxPairedStatus.
  ///
  /// In en, this message translates to:
  /// **'Paired with this device'**
  String get mintyxPairedStatus;

  /// No description provided for @mintyxLineSkippedNote.
  ///
  /// In en, this message translates to:
  /// **'Initial line creation was skipped for migration.'**
  String get mintyxLineSkippedNote;

  /// No description provided for @mintyxOpenServer.
  ///
  /// In en, this message translates to:
  /// **'Open server'**
  String get mintyxOpenServer;

  /// No description provided for @panelRepairServer.
  ///
  /// In en, this message translates to:
  /// **'Re-pair server'**
  String get panelRepairServer;

  /// No description provided for @mintyxRepairSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in over SSH once as root or a sudo user to rotate this device\'s restricted tunnel key and panel token. Accounts and lines stay untouched.'**
  String get mintyxRepairSubtitle;

  /// No description provided for @mintyxRepairAction.
  ///
  /// In en, this message translates to:
  /// **'Re-pair'**
  String get mintyxRepairAction;

  /// No description provided for @mintyxRepairSuccess.
  ///
  /// In en, this message translates to:
  /// **'Server re-paired'**
  String get mintyxRepairSuccess;

  /// No description provided for @panelSettingsMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Server maintenance'**
  String get panelSettingsMaintenance;

  /// No description provided for @panelSettingsMaintenanceTip.
  ///
  /// In en, this message translates to:
  /// **'Runs directly over root or sudo SSH without storing your admin SSH credentials.'**
  String get panelSettingsMaintenanceTip;

  /// No description provided for @mintyxUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade server components'**
  String get mintyxUpgradeTitle;

  /// No description provided for @mintyxUpgradeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Updates Mintyx panel, Xray, and Caddy Naive over SSH and restarts the service cleanly.'**
  String get mintyxUpgradeSubtitle;

  /// No description provided for @mintyxUpgradeUpdateGeo.
  ///
  /// In en, this message translates to:
  /// **'Refresh GeoIP and GeoSite data'**
  String get mintyxUpgradeUpdateGeo;

  /// No description provided for @mintyxUpgradeAction.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get mintyxUpgradeAction;

  /// No description provided for @mintyxUpgradeDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Components updated'**
  String get mintyxUpgradeDoneTitle;

  /// No description provided for @mintyxComponentCaddy.
  ///
  /// In en, this message translates to:
  /// **'Caddy Naive'**
  String get mintyxComponentCaddy;

  /// No description provided for @mintyxResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset admin password'**
  String get mintyxResetPasswordTitle;

  /// No description provided for @mintyxResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generates a new one-time password for the panel admin account over SSH.'**
  String get mintyxResetPasswordSubtitle;

  /// No description provided for @mintyxResetDisableTotp.
  ///
  /// In en, this message translates to:
  /// **'Turn off two-factor authentication (2FA)'**
  String get mintyxResetDisableTotp;

  /// No description provided for @mintyxResetDisableTotpTip.
  ///
  /// In en, this message translates to:
  /// **'Turn this on if you lost access to your authenticator app.'**
  String get mintyxResetDisableTotpTip;

  /// No description provided for @mintyxResetPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get mintyxResetPasswordAction;

  /// No description provided for @mintyxResetPasswordDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin password reset'**
  String get mintyxResetPasswordDoneTitle;

  /// No description provided for @mintyxResetTotpDisabledDone.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication has been turned off.'**
  String get mintyxResetTotpDisabledDone;

  /// No description provided for @mintyxErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid deployment input: {reason}'**
  String mintyxErrorInvalidInput(String reason);

  /// No description provided for @mintyxErrorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server over SSH. Check the IP address, port, and firewall.'**
  String get mintyxErrorUnreachable;

  /// No description provided for @mintyxErrorAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'SSH authentication failed. Check the username and password or private key.'**
  String get mintyxErrorAuthFailed;

  /// No description provided for @mintyxErrorHostKeyChanged.
  ///
  /// In en, this message translates to:
  /// **'The server\'s SSH host key changed and was not accepted.'**
  String get mintyxErrorHostKeyChanged;

  /// No description provided for @mintyxErrorNeedsRoot.
  ///
  /// In en, this message translates to:
  /// **'This SSH user could not run commands with root privileges via sudo.'**
  String get mintyxErrorNeedsRoot;

  /// No description provided for @mintyxErrorPassphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'This SSH private key is encrypted. Enter its passphrase.'**
  String get mintyxErrorPassphraseRequired;

  /// No description provided for @mintyxErrorPassphraseWrong.
  ///
  /// In en, this message translates to:
  /// **'Incorrect passphrase for the SSH private key.'**
  String get mintyxErrorPassphraseWrong;

  /// No description provided for @mintyxErrorBadKey.
  ///
  /// In en, this message translates to:
  /// **'Could not read the SSH private key. Use a valid OpenSSH or PEM key.'**
  String get mintyxErrorBadKey;

  /// No description provided for @mintyxErrorUnsupportedServer.
  ///
  /// In en, this message translates to:
  /// **'Unsupported server ({reason}). Mintyx requires Linux (x86_64 or arm64) with systemd.'**
  String mintyxErrorUnsupportedServer(String reason);

  /// No description provided for @mintyxErrorNoPayload.
  ///
  /// In en, this message translates to:
  /// **'Could not download or locate the Mintyx server binary for this architecture.'**
  String get mintyxErrorNoPayload;

  /// No description provided for @mintyxErrorUploadCorrupt.
  ///
  /// In en, this message translates to:
  /// **'Uploaded binary failed SHA-256 verification. Please try again.'**
  String get mintyxErrorUploadCorrupt;

  /// No description provided for @mintyxErrorNoCoverSite.
  ///
  /// In en, this message translates to:
  /// **'The panel could not find a reachable TLS cover site for REALITY.'**
  String get mintyxErrorNoCoverSite;

  /// No description provided for @mintyxErrorPanelNotAnswering.
  ///
  /// In en, this message translates to:
  /// **'The Mintyx service started, but its API did not answer in time.'**
  String get mintyxErrorPanelNotAnswering;

  /// No description provided for @mintyxErrorPanelTaken.
  ///
  /// In en, this message translates to:
  /// **'Another root session initialized the panel during installation. Verify server access.'**
  String get mintyxErrorPanelTaken;

  /// No description provided for @mintyxErrorPanel.
  ///
  /// In en, this message translates to:
  /// **'Panel error: {reason}'**
  String mintyxErrorPanel(String reason);

  /// No description provided for @mintyxErrorNotDeployed.
  ///
  /// In en, this message translates to:
  /// **'Mintyx is not installed on this server yet.'**
  String get mintyxErrorNotDeployed;

  /// No description provided for @mintyxErrorPanelTooOld.
  ///
  /// In en, this message translates to:
  /// **'The Mintyx build on this server does not support this operation yet. Upgrade server components first.'**
  String get mintyxErrorPanelTooOld;

  /// No description provided for @mintyxErrorTooManyTokens.
  ///
  /// In en, this message translates to:
  /// **'This panel has reached its API token limit. Revoke unused tokens first.'**
  String get mintyxErrorTooManyTokens;

  /// No description provided for @mintyxErrorPanelServesTls.
  ///
  /// In en, this message translates to:
  /// **'The panel listens with TLS rather than plain loopback HTTP required for SSH tunneling.'**
  String get mintyxErrorPanelServesTls;

  /// No description provided for @mintyxErrorSshdForwardingDisabled.
  ///
  /// In en, this message translates to:
  /// **'The server\'s SSH daemon refused local TCP forwarding. Enable AllowTcpForwarding in sshd_config.'**
  String get mintyxErrorSshdForwardingDisabled;

  /// No description provided for @mintyxErrorLinkVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the restricted mintyx-link SSH tunnel on the server.'**
  String get mintyxErrorLinkVerifyFailed;

  /// No description provided for @mintyxErrorPairingFailed.
  ///
  /// In en, this message translates to:
  /// **'Server setup completed, but saving the pairing on this device failed.'**
  String get mintyxErrorPairingFailed;

  /// No description provided for @mintyxErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out while waiting for the server.'**
  String get mintyxErrorTimeout;

  /// No description provided for @mintyxErrorCanceled.
  ///
  /// In en, this message translates to:
  /// **'Operation canceled.'**
  String get mintyxErrorCanceled;

  /// No description provided for @mintyxErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Deployment failed.'**
  String get mintyxErrorUnknown;

  /// No description provided for @fingerprint.
  ///
  /// In en, this message translates to:
  /// **'My fingerprint'**
  String get fingerprint;

  /// No description provided for @fingerprintRisk.
  ///
  /// In en, this message translates to:
  /// **'{count} give you away'**
  String fingerprintRisk(Object count);

  /// No description provided for @fingerprintNotice.
  ///
  /// In en, this message translates to:
  /// **'{count} to look into'**
  String fingerprintNotice(Object count);

  /// No description provided for @fingerprintGood.
  ///
  /// In en, this message translates to:
  /// **'Everything matches'**
  String get fingerprintGood;

  /// No description provided for @fingerprintOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect or pick a persona'**
  String get fingerprintOffline;

  /// No description provided for @fingerprintMatch.
  ///
  /// In en, this message translates to:
  /// **'Match everything'**
  String get fingerprintMatch;

  /// No description provided for @fingerprintMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'This changes the settings of the whole computer:\n\n{changes}\n\nLog out and back in for every app to use the new language.'**
  String fingerprintMatchMessage(Object changes);

  /// No description provided for @fingerprintGroupExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get fingerprintGroupExit;

  /// No description provided for @fingerprintGroupExposure.
  ///
  /// In en, this message translates to:
  /// **'Leaks'**
  String get fingerprintGroupExposure;

  /// No description provided for @fingerprintGroupSystem.
  ///
  /// In en, this message translates to:
  /// **'This computer'**
  String get fingerprintGroupSystem;

  /// No description provided for @fingerprintGroupBrowser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get fingerprintGroupBrowser;

  /// No description provided for @fingerprintRunCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get fingerprintRunCheck;

  /// No description provided for @fingerprintCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get fingerprintCheckAgain;

  /// No description provided for @fingerprintChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get fingerprintChecking;

  /// No description provided for @fingerprintExposureIntro.
  ///
  /// In en, this message translates to:
  /// **'Sees whether an app that ignores the system proxy shows your own address. It asks ipify.org and ip-api.com, partly without the proxy.'**
  String get fingerprintExposureIntro;

  /// No description provided for @fingerprintBrowserIntro.
  ///
  /// In en, this message translates to:
  /// **'Opens a page from this computer in your default browser and reads what every site can. The result stays here. It asks ipify.org, ip-api.com and the call servers of Google and Cloudflare which address you show.'**
  String get fingerprintBrowserIntro;

  /// No description provided for @fingerprintBrowserReopen.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get fingerprintBrowserReopen;

  /// No description provided for @fingerprintBrowserNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'The browser sent nothing back.'**
  String get fingerprintBrowserNoAnswer;

  /// No description provided for @fingerprintAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get fingerprintAddress;

  /// No description provided for @fingerprintCountry.
  ///
  /// In en, this message translates to:
  /// **'Country or region'**
  String get fingerprintCountry;

  /// No description provided for @fingerprintOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get fingerprintOperator;

  /// No description provided for @fingerprintIpType.
  ///
  /// In en, this message translates to:
  /// **'Address type'**
  String get fingerprintIpType;

  /// No description provided for @fingerprintReputation.
  ///
  /// In en, this message translates to:
  /// **'Reputation'**
  String get fingerprintReputation;

  /// No description provided for @fingerprintReputationClean.
  ///
  /// In en, this message translates to:
  /// **'Good reputation'**
  String get fingerprintReputationClean;

  /// No description provided for @fingerprintReputationProxy.
  ///
  /// In en, this message translates to:
  /// **'Listed as a proxy or VPN'**
  String get fingerprintReputationProxy;

  /// No description provided for @fingerprintReputationAbuse.
  ///
  /// In en, this message translates to:
  /// **'Listed for abuse'**
  String get fingerprintReputationAbuse;

  /// No description provided for @fingerprintDirectV4.
  ///
  /// In en, this message translates to:
  /// **'Direct apps'**
  String get fingerprintDirectV4;

  /// No description provided for @fingerprintDirectV6.
  ///
  /// In en, this message translates to:
  /// **'IPv6'**
  String get fingerprintDirectV6;

  /// No description provided for @fingerprintResolver.
  ///
  /// In en, this message translates to:
  /// **'DNS server'**
  String get fingerprintResolver;

  /// No description provided for @fingerprintTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get fingerprintTimeZone;

  /// No description provided for @fingerprintRegion.
  ///
  /// In en, this message translates to:
  /// **'Regional format'**
  String get fingerprintRegion;

  /// No description provided for @fingerprintDefaultBrowser.
  ///
  /// In en, this message translates to:
  /// **'Default browser'**
  String get fingerprintDefaultBrowser;

  /// No description provided for @fingerprintSystemVersion.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get fingerprintSystemVersion;

  /// No description provided for @fingerprintWebRtc.
  ///
  /// In en, this message translates to:
  /// **'WebRTC'**
  String get fingerprintWebRtc;

  /// No description provided for @fingerprintUserAgent.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get fingerprintUserAgent;

  /// No description provided for @fingerprintAutomation.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get fingerprintAutomation;

  /// No description provided for @fingerprintGpu.
  ///
  /// In en, this message translates to:
  /// **'Graphics'**
  String get fingerprintGpu;

  /// No description provided for @fingerprintScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get fingerprintScreen;

  /// No description provided for @fingerprintHardware.
  ///
  /// In en, this message translates to:
  /// **'Cores and memory'**
  String get fingerprintHardware;

  /// No description provided for @fingerprintCanvas.
  ///
  /// In en, this message translates to:
  /// **'Canvas'**
  String get fingerprintCanvas;

  /// No description provided for @fingerprintAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get fingerprintAudio;

  /// No description provided for @fingerprintFonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get fingerprintFonts;

  /// No description provided for @fingerprintUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get fingerprintUnknown;

  /// No description provided for @fingerprintNotExposed.
  ///
  /// In en, this message translates to:
  /// **'Not exposed'**
  String get fingerprintNotExposed;

  /// No description provided for @fingerprintNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not detected'**
  String get fingerprintNotFound;

  /// No description provided for @fingerprintFound.
  ///
  /// In en, this message translates to:
  /// **'Detected'**
  String get fingerprintFound;

  /// No description provided for @fingerprintTimeZoneTip.
  ///
  /// In en, this message translates to:
  /// **'{zone} time is what fits.'**
  String fingerprintTimeZoneTip(Object zone);

  /// No description provided for @fingerprintLanguageTip.
  ///
  /// In en, this message translates to:
  /// **'{language} is what fits.'**
  String fingerprintLanguageTip(Object language);

  /// No description provided for @fingerprintRegionTip.
  ///
  /// In en, this message translates to:
  /// **'Set to another country.'**
  String get fingerprintRegionTip;

  /// No description provided for @fingerprintHostingTip.
  ///
  /// In en, this message translates to:
  /// **'Sites can tell this address belongs to a data center.'**
  String get fingerprintHostingTip;

  /// No description provided for @fingerprintReputationTip.
  ///
  /// In en, this message translates to:
  /// **'Some sites ask for more proof from such an address.'**
  String get fingerprintReputationTip;

  /// No description provided for @fingerprintDirectTip.
  ///
  /// In en, this message translates to:
  /// **'An app that ignores the system proxy shows this address. Turn protection on to route it as well.'**
  String get fingerprintDirectTip;

  /// No description provided for @fingerprintResolverTip.
  ///
  /// In en, this message translates to:
  /// **'Names are looked up in another country than your exit.'**
  String get fingerprintResolverTip;

  /// No description provided for @fingerprintBrowserAddressTip.
  ///
  /// In en, this message translates to:
  /// **'The browser comes out somewhere else than your exit.'**
  String get fingerprintBrowserAddressTip;

  /// No description provided for @fingerprintWebRtcTip.
  ///
  /// In en, this message translates to:
  /// **'Any site can read this address, even with the proxy on.'**
  String get fingerprintWebRtcTip;

  /// No description provided for @fingerprintUserAgentTip.
  ///
  /// In en, this message translates to:
  /// **'Names another system than this computer runs.'**
  String get fingerprintUserAgentTip;

  /// No description provided for @fingerprintAutomationTip.
  ///
  /// In en, this message translates to:
  /// **'Sites see a browser that a program is driving.'**
  String get fingerprintAutomationTip;

  /// No description provided for @fingerprintGpuTip.
  ///
  /// In en, this message translates to:
  /// **'Looks like a virtual machine.'**
  String get fingerprintGpuTip;

  /// No description provided for @fingerprintSuggested.
  ///
  /// In en, this message translates to:
  /// **'Fits'**
  String get fingerprintSuggested;

  /// No description provided for @fingerprintCurrent.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get fingerprintCurrent;

  /// No description provided for @fingerprintOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get fingerprintOthers;

  /// No description provided for @fingerprintTimeZoneAdminPrompt.
  ///
  /// In en, this message translates to:
  /// **'Myntra needs an administrator password to change the time zone.'**
  String get fingerprintTimeZoneAdminPrompt;

  /// No description provided for @fingerprintTimeZoneAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Changed, but Windows sets the time zone by location and may change it back.'**
  String get fingerprintTimeZoneAutomatic;

  /// No description provided for @fingerprintLanguageMessage.
  ///
  /// In en, this message translates to:
  /// **'This sets the language and regional format of the whole computer to {language}. Log out and back in for every app to use it.'**
  String fingerprintLanguageMessage(Object language);

  /// No description provided for @fingerprintChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get fingerprintChanged;

  /// No description provided for @fingerprintUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed'**
  String get fingerprintUnchanged;

  /// No description provided for @fingerprintChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'The system did not accept the change'**
  String get fingerprintChangeFailed;

  /// No description provided for @fingerprintBrowserHandedOver.
  ///
  /// In en, this message translates to:
  /// **'Pick it in the Windows settings that just opened'**
  String get fingerprintBrowserHandedOver;

  /// No description provided for @fingerprintPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Myntra browser check'**
  String get fingerprintPageTitle;

  /// No description provided for @fingerprintPageRunning.
  ///
  /// In en, this message translates to:
  /// **'This takes a few seconds…'**
  String get fingerprintPageRunning;

  /// No description provided for @fingerprintPageDone.
  ///
  /// In en, this message translates to:
  /// **'Done. You can close this page and go back to Myntra.'**
  String get fingerprintPageDone;

  /// No description provided for @fingerprintPageFailed.
  ///
  /// In en, this message translates to:
  /// **'The result did not reach Myntra. Start the check again there.'**
  String get fingerprintPageFailed;

  /// No description provided for @fingerprintMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get fingerprintMatched;

  /// No description provided for @fingerprintExitTip.
  ///
  /// In en, this message translates to:
  /// **'The exit is not where this persona lives. Switch to another node.'**
  String get fingerprintExitTip;

  /// No description provided for @fingerprintPickNode.
  ///
  /// In en, this message translates to:
  /// **'Switch node'**
  String get fingerprintPickNode;

  /// No description provided for @fingerprintPersonas.
  ///
  /// In en, this message translates to:
  /// **'Pick a persona'**
  String get fingerprintPersonas;

  /// No description provided for @fingerprintPersonaFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow the exit'**
  String get fingerprintPersonaFollow;

  /// No description provided for @fingerprintPersonaUsEast.
  ///
  /// In en, this message translates to:
  /// **'East Coast Uncle Sam'**
  String get fingerprintPersonaUsEast;

  /// No description provided for @fingerprintPersonaUsWest.
  ///
  /// In en, this message translates to:
  /// **'Silicon Valley guy'**
  String get fingerprintPersonaUsWest;

  /// No description provided for @fingerprintPersonaUsDesigner.
  ///
  /// In en, this message translates to:
  /// **'LA designer'**
  String get fingerprintPersonaUsDesigner;

  /// No description provided for @fingerprintPersonaTokyo.
  ///
  /// In en, this message translates to:
  /// **'Tokyo sakura girl'**
  String get fingerprintPersonaTokyo;

  /// No description provided for @fingerprintPersonaSeoul.
  ///
  /// In en, this message translates to:
  /// **'Seoul college girl'**
  String get fingerprintPersonaSeoul;

  /// No description provided for @fingerprintPersonaSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore banker'**
  String get fingerprintPersonaSingapore;

  /// No description provided for @fingerprintPersonaBeijing.
  ///
  /// In en, this message translates to:
  /// **'Old Beijing mic hauler'**
  String get fingerprintPersonaBeijing;

  /// No description provided for @fingerprintSalesCountry.
  ///
  /// In en, this message translates to:
  /// **'Sold in'**
  String get fingerprintSalesCountry;

  /// No description provided for @fingerprintChineseModel.
  ///
  /// In en, this message translates to:
  /// **'China model'**
  String get fingerprintChineseModel;

  /// No description provided for @fingerprintChineseModelTip.
  ///
  /// In en, this message translates to:
  /// **'Made to be sold in mainland China. No site can read this, but every program installed here can.'**
  String get fingerprintChineseModelTip;

  /// No description provided for @fingerprintChineseBrowserTip.
  ///
  /// In en, this message translates to:
  /// **'This is a Chinese browser.'**
  String get fingerprintChineseBrowserTip;

  /// No description provided for @fingerprintChinaTip.
  ///
  /// In en, this message translates to:
  /// **'This points to China.'**
  String get fingerprintChinaTip;

  /// No description provided for @fingerprintOutdatedTip.
  ///
  /// In en, this message translates to:
  /// **'This version is too old. Update it.'**
  String get fingerprintOutdatedTip;

  /// No description provided for @fingerprintAlteredTip.
  ///
  /// In en, this message translates to:
  /// **'Not what a normal computer shows. An extension or a privacy setting may have changed it.'**
  String get fingerprintAlteredTip;

  /// No description provided for @fingerprintBrowserLanguageTip.
  ///
  /// In en, this message translates to:
  /// **'“Match everything” changes the system only. If the browser does not follow, change its language in its own settings.'**
  String get fingerprintBrowserLanguageTip;

  /// No description provided for @fingerprintChineseLanguageTip.
  ///
  /// In en, this message translates to:
  /// **'Chinese is in the language list, and “Match everything” leaves it there. Remove it in the system settings.'**
  String get fingerprintChineseLanguageTip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
