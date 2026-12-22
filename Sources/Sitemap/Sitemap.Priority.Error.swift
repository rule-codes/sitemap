extension Sitemap.Priority {

    public enum Error: Swift::Error, Hashable {

        case decimal(String)

        case range(String)

        case scale(String)
    }
}
