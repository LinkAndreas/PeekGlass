import Foundation
import Testing
@testable import PeekGlassData

/// An Objective-C exception, which Swift can't catch, becomes an ordinary error instead of
/// ending the app.
struct ObjCExceptionTests {
    @Test func turnsAnExceptionIntoAnError() {
        #expect(throws: (any Error).self) {
            try catchObjCException {
                NSArray().object(at: 1)
            }
        }
    }

    @Test func runsTheBlockWhenNothingIsRaised() throws {
        var ran = false
        try catchObjCException { ran = true }
        #expect(ran)
    }
}
