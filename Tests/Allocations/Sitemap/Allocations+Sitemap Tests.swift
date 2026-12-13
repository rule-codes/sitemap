#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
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
    }
#endif
