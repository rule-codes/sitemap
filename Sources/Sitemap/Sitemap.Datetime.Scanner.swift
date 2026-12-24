extension Sitemap.Datetime {

    struct Scanner {

        var units: Substring.UTF8View

        init(_ text: some StringProtocol) {
            self.units = Substring(text).utf8
        }
    }
}

extension Sitemap.Datetime.Scanner {

    var isAtEnd: Bool { units.isEmpty }

    mutating func take(_ byte: UInt8) -> Bool {
        guard units.first == byte else { return false }
        units.removeFirst()
        return true
    }

    var digit: Int? {
        guard let byte = units.first, byte >= UInt8(ascii: "0"), byte <= UInt8(ascii: "9") else { return nil }
        return Int(byte - UInt8(ascii: "0"))
    }

    mutating func digits(_ count: Int) -> Int? {
        var value = 0
        for _ in 0..<count {
            guard let digit else { return nil }
            value = value * 10 + digit
            units.removeFirst()
        }
        return value
    }

    mutating func fraction() -> Int? {
        var nanoseconds = 0
        var count = 0
        while let digit {
            if count < 9 {
                nanoseconds = nanoseconds * 10 + digit
            }
            count += 1
            units.removeFirst()
        }
        guard count > 0 else { return nil }
        for _ in min(count, 9)..<9 {
            nanoseconds *= 10
        }
        return nanoseconds
    }

    mutating func designator() -> Int? {
        if take(UInt8(ascii: "Z")) { return 0 }
        let sign: Int
        if take(UInt8(ascii: "+")) {
            sign = 1
        } else if take(UInt8(ascii: "-")) {
            sign = -1
        } else {
            return nil
        }
        guard let hours = digits(2), take(UInt8(ascii: ":")), let minutes = digits(2), minutes < 60 else {
            return nil
        }
        return sign * (hours * 3_600 + minutes * 60)
    }
}
