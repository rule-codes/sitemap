import W3C_XML

extension Sitemaps.Sitemap {

    enum Reader {}
}

extension Sitemaps.Sitemap.Reader {

    static func document(_ bytes: [UInt8], root local: String) throws(Sitemaps.Sitemap.Parse.Error) -> (W3C.XML.Element, Sitemaps.Sitemap.Scope) {
        guard bytes.count <= Sitemaps.Sitemap.Limit.bytes else { throw .limit(.bytes(bytes.count)) }
        let document: W3C.XML.Document
        do throws(W3C.XML.Parse.Error) {
            document = try W3C.XML.parse(bytes)
        } catch {
            throw .xml(error)
        }
        if let encoding = document.declaration?.encoding, encoding.lowercased() != "utf-8" {
            throw .encoding(encoding)
        }
        let scope = Sitemaps.Sitemap.Scope().entering(document.root)
        guard try namespace(of: document.root.name, in: scope) == Sitemaps.Sitemap.namespace.uri,
            document.root.name.local == local
        else {
            throw .unexpected(document.root.name, in: nil)
        }
        return (document.root, scope)
    }

    static func namespace(of name: W3C.XML.Name, in scope: Sitemaps.Sitemap.Scope) throws(Sitemaps.Sitemap.Parse.Error) -> String? {
        if let prefix = name.prefix, scope.bindings[prefix] == nil {
            throw .undeclared(prefix)
        }
        return scope.namespace(of: name)
    }

    static func children(of element: W3C.XML.Element, in scope: Sitemaps.Sitemap.Scope) throws(Sitemaps.Sitemap.Parse.Error) -> [Child] {
        var children: [Child] = []
        for item in element.content {
            switch item {
            case .text(let text), .cdata(let text):
                guard text.utf8.allSatisfy(isWhitespace) else { throw .text(in: element.name) }

            case .comment, .instruction:
                continue

            case .element(let child):
                let inner = scope.entering(child)
                guard let uri = try namespace(of: child.name, in: inner) else {
                    throw .unexpected(child.name, in: element.name)
                }
                children.append(Child(element: child, scope: inner, isSitemap: uri == Sitemaps.Sitemap.namespace.uri))
            }
        }
        return children
    }

    static func isWhitespace(_ byte: UInt8) -> Bool {
        byte == 0x20 || byte == 0x09 || byte == 0x0A || byte == 0x0D
    }

    static func value(_ element: W3C.XML.Element) throws(Sitemaps.Sitemap.Parse.Error) -> String {
        if let child = element.children.first {
            throw .unexpected(child.name, in: element.name)
        }
        let bytes = Array(element.textContent.utf8)
        let start = bytes.firstIndex { !isWhitespace($0) } ?? bytes.endIndex
        let end = bytes.lastIndex { !isWhitespace($0) }.map { $0 + 1 } ?? start
        return String(decoding: bytes[start..<max(start, end)], as: UTF8.self)
    }

    static func `extension`(_ element: W3C.XML.Element, in scope: Sitemaps.Sitemap.Scope) throws(Sitemaps.Sitemap.Parse.Error) -> Sitemaps.Sitemap.Extension {
        var element = element
        for prefix in Sitemaps.Sitemap.Scope.free(in: element).sorted() {
            guard let uri = scope.bindings[prefix] else { continue }
            element.namespaces.append(W3C.XML.Namespace(prefix: prefix.isEmpty ? nil : prefix, uri: uri))
        }
        do throws(Sitemaps.Sitemap.Extension.Error) {
            return try Sitemaps.Sitemap.Extension(element)
        } catch {
            throw .extension(error)
        }
    }
}

extension Sitemaps.Sitemap.Reader {

    static func url(_ element: W3C.XML.Element, in scope: Sitemaps.Sitemap.Scope) throws(Sitemaps.Sitemap.Parse.Error) -> Sitemaps.Sitemap.URL {
        let fields = try self.fields(of: element, in: scope, order: ["loc", "lastmod", "changefreq", "priority"])
        var url = Sitemaps.Sitemap.URL(try location(fields.values["loc"], in: element.name), extensions: fields.extensions)
        if let text = fields.values["lastmod"] {
            url.modified = try modified(text)
        }
        if let text = fields.values["changefreq"] {
            guard let frequency = Sitemaps.Sitemap.Frequency(text) else { throw .frequency(text) }
            url.frequency = frequency
        }
        if let text = fields.values["priority"] {
            do throws(Sitemaps.Sitemap.Priority.Error) {
                url.priority = try Sitemaps.Sitemap.Priority(text)
            } catch {
                throw .priority(error)
            }
        }
        return url
    }

    static func entry(_ element: W3C.XML.Element, in scope: Sitemaps.Sitemap.Scope) throws(Sitemaps.Sitemap.Parse.Error) -> Sitemaps.Sitemap.Index.Entry {
        let fields = try self.fields(of: element, in: scope, order: ["loc", "lastmod"])
        var entry = Sitemaps.Sitemap.Index.Entry(try location(fields.values["loc"], in: element.name), extensions: fields.extensions)
        if let text = fields.values["lastmod"] {
            entry.modified = try modified(text)
        }
        return entry
    }

    static func fields(
        of element: W3C.XML.Element,
        in scope: Sitemaps.Sitemap.Scope,
        order: [String]
    ) throws(Sitemaps.Sitemap.Parse.Error) -> (values: [String: String], extensions: [Sitemaps.Sitemap.Extension]) {
        var values: [String: String] = [:]
        var extensions: [Sitemaps.Sitemap.Extension] = []
        var stage = -1
        for child in try children(of: element, in: scope) {
            guard child.isSitemap else {
                guard stage >= 0 else { throw .missing(W3C.XML.Name(local: "loc"), in: element.name) }
                stage = order.count
                extensions.append(try self.extension(child.element, in: child.scope))
                continue
            }
            guard let position = order.firstIndex(of: child.element.name.local), position > stage else {
                throw .unexpected(child.element.name, in: element.name)
            }
            guard stage >= 0 || position == 0 else { throw .missing(W3C.XML.Name(local: "loc"), in: element.name) }
            stage = position
            values[child.element.name.local] = try value(child.element)
        }
        return (values, extensions)
    }

    static func location(_ text: String?, in parent: W3C.XML.Name) throws(Sitemaps.Sitemap.Parse.Error) -> Sitemaps.Sitemap.Location {
        guard let text else { throw .missing(W3C.XML.Name(local: "loc"), in: parent) }
        do throws(Sitemaps.Sitemap.Location.Error) {
            return try Sitemaps.Sitemap.Location(text)
        } catch {
            throw .location(error)
        }
    }

    static func modified(_ text: String) throws(Sitemaps.Sitemap.Parse.Error) -> Sitemaps.Sitemap.Datetime {
        do throws(Sitemaps.Sitemap.Datetime.Error) {
            return try Sitemaps.Sitemap.Datetime(text)
        } catch {
            throw .modified(error)
        }
    }
}
