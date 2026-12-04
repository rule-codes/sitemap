extension Sitemaps.Sitemap {

    public struct Index: Sendable, Hashable {

        public let entries: [Entry]

        public let extensions: [Extension]

        public let bytes: [UInt8]

        public init(_ entries: [Index.Entry], extensions: [Extension] = []) throws(Limit.Error) {
            self.bytes = try Self.file(entries, extensions: extensions)
            self.entries = entries
            self.extensions = extensions
        }
    }
}

extension Sitemaps.Sitemap.Index {

    public init(
        extensions: [Sitemaps.Sitemap.Extension] = [],
        @Sitemaps.Sitemap.Builder<Sitemaps.Sitemap.Index.Entry> _ entries: () -> [Sitemaps.Sitemap.Index.Entry]
    ) throws(Sitemaps.Sitemap.Limit.Error) {
        let built = entries()
        self.bytes = try Self.file(built, extensions: extensions)
        self.entries = built
        self.extensions = extensions
    }

    static func file(_ entries: [Sitemaps.Sitemap.Index.Entry], extensions: [Sitemaps.Sitemap.Extension]) throws(Sitemaps.Sitemap.Limit.Error) -> [UInt8] {
        guard Sitemaps.Sitemap.Limit.entries.contains(entries.count) else { throw .entries(entries.count) }
        var writer = Sitemaps.Sitemap.Writer()
        var content = extensions.map { writer.element($0) }
        for entry in entries {
            content.append(entry.element(&writer))
        }
        let bytes = writer.document("sitemapindex", content)
        guard bytes.count <= Sitemaps.Sitemap.Limit.bytes else { throw .bytes(bytes.count) }
        return bytes
    }

    public init(parsing bytes: [UInt8]) throws(Sitemaps.Sitemap.Parse.Error) {
        let (root, scope) = try Sitemaps.Sitemap.Reader.document(bytes, root: "sitemapindex")
        var entries: [Sitemaps.Sitemap.Index.Entry] = []
        var extensions: [Sitemaps.Sitemap.Extension] = []
        for child in try Sitemaps.Sitemap.Reader.children(of: root, in: scope) {
            guard child.isSitemap else {
                guard entries.isEmpty else { throw .unexpected(child.element.name, in: root.name) }
                extensions.append(try Sitemaps.Sitemap.Reader.extension(child.element, in: child.scope))
                continue
            }
            guard child.element.name.local == "sitemap" else { throw .unexpected(child.element.name, in: root.name) }
            entries.append(try Sitemaps.Sitemap.Reader.entry(child.element, in: child.scope))
        }
        do throws(Sitemaps.Sitemap.Limit.Error) {
            try self.init(entries, extensions: extensions)
        } catch {
            throw .limit(error)
        }
    }
}
