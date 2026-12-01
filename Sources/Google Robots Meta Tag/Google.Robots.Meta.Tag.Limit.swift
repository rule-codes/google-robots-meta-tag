extension Google.Robots.Meta.Tag {
    /// The value of `max-snippet` (characters) and `max-video-preview` (seconds), written `-1` when unlimited.
    public enum Limit: Sendable, Hashable {
        case unlimited
        case maximum(UInt)
    }
}

extension Google.Robots.Meta.Tag.Limit: CustomStringConvertible {
    public var description: String {
        switch self {
        case .unlimited: "-1"
        case .maximum(let maximum): String(maximum)
        }
    }
}
