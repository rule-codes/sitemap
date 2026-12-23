public import ISO_8601_1

extension Sitemap {

    public enum Datetime: Sendable, Hashable {

        case date(ISO.`8601`.`1`.CalendarDate.Reduced)

        case time(ISO.`8601`.`1`.DateTime)
    }
}

extension Sitemap.Datetime {

    public init(_ date: ISO.`8601`.`1`.CalendarDate) {
        self = .date(ISO.`8601`.`1`.CalendarDate.Reduced(date))
    }

    public init(_ time: ISO.`8601`.`1`.DateTime) {
        self = .time(time)
    }
}

extension Sitemap.Datetime: CustomStringConvertible {

    public var description: String {
        switch self {
        case .date(let date): date.extended
        case .time(let time): time.description
        }
    }
}
