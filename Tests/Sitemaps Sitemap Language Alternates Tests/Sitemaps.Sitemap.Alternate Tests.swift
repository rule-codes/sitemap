#if BCP47

    import Testing

    @testable import Sitemaps_Sitemap_Language_Alternates

    enum `Sitemaps.Sitemap.Alternate Tests` {}

    extension `Sitemaps.Sitemap.Alternate Tests` {
        @Suite
        struct `Language alternates` {
            @Test
            func `alternates are written as xhtml links sorted by language, then x-default`() throws {
                let nl = try Sitemaps.Sitemap.Location("https://example.com/nl/")
                let en = try Sitemaps.Sitemap.Location("https://example.com/en/")
                let set = try Sitemaps.Sitemap.URLSet {
                    Sitemaps.Sitemap.URL(nl, alternates: [.nl: nl, .en: en], default: nl)
                }
                #expect(
                    String(decoding: set.bytes, as: UTF8.self) == """
                        <?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml"><url><loc>https://example.com/nl/</loc><xhtml:link rel="alternate" hreflang="en" href="https://example.com/en/"/><xhtml:link rel="alternate" hreflang="nl" href="https://example.com/nl/"/><xhtml:link rel="alternate" hreflang="x-default" href="https://example.com/nl/"/></url></urlset>
                        """
                )
            }

            @Test
            func `alternates read back from the written set`() throws {
                let nl = try Sitemaps.Sitemap.Location("https://example.com/nl/")
                let en = try Sitemaps.Sitemap.Location("https://example.com/en-GB/")
                let tag = try IETF.BCP.`47`.Tag("en-GB")
                let set = try Sitemaps.Sitemap.URLSet { Sitemaps.Sitemap.URL(nl, alternates: [.nl: nl, tag: en], default: en) }
                let read = try Sitemaps.Sitemap.URLSet(parsing: set.bytes)
                #expect(read == set)
                #expect(
                    try read.urls.first?.alternates == [
                        Sitemaps.Sitemap.Alternate(.tag(tag), en),
                        Sitemaps.Sitemap.Alternate(.tag(.nl), nl),
                        Sitemaps.Sitemap.Alternate(.default, en),
                    ]
                )
            }

            @Test
            func `other extensions follow the alternates`() throws {
                let nl = try Sitemaps.Sitemap.Location("https://example.com/nl/")
                let note = try Sitemaps.Sitemap.Extension(
                    W3C.XML.Element(name: "x:note", namespaces: [W3C.XML.Namespace(prefix: "x", uri: "urn:x")])
                )
                let url = Sitemaps.Sitemap.URL(nl, alternates: [.nl: nl], default: nl, extensions: [note])
                #expect(url.extensions.count == 3)
                #expect(url.extensions.last == note)
            }

            @Test
            func `x-default is read without regard to case`() throws {
                #expect(try Sitemaps.Sitemap.Alternate.Language("X-Default") == .default)
            }

            @Test
            func `other extensions are not alternates`() throws {
                let note = try Sitemaps.Sitemap.Extension(W3C.XML.Element(name: "x:note", namespaces: [W3C.XML.Namespace(prefix: "x", uri: "urn:x")]))
                let url = Sitemaps.Sitemap.URL(try Sitemaps.Sitemap.Location("https://example.com/"), extensions: [note])
                #expect(try url.alternates.isEmpty)
                #expect(throws: Sitemaps.Sitemap.Alternate.Error.link(W3C.XML.Name("x:note"))) {
                    _ = try Sitemaps.Sitemap.Alternate(note)
                }
            }

            @Test
            func `a link with a malformed hreflang or href is refused`() throws {
                func link(_ attributes: [W3C.XML.Attribute]) throws -> Sitemaps.Sitemap.URL {
                    let element = W3C.XML.Element(
                        name: "xhtml:link",
                        attributes: [W3C.XML.Attribute(name: "rel", value: "alternate")] + attributes,
                        namespaces: [Sitemaps.Sitemap.Alternate.namespace]
                    )
                    return Sitemaps.Sitemap.URL(try Sitemaps.Sitemap.Location("https://example.com/"), extensions: [try Sitemaps.Sitemap.Extension(element)])
                }
                #expect(throws: Sitemaps.Sitemap.Alternate.Error.missing("hreflang")) {
                    _ = try link([W3C.XML.Attribute(name: "href", value: "https://example.com/")]).alternates
                }
                #expect(throws: Sitemaps.Sitemap.Alternate.Error.language(.invalidSubtagOrder("en-USA"))) {
                    _ = try link([
                        W3C.XML.Attribute(name: "hreflang", value: "en-USA"),
                        W3C.XML.Attribute(name: "href", value: "https://example.com/"),
                    ]).alternates
                }
                #expect(throws: Sitemaps.Sitemap.Alternate.Error.location(.relative(try IETF.RFC.`3986`.URI("/en/")))) {
                    _ = try link([
                        W3C.XML.Attribute(name: "hreflang", value: "en"),
                        W3C.XML.Attribute(name: "href", value: "/en/"),
                    ]).alternates
                }
            }
        }
    }

#endif
