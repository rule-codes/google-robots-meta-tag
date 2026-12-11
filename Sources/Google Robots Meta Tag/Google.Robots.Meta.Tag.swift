extension Google.Robots.Meta {
    @frozen public struct Tag: Sendable, Hashable {
        public var crawler: Crawler?
        public var directives: [Directive]

        public init(crawler: Crawler? = nil, _ directives: [Directive]) {
            self.crawler = crawler
            self.directives = directives
        }
    }
}

extension Google.Robots.Meta.Tag {
    public static let header = "X-Robots-Tag"

    public static let robots = "robots"

    public var content: String {
        directives.map(\.description).joined(separator: ", ")
    }

    public var name: String {
        crawler?.name ?? Self.robots
    }
}

extension Google.Robots.Meta.Tag: CustomStringConvertible {
    public var description: String {
        guard let crawler else { return content }
        return "\(crawler): \(content)"
    }
}
