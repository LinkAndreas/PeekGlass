import Foundation
import PeekGlassObjC

/// Runs `block`, throwing an Objective-C exception it raises as an error instead of letting it
/// end the app.
func catchObjCException(_ block: () -> Void) throws {
    var error: NSError?
    guard PGCatchObjCException(block, &error) else {
        throw error ?? CocoaError(.featureUnsupported)
    }
}
