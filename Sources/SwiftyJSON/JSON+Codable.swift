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

import Foundation

extension JSON: Codable {
    private static var codableTypes: [any Codable.Type] {
        return [
            Bool.self,
            Int.self,
            Int8.self,
            Int16.self,
            Int32.self,
            Int64.self,
            UInt.self,
            UInt8.self,
            UInt16.self,
            UInt32.self,
            UInt64.self,
            Double.self,
            String.self,
            [JSON].self,
            [String: JSON].self,
        ]
    }
    public init(from decoder: any Decoder) throws {
        var object: Any?

        if let container = try? decoder.singleValueContainer(), !container.decodeNil() {
            for type in JSON.codableTypes {
                if object != nil {
                    break
                }
                switch type {
                case let boolType as Bool.Type:
                    object = try? container.decode(boolType)

                case let intType as Int.Type:
                    object = try? container.decode(intType)

                case let int8Type as Int8.Type:
                    object = try? container.decode(int8Type)

                case let int32Type as Int32.Type:
                    object = try? container.decode(int32Type)

                case let int64Type as Int64.Type:
                    object = try? container.decode(int64Type)

                case let uintType as UInt.Type:
                    object = try? container.decode(uintType)

                case let uint8Type as UInt8.Type:
                    object = try? container.decode(uint8Type)

                case let uint16Type as UInt16.Type:
                    object = try? container.decode(uint16Type)

                case let uint32Type as UInt32.Type:
                    object = try? container.decode(uint32Type)

                case let uint64Type as UInt64.Type:
                    object = try? container.decode(uint64Type)

                case let doubleType as Double.Type:
                    object = try? container.decode(doubleType)

                case let stringType as String.Type:
                    object = try? container.decode(stringType)

                case let jsonValueArrayType as [JSON].Type:
                    object = try? container.decode(jsonValueArrayType)

                case let jsonValueDictType as [String: JSON].Type:
                    object = try? container.decode(jsonValueDictType)

                default:
                    break
                }
            }
        }
        self.init(object ?? NSNull())
    }
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        if object is NSNull {
            try container.encodeNil()
            return
        }
        switch object {
        case let intValue as Int:
            try container.encode(intValue)

        case let int8Value as Int8:
            try container.encode(int8Value)

        case let int32Value as Int32:
            try container.encode(int32Value)

        case let int64Value as Int64:
            try container.encode(int64Value)

        case let uintValue as UInt:
            try container.encode(uintValue)

        case let uint8Value as UInt8:
            try container.encode(uint8Value)

        case let uint16Value as UInt16:
            try container.encode(uint16Value)

        case let uint32Value as UInt32:
            try container.encode(uint32Value)

        case let uint64Value as UInt64:
            try container.encode(uint64Value)

        case let doubleValue as Double:
            try container.encode(doubleValue)

        case let boolValue as Bool:
            try container.encode(boolValue)

        case let stringValue as String:
            try container.encode(stringValue)

        case is [Any]:
            let jsonValueArray = array ?? []
            try container.encode(jsonValueArray)

        case is [String: Any]:
            let jsonValueDictValue = dictionary ?? [:]
            try container.encode(jsonValueDictValue)

        default:
            break
        }
    }
}
