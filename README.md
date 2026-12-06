# Phone Mirror

A Bezel-style macOS app that mirrors iPhones and iPads over USB inside a realistic device frame,
with framed screenshots and recordings.

## Build & run

Requires macOS 14+ and Xcode 16 (Swift 6 toolchain).

```sh
chmod +x build.sh
./build.sh
```

The **Devices** window walks through setup: allow camera access (macOS delivers the device screen
as a camera-class source), connect a cable, unlock and tap **Trust**. A mirror window opens
automatically for each connected device.

Use the script rather than `swift run`: the app needs a bundle with `Info.plist`, otherwise macOS
kills it on the first camera access. Change `CFBundleIdentifier` in `Resources/Info.plist`.

## Features

| Feature | Notes |
|---|---|
| USB mirroring | iPhone and iPad, several devices at once (one window each) |
| Device frames | Per-model profiles: Dynamic Island, notch, home button, iPad; ~25 models by screen resolution |
| Bezel colors | 12 presets plus custom color, or hide the bezel |
| Auto-rotate | Window and frame rotate with the device |
| Framed screenshots ⌘S / ⇧⌘C | Full resolution PNG with bezel and backdrop (or raw) → Desktop + clipboard |
| Framed recordings ⌘R | HEVC + AAC `.mov` with bezel and backdrop (or raw) → ~/Movies; transparent backdrop uses HEVC with alpha |
| Backdrops | None / solid / gradient with presets, adjustable padding, live preview in Settings |
| Frame Image ⌘O | Drop, paste or choose any screenshot and export it framed |
| Audio | Device audio through the Mac, ⇧⌘M to toggle |
| Window sizes | Keep size, true to life (physical size via display mm), pixel perfect |
| Keep on top ⌥⌘T | Floating on all Spaces |
| Full screen | Device centered on the backdrop for presenting |
| Hover controls | Record, screenshot, audio, pin, full screen, settings |
| Sleep / lock detection | Overlay when the device stops sending frames |
| Disconnect handling | Window stays open and resumes when the device is plugged back in |

Everything is in the **Device** menu and the right-click menu too.

## Architecture

| File | Role |
|---|---|
| `DeviceManager` | Enables CoreMediaIO screen-capture devices, discovers devices, permissions, auto-open bookkeeping |
| `MirrorSession` | `AVCaptureSession` per window: preview, audio preview, video/audio data → `FrameHub` |
| `DeviceProfile` | Model table and `DeviceLayout`, the single geometry source for the window and all exports |
| `FrameRenderer` | Core Image compositor; static layers cached, one GPU blend per frame |
| `Recorder` | `AVAssetWriter` (HEVC / HEVC-alpha + AAC) fed from the capture queue |
| `WindowController` | Frameless, aspect-locked window; sizing modes, pinning, full screen |
| `DeviceView` / `MirrorWindow` | Live frame, overlays, hover controls, menu items |
| `DevicesView`, `SettingsView`, `FramerView` | Guided setup, preferences, image framer |

## Limits

- **No wireless (AirPlay) mirroring.** That needs an AirPlay receiver with the FairPlay handshake
  (as reverse-engineered by UxPlay), which is out of scope here.
- **No automatic bezel color.** The capture API doesn't expose the device's color; pick it once in Settings.
- **Landscape side.** iOS doesn't report which way the device is turned, so the cutout defaults to the
  left; flip it in the Device menu if needed.
- **Recordings keep their starting orientation.** If the device rotates mid-recording the frame is
  fitted into the original canvas.
- **Sleep detection threshold.** If a device stops sending frames on a fully static screen, the
  "display off" overlay may show early; tune it in `MirrorSession.tick()`.
- Unknown models fall back to a generic frame; add them to `DeviceProfile.table`.
