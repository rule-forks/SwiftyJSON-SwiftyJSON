import Foundation

let testsFile = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("Tes/Tests.json").path

#if canImport(Darwin)
    let zeroText = "0"
    let longText = "-9.999999991999999e+24"
#else
    let zeroText = "0.0"
    let longText = "-9.999999992e+24"

    let INT64_MAX = Int64.max
    let UINT64_MAX = UInt64.max

    func autoreleasepool<Result>(invoking body: () throws -> Result) rethrows -> Result {
        try body()
    }
#endif
