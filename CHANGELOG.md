# Changelog

## v0.6.2 — Release packaging, Windows installer and orientation hardening

- Added a signed Android release build path while keeping signing keys and keystores outside the repository.
- Added the official CamDroid launcher/desktop identity for Android and Windows.
- Added Windows executable icon resources, runtime window icons and a stable Windows AppUserModelID.
- Added PyInstaller version metadata for `CamDroid.exe`.
- Added a native Windows installer based on Inno Setup 6.
- The installer deploys the CamDroid Host, bundled runtime, native OBS plugin, Start Menu shortcut, optional Desktop shortcut and uninstaller.
- Added SHA-256 generation for the Windows Setup artifact.
- Improved Inno Setup compiler discovery, including per-user Winget installations under `%LOCALAPPDATA%\Programs`.
- Hardened orientation handling for both encoded-dimension mismatch directions:
  - portrait image inside a landscape frame with black side bars;
  - landscape image inside a portrait frame with black top/bottom bars.
- Applied the same bidirectional crop logic to the local Host preview and the OBS shared-memory video bridge.
- Kept Android Camera2, RTSP, audio, the native OBS ABI and the validated native 60 FPS path unchanged.
- Physically validated the Windows installer, Host, OBS video/audio integration and repeated portrait/landscape switching.

## v0.6.1 — Native OBS video + audio

- Added direct I420 video delivery from the receiver to the native OBS source through shared memory (`CamDroidVideoV1`).
- Combined native OBS video and the existing PCM audio bridge into the same visible **CamDroid** source.
- Kept the previous internal OBS source ID for scene compatibility.
- Added dynamic frame-size handling for orientation changes.
- Added receiver-side detection of portrait content pillarboxed inside a 16:9 encoded frame.
- Cropped the portrait pillarbox before publishing to the OBS video bridge, so OBS receives a real 9:16 source while landscape remains 16:9.
- Kept Android Camera2, Samsung native 60 FPS, RTSP and the validated Android rotation path unchanged.
- Physically validated direct video + audio in OBS, including portrait and landscape switching.

## v0.6.0A — OBS Audio Bridge

- Kept the Android app and validated Samsung 60 FPS camera path untouched.
- Split microphone handling into independent **Enviar OBS** and **Monitor PC** destinations.
- `Enviar OBS` defaults ON; `Monitor PC` defaults OFF to avoid feedback.
- AAC is decoded/resampled once to stereo 48 kHz signed 16-bit PCM and fanned out to the selected destinations.
- Added a localhost-only non-blocking UDP bridge on `127.0.0.1:44560`.
- Added sequence number, media timestamp, sample rate, channel count and PCM frame count to each bridge packet.
- Added `audio_bridge_probe.py` plus Windows/Linux launchers for end-to-end bridge testing before the OBS plugin exists.
- Added loopback protocol tests; receiver test suite now covers both core and audio bridge.

## v0.5.17 — cleanup checkpoint

- Preserved the physically validated Samsung native 60 FPS implementation from v0.5.16.
- Removed temporary Samsung vendor inventories and large diagnostic probes from normal startup.
- Removed the abandoned MFNR-off experiment code.
- Removed recurring camera telemetry callbacks that were only needed during the investigation.
- Kept the existing constrained-high-speed path as a fallback if Samsung native session creation fails.
- Kept focus, rotation, menu, RTSP, bitrate, microphone and receiver behavior intact.
- Moved historical phase/version notes to `docs/history/`.
- Removed local Gradle/Android Studio build state, Python virtual environments, bytecode caches and machine-specific `local.properties` from the clean repository.
- Updated `.gitignore`, README and Android app version metadata.

## v0.5.16 — Samsung native 60 FPS validated

The decisive fix was to use a NORMAL Camera2 recording session with the Samsung RECORD stream use case and inject `shootingMode`, `recordingMinFps` and `recordingMaxFps` vendor metadata as session parameters before `configureStreams`, while keeping the same keys on repeating requests.

Physically validated: front/rear camera, 720p60/1080p60, without the blur from the previous constrained-high-speed 120→60 path.
