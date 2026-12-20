import W3C_XML

extension Sitemap {

    struct Writer {

        var namespaces: [W3C.XML.Namespace] = [Sitemap.namespace]
    }
}

extension Sitemap.Writer {

    mutating func element(_ extension: Sitemap.Extension) -> W3C.XML.Element {
        var element = `extension`.element
        var bound: [String: W3C.XML.Namespace] = [:]
        for namespace in namespaces {
            if let prefix = namespace.prefix, bound[prefix] == nil { bound[prefix] = namespace }
        }
        element.namespaces = element.namespaces.filter { namespace in
            guard let prefix = namespace.prefix else { return true }
            if let existing = bound[prefix] {
                return existing.uri != namespace.uri
            }
            namespaces.append(namespace)
            bound[prefix] = namespace
            return false
        }
        return element
    }

    static func element(_ local: String, _ text: String) -> W3C.XML.Element {
        W3C.XML.Element(name: W3C.XML.Name(local: local), content: [.text(text)])
    }

    func document(_ local: String, _ content: [W3C.XML.Element]) -> [UInt8] {
        let root = W3C.XML.Element(
            name: W3C.XML.Name(local: local),
            content: content.map { .element($0) },
            namespaces: namespaces
        )
        return W3C.XML.Document(declaration: Sitemap.declaration, root: root).encode(options: Sitemap.options)
    }
}
