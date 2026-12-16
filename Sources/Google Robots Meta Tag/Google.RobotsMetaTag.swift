extension Google {
    @frozen public struct RobotsMetaTag: Sendable, Hashable {
        public var crawler: Crawler?
        public var directives: [Directive]

        public init(crawler: Crawler? = nil, _ directives: [Directive]) {
            self.crawler = crawler
            self.directives = directives
        }
    }
}

extension Google.RobotsMetaTag {
    public static let header = "X-Robots-Tag"

    public static let robots = "robots"

    public var content: String {
        directives.map(\.description).joined(separator: ", ")
    }

    public var name: String {
        crawler?.name ?? Self.robots
    }
}

extension Google.RobotsMetaTag: CustomStringConvertible {
    public var description: String {
        guard let crawler else { return content }
        return "\(crawler): \(content)"
    }
}
