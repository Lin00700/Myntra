[Setup]
AppId={{APP_ID}}
AppVersion={{APP_VERSION}}
AppName={{DISPLAY_NAME}}
AppPublisher={{PUBLISHER_NAME}}
AppPublisherURL={{PUBLISHER_URL}}
AppSupportURL={{PUBLISHER_URL}}
AppUpdatesURL={{PUBLISHER_URL}}
DefaultDirName={{INSTALL_DIR_NAME}}
DisableProgramGroupPage=yes
OutputDir=.
OutputBaseFilename={{OUTPUT_BASE_FILENAME}}
Compression=lzma
SolidCompression=yes
SetupIconFile={{SETUP_ICON_FILE}}
WizardStyle=modern
WizardImageFile={{WIZARD_IMAGE_FILES}}
WizardSmallImageFile={{WIZARD_SMALL_IMAGE_FILES}}
PrivilegesRequired=admin
ArchitecturesAllowed={{ARCH}}
ArchitecturesInstallIn64BitMode={{ARCH}}

[Code]
const
  SYNCHRONIZE = $00100000;
  FileAttributeReparsePoint = $400;
  HelperServiceKey = 'SYSTEM\CurrentControlSet\Services\MyntraHelperService';
  ConcordServiceKey = 'SYSTEM\CurrentControlSet\Services\MyntraConcordHelper';
  HelperOwnerFlag = ' --owner-sid ';
  WindowColorIndex = 5;
  // SkyColors.light in lib/widgets/sky.dart, as $BBGGRR.
  SkyInk = $38271B;
  SkyInkMuted = $6A5140;
  SkyWell = $F8EFE6;

function OpenProcess(dwDesiredAccess: DWORD; bInheritHandle: BOOL; dwProcessId: DWORD): THandle;
  external 'OpenProcess@kernel32.dll stdcall';
function WaitForSingleObject(hHandle: THandle; dwMilliseconds: DWORD): DWORD;
  external 'WaitForSingleObject@kernel32.dll stdcall';
function CloseHandle(hObject: THandle): BOOL;
  external 'CloseHandle@kernel32.dll stdcall';
function GetSysColor(nIndex: Integer): DWORD;
  external 'GetSysColor@user32.dll stdcall';

var
  HelperOwnerSid: String;
  HelperUnregistered: Boolean;
  HelperRestored: Boolean;

// These colors, and the small image's white corners, suit only the default
// white window, which a high-contrast theme replaces.
procedure InitializeWizard;
begin
  if GetSysColor(WindowColorIndex) <> $FFFFFF then
    Exit;
  WizardForm.Color := SkyWell;
  WizardForm.WelcomeLabel1.Font.Color := SkyInk;
  WizardForm.FinishedHeadingLabel.Font.Color := SkyInk;
  WizardForm.PageNameLabel.Font.Color := SkyInk;
  WizardForm.WelcomeLabel2.Font.Color := SkyInkMuted;
  WizardForm.FinishedLabel.Font.Color := SkyInkMuted;
  WizardForm.PageDescriptionLabel.Font.Color := SkyInkMuted;
end;

// The app passes /updatefrom=<pid> (windowsUpdateArguments in lib/common)
// and exits on its own, stopping the Core and clearing the system proxy. A
// run leaves its kill switch engaged for the relaunched app to resume.
function UpdatingAppPid: Integer;
begin
  Result := StrToIntDef(ExpandConstant('{param:updatefrom|0}'), 0);
end;

function IsAppUpdate: Boolean;
begin
  Result := UpdatingAppPid > 0;
end;

// An administrator who approved the update for a standard user would get the
// app in their own account, where it finds no run to resume and lifts the
// block that run left. That user starts it again instead.
function IsUpdatingUser: Boolean;
var
  User: String;
begin
  User := ExpandConstant('{param:updatefor|}');
  Result := (User = '') or (CompareText(User, GetUserNameString) = 0);
end;

// relaunch=helper: the Helper runs this installer as SYSTEM, which cannot
// start the app in the user's desktop, and reopens it itself (updater.rs).
// relaunch=none: the app installed as the user quit it.
function IsHelperUpdate: Boolean;
begin
  Result := ExpandConstant('{param:relaunch|}') = 'helper';
end;

function RelaunchAfterUpdate: Boolean;
begin
  Result := IsAppUpdate and IsUpdatingUser and (ExpandConstant('{param:relaunch|}') = '');
