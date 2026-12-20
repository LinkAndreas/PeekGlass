<p align="center">
  <img src="Docs/Images/icon.png" width="128" height="128" alt="PeekGlass app icon">
</p>

<h1 align="center">PeekGlass</h1>

<p align="center">
  <strong>Your iPhone or iPad, on your Mac.</strong><br>
  Mirror it over USB inside a realistic device frame, and take presentation-ready screenshots and recordings.
</p>

<p align="center">
  <a href="https://github.com/LinkAndreas/PeekGlass/actions/workflows/deploy.yml"><img src="https://github.com/LinkAndreas/PeekGlass/actions/workflows/deploy.yml/badge.svg" alt="Deploy to App Store Connect"></a>
  <img src="https://img.shields.io/badge/macOS-27%2B-black?logo=apple" alt="macOS 27+">
  <img src="https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white" alt="Swift and SwiftUI">
  <img src="https://img.shields.io/badge/design-Liquid%20Glass-0A84FF" alt="Liquid Glass">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License"></a>
</p>

<p align="center">
  <img src="Docs/Images/demo.png" width="300" alt="A screenshot taken with PeekGlass: an iPhone 17 Pro in its frame, showing a lock screen">
</p>

---

## Contents

- [Features](#features)
- [Getting started](#getting-started)
- [Using PeekGlass](#using-peekglass)
- [Privacy](#privacy)
- [Architecture](#architecture)
- [Development](#development)
- [Limits](#limits)
- [License](#license)

## Features

- **Plug in and see it.** Connect an iPhone or iPad with a cable, unlock it, and its screen and
  sound appear on your Mac. No app on the device, no Wi-Fi, no account.
- **The window is the device.** A realistic frame with the right Dynamic Island, notch or home
  button, corner radius and proportions, from iPhone SE to iPhone 18 Pro, iPads and iPhone Duo.
  Eight finishes like the real devices', a custom color, or no frame at all.
- **Real-world size.** Show the device at 50%, 75%, pixel for pixel, or at its physical size on
  your display.
- **Captures worth sharing.** Screenshots (PNG) and recordings (HEVC, with alpha when framed)
  exactly as the window shows them, or on one of 16 solid colors, 16 gradients, a custom color or
  your own picture, with padding, shadow and aspect ratio.
- **iPhone Duo aware.** Fold it and the mirror shows the outer display; unfold it and the window
  grows to the inner one, at the same real-world scale.
- **Several devices at once.** Each device gets its own window; the Window menu brings back one
  you closed.
- **A native Mac app.** SwiftUI and Liquid Glass, controls that appear only while the pointer is
  over the device, full screen with a background of your choice, keep-on-top, and a menu bar
  trimmed to what a mirroring app needs.
- **In eleven languages.** English, German, French, Spanish, Italian, Portuguese (Brazil), Dutch,
  Japanese, Korean, Simplified Chinese and Russian, following each language’s Mac conventions.
- **Demo mode.** A pretend device for screenshots and recordings, with no iPhone needed.
- **Private by design.** Everything stays on your Mac, inside the App Sandbox. See [Privacy](#privacy).

## Getting started

### Requirements

- A Mac with **macOS 27** or later
- **Xcode 27** to build from source
- An iPhone or iPad and a USB cable that carries data (some only charge)

### Build and run

```sh
git clone https://github.com/LinkAndreas/PeekGlass.git
cd PeekGlass
open PeekGlass.xcodeproj   # then press ⌘R
```

Or build a Release app into `build/PeekGlass.app` and launch it:

```sh
./build.sh
```

### First launch

1. **Allow access.** macOS delivers the device's screen and sound like a camera and a microphone,
   so PeekGlass asks for both once. Your Mac's own camera stays off.
2. **Connect your device**, unlock it and tap **Trust** if it asks.
3. The window becomes the mirror of the first device that connects.

### Building under your own Apple account

The project signs automatically with its development team, so the camera permission survives
rebuilds. To build a fork, set your own team in the PeekGlass target's **Signing & Capabilities**
and change the `BUNDLE_ID_PREFIX` build setting (the bundle identifier is
`$(BUNDLE_ID_PREFIX).peekglass`).

## Using PeekGlass

The window is the device and nothing else. Controls appear when the pointer moves over it and fade
once it rests. Drag the device to move it, drag a corner to resize it, or double-click it for full
screen.

### Keyboard shortcuts

| Action | Shortcut |
|---|---|
| Save screenshot | ⌘S |
| Copy screenshot | ⇧⌘C |
| Start or stop recording | ⌘R |
| Play the device's sound | ⇧⌘M |
| Size: 50% · 75% · pixel for pixel · real-world | ⌘1 · ⌘2 · ⌘3 · ⌘4 |
| Keep on top | ⌥⌘T |
| Full screen | ⌃⌘F |
| Minimize · Close | ⌘M · ⌘W |
| Settings | ⌘, |

Right-clicking the device offers all of these, plus the frame and size.

### Menus

- **Edit**: Copy Screenshot.
- **Device**: Save Screenshot, Start Recording, Play Sound.
- **View**: Frame, the size presets, Enter Full Screen.
- **Window**: Close, Minimize, Keep on Top, and connected devices that have no window open.

There are no documents, so there's no File menu; Help keeps macOS's menu search.

### Settings

PeekGlass › Settings… has one topic per tab. Changes apply immediately, and it reopens on the last
tab used.

| Tab | What you decide |
|---|---|
| **General** | Open a device's window when it connects and bring PeekGlass to the front; keep new windows on top; quit when the last window closes; play the device's sound |
| **Appearance** | The frame (none, eight finishes or a custom color), which side the camera is on in landscape, and the full-screen background, with one live preview that follows the pointer over the swatches |
| **Captures** | Frame (same as the window, or none) and background for screenshots and recordings, with padding, shadow and aspect ratio, and a live preview |
| **Saving** | Where screenshots and recordings go, copying saved screenshots to the clipboard, and the shutter sound |

Screenshots are saved to **Pictures** and copied to the clipboard; recordings go to **Movies**.
Settings › Saving can send either to any other folder, the Desktop included, and reset it.

### Demo mode

Demo mode shows a pretend device so you can take screenshots and recordings without an iPhone,
for example for the App Store or a presentation (the website's screenshots are captured this way).
Everything works as with a real device: the frame, the size presets, full screen, and styled
captures.

In Xcode, run the **PeekGlass Demo** scheme. From the command line:

```sh
open build/PeekGlass.app --args -PeekGlassDemo "iPhone 17 Pro"
```

| Argument | Effect |
|---|---|
| `-PeekGlassDemo <model>` | Turns demo mode on. `<model>` is a name from `DeviceCatalog`, e.g. `"iPad Pro 13″ (M4, M5)"` or `"iPhone Duo"`; `YES` picks iPhone 17 Pro. The screen is generated at that model’s exact resolution; see `-PeekGlassDemoScene`. |
| `-PeekGlassDemoScene lock\|home\|video` | Picks the generated screen: the lock screen (the default), the Home Screen, or a video playing in landscape, which shows the Dynamic Island at the side. None has words that need translating, so screenshots match in every language apart from the localized date. |
| `-PeekGlassDemoScreen <path>` | Shows your own screenshot instead. Its pixel size picks the frame, so a screenshot taken on the device gets its own model's frame. Because of the App Sandbox, it must be in Pictures or Movies. |
| `-PeekGlassDemoPreferences <json>` | Starts from these preferences instead of the defaults, in the stored format, e.g. `'"{\"frame\":\"titanium\"}"'` (the JSON as a quoted string, since launch arguments are read as property lists). A demo never saves preferences, so it can't change the real app's. |
| `-PeekGlassDemoAppearance light\|dark` | Fixes the appearance, whatever the system uses. |
| `-PeekGlassDemoSettings YES` | Opens Settings at launch, on the tab given with `-settings.tab general\|appearance\|captures\|saving`. |

## Privacy

PeekGlass collects nothing and sends nothing.

- It makes **no network connections**: no analytics, no crash reporting, no accounts, no update
  checks.
- It runs in the **App Sandbox**. Its entitlements allow only the camera and microphone (which is
  how macOS delivers the device's screen and sound), Pictures and Movies, and folders or pictures
  you choose yourself. Those choices are kept across launches as security-scoped bookmarks.
- Screenshots and recordings are written only where you tell it to, and your preferences stay in
  the app's own container.

## Architecture

PeekGlass follows clean architecture. The app target in `PeekGlass.xcodeproj` (sources in
`PeekGlass/`) is the composition root. Each layer is its own target in the local `PeekGlassKit`
Swift package, so the compiler enforces the dependency rule: a layer can only see the targets it
depends on, and only what they declare `public`.

```
App  ──►  Presentation  ──►  Domain  ◄──  Data
 └───────────────────────────────────────►┘
            Shared (geometry helpers) is used by Presentation and Data
```

| Layer | Contents | May import |
|---|---|---|
| `PeekGlassDomain` | Entities (`MirrorState`, `Preferences`, `RGBA`, `FrameStyle`, `MirrorDevice`), the device catalog and geometry (`DeviceCatalog`, `DeviceLayout`), use-case services (`ConnectionMonitor`, `RecordingRegistry`, `CaptureFileNaming`) and the ports below | Foundation (plus CoreGraphics for `CGRect`/`CGSize`) |
| `PeekGlassData` | Adapters that implement the ports with system frameworks: capture, discovery, permission, recording, screenshots, the Core Image `FrameRenderer`, persistence, Finder, sound, folders, and demo mode's pretend device | System frameworks, Domain, Shared |
| `PeekGlassPresentation` | View models (`MirrorViewModel`, `DevicesViewModel`, `AppSettings`), SwiftUI views (one per file), menu commands and window management | SwiftUI/AppKit, Domain, Shared |
| `PeekGlassShared` | Turning pure `DeviceGeometry` into paths and colors (continuous corners), and the user's real home folders | CoreGraphics, SwiftUI `Path`, Domain |
| `PeekGlass` (App) | Entry point, app delegate and the composition root | Everything |

**Composition root.** `AppComposition` (owned by `AppDelegate`) is the only place that picks
concrete implementations and wires the object graph. In demo mode it swaps in
`DemoDeviceDiscovery`, `DemoCaptureAuthorization` and `DemoDeviceCapture`, which feed the same
screenshot and recording pipeline as a real device. Each mirror window asks it for a new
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
| `PreferencesStore` | `UserDefaultsPreferencesStore` | User defaults, security-scoped bookmarks |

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

**Adding a device** is one line in `DeviceCatalog`. New generations reuse a `DeviceFrame` family, a
new kind of camera cutout is one case in `Cutout`, and a device with several displays (iPhone Duo)
lists them all. Unknown models fall back to a generic frame.

### Project structure

| Path | Contents |
|---|---|
| `PeekGlass/` | The app target: entry point, composition root, app icon and entitlements |
| `PeekGlassKit/Sources/` | One folder per layer: Domain, Data, Presentation, Shared |
| `PeekGlassKit/Tests/` | `PeekGlassTests` |
| `Config/` | Export options for App Store and Developer ID builds |
| `Docs/Images/` | Images for this README |
| `.github/workflows/` | The App Store Connect deploy and the direct-download release |
| `build.sh` | Command-line Release build into `build/` |

## Development

### Tests

`PeekGlassTests` covers the device catalog, `ConnectionMonitor`, capture file naming, capture
styles and their rendering, recording rotation, and the stored preferences format. No device is
needed.

```sh
xcodebuild test -project PeekGlass.xcodeproj -scheme PeekGlass -destination 'platform=macOS'
```

Or press ⌘U in Xcode, or run `swift test` in `PeekGlassKit/`.

### Branches

The repository follows [git-flow](https://nvie.com/posts/a-successful-git-branching-model/):

- `main` holds released versions, each tagged (`1.0.1`, …). Every merge into it deploys.
- `develop` is where the next release comes together.
- Work happens on `feature/…` and `bugfix/…` branches off `develop`, merged back with `--no-ff`.
- `release/…` branches prepare a version; `hotfix/…` branches fix `main` directly.

Pull requests go into `develop`.

### The project file

`PeekGlass.xcodeproj/project.pbxproj` is stored as JSON. Xcode reads it as is, but writes it back
in its own format when you change a setting there; convert it again with:

```sh
plutil -convert json -r PeekGlass.xcodeproj/project.pbxproj
```

### Localization

Every text has a key such as `status.locked.title`. Code reads texts through the typed `L10n`
namespace ([`L10n.swift`](PeekGlassKit/Sources/PeekGlassPresentation/Support/L10n.swift)), whose
English default values are the source texts. The translations live in the app target’s String
Catalogs: [`Localizable.xcstrings`](PeekGlass/Localizable.xcstrings) and, for the privacy prompts,
[`InfoPlist.xcstrings`](PeekGlass/InfoPlist.xcstrings). Swift packages don’t take part in Xcode’s
string extraction, so keys are added to the catalog by hand (marked *manual*). To add a text:
add an accessor to `L10n` and its key, with a translator comment, to the catalog. To try a
language, launch with `-AppleLanguages "(de)"`.

### Deploying to App Store Connect

The [Deploy to App Store Connect](.github/workflows/deploy.yml) workflow runs on every merge into
`main` and can also be started manually from the Actions tab. On a self-hosted Mac runner with
Xcode 27 (labels `self-hosted`, `xcode-27`), it runs the tests, archives the app with the run
number as build number, and uploads the signed `.pkg` to App Store Connect for TestFlight. It
needs these repository settings:

| Kind | Name | Value |
|---|---|---|
| Variable | `TEAM_ID` | Apple Developer team ID |
| Variable | `BUNDLE_ID_PREFIX` | Bundle identifier prefix, e.g. `com.example` |
| Secret | `API_KEY_ID`, `API_KEY_ISSUER_ID` | App Store Connect API key ID and issuer ID |
| Secret | `API_KEY_BASE64` | The API key's `.p8` file, base64-encoded |
| Secret | `MAC_SIGNING_CERTIFICATE_BASE64`, `MAC_SIGNING_CERTIFICATE_PASSWORD` | Apple Distribution certificate as `.p12`, and its password |
| Secret | `MAC_INSTALLER_CERTIFICATE_BASE64`, `MAC_INSTALLER_CERTIFICATE_PASSWORD` | Mac Installer Distribution certificate as `.p12`, and its password |
| Secret | `KEYCHAIN_PASSWORD` | Any password for the temporary CI keychain |
| Secret | `PROVISIONING_PROFILE_BASE64`, `PROVISIONING_PROFILE_NAME` | Mac App Store profile for `<prefix>.peekglass` |

Encode a file and store it as a secret in one step, for example:

```sh
base64 -i Certificate.p12 | gh secret set MAC_SIGNING_CERTIFICATE_BASE64
```

### Direct download (outside the Mac App Store)

The [Release direct download](.github/workflows/release-direct.yml) workflow runs on the same
merges into `main`. It archives the app signed with a Developer ID certificate, has Apple notarize
it, packs it into `PeekGlass.dmg`, notarizes and staples that too, and attaches it to the GitHub
release of the app's version (the gitflow tag, e.g. `1.0.0`). The website links to
`releases/latest/download/PeekGlass.dmg`, so the latest release must not be a pre-release. Until
the certificate is stored, the workflow skips itself. It reuses the API key, `TEAM_ID`,
`BUNDLE_ID_PREFIX` and `KEYCHAIN_PASSWORD` from above, plus:

| Kind | Name | Value |
|---|---|---|
| Secret | `DEVELOPER_ID_CERTIFICATE_BASE64`, `DEVELOPER_ID_CERTIFICATE_PASSWORD` | Developer ID Application certificate as `.p12`, and its password |

Copies installed this way don't update themselves; the Mac App Store version does.

## Limits

- **No wireless (AirPlay) mirroring.** That needs an AirPlay receiver with the FairPlay handshake,
  which is out of scope here.
- **No automatic bezel color.** The capture API doesn't expose the device's color; pick it once in
  Settings.
- **Landscape side.** iOS doesn't report which way the device is turned, so the camera cutout
  defaults to the left; flip it in Settings › Appearance if needed.
- **Recordings keep their starting orientation.** If the device rotates mid-recording, the frame is
  fitted into the original canvas.
- **Sleep detection threshold.** If a device stops sending frames on a fully static screen, the
  "display off" overlay may show early; tune it in `ConnectionMonitor`.

## License

PeekGlass is available under the MIT license. See [LICENSE](LICENSE). The PeekGlass name and app
icon are not covered by it; see [NOTICE](NOTICE.md). If you ship a fork on the App Store, please
use your own name and icon.

Apple, iPhone, iPad, Mac and App Store are trademarks of Apple Inc.
