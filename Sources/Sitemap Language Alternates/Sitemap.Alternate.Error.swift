#if BCP47

    public import IETF_BCP_47
    public import Sitemap
    public import W3C_XML

    extension Sitemap.Alternate {

        public enum Error: Swift::Error, Hashable {

            case link(W3C.XML.Name)

            case missing(String)

            case language(IETF.BCP.`47`.Error)

            case form(IETF.BCP.`47`.Tag)

            case location(Sitemap.Location.Error)
        }
    }

#endif
