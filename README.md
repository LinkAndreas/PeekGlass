# Speculo

Your iPhone or iPad, on your Mac. Speculo mirrors iPhones and iPads over USB inside a realistic
device frame, with framed screenshots and recordings. On iPhone Duo the window follows the device:
fold it and the mirror shows the outer display, unfold it and the window grows to the inner one,
at the same real-world scale.

## Build & run

Requires macOS 14+ and Xcode 16 (Swift 6 toolchain).

```sh
chmod +x build.sh
./build.sh
```

The first window asks for access, then for a cable. A mirror window opens on its own for each
connected device.

Use the script rather than `swift run`: the app needs a bundle with `Info.plist`, otherwise macOS
kills it on the first camera access. Change `CFBundleIdentifier` in `Resources/Info.plist`.

## Design

One job: show your iPhone or iPad on your Mac. The window is the device and nothing else; controls
appear only while the pointer is over it. There is no Settings window.

| | |
|---|---|
| Hover, bottom | Record ⌘R · Screenshot ⌘S · Sound ⇧⌘M · Keep on Top ⌥⌘T |
| Hover, top corner | Close ⌘W · Full Screen ⌃⌘F (or double-click the device) |
| Right-click / Device menu | Everything above, plus Copy Screenshot ⇧⌘C, Frame (Dark · Light · None), Camera on Right in Landscape |

Captures are exactly what the window shows: the framed device on a transparent background, or the
bare screen with Frame set to None. Screenshots go to the Desktop and the clipboard; recordings
(HEVC with alpha when framed) go to Movies.

## Architecture

| File | Role |
|---|---|
| `DeviceManager` | Enables CoreMediaIO screen-capture devices, discovers devices, permissions, auto-open bookkeeping |
| `MirrorSession` | `AVCaptureSession` per window: preview, audio, native-format frames → `FrameHub`, off-main screenshots |
| `DeviceProfile` | Model table and `DeviceLayout`, the single geometry source for the window and all exports |
| `FrameRenderer` | Core Image compositor; static layers cached, one GPU blend per frame |
| `Recorder` | `AVAssetWriter` (HEVC / HEVC-alpha + AAC) fed from the capture queue |
| `WindowController` | Frameless, aspect-locked window; pinning, full screen |
| `DeviceView` and its parts | Live frame, status, badges, hover controls |
| `DevicesView` | One state at a time: access → connect → devices |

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
