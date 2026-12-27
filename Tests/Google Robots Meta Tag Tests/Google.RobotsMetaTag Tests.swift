import Google_Robots_Meta_Tag
import Testing

enum `Google.RobotsMetaTag Tests` {}

extension `Google.RobotsMetaTag Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Google.RobotsMetaTag Tests` {

    static func refusal(_ value: String) -> Google.RobotsMetaTag.Error? {
        do throws(Google.RobotsMetaTag.Error) {
            _ = try Google.RobotsMetaTag(parsing: value)
            return nil
        } catch {
            return error
        }
    }

    static let every: [(Google.RobotsMetaTag.Directive, String)] = [
        (.all, "all"),
        (.noindex, "noindex"),
        (.nofollow, "nofollow"),
        (Google.RobotsMetaTag.Directive.none, "none"),
        (.nosnippet, "nosnippet"),
        (.indexifembedded, "indexifembedded"),
        (.maxSnippet(.maximum(20)), "max-snippet:20"),
        (.maxImagePreview(Google.RobotsMetaTag.Preview.none), "max-image-preview:none"),
        (.maxImagePreview(.standard), "max-image-preview:standard"),
        (.maxImagePreview(.large), "max-image-preview:large"),
        (.maxVideoPreview(.maximum(30)), "max-video-preview:30"),
        (.notranslate, "notranslate"),
        (.noimageindex, "noimageindex"),
        (.unavailableAfter("2020-09-21"), "unavailable_after: 2020-09-21"),
    ]
}

extension `Google.RobotsMetaTag Tests`.Test.Unit {

    @Test(arguments: `Google.RobotsMetaTag Tests`.every)
    func `each directive round trips`(directive: Google.RobotsMetaTag.Directive, text: String) throws {
        let tag = Google.RobotsMetaTag([directive])
        #expect(tag.description == text)
        #expect(try Google.RobotsMetaTag(parsing: text) == tag)
        #expect(try Google.RobotsMetaTag(name: "robots", content: text) == tag)
    }

    @Test
    func `every directive in one tag round trips`() throws {
        let tag = Google.RobotsMetaTag(`Google.RobotsMetaTag Tests`.every.map(\.0))
        #expect(try Google.RobotsMetaTag(parsing: tag.description) == tag)
    }

    @Test
    func `a crawler's name is the same in any case, in a set too`() throws {
        let named = try #require(Google.RobotsMetaTag.Crawler("GoogleBot"))
        #expect(named == .googlebot)
        #expect(Set([named, .googlebot, .googlebotNews]).count == 2)
    }

    @Test
    func `a tag scoped to a user agent`() throws {
        let tag = try Google.RobotsMetaTag(parsing: "googlebot: noindex, nofollow")
        #expect(tag.crawler == .googlebot)
        #expect(tag.directives == [.noindex, .nofollow])
        #expect(tag.description == "googlebot: noindex, nofollow")
        #expect(tag.name == "googlebot")
        #expect(tag.content == "noindex, nofollow")
        #expect(try Google.RobotsMetaTag(name: tag.name, content: tag.content) == tag)
    }

    @Test
    func `a scoped tag holds directives that take values`() throws {
        let value = "googlebot-news: max-snippet:-1, unavailable_after: 25 Jun 2010 15:00:00 PST"
        let tag = try Google.RobotsMetaTag(parsing: value)
        #expect(tag.crawler == .googlebotNews)
        #expect(tag.directives == [.maxSnippet(.unlimited), .unavailableAfter("25 Jun 2010 15:00:00 PST")])
    }

    @Test
    func `an unscoped tag addresses every crawler`() throws {
        let tag = try Google.RobotsMetaTag(parsing: "max-snippet:20, max-image-preview:large")
        #expect(tag.crawler == nil)
        #expect(tag.name == "robots")
        #expect(tag.description == "max-snippet:20, max-image-preview:large")
    }

    @Test(arguments: [
        Google.RobotsMetaTag.Limit.unlimited, .maximum(0), .maximum(1), .maximum(9), .maximum(160), .maximum(.max),
    ])
    func `numeric limits round trip`(limit: Google.RobotsMetaTag.Limit) throws {
        for directive in [Google.RobotsMetaTag.Directive.maxSnippet(limit), .maxVideoPreview(limit)] {
            let tag = Google.RobotsMetaTag([directive])
            #expect(try Google.RobotsMetaTag(parsing: tag.description) == tag)
        }
    }

    @Test
    func `-1 is unlimited, and a maximum is written in digits`() throws {
        #expect(Google.RobotsMetaTag.Limit.unlimited.description == "-1")
        #expect(Google.RobotsMetaTag.Limit.maximum(0).description == "0")
        let tag = try Google.RobotsMetaTag(parsing: "max-snippet:-1, max-video-preview:0")
        #expect(tag.directives == [.maxSnippet(.unlimited), .maxVideoPreview(.maximum(0))])
    }

