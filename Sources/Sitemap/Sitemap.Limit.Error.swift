public import W3C_XML

extension Sitemap.Limit {

    public enum Error: Swift::Error, Hashable {

        case entries(Int)

        case bytes(Int)

        case xml(W3C.XML.Encode.Error)
    }
}
