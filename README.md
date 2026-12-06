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

**Composition root.** `AppComposition` (owned by `AppDelegate`) is the only place that picks
concrete implementations and wires the object graph. Everything else gets its dependencies through
its initializer or the SwiftUI environment; there are no singletons. Each mirror window asks the
composition for a new `MirrorSession`.

**Boundaries are protocols.** Code that talks to the system sits behind a small protocol, so the
app's logic can be tested with fakes and an implementation can be swapped without touching its users:

| Protocol | Implementation | System API |
|---|---|---|
| `DeviceDiscovery` | `AVDeviceDiscovery` | AVFoundation, CoreMediaIO |
| `CaptureAuthorizing` | `AVCaptureAuthorization` | Camera and microphone permission |
| `DeviceCapturing`, `CapturePreviewSource` | `AVDeviceCapture` | `AVCaptureSession` |
| `FrameStream` | `FrameHub` | Capture callbacks |
| `MovieWriting`, `MovieWriterMaking` | `AssetMovieWriter` | `AVAssetWriter` (HEVC / HEVC-alpha + AAC) |
| `ImageExporting` | `PNGImageExporter` | PNG encoding |
| `ImageClipboard` | `PasteboardImageClipboard` | `NSPasteboard` |
| `FileRevealing` | `FinderRevealer` | Finder |
| `CaptureFeedback` | `SystemSoundFeedback` | System sound |
| `CaptureDestinations` | `StandardCaptureDestinations` | Desktop and Movies folders |
| `PreferencesStore` | `UserDefaultsPreferencesStore` | User defaults |

**One job per type.**

| Folder | Contents |
|---|---|
| `App` | Entry point, app delegate, menu commands, the composition root |
| `Devices` | `DeviceManager` (connected devices, access, open windows) and the device catalog: `DeviceCatalog` lists every model in one line each; `DeviceLayout` is the single geometry source for the window and all exports |
| `Capture` | The live picture and sound |
| `Mirror` | `MirrorSession`: one device's state machine, turning user actions into calls on its services |
| `Screenshots`, `Recording` | Capturing stills and movies; `RecordingRegistry` lets the app finish recordings before quitting |
| `Rendering` | `FrameRenderer`, the Core Image compositor; static layers cached, one GPU blend per frame |
| `Settings` | Preferences, their observable `AppSettings` and storage |
| `System` | Small adapters for Finder, clipboard, sound, folders and file names |
| `Windows` | `WindowController` (frameless, aspect-locked window that keeps the device's real-world scale) and the mirror window's scene views |
| `Views` | SwiftUI views, one per file: `Devices`, `Mirror` and `Brand` |

**Adding a device** is one line in `DeviceCatalog`. New generations reuse a `DeviceFrame` family, a
new kind of camera cutout is one case in `Cutout`, and a device with several displays (iPhone Duo)
lists them all.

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
- Unknown models fall back to a generic frame; add them to `DeviceCatalog`.
