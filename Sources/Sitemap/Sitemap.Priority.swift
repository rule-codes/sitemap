extension Sitemap {

    public struct Priority: Sendable, Hashable {

        let parts: UInt64

        private init(unchecked parts: UInt64) {
            self.parts = parts
        }
    }
}

extension Sitemap.Priority {

    public static let maximumScale = 18

    static let whole: UInt64 = 1_000_000_000_000_000_000

    public init(_ text: some StringProtocol) throws(Error) {
        var scanner = Sitemap.Scanner(text)
        let isNegative = scanner.take(UInt8(ascii: "-"))
        if !isNegative { _ = scanner.take(UInt8(ascii: "+")) }
        var hasDigits = false
        var integer: UInt64 = 0
        while let digit = scanner.digit() {
            hasDigits = true
            integer = min(integer &* 10 &+ UInt64(digit), 2)
        }
        var fraction: UInt64 = 0
        var isTooLong = false
        if scanner.take(UInt8(ascii: ".")) {
            var place = Self.whole / 10
            while let digit = scanner.digit() {
                hasDigits = true
                if place == 0, digit > 0 { isTooLong = true }
                fraction &+= UInt64(digit) &* place
                place /= 10
            }
        }
        guard hasDigits, scanner.isAtEnd else { throw .decimal(String(text)) }
        guard !isTooLong else { throw .scale(String(text)) }
        let parts = integer &* Self.whole &+ fraction
        guard parts <= (isNegative ? 0 : Self.whole) else { throw .range(String(text)) }
        self.init(unchecked: parts)
    }

    public init(_ value: Double) throws(Error) {
        let text = value.description
        guard value.isFinite else { throw .decimal(text) }
        guard value >= 0, value <= 1 else { throw .range(text) }
        var scanner = Sitemap.Scanner(Substring(text.utf8.drop { $0 != UInt8(ascii: "-") }.dropFirst()))
        var exponent = 0
        while let digit = scanner.digit() {
            exponent = exponent &* 10 &+ Int(digit)
        }
        guard exponent > 0 else {
            try self.init(text)
            return
        }
        let digits = String(decoding: text.utf8.prefix { $0 != UInt8(ascii: "e") }.filter { $0 != UInt8(ascii: ".") }, as: UTF8.self)
        try self.init("0." + String(repeating: "0", count: max(0, exponent &- 1)) + digits)
    }
}

extension Sitemap.Priority: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.parts < rhs.parts }
}

extension Sitemap.Priority: CustomStringConvertible {

    public var description: String {
        guard parts < Self.whole else { return "1.0" }
        guard parts > 0 else { return "0.0" }
        var digits = parts
        var one = Self.whole
        while digits % 10 == 0 {
            digits /= 10
            one /= 10
        }
        return "0." + Substring(String(one &+ digits).utf8.dropFirst())
    }
}
