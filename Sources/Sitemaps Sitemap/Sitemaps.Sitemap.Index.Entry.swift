import W3C_XML

extension Sitemaps.Sitemap.Index {

    public struct Entry: Sendable, Hashable {

        public var location: Sitemaps.Sitemap.Location

        public var modified: Sitemaps.Sitemap.Datetime?

        public var extensions: [Sitemaps.Sitemap.Extension]

        public init(
            _ location: Sitemaps.Sitemap.Location,
            modified: Sitemaps.Sitemap.Datetime? = nil,
            extensions: [Sitemaps.Sitemap.Extension] = []
        ) {
            self.location = location
            self.modified = modified
            self.extensions = extensions
        }
    }
}

extension Sitemaps.Sitemap.Index.Entry {

    func element(_ writer: inout Sitemaps.Sitemap.Writer) -> W3C.XML.Element {
        var children = [Sitemaps.Sitemap.Writer.element("loc", location.uri.value)]
        if let modified {
            children.append(Sitemaps.Sitemap.Writer.element("lastmod", modified.description))
        }
        for item in extensions {
            children.append(writer.element(item))
        }
        return W3C.XML.Element(name: W3C.XML.Name(local: "sitemap"), content: children.map { .element($0) })
    }
}
