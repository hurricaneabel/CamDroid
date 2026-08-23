# Samsung native 60 FPS camera path

## Status

Validated on 22/08/2026 on Samsung hardware:

- front camera: 720p60 and 1080p60
- rear camera: 720p60 and 1080p60
- no high-speed blur

## Problem that was solved

The first stable 60 FPS implementation used Android `CONSTRAINED_HIGH_SPEED` at 120 FPS and discarded half the frames before streaming 60 FPS. Frame cadence was correct, but Samsung's high-speed ISP/sensor pipeline produced a visibly soft/blurred image.

A NORMAL Camera2 request with only `[60,60]` did not solve it: Samsung clamped the actual pipeline to about 30 FPS.

Captures of the Samsung Camera app showed that its FHD60 mode was different:

- operation mode remained NORMAL
- Samsung selected its `SecVideo` / `VIDEO_60FPS` sensor tuning
- the recording stream used Samsung RECORD use case `0x410000`
- request/result metadata contained `shootingMode=3`, `recordingMinFps=15` and `recordingMaxFps=60`

## Working configuration

The current implementation in `HighSpeedCamera2Source.java` does the following on Samsung:

1. Calls Samsung's private `CustomInterfaceHelper.setSamsungParameter(...)` with video mode parameters including `shootingmode=3` and `recording-fps=60`.
2. Creates a regular (`SESSION_REGULAR`) Camera2 session.
3. Marks the output with stream use case `0x410000` when the Android API supports it.
4. Before `configureStreams`, supplies session parameters with:
   - `CONTROL_CAPTURE_INTENT_VIDEO_RECORD`
   - `CONTROL_AE_TARGET_FPS_RANGE = [15,60]`
   - `samsung.android.control.shootingMode = 3`
   - `samsung.android.control.recordingMinFps = 15`
   - `samsung.android.control.recordingMaxFps = 60`
5. On the repeating request, keeps the three Samsung vendor keys and requests strict `[60,60]`.

The three Samsung vendor keys are essential. During V0.5.15, asking for `[60,60]` without the effective vendor metadata still resulted in an actual `[7,30]` pipeline and ~30 FPS.

## Fallback

If the Samsung native path cannot be created, the app reopens the camera using the existing constrained-high-speed >=120 FPS path. This keeps 60 FPS functionality available on devices where the private Samsung path is not usable, though image processing quality can differ by manufacturer/device.

## Maintenance rule

Treat the following as one atomic configuration and do not remove any component without physical regression testing:

```text
Samsung helper video params
+ SESSION_REGULAR
+ RECORD stream use case 0x410000
+ session vendor keys (3 / 15 / 60)
+ session AE [15,60]
+ repeating vendor keys
+ repeating AE [60,60]
```

Regression tests should always include:

- front 720p60
- front 1080p60
- rear 720p60
- rear 1080p60
- visual sharpness comparison against 30 FPS
- receiver measured FPS close to 60
