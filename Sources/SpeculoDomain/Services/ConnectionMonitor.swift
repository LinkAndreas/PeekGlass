import Foundation

/// Decides, from when the last picture arrived, whether a device is live, asleep, or needs its
/// input re-created.
///
/// iOS stops delivering frames while the display is off or locked, and after unlocking the
/// stream often doesn't resume on its own. While frames are missing, the input is re-created
/// every few seconds until they come back.
public struct ConnectionMonitor: Sendable {
    public init() {}

    public struct Decision: Equatable {
        public let state: MirrorState
        public let restartInput: Bool
    }

    /// A picture this recent means the device is live.
    public var liveWithin: TimeInterval = 1
    /// No picture for this long means the display is off.
    public var asleepAfter: TimeInterval = 4
    /// How often to re-create the input while waiting for pictures.
    public var restartEvery: TimeInterval = 3

    private(set) var lastRestart = Date.distantPast

    public mutating func didRestart(at date: Date) {
        lastRestart = date
    }

    /// Called twice a second.
    public mutating func check(_ state: MirrorState, lastFrame: Date, now: Date) -> Decision {
        let age = now.timeIntervalSince(lastFrame)
        switch state {
        case .connecting, .asleep:
            if age < liveWithin { return Decision(state: .live, restartInput: false) }
            if now.timeIntervalSince(lastRestart) > restartEvery {
                lastRestart = now
                return Decision(state: state, restartInput: true)
            }
            return Decision(state: state, restartInput: false)
        case .live:
            return Decision(state: age > asleepAfter ? .asleep : .live, restartInput: false)
        case .idle, .disconnected, .failed:
            return Decision(state: state, restartInput: false)
        }
    }
}
