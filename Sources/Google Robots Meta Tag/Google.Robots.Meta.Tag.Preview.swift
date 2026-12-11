extension Google.Robots.Meta.Tag {
    @frozen public enum Preview: String, Sendable, Hashable, CaseIterable {
        case none
        case standard
        case large
    }
}

extension Google.Robots.Meta.Tag.Preview: CustomStringConvertible {
    public var description: String { rawValue }
}
