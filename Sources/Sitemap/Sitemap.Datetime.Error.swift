public import ISO_8601_1

extension Sitemap.Datetime {

    public enum Error: Swift::Error, Equatable {

        case form(String)

        case date(ISO.`8601`.`1`.CalendarDate.Error)

        case time(ISO.`8601`.`1`.DateTime.Error)

        case offset(ISO.`8601`.`1`.Timezone.Offset.Error)
    }
}

extension Sitemap.Datetime.Error: Swift.Hashable {}
