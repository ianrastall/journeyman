#ifndef SourceDir
  #define SourceDir "..\artifacts\publish\Journeyman"
#endif
#ifndef OutputDir
  #define OutputDir "..\artifacts\installer"
#endif
[Setup]
; Stable identity for all Journeyman upgrades. User data is never installed under {app}.
AppId={{95EC86B8-75CF-4DEB-A8F0-BE5338F039F7}
AppName=Journeyman
AppVersion=0.2.0
AppPublisher=Ian Rastall
DefaultDirName={localappdata}\Programs\Journeyman
DefaultGroupName=Journeyman
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.26100
UninstallDisplayName=Journeyman
UninstallDisplayIcon={app}\Journeyman.exe
OutputDir={#OutputDir}
OutputBaseFilename=Journeyman-0.2.0-Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{autoprograms}\Journeyman"; Filename: "{app}\Journeyman.exe"; AppUserModelID: "Jupiter.Journeyman"
[Run]
Filename: "{app}\Journeyman.exe"; Description: "Launch Journeyman"; Flags: nowait postinstall skipifsilent
; No uninstall-delete entries: settings and campaigns in LocalAppData\Jupiter\Journeyman survive.
