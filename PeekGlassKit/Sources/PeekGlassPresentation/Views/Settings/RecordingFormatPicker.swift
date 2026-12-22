import SwiftUI
import PeekGlassDomain

/// The file format recordings are saved in, with a line on what the chosen one is good for.
struct RecordingFormatPicker: View {
    @Binding var format: RecordingFormat

    var body: some View {
        Picker(selection: $format) {
            ForEach(RecordingFormat.allCases, id: \.self) { format in
                Text(format.title).tag(format)
            }
        } label: {
            Text(L10n.Settings.recordingFormat)
            Text(format.footer)
        }
    }
}
