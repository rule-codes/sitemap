#if BCP47

    public import IETF_BCP_47
    public import Sitemaps_Sitemap
    public import W3C_XML

    extension Sitemaps.Sitemap.Alternate {

        public enum Error: Swift::Error, Sendable, Equatable {

            case link(W3C.XML.Name)

            case missing(String)

            case language(IETF.BCP.`47`.Error)

            case location(Sitemaps.Sitemap.Location.Error)
        }
    }

#endif
