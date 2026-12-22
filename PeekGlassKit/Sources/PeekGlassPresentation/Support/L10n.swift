// Keys and English source texts; the translations live in PeekGlass/Localizable.xcstrings.
import Foundation

/// Every user-facing text of the app, by key. The texts live in the app’s String Catalog
/// (Localizable.xcstrings in the main bundle); English is the source language.
enum L10n {
    enum Menu {
        static var device: String {
            String(localized: "menu.device", defaultValue: "Device", comment: "Menu bar menu with the device commands")
        }
        static var minimize: String {
            String(localized: "menu.minimize", defaultValue: "Minimize", comment: "Menu item and button that minimizes the window")
        }
        static func openDevice(_ device: String) -> String {
            String(localized: "menu.openDevice", defaultValue: "Open \(device)", comment: "Menu item that opens a window for a device. {device} is the device’s name, e.g. “Alex’s iPhone”")
        }
        static var size: String {
            String(localized: "menu.size", defaultValue: "Size", comment: "Submenu with window sizes")
        }
        static var frame: String {
            String(localized: "menu.frame", defaultValue: "Frame", comment: "Submenu and setting: the device frame drawn around the screen")
        }
        static var keepOnTop: String {
            String(localized: "menu.keepOnTop", defaultValue: "Keep on Top", comment: "Toggle that keeps the window above all other windows")
        }
        static var playSound: String {
            String(localized: "menu.playSound", defaultValue: "Play Sound", comment: "Toggle that plays the device’s audio on the Mac")
        }
        static var saveScreenshot: String {
            String(localized: "menu.saveScreenshot", defaultValue: "Save Screenshot", comment: "Saves a screenshot of the device to a file")
        }
        static var copyScreenshot: String {
            String(localized: "menu.copyScreenshot", defaultValue: "Copy Screenshot", comment: "Copies a screenshot of the device to the clipboard")
        }
        static var startRecording: String {
            String(localized: "menu.startRecording", defaultValue: "Start Recording", comment: "Starts a screen recording of the device")
        }
        static var stopRecording: String {
            String(localized: "menu.stopRecording", defaultValue: "Stop Recording", comment: "Stops the screen recording")
        }
        static var enterFullScreen: String {
            String(localized: "menu.enterFullScreen", defaultValue: "Enter Full Screen", comment: "Switches the window to full screen")
        }
        static var exitFullScreen: String {
            String(localized: "menu.exitFullScreen", defaultValue: "Exit Full Screen", comment: "Leaves full screen")
        }
    }
    enum Controls {
        static var record: String {
            String(localized: "controls.record", defaultValue: "Record", comment: "Tooltip of the record button")
        }
        static var rightClickToCopy: String {
            String(localized: "controls.rightClickToCopy", defaultValue: "Right-click to copy", comment: "Tooltip hint on the screenshot button")
        }
        static var unavailableUntilLive: String {
            String(localized: "controls.unavailableUntilLive", defaultValue: "Available once the screen is showing", comment: "Tooltip of the capture buttons while there is no picture yet")
        }
        static var mute: String {
            String(localized: "controls.mute", defaultValue: "Mute", comment: "Button that silences the device’s audio")
        }
        static var unmute: String {
            String(localized: "controls.unmute", defaultValue: "Unmute", comment: "Button that turns the device’s audio back on")
        }
        static var stopKeepingOnTop: String {
            String(localized: "controls.stopKeepingOnTop", defaultValue: "Stop Keeping on Top", comment: "Accessibility label of the pin button while the window is kept on top")
        }
        static var close: String {
            String(localized: "controls.close", defaultValue: "Close", comment: "Button that closes the window")
        }
        static var fullScreen: String {
            String(localized: "controls.fullScreen", defaultValue: "Full Screen", comment: "Tooltip of the full-screen button")
        }
        static var minimizeUnavailable: String {
            String(localized: "controls.minimizeUnavailable", defaultValue: "Exit full screen to minimize", comment: "Tooltip of the minimize button in full screen")
        }
    }
    enum Status {
        static func connectingTitle(_ device: String) -> String {
            String(localized: "status.connecting.title", defaultValue: "Unlock \(device)", comment: "Shown while connecting. {device} is the device’s name")
        }
        static var connectingTitleGeneric: String {
            String(localized: "status.connecting.titleGeneric", defaultValue: "Unlock Your Device", comment: "Shown while connecting when the device’s name is unknown")
        }
        static var connectingDetail: String {
            String(localized: "status.connecting.detail", defaultValue: "If asked, tap Trust on the device.", comment: "“Trust” is the button iOS shows when a computer connects")
        }
        static var lockedTitle: String {
            String(localized: "status.locked.title", defaultValue: "Screen Locked", comment: "Shown while the device is locked")
        }
        static func lockedDetail(_ device: String) -> String {
            String(localized: "status.locked.detail", defaultValue: "Unlock \(device) to see its screen.", comment: "{device} is the device’s name")
        }
        static var lockedDetailGeneric: String {
            String(localized: "status.locked.detailGeneric", defaultValue: "Unlock your device to see its screen.", comment: "Shown while the device is locked and its name is unknown")
        }
        static var disconnectedTitle: String {
            String(localized: "status.disconnected.title", defaultValue: "Disconnected", comment: "Shown when the cable was unplugged")
        }
        static var disconnectedDetail: String {
            String(localized: "status.disconnected.detail", defaultValue: "Connect it with a cable to continue.", comment: "Shown when the cable was unplugged")
        }
        static var failedTitle: String {
            String(localized: "status.failed.title", defaultValue: "Couldn’t Start Mirroring", comment: "Shown when the device’s screen could not be shown")
        }
        static var tryAgain: String {
            String(localized: "status.tryAgain", defaultValue: "Try Again", comment: "Button that retries connecting")
        }
    }
    enum Notice {
        static func savedTo(_ folder: String) -> String {
            String(localized: "notice.savedTo", defaultValue: "Saved to \(folder)", comment: "After a screenshot. {folder} is a folder name, e.g. “Pictures”")
        }
        static func savedToAndCopied(_ folder: String) -> String {
            String(localized: "notice.savedToAndCopied", defaultValue: "Saved to \(folder) and copied", comment: "After a screenshot that was also copied. {folder} is a folder name")
        }
        static var copied: String {
            String(localized: "notice.copied", defaultValue: "Copied", comment: "After a screenshot was copied to the clipboard")
        }
        static func recordingSavedTo(_ folder: String) -> String {
            String(localized: "notice.recordingSavedTo", defaultValue: "Recording saved to \(folder)", comment: "After a recording. {folder} is a folder name, e.g. “Movies”")
        }
        static var showInFinder: String {
            String(localized: "notice.showInFinder", defaultValue: "Show in Finder", comment: "Reveals a file in the Finder")
        }
        static func recordingDuration(_ duration: String) -> String {
            String(localized: "notice.recordingDuration", defaultValue: "Recording, \(duration)", comment: "Accessibility label of the recording timer. {duration} is e.g. “1 minute, 5 seconds”")
        }
    }
    enum Errors {
        static var saveScreenshotTitle: String {
            String(localized: "error.saveScreenshot.title", defaultValue: "Couldn’t Save Screenshot", comment: "Alert title")
        }
        static var startRecordingTitle: String {
            String(localized: "error.startRecording.title", defaultValue: "Couldn’t Start Recording", comment: "Alert title")
        }
        static var saveRecordingTitle: String {
            String(localized: "error.saveRecording.title", defaultValue: "Couldn’t Save Recording", comment: "Alert title")
        }
        static var saveRecordingMessage: String {
            String(localized: "error.saveRecording.message", defaultValue: "No video was recorded. Make sure the device is unlocked and that you can save to the chosen folder.", comment: "Alert message when a recording produced no video")
        }
    }
    enum Setup {
        static var accessMessage: String {
            String(localized: "setup.access.message", defaultValue: "macOS delivers your device’s screen like a camera. Your Mac’s own camera stays off.", comment: "Explains why camera access is needed")
        }
        static var accessWaiting: String {
            String(localized: "setup.access.waiting", defaultValue: "Waiting for Your Answer…", comment: "Button label while macOS asks for access")
        }
        static var accessContinue: String {
            String(localized: "setup.access.continue", defaultValue: "Continue", comment: "Button that asks for access")
        }
        static var restrictedTitle: String {
            String(localized: "setup.restricted.title", defaultValue: "Access Is Restricted", comment: "Shown when the Mac is managed and camera access is blocked")
        }
        static var restrictedMessage: String {
            String(localized: "setup.restricted.message", defaultValue: "This Mac’s settings don’t let apps use the camera. Ask the person who manages it.", comment: "Shown when the Mac is managed and camera access is blocked")
        }
        static var allowTitle: String {
            String(localized: "setup.allow.title", defaultValue: "Allow Access", comment: "Shown when access was denied")
        }
        static var allowDenied: String {
            String(localized: "setup.allow.denied", defaultValue: "Turn on PeekGlass under Camera in Privacy & Security.", comment: "“Privacy & Security” is the pane in System Settings")
        }
        static var allowNotAsked: String {
            String(localized: "setup.allow.notAsked", defaultValue: "macOS didn’t ask for access. Turn on PeekGlass under Camera in Privacy & Security.", comment: "Shown when macOS showed no access prompt")
        }
        static var connectTitle: String {
            String(localized: "setup.connect.title", defaultValue: "Connect Your iPhone or iPad", comment: "Shown when no device is connected")
        }
        static var connectHint: String {
            String(localized: "setup.connect.hint", defaultValue: "Still nothing? Try another cable. Some only charge.", comment: "Hint below the connect instructions")
        }
    }
    enum Onboarding {
        static var connectMessage: String {
            String(localized: "onboarding.connect.message", defaultValue: "It opens in its own window as soon as it’s connected.", comment: "Connect page of the welcome window, under “Connect Your iPhone or iPad”")
        }
        static var plugTitle: String {
            String(localized: "onboarding.connect.plug.title", defaultValue: "Plug It In", comment: "First step on the connect page")
        }
        static var plugDetail: String {
            String(localized: "onboarding.connect.plug.detail", defaultValue: "Connect it to your Mac with a USB or Lightning cable.", comment: "First step on the connect page")
        }
        static var unlockTitle: String {
            String(localized: "onboarding.connect.unlock.title", defaultValue: "Unlock It", comment: "Second step on the connect page")
        }
        static var unlockDetail: String {
            String(localized: "onboarding.connect.unlock.detail", defaultValue: "Wake your device and enter its passcode.", comment: "Second step on the connect page")
        }
        static var trustTitle: String {
            String(localized: "onboarding.connect.trust.title", defaultValue: "Tap Trust", comment: "Third step on the connect page. “Trust” is the button iOS shows when a computer connects")
        }
        static var trustDetail: String {
            String(localized: "onboarding.connect.trust.detail", defaultValue: "If asked, trust this Mac on your device.", comment: "Third step on the connect page")
        }
        static var welcomeTitle: String {
            String(localized: "onboarding.welcome.title", defaultValue: "Welcome to PeekGlass", comment: "Welcome window title and first page title")
        }
        static var welcomeMessage: String {
            String(localized: "onboarding.welcome.message", defaultValue: "See and hear your iPhone or iPad on your Mac, in a window shaped just like it.", comment: "First page of the welcome window")
        }
        static var cableTitle: String {
            String(localized: "onboarding.feature.cable.title", defaultValue: "Just a Cable", comment: "Feature on the welcome page")
        }
        static var cableDetail: String {
            String(localized: "onboarding.feature.cable.detail", defaultValue: "No app on your device, no Wi‑Fi, no account.", comment: "Feature on the welcome page")
        }
        static var captureTitle: String {
            String(localized: "onboarding.feature.capture.title", defaultValue: "Screenshots and Recordings", comment: "Feature on the welcome page")
        }
        static var captureDetail: String {
            String(localized: "onboarding.feature.capture.detail", defaultValue: "Framed like the real device, ready to share.", comment: "Feature on the welcome page")
        }
        static var privateTitle: String {
            String(localized: "onboarding.feature.private.title", defaultValue: "Private by Design", comment: "Feature on the welcome page")
        }
        static var privateDetail: String {
            String(localized: "onboarding.feature.private.detail", defaultValue: "Everything stays on your Mac.", comment: "Feature on the welcome page")
        }
        static var accessPrivacy: String {
            String(localized: "onboarding.access.privacy", defaultValue: "Nothing is sent anywhere. PeekGlass doesn’t use the internet.", comment: "Reassurance under the access explanation")
        }
        static var accessReturns: String {
            String(localized: "onboarding.access.returns", defaultValue: "PeekGlass continues on its own once access is on.", comment: "Shown when access must be turned on in System Settings")
        }
        static var searching: String {
            String(localized: "onboarding.searching", defaultValue: "Looking for devices…", comment: "Shown while waiting for a device to be plugged in")
        }
        static func page(_ page: Int, of count: Int) -> String {
            String(localized: "onboarding.page", defaultValue: "Step \(page) of \(count)", comment: "Accessibility label of the welcome window's page dots")
        }
    }
    enum Common {
        static var openSystemSettings: String {
            String(localized: "common.openSystemSettings", defaultValue: "Open System Settings", comment: "Button that opens System Settings")
        }
        static var choose: String {
            String(localized: "common.choose", defaultValue: "Choose", comment: "Confirm button of the open panel")
        }
    }
    enum Settings {
        static var tabGeneral: String {
            String(localized: "settings.tab.general", defaultValue: "General", comment: "Settings tab")
        }
        static var tabCaptures: String {
            String(localized: "settings.tab.captures", defaultValue: "Captures", comment: "Settings tab: how screenshots and recordings look")
        }
        static var tabSaving: String {
            String(localized: "settings.tab.saving", defaultValue: "Saving", comment: "Settings tab: where captures are saved")
        }
        static var preview: String {
            String(localized: "settings.preview", defaultValue: "Preview", comment: "Accessibility label of the live preview in Settings")
        }
        static var whenConnects: String {
            String(localized: "settings.general.whenConnects", defaultValue: "When a Device Connects", comment: "Section title")
        }
        static var openAutomatically: String {
            String(localized: "settings.general.openAutomatically", defaultValue: "Open a window automatically", comment: "Toggle")
        }
        static var openAutomaticallyFooter: String {
            String(localized: "settings.general.openAutomaticallyFooter", defaultValue: "Otherwise, open it from the Window menu.", comment: "Explains the toggle above")
        }
        static var bringToFront: String {
            String(localized: "settings.general.bringToFront", defaultValue: "Bring PeekGlass to the front", comment: "Toggle")
        }
        static var bringToFrontFooter: String {
            String(localized: "settings.general.bringToFrontFooter", defaultValue: "Switch to PeekGlass when the window opens.", comment: "Explains the toggle above")
        }
        static var windows: String {
            String(localized: "settings.general.windows", defaultValue: "Windows", comment: "Section title")
        }
        static var keepOnTop: String {
            String(localized: "settings.general.keepOnTop", defaultValue: "Keep new windows on top", comment: "Toggle")
        }
        static var keepOnTopFooter: String {
            String(localized: "settings.general.keepOnTopFooter", defaultValue: "They float above other apps. Change any window in the Window menu.", comment: "Explains the toggle above")
        }
        static var quitWhenClosed: String {
            String(localized: "settings.general.quitWhenClosed", defaultValue: "Quit when the last window closes", comment: "Toggle")
        }
        static var quitWhenClosedFooter: String {
            String(localized: "settings.general.quitWhenClosedFooter", defaultValue: "Otherwise, PeekGlass stays open, ready for the next device.", comment: "Explains the toggle above")
        }
        static var sound: String {
            String(localized: "settings.general.sound", defaultValue: "Sound", comment: "Section title")
        }
        static var playSound: String {
            String(localized: "settings.general.playSound", defaultValue: "Play sound from the device", comment: "Toggle")
        }
        static var soundFooter: String {
            String(localized: "settings.general.soundFooter", defaultValue: "Hear music, videos and alerts on this Mac.", comment: "Explains the toggle above")
        }
        static var soundDenied: String {
            String(localized: "settings.general.soundDenied", defaultValue: "Turn on PeekGlass under Microphone in Privacy & Security to hear the device.", comment: "Shown when microphone access was denied")
        }
        static var soundRestricted: String {
            String(localized: "settings.general.soundRestricted", defaultValue: "This Mac’s settings don’t let apps use the microphone, so the device stays silent.", comment: "Shown when the Mac is managed and microphone access is blocked")
        }
        static var microphoneOff: String {
            String(localized: "settings.general.microphoneOff", defaultValue: "Microphone access is off", comment: "Shown next to the Open System Settings button")
        }
        static var finish: String {
            String(localized: "settings.appearance.finish", defaultValue: "Finish", comment: "Label of the device frame color choices, like the finishes of an iPhone")
        }
        static var left: String {
            String(localized: "settings.appearance.left", defaultValue: "Left", comment: "Camera side choice")
        }
        static var right: String {
            String(localized: "settings.appearance.right", defaultValue: "Right", comment: "Camera side choice")
        }
        static var cameraSide: String {
            String(localized: "settings.appearance.cameraSide", defaultValue: "Dynamic Island in landscape", comment: "Picker: which side the Dynamic Island (or notch) is on in landscape")
        }
        static var cameraSideFooter: String {
            String(localized: "settings.appearance.cameraSideFooter", defaultValue: "The mirrored picture doesn’t say which way the device is turned. If the Dynamic Island or notch appears on the wrong side, choose the other side.", comment: "Explains the picker above: why PeekGlass can’t tell the side itself")
        }
        static var fullScreen: String {
            String(localized: "settings.appearance.fullScreen", defaultValue: "Full Screen", comment: "Section title")
        }
        static func devicePreviewCaption(frame: String, background: String) -> String {
            String(localized: "settings.device.previewCaption", defaultValue: "Frame: \(frame) · Background: \(background)",
                   comment: "Under the Device tab's preview. {frame} is a finish, e.g. “Titanium”; {background} the full-screen background, e.g. “Black”")
        }
        static var background: String {
            String(localized: "settings.background", defaultValue: "Background", comment: "Setting: what is drawn around the device")
        }
        static var fullScreenBackgroundFooter: String {
            String(localized: "settings.appearance.fullScreenBackgroundFooter", defaultValue: "Shown around the device in full screen.", comment: "Explains the background setting")
        }
        static var captureBackgroundFooter: String {
            String(localized: "settings.captures.backgroundFooter", defaultValue: "Makes captures ready to share.", comment: "Explains the background setting for screenshots and recordings")
        }
        static var layout: String {
            String(localized: "settings.captures.layout", defaultValue: "Layout", comment: "Section title")
        }
        static var padding: String {
            String(localized: "settings.captures.padding", defaultValue: "Padding", comment: "Slider: space around the device in captures")
        }
        static var dropShadow: String {
            String(localized: "settings.captures.dropShadow", defaultValue: "Drop shadow", comment: "Toggle")
        }
        static var aspectRatio: String {
            String(localized: "settings.captures.aspectRatio", defaultValue: "Aspect ratio", comment: "Picker")
        }
        static var copyToClipboard: String {
            String(localized: "settings.saving.copyToClipboard", defaultValue: "Copy to clipboard", comment: "Toggle: also copy each saved screenshot")
        }
        static var copyFooter: String {
            String(localized: "settings.saving.copyFooter", defaultValue: "Paste it anywhere right after you take it.", comment: "Explains the toggle above")
        }
        static var shutterSound: String {
            String(localized: "settings.saving.shutterSound", defaultValue: "Play shutter sound", comment: "Toggle")
        }
        static var tabDevice: String {
            String(localized: "settings.tab.device", defaultValue: "Device", comment: "Settings tab: how the device looks on the Mac")
        }
        static var previewing: String {
            String(localized: "settings.previewing", defaultValue: "Previewing", comment: "Badge next to the preview while the pointer rests on a choice that isn’t made yet")
        }
        static var showFrame: String {
            String(localized: "settings.device.showFrame", defaultValue: "Show device frame", comment: "Toggle")
        }
        static var showFrameFooter: String {
            String(localized: "settings.device.showFrameFooter", defaultValue: "Draws the iPhone or iPad around its screen.", comment: "Explains the toggle above")
        }
        static var finishNeedsFrame: String {
            String(localized: "settings.device.finishNeedsFrame", defaultValue: "Turn on the frame to choose a finish.", comment: "Shown under Finish while the frame is off")
        }
        static var bringToFrontNeedsOpen: String {
            String(localized: "settings.general.bringToFrontNeedsOpen", defaultValue: "Only when a window opens automatically.", comment: "Shown under “Bring PeekGlass to the front” while windows don’t open automatically")
        }
        static var look: String {
            String(localized: "settings.captures.look", defaultValue: "Look", comment: "Section title: how captures look")
        }
        static var includeFrame: String {
            String(localized: "settings.captures.includeFrame", defaultValue: "Include device frame", comment: "Toggle: draw the device frame in screenshots and recordings")
        }
        static func includeFrameUses(_ finish: String) -> String {
            String(localized: "settings.captures.includeFrameUses", defaultValue: "Uses the finish from the Device tab: \(finish).", comment: "Explains the toggle above. {finish} is the frame’s finish, e.g. “Titanium”. “Device” is the Settings tab")
        }
        static var includeFrameOff: String {
            String(localized: "settings.captures.includeFrameOff", defaultValue: "Captures show only the screen.", comment: "Explains the toggle above while it is off")
        }
        static var frameOffInDevice: String {
            String(localized: "settings.captures.frameOffInDevice", defaultValue: "The frame is off in the Device tab.", comment: "Explains why captures have no frame. “Device” is the Settings tab")
        }
        static var layoutNeedsBackground: String {
            String(localized: "settings.captures.layoutNeedsBackground", defaultValue: "Choose a background to use these.", comment: "Shown under the Layout section while captures have no background")
        }
        static var screenshotsFolder: String {
            String(localized: "settings.saving.screenshotsFolder", defaultValue: "Save Screenshots To", comment: "Section title above the screenshot folder")
        }
        static var recordingsFolder: String {
            String(localized: "settings.saving.recordingsFolder", defaultValue: "Save Recordings To", comment: "Section title above the recording folder")
        }
        static var recordingFormat: String {
            String(localized: "settings.saving.recordingFormat", defaultValue: "Recording Format", comment: "Section title above the recording file format picker")
        }
        static var formatMP4: String {
            String(localized: "settings.saving.formatMP4", defaultValue: "MP4", comment: "Recording format choice: MP4 with HEVC video")
        }
        static var formatMP4H264: String {
            String(localized: "settings.saving.formatMP4H264", defaultValue: "MP4 (H.264)", comment: "Recording format choice: MP4 with H.264 video, the most compatible")
        }
        static var formatMOV: String {
            String(localized: "settings.saving.formatMOV", defaultValue: "MOV", comment: "Recording format choice: QuickTime movie")
        }
        static var formatMP4Footer: String {
            String(localized: "settings.saving.formatMP4Footer", defaultValue: "Small files that play on current devices and most websites. Transparent corners are filled with black.", comment: "Explains the MP4 recording format")
        }
        static var formatMP4H264Footer: String {
            String(localized: "settings.saving.formatMP4H264Footer", defaultValue: "Plays almost everywhere, also on older computers. Files are larger. Transparent corners are filled with black.", comment: "Explains the MP4 (H.264) recording format")
        }
        static var formatMOVFooter: String {
            String(localized: "settings.saving.formatMOVFooter", defaultValue: "QuickTime movie. Keeps transparent corners when captures have no background.", comment: "Explains the MOV recording format")
        }
        static var afterScreenshot: String {
            String(localized: "settings.saving.afterScreenshot", defaultValue: "After Taking a Screenshot", comment: "Section title")
        }
        static var hearShutter: String {
            String(localized: "settings.saving.hearShutter", defaultValue: "Hear the shutter sound", comment: "Button that plays the shutter sound once")
        }
    }
    enum Background {
        static var transparent: String {
            String(localized: "background.transparent", defaultValue: "Transparent", comment: "Captures preview caption when there is no background")
        }
        static var gradient: String {
            String(localized: "background.gradient", defaultValue: "Gradient", comment: "Row of gradient backgrounds")
        }
        static var customColor: String {
            String(localized: "background.customColor", defaultValue: "Custom Color", comment: "Background choice that opens the color picker")
        }
        static var picture: String {
            String(localized: "background.picture", defaultValue: "Picture", comment: "Background choice: an image file")
        }
        static var none: String {
            String(localized: "background.none", defaultValue: "None", comment: "Background choice: transparent")
        }
        static var black: String {
            String(localized: "background.black", defaultValue: "Black", comment: "Background choice in full screen: plain black")
        }
        static var choose: String {
            String(localized: "background.choose", defaultValue: "Choose…", comment: "Button that picks another background picture")
        }
        static func missing(_ file: String) -> String {
            String(localized: "background.missing", defaultValue: "\(file) is missing", comment: "{file} is the background picture’s file name")
        }
        static var choosePicture: String {
            String(localized: "background.choosePicture", defaultValue: "Choose a picture for the background.", comment: "Message in the open panel")
        }
        static var color: String {
            String(localized: "background.color", defaultValue: "Color", comment: "Background kind: a solid or custom color")
        }
        static var dropPicture: String {
            String(localized: "background.dropPicture", defaultValue: "Drop a picture here, or choose one.", comment: "Shown in the picture well before a picture is chosen")
        }
    }
    enum Desktop {
        static var message: String {
            String(localized: "desktop.message", defaultValue: "PeekGlass saves screenshots and recordings to your Desktop. Click Allow to let it — you only need to do this once.", comment: "Open panel shown before the first capture, pointed at the Desktop")
        }
        static var allow: String {
            String(localized: "desktop.allow", defaultValue: "Allow", comment: "Button in the open panel that allows saving to the Desktop")
        }
    }
    enum Folder {
        static func resetTo(_ folder: String) -> String {
            String(localized: "folder.resetTo", defaultValue: "Reset to \(folder)", comment: "Resets the save folder. {folder} is e.g. “Pictures”")
        }
        static func unavailable(_ missing: String, _ standard: String) -> String {
            String(localized: "folder.unavailable", defaultValue: "\(missing) isn’t available, so captures go to \(standard).", comment: "{missing} is the chosen folder that is gone, {standard} the folder used instead")
        }
        static var change: String {
            String(localized: "folder.change", defaultValue: "Change…", comment: "Button that picks another save folder")
        }
    }
    enum Size {
        static func actualPixels(_ percent: String) -> String {
            String(localized: "size.actualPixels", defaultValue: "\(percent) (Pixel for Pixel)", comment: "Window size: one device pixel per screen pixel. {percent} is “100%”, formatted for the locale")
        }
        static var realWorld: String {
            String(localized: "size.realWorld", defaultValue: "Real-World Size", comment: "Window size: as large as the device really is")
        }
    }
    enum Aspect {
        static var fit: String {
            String(localized: "aspect.fit", defaultValue: "Fit Device", comment: "Aspect ratio: as tall and wide as the device")
        }
        static var square: String {
            String(localized: "aspect.square", defaultValue: "Square (1:1)", comment: "Aspect ratio")
        }
        static var portrait: String {
            String(localized: "aspect.portrait", defaultValue: "Portrait (4:5)", comment: "Aspect ratio")
        }
        static var landscape: String {
            String(localized: "aspect.landscape", defaultValue: "Landscape (16:9)", comment: "Aspect ratio")
        }
        static var story: String {
            String(localized: "aspect.story", defaultValue: "Story (9:16)", comment: "Aspect ratio for social media stories")
        }
        static var fitShort: String {
            String(localized: "aspect.fitShort", defaultValue: "Fit", comment: "Short name of the “Fit Device” aspect ratio, on a small tile")
        }
    }
    enum Frame {
        static var black: String {
            String(localized: "frame.black", defaultValue: "Black", comment: "Device frame finish")
        }
        static var silver: String {
            String(localized: "frame.silver", defaultValue: "Silver", comment: "Device frame finish")
        }
        static var titanium: String {
            String(localized: "frame.titanium", defaultValue: "Titanium", comment: "Device frame finish")
        }
        static var gold: String {
            String(localized: "frame.gold", defaultValue: "Gold", comment: "Device frame finish")
        }
        static var blue: String {
            String(localized: "frame.blue", defaultValue: "Blue", comment: "Device frame finish")
        }
        static var orange: String {
            String(localized: "frame.orange", defaultValue: "Orange", comment: "Device frame finish")
        }
        static var sage: String {
            String(localized: "frame.sage", defaultValue: "Sage", comment: "Device frame finish: a soft gray green")
        }
        static var lavender: String {
            String(localized: "frame.lavender", defaultValue: "Lavender", comment: "Device frame finish")
        }
        static var custom: String {
            String(localized: "frame.custom", defaultValue: "Custom", comment: "Device frame finish picked with the color picker")
        }
        static var none: String {
            String(localized: "frame.none", defaultValue: "None", comment: "No device frame")
        }
    }
    enum Colors {
        static var white: String {
            String(localized: "color.white", defaultValue: "White", comment: "Background color")
        }
        static var cloud: String {
            String(localized: "color.cloud", defaultValue: "Cloud", comment: "Background color: very light gray")
        }
        static var silver: String {
            String(localized: "color.silver", defaultValue: "Silver", comment: "Background color")
        }
        static var gray: String {
            String(localized: "color.gray", defaultValue: "Gray", comment: "Background color")
        }
        static var slate: String {
            String(localized: "color.slate", defaultValue: "Slate", comment: "Background color: blue gray")
        }
        static var graphite: String {
            String(localized: "color.graphite", defaultValue: "Graphite", comment: "Background color: dark gray")
        }
        static var charcoal: String {
            String(localized: "color.charcoal", defaultValue: "Charcoal", comment: "Background color: almost black")
        }
        static var black: String {
            String(localized: "color.black", defaultValue: "Black", comment: "Background color")
        }
        static var red: String {
            String(localized: "color.red", defaultValue: "Red", comment: "Background color")
        }
        static var orange: String {
            String(localized: "color.orange", defaultValue: "Orange", comment: "Background color")
        }
        static var yellow: String {
            String(localized: "color.yellow", defaultValue: "Yellow", comment: "Background color")
        }
        static var green: String {
            String(localized: "color.green", defaultValue: "Green", comment: "Background color")
        }
        static var teal: String {
            String(localized: "color.teal", defaultValue: "Teal", comment: "Background color: blue green")
        }
        static var blue: String {
            String(localized: "color.blue", defaultValue: "Blue", comment: "Background color")
        }
        static var indigo: String {
            String(localized: "color.indigo", defaultValue: "Indigo", comment: "Background color")
        }
        static var pink: String {
            String(localized: "color.pink", defaultValue: "Pink", comment: "Background color")
        }
        static var snow: String {
            String(localized: "color.snow", defaultValue: "Snow", comment: "Gradient background: white to warm gray")
        }
        static var peach: String {
            String(localized: "color.peach", defaultValue: "Peach", comment: "Gradient background")
        }
        static var rose: String {
            String(localized: "color.rose", defaultValue: "Rose", comment: "Gradient background: light pink to pink")
        }
        static var berry: String {
            String(localized: "color.berry", defaultValue: "Berry", comment: "Gradient background: pink red to dark red")
        }
        static var sunset: String {
            String(localized: "color.sunset", defaultValue: "Sunset", comment: "Gradient background: yellow, orange, pink")
        }
        static var citrus: String {
            String(localized: "color.citrus", defaultValue: "Citrus", comment: "Gradient background: yellow to green")
        }
        static var mint: String {
            String(localized: "color.mint", defaultValue: "Mint", comment: "Gradient background")
        }
        static var forest: String {
            String(localized: "color.forest", defaultValue: "Forest", comment: "Gradient background: greens")
        }
        static var sky: String {
            String(localized: "color.sky", defaultValue: "Sky", comment: "Gradient background: light blues")
        }
        static var ocean: String {
            String(localized: "color.ocean", defaultValue: "Ocean", comment: "Gradient background: deep blues")
        }
        static var aurora: String {
            String(localized: "color.aurora", defaultValue: "Aurora", comment: "Gradient background: northern lights colors")
        }
        static var lavender: String {
            String(localized: "color.lavender", defaultValue: "Lavender", comment: "Gradient background")
        }
        static var plum: String {
            String(localized: "color.plum", defaultValue: "Plum", comment: "Gradient background: purples")
        }
        static var dusk: String {
            String(localized: "color.dusk", defaultValue: "Dusk", comment: "Gradient background: evening sky")
        }
        static var midnight: String {
            String(localized: "color.midnight", defaultValue: "Midnight", comment: "Gradient background: very dark blue")
        }
    }
}
