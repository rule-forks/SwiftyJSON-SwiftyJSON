import Foundation

let testsFile = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("Tes/Tests.json").path

#if !canImport(Darwin)
    let INT64_MAX = Int64.max
    let UINT64_MAX = UInt64.max

    func autoreleasepool<Result>(invoking body: () throws -> Result) rethrows -> Result {
        try body()
    }
#endif
