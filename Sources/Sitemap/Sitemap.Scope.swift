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

    static func precedes(_ left: W3C.XML.Namespace, _ right: W3C.XML.Namespace) -> Bool {
        key(left.prefix) < key(right.prefix)
    }

    static func free(in element: W3C.XML.Element) -> Set<String> {
        var free: Set<String> = []
        undeclared(in: element) { free.insert($0) }
        return free
    }

    static func undeclared(
        in element: W3C.XML.Element,
        _ body: (String) -> Void,
        declared outer: (String) -> Bool = { $0 == "xml" }
    ) {
        func declared(_ prefix: String) -> Bool {
            element.namespaces.contains { key($0.prefix) == prefix } || outer(prefix)
        }
        let name = key(element.name.prefix)
        if !declared(name) { body(name) }
        for attribute in element.attributes {
            if let prefix = attribute.name.prefix, !declared(prefix) { body(prefix) }
        }
        for case .element(let child) in element.content {
            undeclared(in: child, body, declared: declared)
        }
    }
}
