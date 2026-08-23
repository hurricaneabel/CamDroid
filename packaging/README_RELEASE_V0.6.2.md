# CamDroid Windows release — v0.6.2

The Windows public release uses a single Inno Setup installer.

It installs:

- CamDroid Host and bundled PyInstaller runtime in `Program Files\CamDroid`;
- the native CamDroid OBS plugin in `ProgramData\obs-studio\plugins\camdroid-audio`;
- Start Menu shortcut;
- optional Desktop shortcut;
- uninstaller.

The same official CamDroid identity is used for the Host, executable, window, shortcuts and Setup.

## Host build

```powershell
cd windows\receiver
.\build_exe.ps1
```

## Installer build

Requires Inno Setup 6.

```powershell
cd packaging
.\build_installer.ps1
```

`build_installer.ps1` detects common machine-wide Inno Setup installs and per-user Winget installs under `%LOCALAPPDATA%\Programs\Inno Setup 6`.

Output:

```text
release\CamDroid-Setup-v0.6.2.exe
release\CamDroid-Setup-v0.6.2-SHA256.txt
```

Before publishing a release, test the installed Host rather than `windows\receiver\dist\CamDroid\CamDroid.exe`, verify OBS source video+audio, repeated portrait/landscape switching, and uninstall behavior.
