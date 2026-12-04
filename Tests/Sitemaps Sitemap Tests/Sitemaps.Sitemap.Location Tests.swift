import Testing

@testable import Sitemaps_Sitemap

enum `Sitemaps.Sitemap.Location Tests` {}

extension `Sitemaps.Sitemap.Location Tests` {
    @Suite
    struct `Location limits` {
        @Test
        func `a relative reference is refused`() throws {
            let uri = try IETF.RFC.`3986`.URI("/about")
            #expect(throws: Sitemaps.Sitemap.Location.Error.relative(uri)) {
                _ = try Sitemaps.Sitemap.Location(uri)
            }
        }

        @Test
        func `text that is not a URI is refused`() {
            #expect(throws: Sitemaps.Sitemap.Location.Error.self) {
                _ = try Sitemaps.Sitemap.Location("https://example.com/ü")
            }
        }

        @Test
        func `the escaped length must be under 2048 characters`() throws {
            let prefix = "https://example.com/"
            let longest = prefix + String(repeating: "a", count: 2_047 - prefix.count)
            #expect(try Sitemaps.Sitemap.Location(longest).uri.value.count == 2_047)
            #expect(throws: Sitemaps.Sitemap.Location.Error.length(2_048)) {
                _ = try Sitemaps.Sitemap.Location(longest + "a")
            }
        }

        @Test
        func `an ampersand counts as its five-character escape`() throws {
            let prefix = "https://example.com/?"
            let text = prefix + String(repeating: "a", count: 2_043 - prefix.count) + "&"
            #expect(text.count == 2_044)
            #expect(throws: Sitemaps.Sitemap.Location.Error.length(2_048)) {
                _ = try Sitemaps.Sitemap.Location(text)
            }
        }

        @Test
        func `the escaped length must be at least 12 characters`() throws {
            #expect(throws: Sitemaps.Sitemap.Location.Error.length(11)) {
                _ = try Sitemaps.Sitemap.Location("http://a.b/")
            }
            #expect(try Sitemaps.Sitemap.Location("http://ab.c/").uri.value == "http://ab.c/")
        }
    }
}
