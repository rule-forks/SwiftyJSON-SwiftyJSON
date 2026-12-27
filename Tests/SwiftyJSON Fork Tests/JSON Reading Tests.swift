import Foundation
import SwiftyJSON
import Testing

@Suite struct `JSON Reading` {

    private static let numbersFoundationCaches = (Int64(-1)...12).map { NSNumber(value: $0) }

    init() { _ = Self.numbersFoundationCaches }

    private static func shown(_ read: () throws -> Any) -> String {
        do {
            return shown(try read())
        } catch {
            return "\((error as NSError).domain) \((error as NSError).code) \(error.localizedDescription)"
        }
    }

    private static func shown(_ object: Any) -> String {
        switch object {
        case let number as NSNumber:
            return "\(number is NSDecimalNumber) \(String(cString: number.objCType)) \(number.stringValue)"
        case let string as String:
            return "\(string.unicodeScalars.map(\.value))"
        case let array as [Any]:
            return "[" + array.map { shown($0) }.joined(separator: ",") + "]"
        case let dictionary as [String: Any]:
            return "{" + dictionary.keys.sorted().map { "\($0):\(shown(dictionary[$0]!))" }.joined(separator: ",") + "}"
        default:
            return "\(object is NSNull)"
        }
    }

    private static func expectFoundation(_ data: Data) {
        #expect(shown { try JSON(data: data).object } == shown { try JSONSerialization.jsonObject(with: data) })
    }

    @Test(arguments: [
        "0", "-0", "-0.0", "1", "1.0", "1.5", "0.1", "1.10", "1e2", "1e22", "1e23", "1E400", "-1e400", "1e-400",
        "5e-324", "2.2250738585072011e-308", "1234567890123456", "12345678901234567", "123456789012345678",
        "0.12345678901234", "0.123456789012345", "0.1234567890123456", "9007199254740993", "9223372036854775807",
        "9223372036854775808", "18446744073709551615", "18446744073709551616", "-9223372036854775808",
        "-9223372036854775809", "123456789012345678901234567890", "3.14159265358979323846", "01", "+1", ".5", "1.",
        "1e", "-", "0x10", "NaN",
    ])
    func `a number is the one Foundation reads`(_ number: String) {
        Self.expectFoundation(Data("[\(number)]".utf8))
    }

    @Test(arguments: [
        "", " ", "{}", "[]", "\"x\"", "1", "null", "[true,false,null]", "{\"a\":1,\"a\":2}", "[1,]", "{\"a\":1,}",
        "[1 2]", "[1]x", "[1] \n", "[tru]", "{a:1}", "['a']", "//c\n[1]", "[1]\0", "\u{FEFF}[1]", "\u{0B}[1]",
        #"["\ud800"]"#, #"["\ud83d\ude00"]"#, #"["\udc00\ud800"]"#, #"["\u0000"]"#, #"["\x"]"#, #"["\/"]"#,
        "[\"a\tb\"]", "[\"\u{7F}\"]", "[\"é\u{301}\"]", "{\"é\":1,\"e\u{301}\":2}", #"{"a":{"b":[1,{"c":"d"}]}}"#,
    ])
    func `a text reads as Foundation reads it`(_ text: String) {
        Self.expectFoundation(Data(text.utf8))
    }

    @Test(arguments: [511, 512, 513])
    func `nesting ends where Foundation ends it`(_ depth: Int) async {
        let data = Data((String(repeating: "[", count: depth) + String(repeating: "]", count: depth)).utf8)
        let (read, expected) = await withCheckedContinuation { (continuation: CheckedContinuation<(String, String), Never>) in
            // SwiftyJSON walks a nested array by recursion, and a test's own thread on macOS has a stack of 512 KB.
            let thread = Thread {
                continuation.resume(
                    returning: (
                        Self.shown { try JSON(data: data).object },
                        Self.shown { try JSONSerialization.jsonObject(with: data) }
                    )
                )
            }
            thread.stackSize = 8 << 20
            thread.start()
        }
        #expect(read == expected)
    }

    @Test(arguments: [String.Encoding.utf16, .utf16LittleEndian, .utf16BigEndian, .utf32])
    func `another encoding reads as Foundation reads it`(_ encoding: String.Encoding) throws {
        Self.expectFoundation(try #require("[1,\"é\"]".data(using: encoding)))
    }

    @Test(arguments: [[0xFF], [0xC0, 0x80], [0xED, 0xA0, 0x80]] as [[UInt8]])
    func `octets that are no UTF-8 fail as in Foundation`(_ octets: [UInt8]) {
        Self.expectFoundation(Data([0x5B, 0x22] + octets + [0x22, 0x5D]))
    }

    private static let marksOnEachPlatform = [
        ("\u{FEFF}a", "a"), ("\u{FEFF}\u{FEFF}a", "\u{FEFF}a"), ("a\u{FEFF}", "a\u{FEFF}"), ("a\u{FEFF}c", "a\u{FEFF}c"),
        (#"a\nb\#u{FEFF}c"#, "a\nb\u{FEFF}c"), ("\u{FEFF}" + #"\n"#, "\n"), ("a\u{FEFF}" + #"\n"#, "a\u{FEFF}\n"),
    ]

    #if canImport(Darwin)
        private static let marksOnThisPlatform = [
            (#"\n\#u{FEFF}a"#, "\n\u{FEFF}a"), (#"a\n\#u{FEFF}c"#, "a\n\u{FEFF}c"), (#"\\\#u{FEFF}"#, "\\\u{FEFF}"),
            (#"\ud83d\ude00\#u{FEFF}a"#, "\u{1F600}\u{FEFF}a"), (#"\uFEFFa"#, "a"),
        ]
    #else
        private static let marksOnThisPlatform = [
            (#"\n\#u{FEFF}a"#, "\na"), (#"a\n\#u{FEFF}c"#, "a\nc"), (#"\\\#u{FEFF}"#, "\\"),
            (#"\ud83d\ude00\#u{FEFF}a"#, "\u{1F600}a"), (#"\uFEFFa"#, "\u{FEFF}a"),
        ]
    #endif

    @Test(arguments: marksOnEachPlatform + marksOnThisPlatform)
    func `Foundation leaves a byte-order mark out where the README says`(_ written: String, _ read: String) throws {
        let expected = read.unicodeScalars.map(\.value)
        let array = try JSONSerialization.jsonObject(with: Data("[\"\(written)\"]".utf8)) as? [String]
        let string = array?.first?.unicodeScalars.map(\.value)
        #expect(string == expected)
        let dictionary = try JSONSerialization.jsonObject(with: Data("{\"\(written)\":1}".utf8)) as? [String: Any]
        let name = dictionary?.keys.first?.unicodeScalars.map(\.value)
        #expect(name == expected)
    }

    // By raw value, since not every platform names these: 8 is `.json5Allowed`, 16 `.topLevelDictionaryAssumed`.
    @Test(arguments: [("//c\n[1]", 8), ("{a:1}", 8), ("['a']", 8), ("\"a\":1", 16), ("\"a\":1", 20), ("", 16)] as [(String, UInt)])
    func `a text that needs an option only Foundation applies is refused`(_ text: String, _ options: UInt) {
        #expect(throws: (any Error).self) {
            try JSON(data: Data(text.utf8), options: JSONSerialization.ReadingOptions(rawValue: options))
        }
    }

    @Test func `an option reads the text by that option`() throws {
        #expect(try JSON(data: Data("1".utf8), options: .fragmentsAllowed).int == 1)
    }
}
