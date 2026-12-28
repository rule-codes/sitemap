#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_BCP_47
    import Sitemap_Language_Alternates
    import Testing

    extension Allocations {
        @Test
        func `Sitemap.Alternate.Language adds nothing to IETF.BCP.47.Tag`() {
            let tag = "de-CH"
            let parse = Self.calls("IETF.BCP.47.Tag.init(_:)") {
                do throws(IETF.BCP.`47`.Error) { Benchmark.consume(try IETF.BCP.`47`.Tag(tag)) } catch {}
            }
            Self.record("Sitemap.Alternate.Language.init(_:)", expected: parse) {
                do throws(Sitemap.Alternate.Error) {
                    Benchmark.consume(try Sitemap.Alternate.Language(tag))
                } catch {}
            }
        }

        @Test
        func `Sitemap.Alternate by hand`() throws {
            let location = try Sitemap.Location("https://example.com/")
            let language = try Sitemap.Alternate.Language("de-CH")
            let alternate = Sitemap.Alternate(language, location)
            let link = Sitemap.Extension(alternate)
            Self.record("Sitemap.Alternate.init(_:_:)", expected: 0) {
                Benchmark.consume(Sitemap.Alternate(language, location))
            }
            Self.record("Sitemap.Extension.init(_:)", expected: 1) { Benchmark.consume(Sitemap.Extension(alternate)) }
            Self.record("Sitemap.Alternate.init(_:)", expected: 2) {
                do throws(Sitemap.Alternate.Error) { Benchmark.consume(try Sitemap.Alternate(link)) } catch {}
            }
        }

        @Test
        func `Sitemap.URL alternates by hand`() throws {
            let location = try Sitemap.Location("https://example.com/")
            let alternates = [try IETF.BCP.`47`.Tag("de-CH"): location]
            let url = Sitemap.URL(location, alternates: alternates)
            Self.record("Sitemap.URL.init(_:modified:frequency:priority:alternates:default:extensions:)", expected: 4) {
                Benchmark.consume(Sitemap.URL(location, alternates: alternates))
            }
            Self.record("Sitemap.URL.alternates", expected: 3) {
                do throws(Sitemap.Alternate.Error) { Benchmark.consume(try url.alternates) } catch {}
            }
        }
    }
#endif
