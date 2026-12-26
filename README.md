# SwiftyJSON-SwiftyJSON

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `SwiftyJSON/SwiftyJSON`. Not affiliated with `SwiftyJSON`.

The API of [SwiftyJSON](https://github.com/SwiftyJSON/SwiftyJSON) 5.0.2, over rule.codes.

Code that is written against SwiftyJSON builds against this one when its manifest changes the lines below. The module is still `SwiftyJSON`.

| SwiftyJSON's name | What gives it here |
|---|---|
| Reading text: `JSON(data:)`, `JSON(parseJSON:)` and `JSON(_:)` with `Data` | [ietf-rfc-8259](https://github.com/rule-codes/ietf-rfc-8259), rule.codes' reader of JSON text, which gives the objects Foundation makes of the same text and, on Linux, Foundation's errors |
| On Apple platforms, the same with a reading option, or a text that Foundation reads by a choice of its own: a comma before the end, a name given twice, a number of 17 characters or more, and every error | Foundation's `JSONSerialization` |
| Writing text: `rawData`, `rawString`, `description` | On Linux, rule.codes' writer, which writes the octets and errors of Linux Foundation; on Apple platforms, Foundation's `JSONSerialization`. Its options are part of the API |
| `JSON` with its subscripts, typed values, merging, comparison and `Codable` | SwiftyJSON's code: it holds any Foundation object, also one that is no JSON, which a value of RFC 8259 cannot |

```swift
// SwiftyJSON's package
.package(url: "https://github.com/SwiftyJSON/SwiftyJSON", from: "5.0.2")
.product(name: "SwiftyJSON", package: "SwiftyJSON")

// This fork
.package(url: "https://github.com/rule-forks/SwiftyJSON-SwiftyJSON", branch: "main")
.product(name: "SwiftyJSON", package: "SwiftyJSON-SwiftyJSON")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes `https://github.com/SwiftyJSON/SwiftyJSON`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so write the address as the other dependency writes it: set the line that fits, or both:

```sh
swift package config set-mirror --original https://github.com/SwiftyJSON/SwiftyJSON --mirror https://github.com/rule-forks/SwiftyJSON-SwiftyJSON
swift package config set-mirror --original https://github.com/SwiftyJSON/SwiftyJSON.git --mirror https://github.com/rule-forks/SwiftyJSON-SwiftyJSON
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 proved the dependency, product and mirror lines on 24 December 2026; for the address with `.git` it took one whose dependency writes it so.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. SwiftyJSON 5.0.2 itself does not compile on Linux with Swift 6.4.

The copies of SwiftyJSON's tests in this repository expect what SwiftyJSON 5.0.2's tests expect. They read `Tests.json` beside themselves, because SwiftPM does not put it where SwiftyJSON 5.0.2 looks, and on Linux they declare three names that only Apple's platforms have: `INT64_MAX`, `UINT64_MAX` and `autoreleasepool`.

No rule.codes package depends on this one.

## What differs from SwiftyJSON 5.0.2

Both tests pass on macOS. On Linux they fail because of the text that Foundation gives there for a number; SwiftyJSON 5.0.2, patched so that it compiles on Linux, fails them with the same values.

- test `SwiftJSONTests.BaseTests.testNumberConvertToString` on Linux: the text of the number that stands for no number is `0.0`, and the test expects `0`
- test `SwiftJSONTests.BaseTests.testNumberPrint` on Linux: the text of one long number is `-9.999999992e+24`, and the test expects `-9.999999991999999e+24`

SwiftyJSON 5.0.2 does not compile on Linux (`SwiftyJSON.swift:1215:51: error: ambiguous use of operator '<'`). There `rule codes fork surface` compares nothing, and `rule codes fork oracle` judges the copies of SwiftyJSON's tests that this repository holds against the two items above.

Text reads as the standards say where Foundation says otherwise. `rule codes fork input` gives both packages the same inputs, made from a seed by `Tests/Same Input`, and finds this difference and no other:

- input `a byte-order mark inside a text`: the character U+FEFF, written as itself inside a string, stays in the string, as RFC 8259 says. Foundation, and SwiftyJSON 5.0.2 with it, leaves out one of them at the start of a string or a name; elsewhere in plain text it stays. Right after an escape Foundation leaves one out on Linux and keeps it on macOS. Written as `\uFEFF` at the start, it stays on Linux and is left out on macOS. In a text in UTF-16 or UTF-32 it stays here too. A text that Foundation reads by a choice of its own, such as one with a number of 17 characters or more, reads here as Foundation reads it. Of several numbers too large to hold in one text, Foundation names any one in its error, and so does this fork.

This fork is not finished: on Apple platforms the inputs below still go to Foundation's `JSONSerialization`, which SwiftyJSON 5.0.2 uses, so they read and write as they do there.

- fallback `SwiftyJSON.JSON.init(data:options:)`: on Apple platforms, a read with a reading option, which Foundation applies, rule-codes/ietf-rfc-8259#1
- fallback `SwiftyJSON.JSON.init(data:)`: on Apple platforms, a number of 17 characters or more, or a name given twice in one object, which Foundation reads by choices of its own, rule-codes/ietf-rfc-8259#1
- fallback `SwiftyJSON.JSON.init(parseJSON:)`: on Apple platforms, a text beyond RFC 8259, and every refused text, also a top-level value that is no array and no object, whose error Foundation gives, rule-codes/ietf-rfc-8259#1
- fallback `SwiftyJSON.JSON.rawData(options:)`: on Apple platforms, every array and object written, also by `rawString` and `description`, with Foundation's writing options and layout, rule-codes/ietf-rfc-8259#1

On Linux the test builds SwiftyJSON 5.0.2 with the one line of `Tests/Same Input/original-linux.patch`, without which it does not compile there.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, tests and code of SwiftyJSON are Ruoyu Fu's and Pinglin Tang's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the upstream keeps its header.