    @Test(arguments: [
        "2020-09-21",
        "2020-09-21T15:00:00Z",
        "25 Jun 2010 15:00:00 PST",
        "Sun, 06 Nov 1994 08:49:37 GMT",
        "Sunday, 06-Nov-94 08:49:37 GMT",
    ])
    func `a date for unavailable_after round trips`(date: String) throws {
        let tag = Google.RobotsMetaTag(crawler: .googlebot, [.noindex, .unavailableAfter(date), .nofollow])
        #expect(tag.description == "googlebot: noindex, unavailable_after: \(date), nofollow")
        #expect(try Google.RobotsMetaTag(parsing: tag.description) == tag)
    }

    @Test(arguments: [
        ("", Google.RobotsMetaTag.Error.empty),
        ("googlebot:", .empty),
        ("noindex,", .emptyDirective),
        ("noindex,,nofollow", .emptyDirective),
        ("noarchive", .unknown("noarchive")),
        ("nocache", .unknown("nocache")),
        ("nositelinkssearchbox", .unknown("nositelinkssearchbox")),
        ("googlebot: noindex, otherbot: nofollow", .unknown("otherbot")),
        ("max-snippet", .missingValue("max-snippet")),
        ("max-snippet:", .missingValue("max-snippet")),
        ("max-image-preview", .missingValue("max-image-preview")),
        ("max-image-preview:", .missingValue("max-image-preview")),
        ("unavailable_after", .missingValue("unavailable_after")),
        ("noindex: yes", .unexpectedValue("noindex")),
        ("max-snippet:-2", .invalidLimit("-2")),
        ("max-snippet:-0", .invalidLimit("-0")),
        ("max-snippet:+5", .invalidLimit("+5")),
        ("max-snippet:1/", .invalidLimit("1/")),
        ("max-snippet:1:", .invalidLimit("1:")),
        ("max-video-preview:ten", .invalidLimit("ten")),
        ("max-snippet:99999999999999999999999", .invalidLimit("99999999999999999999999")),
        ("max-image-preview:huge", .invalidPreview("huge")),
    ])
    func `a malformed value is refused`(value: String, refusal: Google.RobotsMetaTag.Error) {
        #expect(`Google.RobotsMetaTag Tests`.refusal(value) == refusal)
    }
}

extension `Google.RobotsMetaTag Tests`.Test.`Edge Case` {

    @Test
    func `names, values and the crawler are read without regard to case`() throws {
        let tag = try Google.RobotsMetaTag(parsing: "GoogleBot: NOINDEX, Max-Image-Preview:LARGE")
        #expect(tag.crawler == .googlebot)
        #expect(tag.crawler?.name == "GoogleBot")
        #expect(tag.directives == [.noindex, .maxImagePreview(.large)])
        #expect(try Google.RobotsMetaTag(name: "ROBOTS", content: "NoFollow").crawler == nil)
    }

    @Test
    func `whitespace around directives and colons is skipped`() throws {
        let tag = try Google.RobotsMetaTag(parsing: "  googlebot :noindex ,\tmax-snippet : 20  ")
        #expect(tag == Google.RobotsMetaTag(crawler: .googlebot, [.noindex, .maxSnippet(.maximum(20))]))
    }

    @Test
    func `a meta element's content holds no crawler`() {
        #expect(throws: Google.RobotsMetaTag.Error.unknown("googlebot")) {
            try Google.RobotsMetaTag(name: "robots", content: "googlebot: noindex")
        }
        #expect(throws: Google.RobotsMetaTag.Error.invalidCrawler("google bot")) {
            try Google.RobotsMetaTag(name: "google bot", content: "noindex")
        }
    }

    @Test
    func `a crawler named like a directive is no crawler`() {
        let refusal = `Google.RobotsMetaTag Tests`.refusal("max-snippet: noindex")
        #expect(refusal == .invalidLimit("noindex"))
    }

    @Test
    func `the header and meta names`() {
        #expect(Google.RobotsMetaTag.header == "X-Robots-Tag")
        #expect(Google.RobotsMetaTag.robots == "robots")
    }
}

extension `Google.RobotsMetaTag Tests`.Test.`Edge Case` {

    @Test
    func `description writes names and values in lower case and keeps the crawler as written`() throws {
        let tag = try Google.RobotsMetaTag(parsing: "GoogleBot: NOINDEX, Max-Image-Preview:LARGE")
        #expect(tag.description == "GoogleBot: noindex, max-image-preview:large")
    }

    @Test
    func `a date for unavailable_after is kept as written, trimmed`() throws {
        let tag = try Google.RobotsMetaTag(parsing: "unavailable_after:   25 jun 2010 15:00:00 pst  ")
        #expect(tag.directives == [.unavailableAfter("25 jun 2010 15:00:00 pst")])
    }

    @Test
    func `a tag keeps its directives in order, repeats and conflicts included`() throws {
        let tag = try Google.RobotsMetaTag(parsing: "noindex, all, noindex, max-snippet:0, max-snippet:-1")
        #expect(
            tag.directives == [.noindex, .all, .noindex, .maxSnippet(.maximum(0)), .maxSnippet(.unlimited)]
        )
    }
}
