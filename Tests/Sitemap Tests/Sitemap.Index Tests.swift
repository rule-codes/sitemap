import Testing

@testable import Sitemap

enum `Sitemap.Index Tests` {}

extension `Sitemap.Index Tests` {
    @Suite
    struct `Sitemap index` {
        @Test
        func `an index is written as a sitemapindex of sitemap entries`() throws {
            let index = try Sitemap.Index([
                Sitemap.Index.Entry(try Sitemap.Location("https://example.com/sitemap-1.xml"), modified: try Sitemap.Datetime("2026-11")),
                Sitemap.Index.Entry(try Sitemap.Location("https://example.com/sitemap-2.xml")),
            ])
            #expect(
                String(decoding: index.bytes, as: UTF8.self) == """
                    <?xml version="1.0" encoding="UTF-8"?><sitemapindex xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><sitemap><loc>https://example.com/sitemap-1.xml</loc><lastmod>2026-11</lastmod></sitemap><sitemap><loc>https://example.com/sitemap-2.xml</loc></sitemap></sitemapindex>
                    """
            )
            #expect(try Sitemap.Index(parsing: index.bytes) == index)
        }

        @Test
        func `a built index takes conditions, loops and its own extensions`() throws {
            let first = Sitemap.Index.Entry(try Sitemap.Location("https://example.com/sitemap-1.xml"))
            let second = Sitemap.Index.Entry(try Sitemap.Location("https://example.com/sitemap-2.xml"))
            let note = try Sitemap.Extension(
                W3C.XML.Element(name: "x:note", namespaces: [W3C.XML.Namespace(prefix: "x", uri: "urn:example:x")])
            )
            for flag in [true, false] {
                let index = try Sitemap.Index(extensions: [note]) {
                    if flag { first }
                    if flag { first } else { second }
                    for entry in [first, second] { entry }
                    [second]
                    if #available(macOS 27, *) { first }
                }
                let expected =
                    flag ? [first, first, first, second, second, first] : [second, first, second, second, first]
                #expect(index.entries == expected)
                #expect(try Sitemap.Index(parsing: index.bytes) == index)
                #expect(index.extensions == [note])
            }
        }

        @Test
        func `a builder with one part gives that part`() throws {
            let entry = Sitemap.Index.Entry(try Sitemap.Location("https://example.com/sitemap.xml"))
            let index = try Sitemap.Index { [entry] }
            #expect(index.entries == [entry])
        }

        @Test
        func `an entry whose location is only white space is refused`() {
            #expect(throws: Sitemap.Parse.Error.self) {
                _ = try Sitemap.Index(
                    parsing: Array(
                        #"<sitemapindex xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><sitemap><loc>  </loc></sitemap></sitemapindex>"#
                            .utf8
                    )
                )
            }
        }

        @Test
        func `an index holds one to fifty thousand entries`() throws {
            #expect(throws: Sitemap.Limit.Error.entries(0)) {
                _ = try Sitemap.Index([])
            }
            let entry = Sitemap.Index.Entry(try Sitemap.Location("https://example.com/sitemap.xml"))
            #expect(throws: Sitemap.Limit.Error.entries(50_001)) {
                _ = try Sitemap.Index(Array(repeating: entry, count: 50_001))
            }
        }

        @Test
        func `an entry takes only loc and lastmod`() {
            #expect(throws: Sitemap.Parse.Error.unexpected(W3C.XML.Name("priority"), in: W3C.XML.Name("sitemap"))) {
                _ = try Sitemap.Index(
                    parsing: Array(
                        #"<sitemapindex xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><sitemap><loc>https://example.com/s.xml</loc><priority>1</priority></sitemap></sitemapindex>"#
                            .utf8
                    )
                )
            }
        }

        @Test
        func `a urlset is not an index`() {
            #expect(throws: Sitemap.Parse.Error.unexpected(W3C.XML.Name("urlset"), in: nil)) {
                _ = try Sitemap.Index(
                    parsing: Array(#"<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"/>"#.utf8)
                )
            }
        }
    }
}
