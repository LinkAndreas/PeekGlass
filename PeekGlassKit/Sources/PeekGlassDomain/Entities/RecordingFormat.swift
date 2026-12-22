/// The file format recordings are saved in.
public enum RecordingFormat: CaseIterable, Sendable {
    /// HEVC in MP4: small files that play on current devices and most websites.
    case mp4
    /// H.264 in MP4: larger files that play almost everywhere, including older computers.
    case mp4H264
    /// HEVC in a QuickTime movie, the only one of these that keeps transparency.
    case mov

    public var fileExtension: String {
        switch self {
        case .mp4, .mp4H264: "mp4"
        case .mov: "mov"
        }
    }

    /// MP4 can't hold a transparent picture, so transparent areas are filled with black.
    public var keepsTransparency: Bool { self == .mov }
}
