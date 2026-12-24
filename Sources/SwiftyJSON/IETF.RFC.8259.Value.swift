import Byte
import Foundation
import IETF_RFC_8259

extension IETF.RFC.`8259`.Value {
    init?(text: Data) {
        guard (try? UTF8Span(validating: text.span)) != nil,
            let value = try? text.span.bytes({ bytes throws(IETF.RFC.`8259`.Error) in
                try IETF.RFC.`8259`.Decode.parse(bytes)
            }),
            value.array != nil || value.object != nil
        else { return nil }
        self = value
    }
    var foundation: Any? {
        switch self {
        case .null: return NSNull()
        case .bool(let bool): return NSNumber(value: bool)
        case .number(let number): return number.foundation
        case .string(let string): return string

        case .array(let array):
            var objects: [Any] = []
            objects.reserveCapacity(array.count)
            for value in array {
                guard let object = value.foundation else { return nil }
                objects.append(object)
            }
            return objects

        case .object(let members):
            var objects: [String: Any] = [:]
            objects.reserveCapacity(members.count)
            for (key, value) in members {
                guard let object = value.foundation, objects.updateValue(object, forKey: key) == nil
                else { return nil }
            }
            return objects
        }
    }
}
