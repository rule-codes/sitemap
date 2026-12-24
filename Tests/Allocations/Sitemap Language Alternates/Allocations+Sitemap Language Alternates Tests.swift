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
    }
#endif
