public import W3C_XML

extension Sitemaps.Sitemap {

    public struct Extension: Sendable, Hashable {

        public let element: W3C.XML.Element

        public init(_ element: W3C.XML.Element) throws(Error) {
            if let prefix = Sitemaps.Sitemap.Scope.free(in: element).min() {
                throw .undeclared(prefix.isEmpty ? nil : prefix)
            }
            guard let uri = Sitemaps.Sitemap.Scope().entering(element).namespace(of: element.name) else {
                throw .unqualified(element.name)
            }
            guard uri != Sitemaps.Sitemap.namespace.uri else { throw .sitemap(element.name) }
            self.init(unchecked: element)
        }

        package init(unchecked element: W3C.XML.Element) {
            var element = element
            element.namespaces.sort { Sitemaps.Sitemap.Scope.key($0.prefix) < Sitemaps.Sitemap.Scope.key($1.prefix) }
            self.element = element
        }
    }
}

extension Sitemaps.Sitemap.Extension {

    public var namespace: W3C.XML.Namespace {
        element.namespaces.first { $0.prefix == element.name.prefix } ?? W3C.XML.Namespace(prefix: element.name.prefix, uri: "")
    }
}
