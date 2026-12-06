/// Something that may be recording and can stop.
@MainActor
public protocol RecordingStoppable: AnyObject {
    var isRecording: Bool { get }
    /// `reveal` shows the file in Finder, for when no window can confirm it any more.
    func stopRecording(reveal: Bool)
}
