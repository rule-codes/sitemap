extension Sitemap.Limit {

    public enum Error: Swift::Error, Hashable {

        case entries(Int)

        case bytes(Int)
    }
}
