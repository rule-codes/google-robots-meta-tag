#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Robots_Meta_Tag
    import Testing

    extension Allocations {
        @Test
        func `Google.RobotsMetaTag.init(parsing:)`() {
            Self.record("Google.RobotsMetaTag.init(parsing:)", expected: 1) {
                do throws(Google.RobotsMetaTag.Error) { Benchmark.consume(try Google.RobotsMetaTag(parsing: "googlebot: noindex, nofollow")) } catch {}
            }
        }

        @Test
        func `Google.RobotsMetaTag.init(name:content:)`() {
            Self.record("Google.RobotsMetaTag.init(name:content:)", expected: 1) {
                do throws(Google.RobotsMetaTag.Error) { Benchmark.consume(try Google.RobotsMetaTag(name: "googlebot", content: "noindex, nofollow")) } catch {}
            }
        }
    }
#endif
