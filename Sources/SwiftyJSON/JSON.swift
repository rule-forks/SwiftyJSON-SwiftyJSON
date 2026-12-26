//  Copyright (c) 2014 - 2017 Ruoyu Fu, Pinglin Tang
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.

public import Foundation
import IETF_RFC_8259
import IETF_RFC_8259_Foundation_Integration

public struct JSON {
    public init(data: Data, options opt: JSONSerialization.ReadingOptions = []) throws {
        #if canImport(Darwin)
            if opt.isEmpty, let object = IETF.RFC.`8259`.Value.foundation(text: data) {
                self.init(jsonObject: object)
            } else {
                self.init(jsonObject: try JSONSerialization.jsonObject(with: data, options: opt))
            }
        #else
            self.init(jsonObject: try IETF.RFC.`8259`.Value.foundation(text: data, options: opt))
        #endif
    }
    public init(_ object: Any) {
        switch object {
        case let object as Data:
            do {
                try self.init(data: object)
            } catch {
                self.init(jsonObject: NSNull())
            }

        default:
            self.init(jsonObject: object)
        }
    }
    public init(parseJSON jsonString: String) {
        if let data = jsonString.data(using: .utf8) {
            self.init(data)
        } else {
            self.init(NSNull())
        }
    }
    internal init(jsonObject: Any) {
        object = jsonObject
    }
    internal var rawArray: [Any] = []
    internal var rawDictionary: [String: Any] = [:]
    internal var rawString: String = ""
    internal var rawNumber: NSNumber = 0
    internal var rawNull: NSNull = NSNull()
    internal var rawBool: Bool = false
    public internal(set) var type: Type = .null
    public internal(set) var error: SwiftyJSONError?
}
internal func unwrap(_ object: Any) -> Any {
    switch object {
    case let json as JSON:
        return unwrap(json.object)

    case let array as [Any]:
        return array.map(unwrap)

    case let dictionary as [String: Any]:
        var d = dictionary
        dictionary.forEach { pair in
            d[pair.key] = unwrap(pair.value)
        }
        return d

    default:
        return object
    }
}

extension JSON {
    public mutating func merge(with other: JSON) throws {
        try self.merge(with: other, typecheck: true)
    }
    public func merged(with other: JSON) throws -> JSON {
        var merged = self
        try merged.merge(with: other, typecheck: true)
        return merged
    }
    internal mutating func merge(with other: JSON, typecheck: Bool) throws {
        if type == other.type {
            switch type {
            case .dictionary:
                for (key, _) in other {
                    try self[key].merge(with: other[key], typecheck: false)
                }

            case .array:
                self = JSON(arrayValue + other.arrayValue)

            default:
                self = other
            }
        } else {
            if typecheck {
                throw SwiftyJSONError.wrongType
            } else {
                self = other
            }
        }
    }
    public var object: Any {
        get {
            switch type {
            case .array: return rawArray
            case .dictionary: return rawDictionary
            case .string: return rawString
            case .number: return rawNumber
            case .bool: return rawBool
            default: return rawNull
            }
        }
        set {
            error = nil
            switch unwrap(newValue) {
            case let number as NSNumber:
                if number.isBool {
                    type = .bool
                    rawBool = number.boolValue
                } else {
                    type = .number
                    rawNumber = number
                }

            case let string as String:
                type = .string
                rawString = string

            case _ as NSNull:
                type = .null

            case Optional<Any>.none:
                type = .null

            case let array as [Any]:
                type = .array
                rawArray = array

            case let dictionary as [String: Any]:
                type = .dictionary
                rawDictionary = dictionary

            default:
                type = .unknown
                error = SwiftyJSONError.unsupportedType
            }
        }
    }
    @available(*, unavailable, renamed: "null")
    public static var nullJSON: JSON { return null }
    public static var null: JSON { return JSON(NSNull()) }
}

extension JSON {
    internal subscript(index index: Int) -> JSON {
        get {
            if type != .array {
                var r = JSON.null
                r.error = self.error ?? SwiftyJSONError.wrongType
                return r
            } else if rawArray.indices.contains(index) {
                return JSON(rawArray[index])
            } else {
                var r = JSON.null
                r.error = SwiftyJSONError.indexOutOfBounds
                return r
            }
        }
        set {
            if type == .array && rawArray.indices.contains(index) && newValue.error == nil {
                rawArray[index] = newValue.object
            }
        }
    }
    internal subscript(key key: String) -> JSON {
        get {
            var r = JSON.null
            if type == .dictionary {
                if let o = rawDictionary[key] {
                    r = JSON(o)
                } else {
                    r.error = SwiftyJSONError.notExist
                }
            } else {
                r.error = self.error ?? SwiftyJSONError.wrongType
            }
            return r
        }
        set {
            if type == .dictionary && newValue.error == nil {
                rawDictionary[key] = newValue.object
            }
        }
    }
    internal subscript(sub sub: any JSONSubscriptType) -> JSON {
        get {
            switch sub.jsonKey {
            case .index(let index): return self[index: index]
            case .key(let key): return self[key: key]
            }
        }
        set {
            switch sub.jsonKey {
            case .index(let index): self[index: index] = newValue
            case .key(let key): self[key: key] = newValue
            }
        }
    }
    public subscript(path: [any JSONSubscriptType]) -> JSON {
        get {
            return path.reduce(self) { $0[sub: $1] }
        }
        set {
            switch path.count {
            case 0: return
            case 1: self[sub: path[0]].object = newValue.object

            default:
                var aPath = path
                aPath.remove(at: 0)
                var nextJSON = self[sub: path[0]]
                nextJSON[aPath] = newValue
                self[sub: path[0]] = nextJSON
            }
        }
    }
    public subscript(path: any JSONSubscriptType...) -> JSON {
        get {
            return self[path]
        }
        set {
            self[path] = newValue
        }
    }
}

