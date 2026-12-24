import Foundation
import IETF_RFC_8259

extension IETF.RFC.`8259`.Number {
    var foundation: NSNumber? {
        guard original.count < 17 else { return nil }
        switch parsed {
        case .integer(let value): return NSNumber(value: value)
        case .unsigned(let value): return NSNumber(value: value)
        case .float(let value): return NSNumber(value: value)
        }
    }
}
