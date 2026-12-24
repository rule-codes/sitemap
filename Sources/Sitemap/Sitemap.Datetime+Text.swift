import ISO_8601_1

extension Sitemap.Datetime {

    public init(_ text: some StringProtocol) throws(Error) {
        var scanner = Sitemap.Datetime.Scanner(text)
        guard let year = scanner.digits(4) else { throw .form(String(text)) }
        guard scanner.take(UInt8(ascii: "-")) else {
            guard scanner.isAtEnd else { throw .form(String(text)) }
            self = .date(try Self.reduced(year: year))
            return
        }
        guard let month = scanner.digits(2) else { throw .form(String(text)) }
        guard scanner.take(UInt8(ascii: "-")) else {
            guard scanner.isAtEnd else { throw .form(String(text)) }
            self = .date(try Self.reduced(year: year, month: month))
            return
        }
        guard let day = scanner.digits(2) else { throw .form(String(text)) }
        guard scanner.take(UInt8(ascii: "T")) else {
            guard scanner.isAtEnd else { throw .form(String(text)) }
            self = .date(try Self.reduced(year: year, month: month, day: day))
            return
        }
        guard let hour = scanner.digits(2), scanner.take(UInt8(ascii: ":")), let minute = scanner.digits(2) else {
            throw .form(String(text))
        }
        var second = 0
        var nanoseconds = 0
        if scanner.take(UInt8(ascii: ":")) {
            guard let value = scanner.digits(2) else { throw .form(String(text)) }
            second = value
            if scanner.take(UInt8(ascii: ".")) {
                guard let fraction = scanner.fraction() else { throw .form(String(text)) }
                nanoseconds = fraction
            }
        }
        guard let offsetSeconds = scanner.designator(), scanner.isAtEnd else { throw .form(String(text)) }
        let offset: ISO.`8601`.`1`.Timezone.Offset
        do throws(ISO.`8601`.`1`.Timezone.Offset.Error) {
            offset = try ISO.`8601`.`1`.Timezone.Offset(seconds: offsetSeconds)
        } catch {
            throw .offset(error)
        }
        do throws(ISO.`8601`.`1`.DateTime.Error) {
            self = .time(
                try ISO.`8601`.`1`.DateTime(
                    year: year,
                    month: month,
                    day: day,
                    hour: hour,
                    minute: minute,
                    second: second,
                    nanoseconds: nanoseconds,
                    offset: offset
                )
            )
        } catch {
            throw .time(error)
        }
    }

    private static func reduced(
        year: Int,
        month: Int? = nil,
        day: Int? = nil
    ) throws(Error) -> ISO.`8601`.`1`.CalendarDate.Reduced {
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            return try ISO.`8601`.`1`.CalendarDate.Reduced(year: year, month: month, day: day)
        } catch {
            throw .date(error)
        }
    }
}
