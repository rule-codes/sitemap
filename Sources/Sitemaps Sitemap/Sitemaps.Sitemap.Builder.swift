extension Sitemaps.Sitemap {

    @resultBuilder
    public enum Builder<Element> {

        public static func buildExpression(_ element: Element) -> [Element] { [element] }

        public static func buildExpression(_ elements: [Element]) -> [Element] { elements }

        public static func buildBlock(_ components: [Element]...) -> [Element] { joined(components) }

        public static func buildOptional(_ component: [Element]?) -> [Element] { component ?? [] }

        public static func buildEither(first component: [Element]) -> [Element] { component }

        public static func buildEither(second component: [Element]) -> [Element] { component }

        public static func buildArray(_ components: [[Element]]) -> [Element] { joined(components) }

        public static func buildLimitedAvailability(_ component: [Element]) -> [Element] { component }
    }
}

extension Sitemaps.Sitemap.Builder {

    private static func joined(_ components: [[Element]]) -> [Element] {
        guard components.count != 1 else { return components[0] }
        var result: [Element] = []
        result.reserveCapacity(components.reduce(0) { $0 + $1.count })
        for component in components {
            result.append(contentsOf: component)
        }
        return result
    }
}
