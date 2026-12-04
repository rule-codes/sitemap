public import W3C_XML

extension Sitemaps {

    public enum Sitemap {}
}

@available(*, deprecated, renamed: "Sitemaps.Sitemap")
public typealias Sitemap = Sitemaps.Sitemap

extension Sitemaps.Sitemap {

    public static let namespace = W3C.XML.Namespace(uri: "http://www.sitemaps.org/schemas/sitemap/0.9")

    static let options = W3C.XML.Options(
        prettyPrint: false,
        includeDeclaration: true,
        escapeApostrophe: true,
        escapeQuotesInText: true
    )

    static let declaration = W3C.XML.Declaration(version: .v1_0, encoding: "UTF-8")

    static func escaped(_ text: String) -> [UInt8] {
        guard !text.isEmpty else { return [] }
        let encoded = W3C.XML.Element(name: "x", content: [.text(text)]).encode(options: options)
        return Array(encoded.dropFirst(3).dropLast(4))
    }
}
