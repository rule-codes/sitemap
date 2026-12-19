import W3C_XML

extension Sitemap {

    struct Scope {

        var bindings: [String: W3C.XML.Namespace]

        init() {
            self.bindings = ["xml": .xml]
        }
    }
}

extension Sitemap.Scope {

    static func key(_ prefix: String?) -> String { prefix ?? "" }

    func entering(_ element: W3C.XML.Element) -> Self {
        var scope = self
        for namespace in element.namespaces {
            scope.bindings[Self.key(namespace.prefix)] = namespace
        }
        return scope
    }

    func namespace(of name: W3C.XML.Name) -> IETF.RFC.`3987`.IRI.Reference? {
        bindings[Self.key(name.prefix)]?.uri
    }

    static func free(in element: W3C.XML.Element, declared outer: Set<String> = ["xml"]) -> Set<String> {
        var declared = outer
        for namespace in element.namespaces {
            declared.insert(key(namespace.prefix))
        }
        var free: Set<String> = []
        if !declared.contains(key(element.name.prefix)) {
            free.insert(key(element.name.prefix))
        }
        for attribute in element.attributes {
            if let prefix = attribute.name.prefix, !declared.contains(prefix) {
                free.insert(prefix)
            }
        }
        for child in element.children {
            free.formUnion(Self.free(in: child, declared: declared))
        }
        return free
    }
}
