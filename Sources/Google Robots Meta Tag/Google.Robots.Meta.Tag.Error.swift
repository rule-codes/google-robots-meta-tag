extension Google.Robots.Meta.Tag {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case empty
        case emptyDirective
        case invalidCrawler(String)
        case unknown(String)
        case missingValue(String)
        case unexpectedValue(String)
        case invalidLimit(String)
        case invalidPreview(String)
    }
}
