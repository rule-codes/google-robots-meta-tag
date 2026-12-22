extension Google.RobotsMetaTag {
    @frozen public enum Preview: String, Hashable, CaseIterable {
        case none
        case standard
        case large
    }
}

extension Google.RobotsMetaTag.Preview: CustomStringConvertible {
    public var description: String { rawValue }
}
