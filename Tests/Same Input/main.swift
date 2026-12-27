import Foundation
import SwiftyJSON

Same(
    make: Document.init,
    show: \.shown,
    causes: [
        ("a byte-order mark inside a text", { $0.withoutMarksInside }),
        ("a read with .json5Allowed", { $0.without(.json5) }),
        ("a read with .topLevelDictionaryAssumed", { $0.without(.topLevelDictionary) }),
    ],
    operations: [
        ("read data", { Reading.value(try Reading.read($0)) }),
        ("read by parseJSON", { Reading.value(JSON(parseJSON: String(decoding: $0.data, as: UTF8.self))) }),
        ("read by init", { Reading.value(JSON($0.data as Any)) }),
        ("ask each typed value", { var count = 0; return Reading.typed(try Reading.read($0), &count) }),
        ("write what was read", { Reading.written(try Reading.read($0)) }),
        ("compare, merge, change and code what was read", { Reading.worked(try Reading.read($0)) }),
    ]
).run()
