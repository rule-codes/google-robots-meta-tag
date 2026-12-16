extension Google.RobotsMetaTag {
    @frozen public enum Preview: String, Sendable, Hashable, CaseIterable {
        case none
        case standard
        case large
    }
}

extension Google.RobotsMetaTag.Preview: CustomStringConvertible {
    public var description: String { rawValue }
}
