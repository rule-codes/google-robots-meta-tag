extension Google.Robots.Meta.Tag {
    public init(parsing value: some StringProtocol) throws(Error) {
        var text = Substring(value).trimmed
        var crawler: Google.Robots.Meta.Tag.Crawler?
        if let colon = text.firstIndex(of: ":") {
            let prefix = text[..<colon].trimmed
            if Google.Robots.Meta.Tag.Directive.names[prefix.lowercased()] == nil,
                let named = Google.Robots.Meta.Tag.Crawler(String(prefix))
            {
                crawler = named
                text = text[text.index(after: colon)...]
            }
        }
        self.init(crawler: crawler, try Self.directives(in: text))
    }

    public init(name: some StringProtocol, content: some StringProtocol) throws(Error) {
        let name = Substring(name).trimmed
        var crawler: Google.Robots.Meta.Tag.Crawler?
        if name.lowercased() != Google.Robots.Meta.Tag.robots {
            guard let named = Google.Robots.Meta.Tag.Crawler(String(name)) else {
                throw .invalidCrawler(String(name))
            }
            crawler = named
        }
        self.init(crawler: crawler, try Self.directives(in: Substring(content)))
    }
}

extension Google.Robots.Meta.Tag {
    private static func directives(in text: Substring) throws(Error) -> [Google.Robots.Meta.Tag.Directive] {
        guard !text.trimmed.isEmpty else { throw .empty }
        var directives: [Google.Robots.Meta.Tag.Directive] = []
        directives.reserveCapacity(text.utf8.count { $0 == UInt8(ascii: ",") } + 1)
        var date: Substring?
        var remaining: Substring? = text
        while let rest = remaining {
            let comma = rest.firstIndex(of: ",")
            let segment = comma.map { rest[..<$0] } ?? rest
            remaining = comma.map { rest[rest.index(after: $0)...] }
            let (name, raw) = segment.directive
            if let pending = date, Google.Robots.Meta.Tag.Directive.names[name] == nil, !segment.trimmed.isEmpty {
                date = pending + "," + segment
                continue
            }
            if let pending = date {
                directives.append(.unavailableAfter(String(pending.trimmed)))
                date = nil
            }
            guard !name.isEmpty else { throw .emptyDirective }
            guard let kind = Google.Robots.Meta.Tag.Directive.names[name] else { throw .unknown(name) }
            let value = raw?.trimmed
            switch kind {
            case .unavailableAfter:
                guard let value, !value.isEmpty else { throw .missingValue(name) }
                date = raw

            case .maxSnippet:
                directives.append(.maxSnippet(try limit(name, value)))

            case .maxVideoPreview:
                directives.append(.maxVideoPreview(try limit(name, value)))

            case .maxImagePreview:
                guard let value, !value.isEmpty else { throw .missingValue(name) }
                guard let preview = Google.Robots.Meta.Tag.Preview(rawValue: value.lowercased()) else {
                    throw .invalidPreview(String(value))
                }
                directives.append(.maxImagePreview(preview))

            default:
                guard value == nil else { throw .unexpectedValue(name) }
                directives.append(kind)
            }
        }
        if let pending = date {
            directives.append(.unavailableAfter(String(pending.trimmed)))
        }
        return directives
    }

    private static func limit(_ name: String, _ value: Substring?) throws(Error) -> Google.Robots.Meta.Tag.Limit {
        guard let value, !value.isEmpty else { throw .missingValue(name) }
        guard let limit = Google.Robots.Meta.Tag.Limit(parsing: value) else { throw .invalidLimit(String(value)) }
        return limit
    }
}

extension Google.Robots.Meta.Tag.Directive {
    static let names: [String: Google.Robots.Meta.Tag.Directive] = Dictionary(
        uniqueKeysWithValues: [
            Self.all, .noindex, .nofollow, .none, .nosnippet, .indexifembedded,
            .maxSnippet(.unlimited), .maxImagePreview(.standard), .maxVideoPreview(.unlimited),
            .notranslate, .noimageindex, .unavailableAfter(""),
        ].map { ($0.name, $0) }
    )
}

extension Google.Robots.Meta.Tag.Limit {
    init?(parsing text: Substring) {
        if text == "-1" {
            self = .unlimited
            return
        }
        guard !text.isEmpty, text.utf8.allSatisfy({ (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }),
            let maximum = UInt(text)
        else { return nil }
        self = .maximum(maximum)
    }
}

extension Substring {
    var trimmed: Substring {
        var slice = self
        while let first = slice.first, first == " " || first == "\t" { slice.removeFirst() }
        while let last = slice.last, last == " " || last == "\t" { slice.removeLast() }
        return slice
    }

    var directive: (name: String, value: Substring?) {
        guard let colon = firstIndex(of: ":") else { return (trimmed.lowercased(), nil) }
        return (self[..<colon].trimmed.lowercased(), self[index(after: colon)...])
    }
}
