extension Google.Robots.Meta {
    /// The value of Google's robots meta tag or `X-Robots-Tag` header: directives, optionally for one crawler.
    public struct Tag: Sendable, Hashable {
        public var crawler: Crawler?
        public var directives: [Directive]

        public init(crawler: Crawler? = nil, _ directives: [Directive]) {
            self.crawler = crawler
            self.directives = directives
        }
    }
}

extension Google.Robots.Meta.Tag {
    /// The HTTP header field that carries the value.
    public static let header = "X-Robots-Tag"

    /// The meta element `name` that addresses every crawler.
    public static let robots = "robots"

    /// The meta element's `content`: the directives, without the crawler.
    public var content: String {
        directives.map(\.description).joined(separator: ", ")
    }

    /// The meta element's `name`: the crawler, or `robots` for every crawler.
    public var name: String {
        crawler?.name ?? Self.robots
    }
}

extension Google.Robots.Meta.Tag: CustomStringConvertible {
    /// The `X-Robots-Tag` value: the directives, after the crawler and a colon when there is one.
    public var description: String {
        guard let crawler else { return content }
        return "\(crawler): \(content)"
    }
}
