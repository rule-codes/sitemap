#if BCP47

    public import IETF_BCP_47
    public import Sitemaps_Sitemap

    extension Sitemaps.Sitemap.URL {

        public init(
            _ location: Sitemaps.Sitemap.Location,
            modified: Sitemaps.Sitemap.Datetime? = nil,
            frequency: Sitemaps.Sitemap.Frequency? = nil,
            priority: Sitemaps.Sitemap.Priority? = nil,
            alternates: [IETF.BCP.`47`.Tag: Sitemaps.Sitemap.Location],
            default: Sitemaps.Sitemap.Location? = nil,
            extensions: [Sitemaps.Sitemap.Extension] = []
        ) {
            var links =
                alternates
                .sorted { $0.key.value < $1.key.value }
                .map { Sitemaps.Sitemap.Alternate(.tag($0.key), $0.value) }
            if let `default` {
                links.append(Sitemaps.Sitemap.Alternate(.default, `default`))
            }
            self.init(
                location,
                modified: modified,
                frequency: frequency,
                priority: priority,
                extensions: links.map(Sitemaps.Sitemap.Extension.init) + extensions
            )
        }

        public var alternates: [Sitemaps.Sitemap.Alternate] {
            get throws(Sitemaps.Sitemap.Alternate.Error) {
                var alternates: [Sitemaps.Sitemap.Alternate] = []
                for item in extensions where Sitemaps.Sitemap.Alternate.isAlternate(item) {
                    alternates.append(try Sitemaps.Sitemap.Alternate(item))
                }
                return alternates
            }
        }
    }

#endif
