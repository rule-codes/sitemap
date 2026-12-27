#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3986
    import Sitemap
    import Testing

    extension Allocations {
        static let urlset = [UInt8](
            "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\"><url><loc>https://example.com/</loc></url></urlset>"
                .utf8
        )
        static let index = [UInt8](
            "<sitemapindex xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\"><sitemap><loc>https://example.com/a.xml</loc></sitemap></sitemapindex>"
                .utf8
        )

        @Test
        func `Sitemap.URLSet.init(parsing:) by hand`() {
            Self.record("Sitemap.URLSet.init(parsing:)", expected: 1085) {
                do throws(Sitemap.Parse.Error) { Benchmark.consume(try Sitemap.URLSet(parsing: Self.urlset)) } catch {}
            }
        }

        @Test
        func `Sitemap.Index.init(parsing:) by hand`() {
            Self.record("Sitemap.Index.init(parsing:)", expected: 1093) {
                do throws(Sitemap.Parse.Error) { Benchmark.consume(try Sitemap.Index(parsing: Self.index)) } catch {}
            }
        }

        @Test
        func `Sitemap.Location adds nothing to IETF.RFC.3986.URI`() {
            let address = "https://example.com/"
            let parse = Self.calls("IETF.RFC.3986.URI.init(_:)") {
                do throws(IETF.RFC.`3986`.Error) { Benchmark.consume(try IETF.RFC.`3986`.URI(address)) } catch {}
            }
            Self.record("Sitemap.Location.init(_: some StringProtocol)", expected: parse) {
                do throws(Sitemap.Location.Error) { Benchmark.consume(try Sitemap.Location(address)) } catch {}
            }
        }

        @Test
        func `Sitemap.Priority.description by hand`() throws {
            let short = try Sitemap.Priority("0.8")
            Self.record("Sitemap.Priority.description", expected: 0) { Benchmark.consume(short.description) }
        }

        @Test
        func `Sitemap.Priority.<(_:_:) by hand`() throws {
            let half = try Sitemap.Priority("0.5")
            let whole = try Sitemap.Priority("1")
            Self.record("Sitemap.Priority.<(_:_:)", expected: 0) { Benchmark.consume(half < whole) }
        }
    }
#endif
