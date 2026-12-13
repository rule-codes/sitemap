#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Sitemaps_Sitemap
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
        func `Sitemaps.Sitemap.URLSet.init(parsing:) by hand`() {
            Self.record("Sitemaps.Sitemap.URLSet.init(parsing:)", expected: 1085) {
                do throws(Sitemaps.Sitemap.Parse.Error) { Benchmark.consume(try Sitemaps.Sitemap.URLSet(parsing: Self.urlset)) } catch {}
            }
        }

        @Test
        func `Sitemaps.Sitemap.Index.init(parsing:) by hand`() {
            Self.record("Sitemaps.Sitemap.Index.init(parsing:)", expected: 1093) {
                do throws(Sitemaps.Sitemap.Parse.Error) { Benchmark.consume(try Sitemaps.Sitemap.Index(parsing: Self.index)) } catch {}
            }
        }
    }
#endif
