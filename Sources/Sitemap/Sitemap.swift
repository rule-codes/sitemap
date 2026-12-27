public import W3C_XML

public enum Sitemap {}

extension Sitemap {

    public static let namespace = W3C.XML.Namespace(uri: "http://www.sitemaps.org/schemas/sitemap/0.9")

    static let options = W3C.XML.Options(
        prettyPrint: false,
        includeDeclaration: true,
        escapeApostrophe: true,
        escapeQuotesInText: true
    )

    static let declaration = W3C.XML.Declaration(version: .v1_0, encoding: "UTF-8")

    static func escapedLength(of text: String) -> Int {
        text.utf8.reduce(0) { length, byte in
            switch byte {
            case UInt8(ascii: "&"): length &+ 5
            case UInt8(ascii: "'"), UInt8(ascii: "\""): length &+ 6
            case UInt8(ascii: "<"), UInt8(ascii: ">"): length &+ 4
            default: length &+ 1
            }
        }
    }
}
