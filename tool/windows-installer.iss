#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#ifndef ReleaseDir
  #define ReleaseDir "..\build\windows\x64\runner\Release"
#endif
#ifndef OutputPath
  #define OutputPath "..\dist"
#endif

[Setup]
AppId=OfflineReader
AppName=Offline Reader
AppVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\OfflineReader
DefaultGroupName=Offline Reader
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutputPath}
OutputBaseFilename=OfflineReader-Setup-x64
Compression=lzma2
SolidCompression=yes
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\offline_reader.exe

[Files]
Source: "{#ReleaseDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Offline Reader"; Filename: "{app}\offline_reader.exe"

[Run]
Filename: "{app}\offline_reader.exe"; Description: "Launch Offline Reader"; Flags: nowait postinstall skipifsilent
