struct Writer {
    var random: Random

    mutating func document() -> String {
        if random.chance(2) {
            let depth = random.pick([2, 30, 128, 129, 511, 512, 513, 600])
            let object = random.chance(30)
            let open = object ? "{\"a\":" : "["
            let inner = object ? "1" : ""
            return String(repeating: open, count: depth) + inner + String(repeating: object ? "}" : "]", count: depth)
        }
        let top: String
        switch random.number(0...19) {
        case 0...8: top = object(depth: 0)
        case 9...17: top = array(depth: 0)
        default: top = value(depth: 4)
        }
        return space() + top + space()
    }

    private mutating func space() -> String {
        random.chance(75) ? "" : random.pick([" ", "  ", "\n", "\t", "\r\n", " \n "])
    }

    private mutating func object(depth: Int) -> String {
        var names: [String] = []
        let members = (0..<random.number(0...5)).map { _ in
            let name = !names.isEmpty && random.chance(8) ? random.pick(names) : string()
            names.append(name)
            return space() + name + space() + ":" + space() + value(depth: depth + 1) + space()
        }
        return "{" + members.joined(separator: ",") + "}"
    }

    private mutating func array(depth: Int) -> String {
        let count = random.chance(2) ? random.number(20...60) : random.number(0...5)
        return "[" + (0..<count).map { _ in space() + value(depth: depth + 1) + space() }.joined(separator: ",") + "]"
    }

    private mutating func value(depth: Int) -> String {
        switch random.number(0...(depth > 3 ? 13 : 19)) {
        case 0: return "null"
        case 1: return random.pick(["true", "false"])
        case 2...7: return number()
        case 8...13: return string()
        case 14...16: return array(depth: depth)
        default: return object(depth: depth)
        }
    }

    private mutating func digits(_ count: Int) -> String {
        String((0..<count).map { _ in Character(Unicode.Scalar(UInt8(48 + random.number(0...9)))) })
    }

    private mutating func number() -> String {
        if random.chance(30) {
            return random.pick([
                "0", "-0", "-0.0", "0.0", "1", "-1", "0.1", "1.0", "1.10", "1e2", "1E+2", "1e-2", "1e22", "1e23", "1e308", "1e309", "-1e400", "1e-400", "5e-324",
                "2.2250738585072011e-308", "127", "128", "255", "256", "32767", "32768", "65536", "2147483647", "2147483648", "4294967296", "9007199254740993",
                "9223372036854775807", "9223372036854775808", "-9223372036854775808", "-9223372036854775809", "18446744073709551615", "18446744073709551616",
                "3.14159265358979323846", "0.1234567890123456", "1234567890123456", "12345678901234567",
            ])
        }
        var text = random.chance(30) ? "-" : ""
        let length = random.pick([1, 1, 2, 3, 5, 8, 10, 15, 16, 17, 19, 20, 25, 40])
        text += String(Character(Unicode.Scalar(UInt8(49 + random.number(0...8))))) + digits(length - 1)
        if random.chance(30) { text += "." + digits(random.pick([1, 2, 3, 8, 15, 17, 30])) }
        if random.chance(15) { text += random.pick(["e", "E"]) + random.pick(["", "+", "-"]) + digits(random.pick([1, 1, 2, 3])) }
        return text
    }

    private mutating func string() -> String {
        let pieces = [
            "a", "b", "key", "1", "true", "yes", "Y", "t", "null", " ", "é", "e\u{301}", "日本", "\u{1F600}", "%20", "http://a.b/c?d=e#f", "\\\"", "\\\\", "\\/", "\\b", "\\f", "\\n",
            "\\r", "\\t", "\\u0041", "\\u00e9", "\\u2028", "\\u0000", "\\uFFFF", "\\ud83d\\ude00", "\u{7F}", "\u{2029}", "\u{FEFF}", "3.5", "-7", "1e3",
        ]
        var text = (0..<random.number(0...4)).map { _ in random.pick(pieces) }.joined()
        if random.chance(1) { text += random.pick(["\\ud800", "\\udc00", "\\udc00\\ud800", "\\x41", "\\u12", "\t", "\u{1}"]) }
        if random.chance(1) { text = String(repeating: "long ", count: random.number(20...300)) }
        return "\"" + text + "\""
    }
}
