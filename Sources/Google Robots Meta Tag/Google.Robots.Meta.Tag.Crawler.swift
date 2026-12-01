extension Google.Robots.Meta.Tag {
    /// A user-agent token that scopes a directive list, compared without regard to case.
    public struct Crawler: Sendable {
        public let name: String

        public init?(_ name: String) {
            guard !name.isEmpty, name.utf8.allSatisfy(Self.isToken) else { return nil }
            self.name = name
        }
    }
}

extension Google.Robots.Meta.Tag.Crawler {
    public static let googlebot = Self(unchecked: "googlebot")
    public static let googlebotNews = Self(unchecked: "googlebot-news")

    private init(unchecked name: String) {
        self.name = name
    }

    private static func isToken(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"),
            UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "-"), UInt8(ascii: "_"), UInt8(ascii: "."):
            true

        default:
            false
        }
    }
}

extension Google.Robots.Meta.Tag.Crawler: Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.name.lowercased() == rhs.name.lowercased()
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(name.lowercased())
    }
}

extension Google.Robots.Meta.Tag.Crawler: CustomStringConvertible {
    public var description: String { name }
}
