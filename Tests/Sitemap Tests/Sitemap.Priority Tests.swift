import Testing

@testable import Sitemap

enum `Sitemap.Priority Tests` {}

extension `Sitemap.Priority Tests` {
    @Suite
    struct `Priority` {
        @Test(arguments: [("0.8", "0.8"), ("1", "1.0"), ("0", "0.0"), ("0.50", "0.5"), ("+.25", "0.25"), ("-0.0", "0.0"), ("1.000", "1.0"), ("00.125", "0.125")])
        func `decimals from 0 to 1 are written canonically`(_ text: String, _ written: String) throws {
            #expect(try Sitemap.Priority(text).description == written)
        }

        @Test(arguments: ["1.01", "-0.1", "2"])
        func `values outside 0 to 1 are refused`(_ text: String) {
            #expect(throws: Sitemap.Priority.Error.range(text)) {
                _ = try Sitemap.Priority(text)
            }
        }

        @Test(arguments: ["", ".", "0.5.", "1e-1", "0,5", " 0.5", "abc"])
        func `text that is not a decimal is refused`(_ text: String) {
            #expect(throws: Sitemap.Priority.Error.decimal(text)) {
                _ = try Sitemap.Priority(text)
            }
        }

        @Test
        func `at most eighteen fraction digits are kept`() throws {
            #expect(try Sitemap.Priority("0." + String(repeating: "1", count: 18)).description.count == 20)
            #expect(throws: Sitemap.Priority.Error.scale("0." + String(repeating: "1", count: 19))) {
                _ = try Sitemap.Priority("0." + String(repeating: "1", count: 19))
            }
        }

        @Test
        func `a double is taken at its shortest decimal`() throws {
            #expect(try Sitemap.Priority(0.8).description == "0.8")
            #expect(try Sitemap.Priority(0.00001).description == "0.00001")
            #expect(try Sitemap.Priority(1.5e-7).description == "0.00000015")
            #expect(throws: Sitemap.Priority.Error.range("1.5")) {
                _ = try Sitemap.Priority(1.5)
            }
        }

        @Test
        func `priorities order by value`() throws {
            #expect(try Sitemap.Priority("0.25") < Sitemap.Priority("0.3"))
            #expect(try Sitemap.Priority("0.30") == Sitemap.Priority("0.3"))
            #expect(try Sitemap.Priority("1") > Sitemap.Priority("0.999"))
        }

        @Test(arguments: ["-1", "1.000000000000000001", "10", "11", "100000000000000000000000000000", "-0.000000000000000001"])
        func `values just or far outside 0 to 1 are refused`(_ text: String) {
            #expect(throws: Sitemap.Priority.Error.range(text)) {
                _ = try Sitemap.Priority(text)
            }
        }

        @Test(arguments: ["+", "-", "+-1", "-+1", "1.5x", "/", ":"])
        func `a sign or a stray character is no decimal`(_ text: String) {
            #expect(throws: Sitemap.Priority.Error.decimal(text)) {
                _ = try Sitemap.Priority(text)
            }
        }

        @Test
        func `a point needs digits on one side only`() throws {
            #expect(try Sitemap.Priority("1.").description == "1.0")
            #expect(try Sitemap.Priority(".5").description == "0.5")
        }

        @Test
        func `the smallest and the largest fraction are written in full`() throws {
            let smallest = "0." + String(repeating: "0", count: 17) + "1"
            let largest = "0." + String(repeating: "9", count: 18)
            #expect(try Sitemap.Priority(smallest).description == smallest)
            #expect(try Sitemap.Priority(largest).description == largest)
            #expect(try Sitemap.Priority(largest) < Sitemap.Priority("1"))
            #expect(try Sitemap.Priority("0") < Sitemap.Priority(smallest))
        }

        @Test
        func `zeros after the eighteenth digit are dropped and count for no digit`() throws {
            let zeros = String(repeating: "0", count: 30)
            #expect(try Sitemap.Priority("0.5" + zeros) == Sitemap.Priority("0.5"))
            #expect(throws: Sitemap.Priority.Error.scale("0." + zeros + "1")) {
                _ = try Sitemap.Priority("0." + zeros + "1")
            }
        }

        @Test
        func `a priority is not before itself`() throws {
            let half = try Sitemap.Priority("0.5")
            #expect(!(half < half))
        }

        @Test
        func `the ends of the doubles from 0 to 1 are taken`() throws {
            #expect(try Sitemap.Priority(0.0).description == "0.0")
            #expect(try Sitemap.Priority(-0.0).description == "0.0")
            #expect(try Sitemap.Priority(1.0).description == "1.0")
            #expect(try Sitemap.Priority(1e-18).description == "0." + String(repeating: "0", count: 17) + "1")
        }

        @Test(arguments: [-1e-7, -1.5e-7, -0.5, 1.5, 1e16, 1.0.nextUp, -.leastNonzeroMagnitude, .greatestFiniteMagnitude])
        func `a double outside 0 to 1 is refused`(_ value: Double) {
            #expect(throws: Sitemap.Priority.Error.range(value.description)) {
                _ = try Sitemap.Priority(value)
            }
        }

        @Test
        func `a double with no finite value is no decimal`() {
            #expect(throws: Sitemap.Priority.Error.decimal("inf")) { _ = try Sitemap.Priority(Double.infinity) }
            #expect(throws: Sitemap.Priority.Error.decimal("-inf")) { _ = try Sitemap.Priority(-Double.infinity) }
            #expect(throws: Sitemap.Priority.Error.decimal("nan")) { _ = try Sitemap.Priority(Double.nan) }
        }

        @Test
        func `a double too small for eighteen digits is refused with its decimal`() {
            #expect(throws: Sitemap.Priority.Error.scale("0." + String(repeating: "0", count: 18) + "1")) {
                _ = try Sitemap.Priority(1e-19)
            }
            #expect(throws: Sitemap.Priority.Error.scale("0." + String(repeating: "0", count: 323) + "5")) {
                _ = try Sitemap.Priority(Double.leastNonzeroMagnitude)
            }
        }
    }
}
