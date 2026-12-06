# PeekGlass

[![Deploy to App Store Connect](https://github.com/LinkAndreas/PeekGlass/actions/workflows/deploy.yml/badge.svg)](https://github.com/LinkAndreas/PeekGlass/actions/workflows/deploy.yml)

Your iPhone or iPad, on your Mac. PeekGlass mirrors iPhones and iPads over USB inside a realistic
device frame, with framed screenshots and recordings. On iPhone Duo the window follows the device:
fold it and the mirror shows the outer display, unfold it and the window grows to the inner one,
at the same real-world scale.

## Build & run

Requires macOS 27+ and Xcode 27.

Open `PeekGlass.xcodeproj` in Xcode and run the PeekGlass scheme, or build from the command line:

```sh
./build.sh
```

PeekGlass has one kind of window: the device. On first launch it asks for access on its screen,
then for a cable, and becomes the mirror of the first device that connects. Each further device
gets its own window; the Window menu lists connected devices without a window, to bring back a closed one.

The project signs automatically with its development team, so the camera permission survives
rebuilds. To build under your own account, change the team and the bundle identifier in the
PeekGlass target's Signing & Capabilities. The Info.plist is generated from the target's build
settings. The app runs in the App Sandbox; its entitlements (`PeekGlass/PeekGlass.entitlements`)
allow the camera and microphone (the device's screen and sound), Pictures and Movies, and
folders and pictures the user chooses, kept across launches as security-scoped bookmarks.

The project file is stored as JSON. Xcode reads it as is, but writes it back in its own format
when you change a setting there; `plutil -convert json -r PeekGlass.xcodeproj/project.pbxproj`
converts it again.

### Deploying to App Store Connect

The [Deploy to App Store Connect](.github/workflows/deploy.yml) workflow runs on every merge into
`main` and can also be started manually from the Actions tab. On a self-hosted Mac runner with
Xcode 27 (labels `self-hosted`, `xcode-27`), it runs the tests, archives the app with the run
number as build number, and uploads the signed `.pkg` to App Store Connect for TestFlight. It
needs these repository settings:

| Kind     | Name                                                                    | Value                                                     |
| -------- | ----------------------------------------------------------------------- | --------------------------------------------------------- |
| Variable | `TEAM_ID`                                                               | Apple Developer team ID                                   |
| Variable | `BUNDLE_ID_PREFIX`                                                      | Bundle identifier prefix, e.g. `de.linkandreas`           |
| Secret   | `API_KEY_ID`, `API_KEY_ISSUER_ID`                                       | App Store Connect API key ID and issuer ID                |
| Secret   | `API_KEY_BASE64`                                                        | The API key's `.p8` file, base64-encoded                  |
| Secret   | `MAC_SIGNING_CERTIFICATE_BASE64`, `MAC_SIGNING_CERTIFICATE_PASSWORD`     | Apple Distribution certificate as `.p12`, and its password |
| Secret   | `MAC_INSTALLER_CERTIFICATE_BASE64`, `MAC_INSTALLER_CERTIFICATE_PASSWORD` | Mac Installer Distribution certificate as `.p12`, and its password |
| Secret   | `KEYCHAIN_PASSWORD`                                                     | Any password for the temporary CI keychain                |
| Secret   | `PROVISIONING_PROFILE_BASE64`, `PROVISIONING_PROFILE_NAME`              | Mac App Store profile for `<prefix>.peekglass`            |

Encode files with `base64 -i <file> | pbcopy`.

## Design

One job: show your iPhone or iPad on your Mac. The window is the device and nothing else; controls
appear when the pointer moves over it and fade once it rests. Drag the device to move it, drag a
corner to resize it, or pick a size (50%, 75%, 100% pixel for pixel, real-world) in the Device
menu.

PeekGlass › Settings… (⌘,) has one topic per tab. Changes apply immediately, and it reopens on the last tab used.

- **General**, how PeekGlass behaves:
  - When a device connects: open its window, and bring PeekGlass to the front.
  - Windows: keep new windows on top, and quit when the last window is closed.
  - Sound: play the device's sound on this Mac.
- **Appearance**, how the device looks on the Mac:
  - The frame: none, eight finishes like the real devices', or a custom color.
  - Which side the camera is on when the device is turned sideways.
  - The full-screen background, from the same solids and gradients. One preview shows all three, and follows the pointer over the swatches.
- **Captures**, how screenshots and recordings look, with a live preview:
  - Frame: Same as Window, or None.
  - Background: 16 solid colors, 16 gradients, a custom color or a picture. Padding, drop shadow and aspect ratio appear once a background is chosen.
- **Saving**, where captures go (Pictures and Movies unless changed, with a reset), copying saved
  screenshots to the clipboard, the shutter sound.

The menu bar keeps only what a mirroring app needs:

- **Edit**: Copy Screenshot.
- **Device**: Save Screenshot, Start Recording, Play Sound.
- **View**: Frame, the size presets, Enter Full Screen.
- **Window**: Close, Minimize, Keep on Top, and connected devices that have no window open.

There are no documents, so there's no File menu; Help keeps macOS's menu search.

| | |
|---|---|
| Hover, bottom | Record ⌘R · Screenshot ⌘S · Sound ⇧⌘M · Keep on Top ⌥⌘T |
| Hover, top corner | Close ⌘W · Full Screen ⌃⌘F (or double-click the device) |
| Right-click | Everything above, plus Copy Screenshot ⇧⌘C, Frame and Size |

By default, captures are exactly what the window shows: the framed device on a transparent
background, or the bare screen with no frame. With a background they become presentation-ready
images and videos. By default screenshots go to Pictures and the clipboard, and
recordings (HEVC with alpha when framed) go to Movies; Settings › Saving can send either somewhere else, the Desktop included, and reset it.

## Architecture

PeekGlass follows clean architecture. The app target in `PeekGlass.xcodeproj` (sources in
`PeekGlass/`) is the composition root. Each layer is its own target in the local `PeekGlassKit`
package, so the compiler
enforces the dependency rule: a layer can only see the targets it depends on, and only what they
declare `public`.

```
App  ──►  Presentation  ──►  Domain  ◄──  Data
 └───────────────────────────────────────►┘
            Shared (geometry helpers) is used by Presentation and Data
```

| Layer | Contents | May import |
|---|---|---|
| `PeekGlassDomain` | Entities (`MirrorState`, `Preferences`, `RGBA`, `FrameStyle`, `MirrorDevice`), the device catalog and geometry (`DeviceCatalog`, `DeviceLayout`), use-case services (`ConnectionMonitor`, `RecordingRegistry`, `CaptureFileNaming`) and the ports below | Foundation (plus CoreGraphics for `CGRect`/`CGSize`) |
| `PeekGlassData` | Adapters that implement the ports with system frameworks: capture, discovery, permission, recording, screenshots, the Core Image `FrameRenderer`, persistence, Finder, sound, folders | System frameworks, Domain, Shared |
| `PeekGlassPresentation` | View models (`MirrorViewModel`, `DevicesViewModel`, `AppSettings`), SwiftUI views (one per file), menu commands and window management | SwiftUI/AppKit, Domain, Shared |
| `PeekGlassShared` | Turning pure `DeviceGeometry` into paths and colors (continuous corners) | CoreGraphics, SwiftUI `Path`, Domain |
| `PeekGlass` (App) | Entry point, app delegate and the composition root | Everything |

**Composition root.** `AppComposition` (owned by `AppDelegate`) is the only place that picks
concrete implementations and wires the object graph. Each mirror window asks it for a new
`MirrorViewModel`. Conformances that would make an inner layer know an outer one, such as
`AVDeviceCapture: CapturePreviewSource`, are declared there too.

**Ports.** The domain defines what it needs; Data supplies it:

| Port | Adapter | System API |
|---|---|---|
| `DeviceDiscovery` | `AVDeviceDiscovery` | AVFoundation, CoreMediaIO |
| `CaptureAuthorizing` | `AVCaptureAuthorization` | Camera and microphone permission |
| `DeviceCapturing` | `AVDeviceCapture` | `AVCaptureSession` |
| `Screenshotting` | `FrameScreenshotter` | Core Image, PNG, `NSPasteboard` |
| `ScreenRecording` | `FrameScreenRecorder` | `AVAssetWriter` (HEVC / HEVC-alpha + AAC) |
| `FileRevealing` | `FinderRevealer` | Finder |
| `CaptureFeedback` | `SystemSoundFeedback` | System sound |
| `CaptureDestinations` | `StandardCaptureDestinations` | Pictures and Movies |
| `PreferencesStore` | `UserDefaultsPreferencesStore` | User defaults |

Presentation adds one port of its own, `CapturePreviewSource`, for the live preview layer.

**Domain and data models are separate.** `Preferences` is a plain value with no storage concerns;
`PreferencesRecord` is the `Codable` shape written to user defaults and maps to and from it, so
the stored format can change without touching the domain (and old keys keep loading). Domain
geometry is pure numbers (`DeviceGeometry`, `RoundedRect`); paths and `CGColor`s are built in
`Shared`, and SwiftUI colors and titles in `Presentation/Support`.

**Public surface.** Data exposes only its adapters, their initializers and the port methods they
implement; helpers such as `FrameHub`, `RecordingJob` and `FrameRenderer` stay internal.
Presentation exposes only what the app entry point needs: the view models, `MirrorWindow`
and `AppCommands`.

**Tests.** Test the PeekGlass scheme in Xcode, or run `swift test` in `PeekGlassKit/`. Both run the `PeekGlassTests` target: the device catalog, `ConnectionMonitor`
and the stored preferences format.

**Adding a device** is one line in `DeviceCatalog`. New generations reuse a `DeviceFrame` family, a
new kind of camera cutout is one case in `Cutout`, and a device with several displays (iPhone Duo)
lists them all.

## Limits

- **No wireless (AirPlay) mirroring.** That needs an AirPlay receiver with the FairPlay handshake
  (as reverse-engineered by UxPlay), which is out of scope here.
- **No automatic bezel color.** The capture API doesn't expose the device's color; pick it once in Settings.
- **Landscape side.** iOS doesn't report which way the device is turned, so the cutout defaults to the
  left; flip it in Settings › Appearance if needed.
- **Recordings keep their starting orientation.** If the device rotates mid-recording the frame is
  fitted into the original canvas.
- **Sleep detection threshold.** If a device stops sending frames on a fully static screen, the
  "display off" overlay may show early; tune it in `ConnectionMonitor`.
- Unknown models fall back to a generic frame; add them to `DeviceCatalog`.

## License

PeekGlass is available under the MIT license. See [LICENSE](LICENSE). The PeekGlass name and app icon
are not covered by it; see [NOTICE](NOTICE.md).

The name "PeekGlass" and the app icon identify the published app; please use your own name and
icon if you ship a fork on the App Store.
