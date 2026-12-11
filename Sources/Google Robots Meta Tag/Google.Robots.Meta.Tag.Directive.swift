extension Google.Robots.Meta.Tag {
    @frozen public enum Directive: Sendable, Hashable {
        case all
        case noindex
        case nofollow
        case none
        case nosnippet
        case indexifembedded
        case maxSnippet(Google.Robots.Meta.Tag.Limit)
        case maxImagePreview(Google.Robots.Meta.Tag.Preview)
        case maxVideoPreview(Google.Robots.Meta.Tag.Limit)
        case notranslate
        case noimageindex
        case unavailableAfter(String)
    }
}

extension Google.Robots.Meta.Tag.Directive {
    public var name: String {
        switch self {
        case .all: "all"
        case .noindex: "noindex"
        case .nofollow: "nofollow"
        case .none: "none"
        case .nosnippet: "nosnippet"
        case .indexifembedded: "indexifembedded"
        case .maxSnippet: "max-snippet"
        case .maxImagePreview: "max-image-preview"
        case .maxVideoPreview: "max-video-preview"
        case .notranslate: "notranslate"
        case .noimageindex: "noimageindex"
        case .unavailableAfter: "unavailable_after"
        }
    }
}

extension Google.Robots.Meta.Tag.Directive: CustomStringConvertible {
    public var description: String {
        switch self {
        case .maxSnippet(let limit), .maxVideoPreview(let limit):
            "\(name):\(limit)"

        case .maxImagePreview(let preview):
            "\(name):\(preview)"

        case .unavailableAfter(let date):
            "\(name): \(date)"

        default:
            name
        }
    }
}
