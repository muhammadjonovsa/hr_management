; Inno Setup Configuration for HR Management
; Professional Windows Installer

#define MyAppName "HR Management"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "HR Management"
#define MyAppCopyright "Copyright (C) 2026 HR Management"
#define MyAppExeName "hr_management.exe"
#ifndef BuildSrcRoot
#define BuildSrcRoot "..\build\windows\x64\runner\Release"
#endif

[Setup]
AppId={{A3F7B2C1-8E4D-4F6A-9B2C-D5E8F1A3B7C5}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppCopyright={#MyAppCopyright}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\dist
OutputBaseFilename=Setup
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
MinVersion=10.0.17763
CloseApplications=yes
RestartApplications=yes
AppMutex=HRManagementAppMutex
VersionInfoVersion={#MyAppVersion}.0
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription={#MyAppName} Setup
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Files]
Source: "{#BuildSrcRoot}\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\flutter_windows.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\concrt140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\msvcp140_1.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\msvcp140_2.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\msvcp140_atomic_wait.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\msvcp140_codecvt_ids.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\vcruntime140_threads.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\dartjni.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\native_assets.json"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\hr_config.json"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildSrcRoot}\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\FOYDALANISH.pdf"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\FOYDALANISH.pdf"; DestDir: "{userdesktop}"; Flags: ignoreversion onlyifdoesntexist

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
