import SwiftUI

/// What stands in for the device's screen in previews: the app's warm gradient.
enum SampleScreen {
    static let gradient = LinearGradient(colors: [Brand.amberLight, Brand.amber, Brand.rose],
                                         startPoint: .top, endPoint: .bottom)
}
