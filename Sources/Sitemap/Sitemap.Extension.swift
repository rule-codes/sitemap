public import W3C_XML

extension Sitemap {

    public struct Extension: Sendable, Hashable {

        public let element: W3C.XML.Element

        public init(_ element: W3C.XML.Element) throws(Error) {
            var least: String?
            Sitemap.Scope.undeclared(in: element) { prefix in
                if least.map({ prefix < $0 }) ?? true { least = prefix }
            }
            if let least {
                throw .undeclared(least.isEmpty ? nil : least)
            }
            let key = Sitemap.Scope.key(element.name.prefix)
            let declared = element.namespaces.last { Sitemap.Scope.key($0.prefix) == key }
            guard let uri = (declared ?? .xml).uri else {
                throw .unqualified(element.name)
            }
            guard uri != Sitemap.namespace.uri else { throw .sitemap(element.name) }
            self.init(unchecked: element)
        }

        package init(unchecked element: W3C.XML.Element) {
            var element = element
            let namespaces = element.namespaces
            if !zip(namespaces, namespaces.dropFirst()).allSatisfy({ !Sitemap.Scope.precedes($1, $0) }) {
                element.namespaces.sort(by: Sitemap.Scope.precedes)
            }
            self.element = element
        }
    }
}

extension Sitemap.Extension {

    public var namespace: W3C.XML.Namespace {
        element.namespaces.first { $0.prefix == element.name.prefix } ?? W3C.XML.Namespace(prefix: element.name.prefix, uri: nil)
    }
}
