#if BCP47

    public import IETF_BCP_47
    public import Sitemap

    extension Sitemap.Alternate {

        public enum Language: Sendable, Hashable {

            case tag(IETF.BCP.`47`.Tag)

            case `default`
        }
    }

    extension Sitemap.Alternate.Language {

        public init(_ text: some StringProtocol) throws(IETF.BCP.`47`.Error) {
            let lowercased = text.utf8.lazy.map { $0 >= 0x41 && $0 <= 0x5A ? $0 + 0x20 : $0 }
            guard !lowercased.elementsEqual("x-default".utf8) else {
                self = .default
                return
            }
            self = .tag(try IETF.BCP.`47`.Tag(text))
        }
    }

    extension Sitemap.Alternate.Language: CustomStringConvertible {

        public var description: String {
            switch self {
            case .tag(let tag): tag.value
            case .default: "x-default"
            }
        }
    }

#endif