end;

procedure WaitForUpdatingApp;
var
  Handle: THandle;
begin
  if not IsAppUpdate then
    Exit;
  Handle := OpenProcess(SYNCHRONIZE, False, UpdatingAppPid);
  if Handle <> 0 then
  begin
    WaitForSingleObject(Handle, 15000);
    CloseHandle(Handle);
  end;
end;

// A portable copy elsewhere runs processes of the same names, so a name alone
// would also end that copy's.
procedure KillProcesses;
var
  AppDir: String;
  ResultCode: Integer;
begin
  AppDir := AddBackslash(ExpandConstant('{app}'));
  StringChangeEx(AppDir, '''', '''''', True);
  Exec('powershell.exe',
    '-NoProfile -NonInteractive -Command "Get-Process -Name Myntra,MyntraCore,MyntraHelperService -ErrorAction SilentlyContinue | ' +
    'Where-Object { $_.Path -and $_.Path.StartsWith(''' + AppDir + ''', [StringComparison]::OrdinalIgnoreCase) } | Stop-Process -Force"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

function PointsIntoApp(Value: String): Boolean;
begin
  Result := Pos(Lowercase(AddBackslash(ExpandConstant('{app}'))), Lowercase(Value)) > 0;
end;

procedure UnregisterHelperService;
var
  HelperPath: String;
  ResultCode: Integer;
begin
  HelperPath := ExpandConstant('{app}\\MyntraHelperService.exe');
  if FileExists(HelperPath) then
  begin
    Exec(HelperPath, 'uninstall', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    HelperUnregistered := True;
  end;
end;

function IsSidString(Value: String): Boolean;
var
  i: Integer;
begin
  Result := (Pos('S-1-', Value) = 1) and (Length(Value) <= 184);
  for i := 2 to Length(Value) do
    if not (((Value[i] >= '0') and (Value[i] <= '9')) or (Value[i] = '-')) then
      Result := False;
end;

// The registration names its owner as owner_sid_arguments in the Helper
// writes it; registering this install's Helper for the same account spares
// that user an elevation prompt after the update.
function ReadHelperOwnerSid: String;
var
  ImagePath: String;
  Index: Integer;
begin
  Result := '';
  if not RegQueryStringValue(HKLM, HelperServiceKey, 'ImagePath', ImagePath) or not PointsIntoApp(ImagePath) then
    Exit;
  Index := Pos(HelperOwnerFlag, ImagePath);
  if Index = 0 then
    Exit;
  Result := Trim(Copy(ImagePath, Index + Length(HelperOwnerFlag), MaxInt));
  if not IsSidString(Result) then
    Result := '';
end;

procedure RestoreHelperService;
var
  HelperPath: String;
  ResultCode: Integer;
begin
  if (HelperOwnerSid = '') or HelperRestored then
    Exit;
  HelperRestored := True;
  HelperPath := ExpandConstant('{app}\\MyntraHelperService.exe');
  if FileExists(HelperPath) then
  begin
    Exec(HelperPath, 'install --owner-sid ' + HelperOwnerSid, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;

// The Core's filters outlive it, and no app is left to lift them. The WSL
// guard outlives every pause and quit, so only removing the app returns WSL
// to the settings it had.
procedure ReleaseKillSwitch;
var
  CorePath: String;
  ResultCode: Integer;
begin
  // Both editions keep one block and one strict mode, so they stay with the
  // Concord one while its service is there.
  if RegKeyExists(HKLM, ConcordServiceKey) then
    Exit;
  CorePath := ExpandConstant('{app}\\MyntraCore.exe');
  if FileExists(CorePath) then
  begin
    Exec(CorePath, '--release-kill-switch', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    Exec(CorePath, '--remove-wsl-guard', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
  // A strict mode left behind would come back with the next install.
  RegDeleteKeyIncludingSubkeys(HKLM64, 'SOFTWARE\Myntra\Strict');
end;

procedure ClearStaleProxy;
var
  AppPath: String;
  ResultCode: Integer;
begin
  AppPath := ExpandConstant('{app}\\{{EXECUTABLE_NAME}}');
  if FileExists(AppPath) then
  begin
    Exec(AppPath, '--clear-stale-proxy', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;

// The value name is appName, which DISPLAY_NAME follows, and the schemes are
// protocolSchemes, both in lib/common.
procedure RemoveUserRegistrations;
var
  Schemes: TArrayOfString;
  Value: String;
  i: Integer;
begin
  if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', '{{DISPLAY_NAME}}', Value) and PointsIntoApp(Value) then
  begin
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', '{{DISPLAY_NAME}}');
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run', '{{DISPLAY_NAME}}');
  end;

  Schemes := ['clash', 'clashmeta', 'myntra'];
  for i := 0 to GetArrayLength(Schemes)-1 do
  begin
    if RegQueryStringValue(HKCU, 'Software\Classes\' + Schemes[i] + '\shell\open\command', '', Value) and PointsIntoApp(Value) then
    begin
      RegDeleteKeyIncludingSubkeys(HKCU, 'Software\Classes\' + Schemes[i]);
    end;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  WaitForUpdatingApp;
  HelperOwnerSid := ReadHelperOwnerSid;
  UnregisterHelperService;
  KillProcesses;
  Result := '';
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    if not IsHelperUpdate then
      ClearStaleProxy;
    RestoreHelperService;
  end;
end;

// A failed or cancelled install still leaves a Helper for the next update to
// go through, and for this one's relaunch.
procedure DeinitializeSetup;
begin
  if HelperUnregistered then
    RestoreHelperService;
end;

function IsReparsePoint(Path: String): Boolean;
var
  Found: TFindRec;
begin
  Result := False;
  if FindFirst(Path, Found) then
  begin
    Result := (Found.Attributes and FileAttributeReparsePoint) <> 0;
    FindClose(Found);
  end;
end;

// The installers the Helper kept for a rollback (updater.rs).
procedure RemoveUpdateStore;
var
  Dir: String;
begin
  Dir := ExpandConstant('{commonappdata}\Myntra');
  if IsReparsePoint(Dir) or IsReparsePoint(Dir + '\Update') then
    Exit;
  DelTree(Dir + '\Update', True, True, True);
  RemoveDir(Dir);
end;

// path_provider names these folders after CompanyName and ProductName in
// windows/runner/Runner.rc.
procedure RemoveUserData;
begin
  DelTree(ExpandConstant('{userappdata}\Link2theWorld\Myntra'), True, True, True);
  DelTree(ExpandConstant('{localappdata}\Link2theWorld\Myntra'), True, True, True);
  RemoveDir(ExpandConstant('{userappdata}\Link2theWorld'));
  RemoveDir(ExpandConstant('{localappdata}\Link2theWorld'));
end;

// usUninstall comes after the user confirms and before the files go, so a user
// who answers No keeps every protection.
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    UnregisterHelperService;
    KillProcesses;
    ReleaseKillSwitch;
    ClearStaleProxy;
  end;
  if CurUninstallStep = usPostUninstall then
  begin
    RemoveUserRegistrations;
    RemoveUpdateStore;
    if not UninstallSilent and (MsgBox(CustomMessage('RemoveUserData'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES) then
    begin
      RemoveUserData;
    end;
  end;
end;

[Languages]
Name: "chineseSimplified"; MessagesFile: "{{CHINESE_SIMPLIFIED_MESSAGES}}"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
english.RemoveUserData=Also delete your profiles and settings?

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
[Files]
Source: "{{SOURCE_DIR}}\\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; NOTE: Don't use "Flags: ignoreversion" on any shared system files

[Registry]
Root: HKLM; Subkey: "SOFTWARE\Link2theWorld\Myntra"; ValueType: string; ValueName: "ReleaseVersion"; ValueData: "{{RELEASE_VERSION}}"; Flags: uninsdeletevalue uninsdeletekeyifempty

[Icons]
Name: "{autoprograms}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"
Name: "{autodesktop}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"; Tasks: desktopicon

[Registry]
Root: HKLM; Subkey: "Software\Classes\myntra"; ValueType: string; ValueName: ""; ValueData: "URL:{{DISPLAY_NAME}}"; Flags: uninsdeletekey
Root: HKLM; Subkey: "Software\Classes\myntra"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKLM; Subkey: "Software\Classes\myntra\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{{EXECUTABLE_NAME}}"" ""%1"""

[Run]
Filename: "{app}\\{{EXECUTABLE_NAME}}"; Description: "{cm:LaunchProgram,{{DISPLAY_NAME}}}"; Flags: runascurrentuser nowait postinstall skipifsilent
Filename: "{app}\\{{EXECUTABLE_NAME}}"; Flags: runascurrentuser nowait; Check: RelaunchAfterUpdate
