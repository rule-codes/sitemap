public import W3C_XML

extension Sitemap.Extension {

    public enum Error: Swift::Error, Hashable {

        case undeclared(String?)

        case unqualified(W3C.XML.Name)

        case sitemap(W3C.XML.Name)
    }
}
