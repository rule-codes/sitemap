#if BCP47

    public import Sitemaps_Sitemap
    import W3C_XML

    extension Sitemaps.Sitemap.Extension {

        public init(_ alternate: Sitemaps.Sitemap.Alternate) {
            self.init(
                unchecked: W3C.XML.Element(
                    name: W3C.XML.Name(local: "link", prefix: Sitemaps.Sitemap.Alternate.namespace.prefix),
                    attributes: [
                        W3C.XML.Attribute(name: "rel", value: "alternate"),
                        W3C.XML.Attribute(name: "hreflang", value: alternate.language.description),
                        W3C.XML.Attribute(name: "href", value: alternate.location.uri.value),
                    ],
                    namespaces: [Sitemaps.Sitemap.Alternate.namespace]
                )
            )
        }
    }

#endif
