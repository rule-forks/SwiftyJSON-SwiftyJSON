import Foundation

struct Document {
    var data: Data
    var options: UInt

    init(_ random: inout Random) {
        var writer = Writer(random: random)
        var text = writer.document()
        random = writer.random
        if random.chance(35) {
            for _ in 0..<random.pick([1, 1, 1, 2, 3]) { text = Self.broken(text, &random) }
        }
        let encoding: String.Encoding = random.chance(9)
            ? random.pick([.utf16, .utf16LittleEndian, .utf16BigEndian, .utf32, .utf32LittleEndian, .utf32BigEndian, .isoLatin1])
            : .utf8
        data = text.data(using: encoding) ?? Data(text.utf8)
        if random.chance(2) { data = Data([0xEF, 0xBB, 0xBF]) + data }
        if random.chance(2), !data.isEmpty {
            data[data.startIndex + random.number(0...(data.count - 1))] = UInt8(random.pick([0x80, 0xC0, 0xED, 0xFF, 0x00]))
        }
        options = random.chance(78) ? 0 : UInt(random.number(1...31))
    }

    /// The raw values of `JSONSerialization.ReadingOptions` that only Apple platforms name.
    enum Option: UInt {
        case json5 = 8
        case topLevelDictionary = 16
    }

    func without(_ option: Option) -> Document {
        var document = self
        document.options &= ~option.rawValue
        return document
    }

    var withoutMarksInside: Document {
        var document = self
        let head = Array(data.prefix(4)) + [1, 1, 1, 1]
        let (encoding, width): (String.Encoding, Int) =
            switch (head[0], head[1], head[2], head[3]) {
            case (0, 0, _, _) where head[2] == 0 || head[2] == 0xFE: (.utf32BigEndian, 4)
            case (_, _, 0, 0) where head[1] == 0 || head[1] == 0xFE: (.utf32LittleEndian, 4)
            case (0, _, _, _), (0xFE, 0xFF, _, _): (.utf16BigEndian, 2)
            case (_, 0, _, _), (0xFF, 0xFE, _, _): (.utf16LittleEndian, 2)
            default: (.utf8, 1)
            }
        guard let mark = "\u{FEFF}".data(using: encoding), let letter = "x".data(using: encoding) else { return document }
        var from = 1
        while from < document.data.count,
            let found = document.data.range(of: mark, in: (document.data.startIndex + from)..<document.data.endIndex)
        {
            let offset = found.lowerBound - document.data.startIndex
            if offset.isMultiple(of: width) {
                document.data.replaceSubrange(found, with: letter)
                from = offset + letter.count
            } else {
                from = offset + 1
            }
        }
        return document
    }

    var shown: String {
        "options \(options), \(data.count) bytes: " + String(decoding: data, as: UTF8.self).debugDescription
    }

    static let pieces = [
        ",", ":", "[", "]", "{", "}", "\"", "\\", "/", "//", "/*", "'", ".", "-", "+", "e", "0", "1", "x", "tru", "null", "NaN", "Infinity", " ", "\n", "\t",
        "\u{0B}", "\u{0}", "\u{A0}", "\u{FEFF}", "é", "\u{1F600}", "\\u", "\\ud800", ",]", ",}", "a:",
    ]

    static func broken(_ text: String, _ random: inout Random) -> String {
        var scalars = Array(text.unicodeScalars)
        let place = random.number(0...scalars.count)
        switch random.number(0...4) {
        case 0, 1: scalars.insert(contentsOf: Array(random.pick(pieces).unicodeScalars), at: place)
        case 2: scalars.removeSubrange(place..<min(scalars.count, place + random.number(1...4)))
        case 3: scalars.removeSubrange(place...)
        default:
            let end = min(scalars.count, place + random.number(1...12))
            let moved = Array(scalars[place..<end])
            scalars.insert(contentsOf: moved, at: random.number(0...scalars.count))
        }
        var broken = String.UnicodeScalarView()
        broken.append(contentsOf: scalars)
        return String(broken)
    }
}
