extension Sitemap {

    struct Scanner {

        var units: Substring.UTF8View.Iterator

        var next: UInt8?

        init(_ text: some StringProtocol) {
            self.units = Substring(text).utf8.makeIterator()
            self.next = units.next()
        }
    }
}

extension Sitemap.Scanner {

    var isAtEnd: Bool { next == nil }

    mutating func take(_ byte: UInt8) -> Bool {
        guard next == byte else { return false }
        next = units.next()
        return true
    }

    mutating func digit() -> UInt8? {
        guard let digit = next.map({ $0 &- UInt8(ascii: "0") }), digit < 10 else { return nil }
        next = units.next()
        return digit
    }

    mutating func pair() -> Int? {
        guard let tens = digit(), let ones = digit() else { return nil }
        return Int(tens) &* 10 &+ Int(ones)
    }

    mutating func year() -> Int? {
        guard let century = pair(), let year = pair() else { return nil }
        return century &* 100 &+ year
    }

    mutating func fraction() -> Int? {
        guard let tenths = digit() else { return nil }
        var nanoseconds = Int(tenths) &* 100_000_000
        var place = 10_000_000
        while let digit = digit() {
            nanoseconds &+= Int(digit) &* place
            place /= 10
        }
        return nanoseconds
    }

    mutating func designator() -> Int? {
        if take(UInt8(ascii: "Z")) { return 0 }
        let isWest = take(UInt8(ascii: "-"))
        guard isWest || take(UInt8(ascii: "+")),
            let hours = pair(), take(UInt8(ascii: ":")), let minutes = pair(), minutes < 60
        else {
            return nil
        }
        let seconds = hours &* 3_600 &+ minutes &* 60
        return isWest ? 0 &- seconds : seconds
    }
}
