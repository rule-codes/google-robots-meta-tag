extension Google.RobotsMetaTag {
    @frozen public enum Error: Swift.Error, Equatable {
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

extension Google.RobotsMetaTag.Error: Swift.Hashable {}
