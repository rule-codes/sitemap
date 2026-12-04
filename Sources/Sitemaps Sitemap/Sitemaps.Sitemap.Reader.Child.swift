import W3C_XML

extension Sitemaps.Sitemap.Reader {

    struct Child {

        let element: W3C.XML.Element

        let scope: Sitemaps.Sitemap.Scope

        let isSitemap: Bool
    }
}
