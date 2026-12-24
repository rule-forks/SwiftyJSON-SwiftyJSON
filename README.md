# SwiftyJSON-SwiftyJSON

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `SwiftyJSON/SwiftyJSON`. Not affiliated with `SwiftyJSON`.

The API of [SwiftyJSON](https://github.com/SwiftyJSON/SwiftyJSON) 5.0.2, over rule.codes.

Code that is written against SwiftyJSON builds against this one when its manifest changes the lines below. The module is still `SwiftyJSON`.

| SwiftyJSON's name | What gives it here |
|---|---|
| Reading text: `JSON(data:)`, `JSON(parseJSON:)` and `JSON(_:)` with `Data` | [ietf-rfc-8259](https://github.com/rule-codes/ietf-rfc-8259), rule.codes' reader of JSON text, whose values become the objects Foundation makes of the same text |
| The same with a reading option, or a text that Foundation reads by a choice of its own: another encoding than UTF-8, a comma before the end, a name given twice, a number of 17 characters or more, and every error | Foundation's `JSONSerialization` |
| Writing text: `rawData`, `rawString`, `description` | Foundation's `JSONSerialization`, whose options are part of the API |
| `JSON` with its subscripts, typed values, merging, comparison and `Codable` | SwiftyJSON's code: it holds any Foundation object, also one that is no JSON, which a value of RFC 8259 cannot |

```swift
// SwiftyJSON's package
.package(url: "https://github.com/SwiftyJSON/SwiftyJSON", from: "5.0.2")
.product(name: "SwiftyJSON", package: "SwiftyJSON")

// This fork
.package(url: "https://github.com/rule-forks/SwiftyJSON-SwiftyJSON", branch: "main")
.product(name: "SwiftyJSON", package: "SwiftyJSON-SwiftyJSON")
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes `https://github.com/SwiftyJSON/SwiftyJSON`, the root package also sets a mirror, and SwiftPM fetches this fork in its place:

```sh
swift package config set-mirror --original https://github.com/SwiftyJSON/SwiftyJSON --mirror https://github.com/rule-forks/SwiftyJSON-SwiftyJSON
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 proved these lines on 24 December 2026.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. SwiftyJSON 5.0.2 itself does not compile on Linux with Swift 6.4.

The copies of SwiftyJSON's tests in this repository read `Tests.json` beside themselves, because SwiftPM does not put it where SwiftyJSON 5.0.2 looks. On Linux they also declare three names that only Apple's platforms have, and expect the text that Foundation gives there for two kinds of number.

No rule.codes package depends on this one.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, tests and code of SwiftyJSON are Ruoyu Fu's and Pinglin Tang's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the upstream keeps its header.
