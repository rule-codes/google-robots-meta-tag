#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Robots_Meta_Tag
    import Testing

    extension Allocations {
        @Test
        func `Google.Robots.Meta.Tag.init(parsing:)`() {
            Self.record("Google.Robots.Meta.Tag.init(parsing:)", expected: 1) {
                do throws(Google.Robots.Meta.Tag.Error) { Benchmark.consume(try Google.Robots.Meta.Tag(parsing: "googlebot: noindex, nofollow")) } catch {}
            }
        }

        @Test
        func `Google.Robots.Meta.Tag.init(name:content:)`() {
            Self.record("Google.Robots.Meta.Tag.init(name:content:)", expected: 1) {
                do throws(Google.Robots.Meta.Tag.Error) { Benchmark.consume(try Google.Robots.Meta.Tag(name: "googlebot", content: "noindex, nofollow")) } catch {}
            }
        }
    }
#endif
