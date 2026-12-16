extension Google.RobotsMetaTag {
    @frozen public enum Limit: Sendable, Hashable {
        case unlimited
        case maximum(UInt)
    }
}

extension Google.RobotsMetaTag.Limit: CustomStringConvertible {
    public var description: String {
        switch self {
        case .unlimited: "-1"
        case .maximum(let maximum): String(maximum)
        }
    }
}
