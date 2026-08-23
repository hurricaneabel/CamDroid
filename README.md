# CamDroid

CamDroid is an open-source Android webcam project that sends a phone camera and optional microphone audio to a PC over the local network, with a native OBS Studio source for direct video + audio capture.

Current development checkpoint: **V0.6.1 — native OBS video + audio**, based on the physically validated Samsung 60 FPS camera path from V0.5.16/V0.5.17.

## Current features

- Android camera preview with portrait/landscape rotation handling.
- 720p and 1080p streaming.
- 30 FPS and 60 FPS modes.
- H.264 video over RTSP/TCP.
- Optional AAC microphone audio.
- Camera switching, tap-to-focus and press/hold focus.
- Configurable bitrate.
- Windows/Linux Python receiver with low-latency preview.
- Native OBS Studio source named **CamDroid** with direct video + audio.
- Local audio bridge: PCM 48 kHz stereo s16 over localhost UDP.
- Local video bridge: I420 frames over shared memory.
- Automatic portrait handling in the receiver and OBS bridge when the encoded stream remains 16:9 with pillarbox bars.
- Native Samsung 60 FPS path that avoids the blur observed with the old constrained-high-speed 120→60 approach.

## Architecture

```text
Android Camera2
   ↓
RootEncoder / H.264 + optional AAC
   ↓
RTSP over TCP / local Wi-Fi
   ↓
CamDroid receiver
   ├─ local preview
   ├─ audio: AAC -> PCM -> UDP 127.0.0.1:44560
   └─ video: decoded I420 -> shared memory CamDroidVideoV1
                            ↓
                     native OBS plugin
                            ↓
                     source: CamDroid
                      video + audio
```

The native OBS path does not use Window Capture and does not require a virtual audio cable.

## Portrait / landscape behavior

On the tested Android pipeline, portrait can still arrive as a 16:9 H.264 frame with the 9:16 camera image centered between black side bars. The receiver detects this case and crops the pillarbox area for its local preview and for the OBS shared-memory bridge. OBS therefore receives a real portrait frame while landscape remains 16:9.

This handling is intentionally kept on the PC side so the already validated Android rotation and Samsung 60 FPS camera path do not need to be changed.

## Samsung 60 FPS camera path

On supported Samsung devices, the validated 60 FPS path uses a **NORMAL Camera2 recording session** rather than the generic constrained-high-speed 120→60 path.

The working path keeps these pieces together:

- Samsung private camera helper parameters with `shootingmode=3` and `recording-fps=60`.
- Recording stream use case `0x410000`.
- Session-time vendor keys:
  - `samsung.android.control.shootingMode = 3`
  - `samsung.android.control.recordingMinFps = 15`
  - `samsung.android.control.recordingMaxFps = 60`
- Session AE range `[15,60]`.
- Repeating request AE range `[60,60]`.

This was physically validated on Samsung hardware with front and rear cameras at 720p60 and 1080p60, without the blur from the previous constrained-high-speed path.

See [`docs/CAMERA_60FPS_SAMSUNG.md`](docs/CAMERA_60FPS_SAMSUNG.md) for the technical record.

## Android setup

Requirements:

- Android Studio
- JDK 17 or newer
- Android SDK compatible with `app/build.gradle`
- Android 6.0 / API 23 or newer device

Open the repository root in Android Studio, let Gradle Sync finish, connect the phone with USB debugging enabled, and press **Run**.

`local.properties`, `.gradle/`, `.idea/` and build outputs are intentionally excluded from the repository.

## Receiver setup

The receiver lives in `windows/receiver` and is shared by Windows/Linux.

### Windows

```powershell
cd windows\receiver
.\setup_windows.ps1
.\run_receiver.bat
```

### Linux

```bash
cd windows/receiver
./setup_linux.sh
./run_receiver.sh
```

Python dependencies are listed in `windows/receiver/requirements.txt`.

## Native OBS plugin — Windows

Development build requirements:

- Visual Studio 2022 or 2026 with Desktop development with C++
- Windows 10/11 SDK
- CMake 3.28+
- Internet access on the first build

```powershell
cd obs-plugin
.\build_windows.ps1 -Clean
.\install_windows.ps1
```

The build script recreates `obs-plugin/.build-bootstrap/` locally. That directory can grow to several gigabytes and is intentionally ignored by Git.

See [`obs-plugin/README.md`](obs-plugin/README.md) for plugin details.

## Repository layout

```text
app/                       Android app
windows/receiver/          Windows/Linux receiver and bridges
obs-plugin/                Native OBS source plugin
packaging/                 Development packaging scripts
docs/                      Current technical documentation
docs/history/              Development / investigation checkpoints
gradle/                    Gradle wrapper metadata
```

## Tests

Receiver tests:

```bash
python -m unittest discover -s windows/receiver/tests -v
```

## Open-source stack

The project uses open-source components including Android SDK / Camera2, RootEncoder, RTSP-Server, PyAV, Pyglet, sounddevice/PortAudio and OBS Studio APIs.

See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) for project notices.

## License

CamDroid is released under the MIT License. See [`LICENSE`](LICENSE).
