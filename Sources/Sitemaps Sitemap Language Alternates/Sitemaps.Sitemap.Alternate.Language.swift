#if BCP47

    public import IETF_BCP_47
    public import Sitemaps_Sitemap

    extension Sitemaps.Sitemap.Alternate {

        public enum Language: Sendable, Hashable {

            case tag(IETF.BCP.`47`.Tag)

            case `default`
        }
    }

    extension Sitemaps.Sitemap.Alternate.Language {

        public init(_ text: some StringProtocol) throws(IETF.BCP.`47`.Error) {
            guard text.lowercased() != "x-default" else {
                self = .default
                return
            }
            self = .tag(try IETF.BCP.`47`.Tag(text))
        }
    }

    extension Sitemaps.Sitemap.Alternate.Language: CustomStringConvertible {

        public var description: String {
            switch self {
            case .tag(let tag): tag.value
            case .default: "x-default"
            }
        }
    }

#endif
