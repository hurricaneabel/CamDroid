# V0.5.17 cleanup notes

This checkpoint intentionally keeps the camera behavior validated in V0.5.16 while removing development residue.

## Removed from active runtime code

- Samsung vendor-key inventory dump from `MainActivity`.
- Samsung helper reflection inventory used only during reverse engineering.
- Qualcomm session-template dump (`HS DEF`).
- MFNR-off experimental session code.
- Repeating per-frame telemetry callbacks used to prove the native 60 FPS cadence.
- Version-specific debug/status text from the normal UI flow.

## Preserved

- Samsung native NORMAL 60 FPS session.
- `streamUseCase=0x410000` RECORD output.
- Direct Samsung session/repeating vendor keys (`shootingMode`, `recordingMinFps`, `recordingMaxFps`).
- Session `[15,60]` and repeating `[60,60]` AE ranges.
- Samsung helper parameter call.
- Constrained-high-speed fallback.
- Focus, camera switching, rotation/menu behavior, bitrate, microphone and RTSP behavior.
- Hidden generic high-speed diagnostic utility, since it remains useful for future device compatibility testing.

## Removed from repository package

- `.gradle/`
- `.idea/`
- `local.properties`
- Android `build/` outputs
- Python `.venv/`
- `__pycache__/` and bytecode

These are regenerated locally and should not be committed.

## Verification performed in this cleanup

- Receiver unit tests: 3/3 passed.
- Python receiver modules: `py_compile` passed.
- Java source syntax smoke check: no syntax-form errors detected. A complete Android Gradle build was not possible in the cleanup environment because the Gradle 9.5 distribution / Android SDK were not available offline.
- Golden Samsung 60 FPS configuration markers were checked after cleanup.
