extension Google.Robots.Meta.Tag {
    /// The value of `max-image-preview`.
    public enum Preview: String, Sendable, Hashable, CaseIterable {
        case none
        case standard
        case large
    }
}

extension Google.Robots.Meta.Tag.Preview: CustomStringConvertible {
    public var description: String { rawValue }
}
