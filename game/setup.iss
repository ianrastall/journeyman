[Setup]
AppId={{95EC86B8-75CF-4DEB-A8F0-BE5338F039F7}
AppName=Journeyman
AppVersion=0.6.0
AppPublisher=Ian Rastall
DefaultDirName={localappdata}\Programs\Journeyman
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..
OutputBaseFilename=Journeyman-0.6.0-Setup
UninstallDisplayIcon={app}\game\Journeyman.exe
Compression=zip/1
[Files]
Source: "Journeyman.exe"; DestDir: "{app}\game"; Flags: ignoreversion
Source: "Journeyman.pck"; DestDir: "{app}\game"; Flags: ignoreversion
[Icons]
Name: "{autoprograms}\Journeyman"; Filename: "{app}\game\Journeyman.exe"; AppUserModelID: "Jupiter.Journeyman"
Name: "{autoprograms}\Journeyman Classic"; Filename: "{app}\Journeyman.exe"; Check: FileExists(ExpandConstant('{app}\Journeyman.exe'))