extension JSON {
    public var array: [JSON]? {
        return type == .array ? rawArray.map { JSON($0) } : nil
    }
    public var arrayValue: [JSON] {
        return self.array ?? []
    }
    public var arrayObject: [Any]? {
        get {
            switch type {
            case .array: return rawArray
            default: return nil
            }
        }
        set {
            self.object = newValue ?? NSNull()
        }
    }
}

extension JSON {
    public var dictionary: [String: JSON]? {
        return type == .dictionary ? rawDictionary.mapValues { JSON($0) } : nil
    }
    public var dictionaryValue: [String: JSON] {
        return dictionary ?? [:]
    }

    public var dictionaryObject: [String: Any]? {
        get {
            switch type {
            case .dictionary: return rawDictionary
            default: return nil
            }
        }
        set {
            object = newValue ?? NSNull()
        }
    }
}

extension JSON {
    public var bool: Bool? {
        get {
            switch type {
            case .bool: return rawBool
            default: return nil
            }
        }
        set {
            object = newValue ?? NSNull()
        }
    }
    public var boolValue: Bool {
        get {
            switch type {
            case .bool: return rawBool
            case .number: return rawNumber.boolValue
            case .string: return ["true", "y", "t", "yes", "1"].contains { rawString.caseInsensitiveCompare($0) == .orderedSame }
            default: return false
            }
        }
        set {
            object = newValue
        }
    }
}

extension JSON {
    public var string: String? {
        get {
            switch type {
            case .string: return object as? String
            default: return nil
            }
        }
        set {
            object = newValue ?? NSNull()
        }
    }
    public var stringValue: String {
        get {
            switch type {
            case .string: return object as? String ?? ""
            case .number: return rawNumber.stringValue
            case .bool: return (object as? Bool).map { String($0) } ?? ""
            default: return ""
            }
        }
        set {
            object = newValue
        }
    }
}

extension JSON {
    public var number: NSNumber? {
        get {
            switch type {
            case .number: return rawNumber
            case .bool: return NSNumber(value: rawBool ? 1 : 0)
            default: return nil
            }
        }
        set {
            object = newValue ?? NSNull()
        }
    }
    public var numberValue: NSNumber {
        get {
            switch type {
            case .string:
                let decimal = NSDecimalNumber(string: object as? String)
                return decimal.compare(NSDecimalNumber.notANumber) == .orderedSame ? .zero : decimal

            case .number: return object as? NSNumber ?? NSNumber(value: 0)
            case .bool: return NSNumber(value: rawBool ? 1 : 0)
            default: return NSNumber(value: 0.0)
            }
        }
        set {
            object = newValue
        }
    }
}

extension JSON {

    public var null: NSNull? {
        get {
            switch type {
            case .null: return rawNull
            default: return nil
            }
        }
        set {
            object = NSNull()
        }
    }
    public func exists() -> Bool {
        if let errorValue = error, (400...1000).contains(errorValue.errorCode) {
            return false
        }
        return true
    }
}

extension JSON {
    public var url: URL? {
        get {
            switch type {
            case .string:
                if rawString.range(of: "%[0-9A-Fa-f]{2}", options: .regularExpression, range: nil, locale: nil) != nil {
                    return Foundation.URL(string: rawString)
                } else if let encodedString_ = rawString.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) {
                    return Foundation.URL(string: encodedString_)
                } else {
                    return nil
                }

            default:
                return nil
            }
        }
        set {
            object = newValue?.absoluteString ?? NSNull()
        }
    }
}

extension JSON {

    public var double: Double? {
        get {
            return number?.doubleValue
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var doubleValue: Double {
        get {
            return numberValue.doubleValue
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var float: Float? {
        get {
            return number?.floatValue
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var floatValue: Float {
        get {
            return numberValue.floatValue
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var int: Int? {
        get {
            return number?.intValue
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var intValue: Int {
        get {
            return numberValue.intValue
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var uInt: UInt? {
        get {
            return number?.uintValue
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var uIntValue: UInt {
        get {
            return numberValue.uintValue
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var int8: Int8? {
        get {
            return number?.int8Value
        }
        set {
            object = newValue.map { NSNumber(value: Int($0)) } ?? NSNull()
        }
    }

    public var int8Value: Int8 {
        get {
            return numberValue.int8Value
        }
        set {
            object = NSNumber(value: Int(newValue))
        }
    }

    public var uInt8: UInt8? {
        get {
            return number?.uint8Value
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var uInt8Value: UInt8 {
        get {
            return numberValue.uint8Value
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var int16: Int16? {
        get {
            return number?.int16Value
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var int16Value: Int16 {
        get {
            return numberValue.int16Value
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var uInt16: UInt16? {
        get {
            return number?.uint16Value
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var uInt16Value: UInt16 {
        get {
            return numberValue.uint16Value
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var int32: Int32? {
        get {
            return number?.int32Value
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var int32Value: Int32 {
        get {
            return numberValue.int32Value
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var uInt32: UInt32? {
        get {
            return number?.uint32Value
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var uInt32Value: UInt32 {
        get {
            return numberValue.uint32Value
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var int64: Int64? {
        get {
            return number?.int64Value
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var int64Value: Int64 {
        get {
            return numberValue.int64Value
        }
        set {
            object = NSNumber(value: newValue)
        }
    }

    public var uInt64: UInt64? {
        get {
            return number?.uint64Value
        }
        set {
            object = newValue.map { NSNumber(value: $0) } ?? NSNull()
        }
    }

    public var uInt64Value: UInt64 {
        get {
            return numberValue.uint64Value
        }
        set {
            object = NSNumber(value: newValue)
        }
    }
}
