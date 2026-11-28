; Void's Windows installer. scripts/package-windows.py compiles it with
; Inno Setup 7 under Wine, from the same files as the portable ZIP.
;
; It installs for the person running it, without administrator rights, and can
; start Void in the tray when they sign in. That is the Run key value
; Settings > Advanced > "Start when you sign in" writes (src/autostart.rs), so
; the installer and the setting turn the same thing on and off.

#ifndef AppVersion
  #error Compile through scripts/package-windows.py, which defines AppVersion, VersionNumber and SourceDir
#endif
; The full preview defines Edition and FileSuffix; the Discord release neither.
; Both share the AppId, so installing one replaces the other.
#ifdef Edition
  #define DisplayName "Void (" + Edition + ")"
#else
  #define DisplayName "Void"
  #define FileSuffix ""
#endif

[Setup]
; Windows knows an installed Void by this; never change it.
AppId={{19FF8D53-8D7E-4E66-91BB-E2F5BE307E9A}
AppName=Void
AppVersion={#AppVersion}
AppVerName={#DisplayName} {#AppVersion}
AppPublisher=Void
AppPublisherURL=https://github.com/Kyouki-Arx/voidcord
AppSupportURL=https://github.com/Kyouki-Arx/voidcord/issues
AppUpdatesURL=https://github.com/Kyouki-Arx/voidcord/releases
VersionInfoVersion={#VersionNumber}
; Per user: %LOCALAPPDATA%\Programs\Void, with no UAC prompt.
PrivilegesRequired=lowest
DefaultDirName={autopf}\Void
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputBaseFilename=Void-{#AppVersion}{#FileSuffix}-windows-x64-setup
SetupIconFile=void.ico
UninstallDisplayIcon={app}\void.exe
UninstallDisplayName={#DisplayName}
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
; Void keeps running in the tray with its window closed, so an update or
; uninstall closes it rather than asking.
CloseApplications=force
RestartApplications=no
#ifdef LicenseFile
LicenseFile={#LicenseFile}
#endif

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
english.StartOnSignIn=Start Void automatically when Windows starts
english.StartOnSignInGroup=Startup:

[Tasks]
Name: "startonsignin"; Description: "{cm:StartOnSignIn}"; GroupDescription: "{cm:StartOnSignInGroup}"
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; README.txt explains the ZIP; the installer needs no instructions.
Source: "{#SourceDir}\*"; Excludes: "README.txt"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Void"; Filename: "{app}\void.exe"
Name: "{autodesktop}\Void"; Filename: "{app}\void.exe"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "Void"; ValueData: """{app}\void.exe"" --background"; Tasks: startonsignin
; Chosen here, it starts even if Task Manager had turned it off before.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"; ValueType: none; ValueName: "Void"; Flags: deletevalue dontcreatekey; Tasks: startonsignin
; Void's own links open here; claiming Discord's stays the person's choice.
Root: HKCU; Subkey: "Software\Classes\void"; ValueType: string; ValueName: ""; ValueData: "URL:Void Protocol"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\void"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\void\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: """{app}\void.exe"",0"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\void\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\void.exe"" --open-link ""%1"""; Flags: uninsdeletekey
; Settings keeps the app discord:// links opened before claiming them here;
; uninstalling gives them back (below) and drops what was kept.
Root: HKCU; Subkey: "Software\Void"; Flags: uninsdeletekeyifempty dontcreatekey
Root: HKCU; Subkey: "Software\Void\DiscordProtocol"; Flags: uninsdeletekey dontcreatekey
; Each start registers Void's name and icon for its notifications
; (src/notify.rs); uninstalling forgets them.
Root: HKCU; Subkey: "Software\Classes\AppUserModelId\io.github.void.Void"; Flags: uninsdeletekey dontcreatekey
; Uninstalling stops starting at sign-in, however it was turned on.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: none; ValueName: "Void"; Flags: uninsdeletevalue dontcreatekey
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"; ValueType: none; ValueName: "Void"; Flags: uninsdeletevalue dontcreatekey

[Run]
Filename: "{app}\void.exe"; Description: "{cm:LaunchProgram,Void}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Before the files go: discord:// links open in the app that had them again,
; if Settings claimed them for this Void.
Filename: "{app}\void.exe"; Parameters: "--release-discord-links"; Flags: runhidden waituntilterminated; RunOnceId: "ReleaseDiscordLinks"
