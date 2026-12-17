[Setup]
AppId={{APP_ID}}
AppVersion={{APP_VERSION}}
AppName={{DISPLAY_NAME}}
AppPublisher={{PUBLISHER_NAME}}
AppPublisherURL={{PUBLISHER_URL}}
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
CloseApplications=yes
CloseApplicationsFilter={{EXECUTABLE_NAME}},concord.exe
RestartApplications=no

[Languages]
Name: "chineseSimplified"; MessagesFile: "{{CHINESE_SIMPLIFIED_MESSAGES}}"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Code]
function SetEnvironmentVariable(Name, Value: String): BOOL;
  external 'SetEnvironmentVariableW@kernel32.dll stdcall';

function OpenProcess(dwDesiredAccess: DWORD; bInheritHandle: BOOL; dwProcessId: DWORD): THandle;
  external 'OpenProcess@kernel32.dll stdcall';
function WaitForSingleObject(hHandle: THandle; dwMilliseconds: DWORD): DWORD;
  external 'WaitForSingleObject@kernel32.dll stdcall';
function CloseHandle(hObject: THandle): BOOL;
  external 'CloseHandle@kernel32.dll stdcall';

function UpdatingAppPid: Integer;
begin
  Result := StrToIntDef(ExpandConstant('{param:updatefrom|0}'), 0);
end;

function RelaunchAfterUpdate: Boolean;
var
  User: String;
begin
  User := ExpandConstant('{param:updatefor|}');
  Result := (UpdatingAppPid > 0) and (User <> '') and (CompareText(User, GetUserNameString) = 0);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Handle: THandle;
begin
  Result := '';
  if FileExists(ExpandConstant('{app}\Myntra.exe')) or
     FileExists(ExpandConstant('{app}\MyntraCore.exe')) or
     FileExists(ExpandConstant('{app}\MyntraHelperService.exe')) then
  begin
    Result := 'Install Myntra Concord into a different directory from Myntra.';
    Exit;
  end;
  if UpdatingAppPid <= 0 then
    Exit;
  Handle := OpenProcess($00100000, False, UpdatingAppPid);
  if Handle <> 0 then
  begin
    if WaitForSingleObject(Handle, 15000) <> 0 then
      Result := 'Close Myntra Concord before installing the update.';
    CloseHandle(Handle);
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  ResultCode: Integer;
begin
  if CurUninstallStep <> usUninstall then
    Exit;
  if not SetEnvironmentVariable('MYNTRA_CONCORD_UNINSTALL_DIR', ExpandConstant('{app}')) then
    RaiseException('Could not locate this Myntra Concord installation.');
  if Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoProfile -NonInteractive -Command "' +
    '$dir = $env:MYNTRA_CONCORD_UNINSTALL_DIR; ' +
    'foreach ($file in @(''{{EXECUTABLE_NAME}}'', ''concord.exe'')) { ' +
    '$path = [IO.Path]::Combine($dir, $file); ' +
    'Get-Process -Name ([IO.Path]::GetFileNameWithoutExtension($file)) -ErrorAction SilentlyContinue | ' +
    'Where-Object { [string]::Equals($_.Path, $path, [StringComparison]::OrdinalIgnoreCase) } | ' +
    'ForEach-Object { try { if (-not $_.HasExited) { $_.Kill() }; ' +
    'if (-not $_.WaitForExit(10000)) { exit 1 } } catch { if (-not $_.HasExited) { exit 1 } } } }; exit 0"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
  begin
    if ResultCode <> 0 then
      RaiseException('Close Myntra Concord before uninstalling.');
  end;
end;

[Files]
Source: "{{SOURCE_DIR}}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{{DISPLAY_NAME}}"; Filename: "{app}\{{EXECUTABLE_NAME}}"

[Run]
Filename: "{app}\{{EXECUTABLE_NAME}}"; Description: "{cm:LaunchProgram,{{DISPLAY_NAME}}}"; Flags: runasoriginaluser nowait postinstall skipifsilent
Filename: "{app}\{{EXECUTABLE_NAME}}"; Flags: runasoriginaluser nowait; Check: RelaunchAfterUpdate
