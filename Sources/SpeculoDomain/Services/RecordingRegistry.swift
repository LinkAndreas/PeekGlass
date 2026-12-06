import Foundation

/// Knows every recording, so the app can finish them all before it quits.
@MainActor
public final class RecordingRegistry {
    public init() {}

    private let sources = NSHashTable<AnyObject>.weakObjects()
    /// Recordings that were stopped but whose file isn't finalised yet.
    private var finalizing = 0
    private var whenIdle: [() -> Void] = []

    public func register(_ source: RecordingStoppable) {
        sources.add(source)
    }

    public func recordingWillFinish() {
        finalizing += 1
    }

    public func recordingDidFinish() {
        finalizing = max(0, finalizing - 1)
        guard finalizing == 0 else { return }
        let callbacks = whenIdle
        whenIdle = []
        callbacks.forEach { $0() }
    }

    /// Stops every recording. Returns false if there's nothing to wait for; otherwise calls
    /// `completion` once every file is finalised.
    public func finishAll(then completion: @escaping () -> Void) -> Bool {
        for case let source as RecordingStoppable in sources.allObjects where source.isRecording {
            source.stopRecording(reveal: true)
        }
        guard finalizing > 0 else { return false }
        whenIdle.append(completion)
        return true
    }
}
