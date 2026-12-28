#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3986
    import Sitemap
    import Testing
    import W3C_XML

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

        @Test
        func `Sitemap.Location.description by hand`() throws {
            let location = try Sitemap.Location("https://example.com/")
            Self.record("Sitemap.Location.description", expected: 0) { Benchmark.consume(location.description) }
        }

        @Test
        func `Sitemap.Extension.namespace by hand`() throws {
            let item = try Sitemap.Extension(
                W3C.XML.Element(
                    name: W3C.XML.Name(local: "a", prefix: "p"),
                    namespaces: [W3C.XML.Namespace(prefix: "p", uri: "urn:example")]
                )
            )
            Self.record("Sitemap.Extension.namespace", expected: 0) { Benchmark.consume(item.namespace) }
        }

        @Test
        func `Sitemap entries by hand`() throws {
            let location = try Sitemap.Location("https://example.com/")
            Self.record("Sitemap.URL.init(_:modified:frequency:priority:extensions:)", expected: 0) {
                Benchmark.consume(Sitemap.URL(location))
            }
            Self.record("Sitemap.Index.Entry.init(_:modified:extensions:)", expected: 0) {
                Benchmark.consume(Sitemap.Index.Entry(location))
            }
        }

        @Test
        func `Sitemap.URLSet.init by hand`() throws {
            let urls = [Sitemap.URL(try Sitemap.Location("https://example.com/"))]
            Self.record("Sitemap.URLSet.init(_:extensions:)", expected: 9) {
                do throws(Sitemap.Limit.Error) { Benchmark.consume(try Sitemap.URLSet(urls)) } catch {}
            }
            Self.record("Sitemap.URLSet.init(extensions:_:)", expected: 11) {
                do throws(Sitemap.Limit.Error) { Benchmark.consume(try Sitemap.URLSet { urls[0] }) } catch {}
            }
        }

        @Test
        func `Sitemap.Index.init by hand`() throws {
            let entries = [Sitemap.Index.Entry(try Sitemap.Location("https://example.com/a.xml"))]
            Self.record("Sitemap.Index.init(_:extensions:)", expected: 9) {
                do throws(Sitemap.Limit.Error) { Benchmark.consume(try Sitemap.Index(entries)) } catch {}
            }
            Self.record("Sitemap.Index.init(extensions:_:)", expected: 11) {
                do throws(Sitemap.Limit.Error) { Benchmark.consume(try Sitemap.Index { entries[0] }) } catch {}
            }
        }
    }
#endif
