extension Sitemaps.Sitemap {

    public struct URLSet: Sendable, Hashable {

        public let urls: [URL]

        public let extensions: [Extension]

        public let bytes: [UInt8]

        public init(_ urls: [URL], extensions: [Extension] = []) throws(Limit.Error) {
            self.bytes = try Self.file(urls, extensions: extensions)
            self.urls = urls
            self.extensions = extensions
        }
    }
}

extension Sitemaps.Sitemap.URLSet {

    public init(
        extensions: [Sitemaps.Sitemap.Extension] = [],
        @Sitemaps.Sitemap.Builder<Sitemaps.Sitemap.URL> _ urls: () -> [Sitemaps.Sitemap.URL]
    ) throws(Sitemaps.Sitemap.Limit.Error) {
        let built = urls()
        self.bytes = try Self.file(built, extensions: extensions)
        self.urls = built
        self.extensions = extensions
    }

    static func file(_ urls: [Sitemaps.Sitemap.URL], extensions: [Sitemaps.Sitemap.Extension]) throws(Sitemaps.Sitemap.Limit.Error) -> [UInt8] {
        guard Sitemaps.Sitemap.Limit.entries.contains(urls.count) else { throw .entries(urls.count) }
        var writer = Sitemaps.Sitemap.Writer()
        var content = extensions.map { writer.element($0) }
        for url in urls {
            content.append(url.element(&writer))
        }
        let bytes = writer.document("urlset", content)
        guard bytes.count <= Sitemaps.Sitemap.Limit.bytes else { throw .bytes(bytes.count) }
        return bytes
    }

    public init(parsing bytes: [UInt8]) throws(Sitemaps.Sitemap.Parse.Error) {
        let (root, scope) = try Sitemaps.Sitemap.Reader.document(bytes, root: "urlset")
        var urls: [Sitemaps.Sitemap.URL] = []
        var extensions: [Sitemaps.Sitemap.Extension] = []
        for child in try Sitemaps.Sitemap.Reader.children(of: root, in: scope) {
            guard child.isSitemap else {
                guard urls.isEmpty else { throw .unexpected(child.element.name, in: root.name) }
                extensions.append(try Sitemaps.Sitemap.Reader.extension(child.element, in: child.scope))
                continue
            }
            guard child.element.name.local == "url" else { throw .unexpected(child.element.name, in: root.name) }
            urls.append(try Sitemaps.Sitemap.Reader.url(child.element, in: child.scope))
        }
        do throws(Sitemaps.Sitemap.Limit.Error) {
            try self.init(urls, extensions: extensions)
        } catch {
            throw .limit(error)
        }
    }
}
