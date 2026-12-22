import PeekGlassDomain

extension RecordingFormat {
    var title: String {
        switch self {
        case .mp4: L10n.Settings.formatMP4
        case .mp4H264: L10n.Settings.formatMP4H264
        case .mov: L10n.Settings.formatMOV
        }
    }

    /// What the format is good for, shown under the picker.
    var footer: String {
        switch self {
        case .mp4: L10n.Settings.formatMP4Footer
        case .mp4H264: L10n.Settings.formatMP4H264Footer
        case .mov: L10n.Settings.formatMOVFooter
        }
    }
}
