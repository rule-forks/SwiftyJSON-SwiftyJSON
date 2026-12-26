import Foundation
import SwiftyJSON

enum Reading {
    static func described(_ error: any Error) -> String {
        let error = error as NSError
        // Of several numbers too large to hold, Foundation names one by the order of a dictionary.
        let shown = "\(error.domain) \(error.code) \(error.localizedDescription) \(error.userInfo.keys.sorted().map { "\($0)=\(error.userInfo[$0]!)" })"
        return shown.replacing(#/Number \S+ is not representable/#, with: "Number is not representable")
    }

    static func scalars(_ text: String) -> String { "\(text.unicodeScalars.map(\.value))" }

    static func object(_ object: Any) -> String {
        switch object {
        case let number as NSNumber:
            return "\(number is NSDecimalNumber) \(String(cString: number.objCType)) \(number.stringValue)"
        case let string as String:
            return scalars(string)
        case let array as [Any]:
            return "[" + array.map { Self.object($0) }.joined(separator: ",") + "]"
        case let dictionary as [String: Any]:
            return "{" + dictionary.keys.sorted { $0.unicodeScalars.lexicographicallyPrecedes($1.unicodeScalars) }
                .map { "\(scalars($0)):\(Self.object(dictionary[$0]!))" }.joined(separator: ",") + "}"
        default:
            return "\(object is NSNull)"
        }
    }

    static func read(_ document: Document) throws -> JSON {
        do {
            return try JSON(data: document.data, options: JSONSerialization.ReadingOptions(rawValue: document.options))
        } catch {
            throw Said(described(error))
        }
    }

    struct Said: Error, CustomStringConvertible {
        let description: String
        init(_ description: String) { self.description = description }
    }

    static func value(_ json: JSON) -> String {
        "\(json.type) " + object(json.object) + " error \(json.error.map { "\($0.errorCode)" } ?? "-")"
    }

    static func typed(_ json: JSON, _ count: inout Int) -> String {
        count += 1
        guard count < 60 else { return "…" }
        var parts = ["\(json.type) exists \(json.exists())"]
        parts.append("\(String(describing: json.bool)) \(json.boolValue) \(String(describing: json.int)) \(json.intValue)")
        parts.append("\(String(describing: json.uInt)) \(json.uIntValue) \(String(describing: json.double?.bitPattern)) \(json.doubleValue.bitPattern)")
        parts.append("\(String(describing: json.float?.bitPattern)) \(json.floatValue.bitPattern) \(String(describing: json.int8)) \(json.uInt8Value)")
        parts.append("\(String(describing: json.int16)) \(json.uInt16Value) \(String(describing: json.int32)) \(json.uInt32Value)")
        parts.append("\(String(describing: json.int64)) \(json.int64Value) \(String(describing: json.uInt64)) \(json.uInt64Value)")
        parts.append("\(json.number.map { object($0) } ?? "-") \(object(json.numberValue))")
        parts.append("\(json.string.map(scalars) ?? "-") \(scalars(json.stringValue)) \(json.url?.absoluteString ?? "-") \(json.null == nil)")
        parts.append("\(json.array?.count ?? -1) \(json.arrayValue.count) \(json.dictionary?.count ?? -1) \(json.arrayObject?.count ?? -1)")
        parts.append("\(json["a"].error?.errorCode ?? 0) \(json[0].error?.errorCode ?? 0) \(json[99].type) \(json["a", 0, "key"].type)")
        for element in json.arrayValue { parts.append(typed(element, &count)) }
        for (name, element) in json.dictionaryValue.sorted(by: { $0.key.unicodeScalars.lexicographicallyPrecedes($1.key.unicodeScalars) }) {
            parts.append(scalars(name) + " " + typed(element, &count))
        }
        return parts.joined(separator: "; ")
    }

    static func written(_ json: JSON) -> String {
        var parts: [String] = []
        for options: JSONSerialization.WritingOptions in [[.sortedKeys], [.sortedKeys, .prettyPrinted]] {
            do {
                parts.append(scalars(String(decoding: try json.rawData(options: options), as: UTF8.self)))
            } catch {
                parts.append(described(error))
            }
            parts.append(json.rawString(options: options).map(scalars) ?? "-")
        }
        parts.append(json.rawString(.utf16, options: [.sortedKeys]).map(scalars) ?? "-")
        let lines = json.description.split(separator: "\n").map { $0.hasSuffix(",") ? String($0.dropLast()) : String($0) }
        parts.append(scalars(lines.sorted().joined(separator: "\n")))
        let cast = json.rawString([.castNilToNSNull: true, .jsonSerialization: JSONSerialization.WritingOptions.sortedKeys])
        parts.append(cast.map { "\($0.unicodeScalars.map(\.value).sorted())" } ?? "-")
        return parts.joined(separator: "\n")
    }

    static func worked(_ json: JSON) -> String {
        var parts = ["\(json == json) \(json < json) \(json <= json) \(json > JSON(1)) \(json == JSON("a"))"]
        var merged = json
        do {
            try merged.merge(with: json)
            parts.append(value(merged))
        } catch {
            parts.append(described(error))
        }
        var changed = json
        changed["a"] = "set"
        changed[0] = 7
        parts.append(value(changed))
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            let text = try encoder.encode(json)
            parts.append(scalars(String(decoding: text, as: UTF8.self)))
            parts.append(value(try JSONDecoder().decode(JSON.self, from: text)))
        } catch {
            parts.append(described(error))
        }
        return parts.joined(separator: "\n")
    }
}
