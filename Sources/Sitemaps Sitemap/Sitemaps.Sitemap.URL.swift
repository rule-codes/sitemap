import W3C_XML

extension Sitemaps.Sitemap {

    public struct URL: Sendable, Hashable {

        public var location: Location

        public var modified: Datetime?

        public var frequency: Frequency?

        public var priority: Priority?

        public var extensions: [Extension]

        public init(
            _ location: Location,
            modified: Datetime? = nil,
            frequency: Frequency? = nil,
            priority: Priority? = nil,
            extensions: [Extension] = []
        ) {
            self.location = location
            self.modified = modified
            self.frequency = frequency
            self.priority = priority
            self.extensions = extensions
        }
    }
}

extension Sitemaps.Sitemap.URL {

    func element(_ writer: inout Sitemaps.Sitemap.Writer) -> W3C.XML.Element {
        var children = [Sitemaps.Sitemap.Writer.element("loc", location.uri.value)]
        if let modified {
            children.append(Sitemaps.Sitemap.Writer.element("lastmod", modified.description))
        }
        if let frequency {
            children.append(Sitemaps.Sitemap.Writer.element("changefreq", frequency.description))
        }
        if let priority {
            children.append(Sitemaps.Sitemap.Writer.element("priority", priority.description))
        }
        for item in extensions {
            children.append(writer.element(item))
        }
        return W3C.XML.Element(name: W3C.XML.Name(local: "url"), content: children.map { .element($0) })
    }
}
