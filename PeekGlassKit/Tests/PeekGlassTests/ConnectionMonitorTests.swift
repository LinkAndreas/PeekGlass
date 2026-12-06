import Foundation
import Testing
@testable import PeekGlassDomain

/// The live / asleep / restart decisions a mirror makes twice a second.
struct ConnectionMonitorTests {
    let now = Date(timeIntervalSinceReferenceDate: 1_000)

    @Test func aRecentPictureMakesAConnectingDeviceLive() {
        var monitor = ConnectionMonitor()
        let decision = monitor.check(.connecting, lastFrame: now.addingTimeInterval(-0.5), now: now)
        #expect(decision == .init(state: .live, restartInput: false))
    }

    @Test func aLiveDeviceFallsAsleepWhenPicturesStop() {
        var monitor = ConnectionMonitor()
        #expect(monitor.check(.live, lastFrame: now.addingTimeInterval(-3), now: now).state == .live)
        #expect(monitor.check(.live, lastFrame: now.addingTimeInterval(-5), now: now).state == .asleep)
    }

    @Test func aSleepingDeviceRestartsItsInputOnlyEverySoOften() {
        var monitor = ConnectionMonitor()
        let lastFrame = now.addingTimeInterval(-60)
        #expect(monitor.check(.asleep, lastFrame: lastFrame, now: now).restartInput)
        #expect(!monitor.check(.asleep, lastFrame: lastFrame, now: now.addingTimeInterval(1)).restartInput)
        #expect(monitor.check(.asleep, lastFrame: lastFrame, now: now.addingTimeInterval(3.5)).restartInput)
    }

    @Test func aManualRestartDelaysTheNextOne() {
        var monitor = ConnectionMonitor()
        monitor.didRestart(at: now)
        #expect(!monitor.check(.connecting, lastFrame: .distantPast, now: now.addingTimeInterval(2)).restartInput)
    }

    @Test(arguments: [MirrorState.idle, .disconnected, .failed("x")])
    func settledStatesStayPut(_ state: MirrorState) {
        var monitor = ConnectionMonitor()
        #expect(monitor.check(state, lastFrame: now, now: now) == .init(state: state, restartInput: false))
    }
}
