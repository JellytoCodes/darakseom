#ifndef AppVersion
  #error AppVersion is required
#endif
#ifndef PublishDir
  #error PublishDir is required
#endif
#ifndef InstallerOutputDir
  #error InstallerOutputDir is required
#endif
#define ProductGuid "6C2E6AF4-2043-4A70-B54B-50D6B8A6826F"
#define FontFile "Cafe24Ssurround-v2.0.ttf"
#define FontFace "Cafe24 Ssurround Bold"

[Setup]
AppId={{{#ProductGuid}}
AppName=Darakseom
AppVersion={#AppVersion}
AppPublisher=JellytoCodes
AppPublisherURL=https://github.com/JellytoCodes/Darakseom
DefaultDirName={localappdata}\Programs\Darakseom
DefaultGroupName=Darakseom
UsePreviousGroup=no
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
OutputDir={#InstallerOutputDir}
OutputBaseFilename=Darakseom-{#AppVersion}-Setup-x64
SetupIconFile=..\src\Darakseom.App\Assets\Brand\darakseom-app.ico
UninstallDisplayIcon={app}\Darakseom.exe
SetupMutex=Local\Darakseom.Setup,Local\AnotherSurface.Setup
CloseApplications=no
RestartApplications=no
Compression=lzma2
SolidCompression=yes
DisableWelcomePage=no
WizardStyle=modern light windows11 hidebevels excludelightbuttons
WizardBackColor=#F3F9F7
WizardImageBackColor=#F3F9F7
WizardSmallImageBackColor=#F3F9F7
WizardImageFile=installer-assets\chomi-welcome.png
WizardSmallImageFile=installer-assets\chomi-header.png

[Languages]
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[LangOptions]
DialogFontName={#FontFace}
WelcomeFontName={#FontFace}

[Messages]
ClickNext=
ClickFinish=
SetupAppTitle=Darakseom
SetupWindowTitle=%1
UninstallAppTitle=Darakseom
UninstallAppFullTitle=%1
WelcomeLabel1=[name]
FinishedHeadingLabel=[name]
korean.WelcomeLabel2=설치할 버전 {#AppVersion}
english.WelcomeLabel2=Version to install: {#AppVersion}

[CustomMessages]
korean.ManageVersion=설치된 버전 %1
korean.ManageUnknown=설치된 버전 확인 불가
korean.TargetVersion=설치할 버전 {#AppVersion}
korean.InstallAgain=다시 설치
korean.InstallVersion=버전 {#AppVersion} 설치
korean.RemoveApp=제거
korean.RepairHint=제거 파일이 없습니다. 먼저 다시 설치해 주세요.
korean.RemoveError=제거 프로그램을 열 수 없습니다.
korean.CloseApp=작업 표시줄의 트레이에서 Darakseom을 종료한 뒤 다시 시도해 주세요.
english.ManageVersion=Installed version %1
english.ManageUnknown=Installed version unknown
english.TargetVersion=Version to install: {#AppVersion}
english.InstallAgain=Reinstall
english.InstallVersion=Install version {#AppVersion}
english.RemoveApp=Uninstall
english.RepairHint=The uninstaller is missing. Reinstall the app first.
english.RemoveError=Could not open the uninstaller.
english.CloseApp=Quit Darakseom from the system tray, then try again.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\src\Darakseom.Windows\Assets\Fonts\{#FontFile}"; Flags: dontcopy
Source: "installer-assets\install.ico"; Flags: dontcopy
Source: "installer-assets\remove.ico"; Flags: dontcopy
Source: "{#PublishDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
Type: files; Name: "{app}\AnotherSurface.exe"; Check: ReusingPreviousInstallDir
Type: files; Name: "{app}\AnotherSurface.dll"; Check: ReusingPreviousInstallDir
Type: files; Name: "{app}\AnotherSurface.Core.dll"; Check: ReusingPreviousInstallDir
Type: files; Name: "{app}\AnotherSurface.Windows.dll"; Check: ReusingPreviousInstallDir
Type: files; Name: "{app}\AnotherSurface.deps.json"; Check: ReusingPreviousInstallDir
Type: files; Name: "{app}\AnotherSurface.runtimeconfig.json"; Check: ReusingPreviousInstallDir
Type: files; Name: "{app}\Assets\Brand\another-surface-dock-icon-v3.png"; Check: ReusingPreviousInstallDir

[Icons]
Name: "{group}\Darakseom"; Filename: "{app}\Darakseom.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\Darakseom"; Filename: "{app}\Darakseom.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\Darakseom.exe"; Description: "{cm:LaunchProgram,Darakseom}"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent

[Code]
const
  UninstallKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{{#ProductGuid}}_is1';
  RunKey = 'Software\Microsoft\Windows\CurrentVersion\Run';
  StartupApprovedKey = 'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run';
  AppMutexName = 'Local\Vellume.Desktop.SingleInstance';
  BM_SETIMAGE = $F7;
  IMAGE_ICON = 1;
  LR_LOADFROMFILE = $10;
var
  InstallAction, RemoveAction: TNewButton;
  InstallIcon, RemoveIcon: THandle;
  Uninstaller: String;
  LeavingForUninstall: Boolean;
  PreviousInstallDir: String;

function AddFontResourceEx(FileName: String; Flags: Cardinal; Reserved: NativeInt): Integer;
  external 'AddFontResourceExW@gdi32.dll stdcall';
function RemoveFontResourceEx(FileName: String; Flags: Cardinal; Reserved: NativeInt): Boolean;
  external 'RemoveFontResourceExW@gdi32.dll stdcall';

function InitializeSetup: Boolean;
begin
  if RegQueryStringValue(HKCU, UninstallKey, 'InstallLocation', PreviousInstallDir) then begin
    PreviousInstallDir := AddBackslash(PreviousInstallDir);
    if not FileExists(PreviousInstallDir + 'AnotherSurface.exe') then PreviousInstallDir := '';
  end;
  ExtractTemporaryFile('{#FontFile}');
  AddFontResourceEx(ExpandConstant('{tmp}\{#FontFile}'), $10, 0);
  Result := True;
end;

function ReusingPreviousInstallDir: Boolean;
begin
  Result := (PreviousInstallDir <> '') and
    (CompareText(PreviousInstallDir, AddBackslash(ExpandConstant('{app}'))) = 0);
end;

procedure RemovePreviousShortcut(const Link: String);
var
  Shell, Shortcut: Variant;
begin
  if not FileExists(Link) then Exit;
  try
    Shell := CreateOleObject('WScript.Shell');
    Shortcut := Shell.CreateShortcut(Link);
    if CompareText(Shortcut.TargetPath, PreviousInstallDir + 'AnotherSurface.exe') = 0 then
      DeleteFile(Link);
  except
    Log('Could not inspect shortcut: ' + Link);
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Command: String;
  Approval: AnsiString;
begin
  if (CurStep <> ssPostInstall) or (PreviousInstallDir = '') then Exit;
  { Silent upgrades must keep login startup working before the first launch. }
  if RegQueryStringValue(HKCU, RunKey, 'Another Surface', Command) and
     (CompareText(Command, '"' + PreviousInstallDir + 'AnotherSurface.exe" --windows-startup') = 0) then begin
    if RegQueryBinaryValue(HKCU, StartupApprovedKey, 'Another Surface', Approval) and
       not RegValueExists(HKCU, StartupApprovedKey, 'Darakseom') then
      RegWriteBinaryValue(HKCU, StartupApprovedKey, 'Darakseom', Approval);
    if RegWriteStringValue(HKCU, RunKey, 'Darakseom', ExpandConstant('"{app}\Darakseom.exe" --windows-startup')) then
      RegDeleteValue(HKCU, RunKey, 'Another Surface');
  end;
  RemovePreviousShortcut(ExpandConstant('{autodesktop}\Another Surface.lnk'));
  RemovePreviousShortcut(ExpandConstant('{autoprograms}\Another Surface\Another Surface.lnk'));
  RemoveDir(ExpandConstant('{autoprograms}\Another Surface'));
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  { The maintenance menu can open while the app is running. }
  if CheckForMutexes(AppMutexName) then Result := CustomMessage('CloseApp')
  else Result := '';
end;

function InitializeUninstall: Boolean;
begin
  if CopyFile(ExpandConstant('{app}\Assets\Fonts\{#FontFile}'), ExpandConstant('{tmp}\{#FontFile}'), False) then
    AddFontResourceEx(ExpandConstant('{tmp}\{#FontFile}'), $10, 0);
  Result := False;
  while CheckForMutexes(AppMutexName) do
    if SuppressibleMsgBox(CustomMessage('CloseApp'), mbInformation, MB_RETRYCANCEL, IDCANCEL) <> IDRETRY then Exit;
  Result := True;
end;

function RegisteredUninstaller: String;
var
  Location, Path, Name: String;
begin
  Result := '';
  if not RegQueryStringValue(HKCU, UninstallKey, 'InstallLocation', Location) or
     not RegQueryStringValue(HKCU, UninstallKey, 'UninstallString', Path) then Exit;
  Path := RemoveQuotes(Path);
  Name := Lowercase(ExtractFileName(Path));
  if (CompareText(AddBackslash(ExtractFileDir(Path)), AddBackslash(Location)) = 0) and
     (Length(Name) = 12) and (Copy(Name, 1, 5) = 'unins') and
     (StrToIntDef(Copy(Name, 6, 3), -1) >= 0) and (ExtractFileExt(Name) = '.exe') and
     FileExists(Path) and FileExists(ChangeFileExt(Path, '.dat')) then
    Result := Path;
end;

procedure StartInstall(Sender: TObject);
begin
  WizardForm.NextButton.OnClick(WizardForm.NextButton);
end;

procedure StartUninstall(Sender: TObject);
var
  ErrorCode: Integer;
begin
  if Exec(Uninstaller, '', ExtractFileDir(Uninstaller), SW_SHOWNORMAL, ewNoWait, ErrorCode) then begin
    LeavingForUninstall := True;
    WizardForm.Close;
  end else
    MsgBox(CustomMessage('RemoveError') + #13#10 + SysErrorMessage(ErrorCode), mbError, MB_OK);
end;

function LoadImage(Instance: THandle; Name: String; Kind, Width, Height, Flags: Integer): THandle;
  external 'LoadImageW@user32.dll stdcall';
function DestroyIcon(Icon: THandle): Boolean;
  external 'DestroyIcon@user32.dll stdcall';

function AddAction(const Caption, IconFile: String; var Icon: THandle;
  Top: Integer; Handler: TNotifyEvent): TNewButton;
begin
  Result := TNewButton.Create(WizardForm);
  Result.Parent := WizardForm.WelcomePage;
  Result.Font.Name := '{#FontFace}';
  Result.Font.Size := 11;
  Result.Caption := Caption;
  Result.SetBounds(WizardForm.WelcomeLabel2.Left, Top, WizardForm.WelcomeLabel2.Width, ScaleY(66));
  ExtractTemporaryFile(IconFile);
  Icon := LoadImage(0, ExpandConstant('{tmp}\') + IconFile, IMAGE_ICON, ScaleX(40), ScaleX(40), LR_LOADFROMFILE);
  SendMessage(Result.Handle, BM_SETIMAGE, IMAGE_ICON, Icon);
  Result.Anchors := [akLeft, akTop, akRight];
  Result.OnClick := Handler;
end;

procedure InitializeWizard;
var
  Version, InstallCaption: String;
  RepairHint: TNewStaticText;
begin
  if WizardSilent or not RegKeyExists(HKCU, UninstallKey) then Exit;
  RegQueryStringValue(HKCU, UninstallKey, 'DisplayVersion', Version);
  if Version = '' then
    WizardForm.WelcomeLabel2.Caption := CustomMessage('ManageUnknown')
  else
    WizardForm.WelcomeLabel2.Caption := FmtMessage(CustomMessage('ManageVersion'), [Version]);
  WizardForm.WelcomeLabel2.Caption := WizardForm.WelcomeLabel2.Caption + #13#10 + CustomMessage('TargetVersion');
  WizardForm.WelcomeLabel2.AdjustHeight;
  if Version = '{#AppVersion}' then InstallCaption := CustomMessage('InstallAgain')
  else InstallCaption := CustomMessage('InstallVersion');
  InstallAction := AddAction(InstallCaption, 'install.ico', InstallIcon,
    WizardForm.WelcomeLabel2.Top + WizardForm.WelcomeLabel2.Height + ScaleY(20), @StartInstall);
  Uninstaller := RegisteredUninstaller;
  RemoveAction := AddAction(CustomMessage('RemoveApp'), 'remove.ico', RemoveIcon,
    InstallAction.Top + InstallAction.Height + ScaleY(10), @StartUninstall);
  RemoveAction.Enabled := Uninstaller <> '';
  if not RemoveAction.Enabled then begin
    RepairHint := TNewStaticText.Create(WizardForm);
    RepairHint.Parent := WizardForm.WelcomePage;
    RepairHint.SetBounds(RemoveAction.Left, RemoveAction.Top + RemoveAction.Height + ScaleY(6), RemoveAction.Width, ScaleY(22));
    RepairHint.AutoSize := False;
    RepairHint.WordWrap := True;
    RepairHint.Caption := CustomMessage('RepairHint');
    RepairHint.AdjustHeight;
  end;
end;

procedure DeinitializeSetup;
begin
  RemoveFontResourceEx(ExpandConstant('{tmp}\{#FontFile}'), $10, 0);
  if InstallIcon <> 0 then DestroyIcon(InstallIcon);
  if RemoveIcon <> 0 then DestroyIcon(RemoveIcon);
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if InstallAction = nil then Exit;
  if CurPageID = wpWelcome then begin
    WizardForm.NextButton.Hide;
    WizardForm.ActiveControl := InstallAction;
  end;
end;

procedure CancelButtonClick(CurPageID: Integer; var Cancel, Confirm: Boolean);
begin
  if LeavingForUninstall then begin
    Cancel := True;
    Confirm := False;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Command: String;
begin
  { Keep the media library and settings. Only remove autostart owned by this installation. }
  if CurUninstallStep = usUninstall then
    if RegQueryStringValue(HKCU, RunKey, 'Darakseom', Command) then
      if CompareText(Command, ExpandConstant('"{app}\Darakseom.exe" --windows-startup')) = 0 then
        RegDeleteValue(HKCU, RunKey, 'Darakseom');
end;

procedure DeinitializeUninstall;
begin
  RemoveFontResourceEx(ExpandConstant('{tmp}\{#FontFile}'), $10, 0);
end;
