# CamDroid packaging — v0.6.2

The official public release route is:

- **Android:** signed release APK generated with the private release keystore kept outside the repository.
- **Windows:** `CamDroid-Setup-v0.6.2.exe` generated with Inno Setup 6.

The previous portable ZIP + PowerShell install flow is retained only as development/legacy material and is **not** the recommended end-user distribution.

## Windows official release

Build the Host:

```powershell
cd windows\receiver
.\build_exe.ps1
```

Build the native OBS plugin when needed:

```powershell
cd obs-plugin
.\build_windows.ps1 -Clean
```

Build the installer:

```powershell
cd packaging
.\build_installer.ps1
```

The installer script automatically looks for Inno Setup 6 in common system locations and in the per-user Winget location under `%LOCALAPPDATA%\Programs`.

Outputs:

```text
release\CamDroid-Setup-v0.6.2.exe
release\CamDroid-Setup-v0.6.2-SHA256.txt
```

The Setup installs the Host/runtime, native OBS plugin, Start Menu shortcut, optional Desktop shortcut and uninstaller.

## Android public release

The internal Android application ID remains:

```text
com.wificamobs.app
```

This is intentional to avoid changing the already validated camera pipeline identity.

The release keystore and passwords must remain outside Git. Do not commit:

```text
*.jks
*.keystore
key.properties
keystore.properties
```

For the public v0.6.2 APK, use Android Studio **Build → Generate Signed App Bundle or APK → APK** and select the `release` variant.

`build_android_package.ps1` may still be used for development/debug packaging, but it is not the source of the signed public APK.
