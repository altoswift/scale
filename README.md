# ![AltoScale](.github/banner.svg)

Generate type scales and spacing grids, infer ratios and check design values in Swift.

![Swift 6.0+](https://img.shields.io/badge/Swift-6.0%2B-ff994f?labelColor=111111)
[![MIT license](https://img.shields.io/badge/License-MIT-ff994f?labelColor=111111)](LICENSE)

- Derive a family of text sizes from a body size and a ratio.
- Build a fixed grid, a Fibonacci sequence or interleaved scales.
- Estimate a modular scale from existing measurements.
- Find inconsistent values and suggest or apply corrections.

Requires Swift 6.0 or later. Supports Linux, macOS 13, iOS 16, tvOS 16,
watchOS 9 and visionOS 1 or later. No package dependencies.

## When to use it

Use AltoScale to choose the numbers behind a design system. For example,
a base of 16 and a ratio of 1.25 give a caption of 12.8, a subheading of
20 and a title of 25. On Apple platforms, use these sizes as inputs to
Dynamic Type so the reader can still choose a comfortable text size.

## Installation

AltoScale has no tagged release yet. Until 0.1.0 is published, depend on the
`main` branch.

In Xcode, choose File → Add Package Dependencies, paste
`https://github.com/altoswift/scale.git`, select the `main` branch and add
`AltoScale` to your target.

For a Swift package, add the dependency and product in `Package.swift`.
Set the deployment target for each platform you support. A new macOS
package may default to an earlier version, so include `.macOS(.v13)` or later.

```swift
platforms: [.macOS(.v13), .iOS(.v16)],
dependencies: [
    .package(url: "https://github.com/altoswift/scale.git", branch: "main")
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "AltoScale", package: "scale")
    ])
]
```

To work on AltoScale alongside your app, clone it next to your package and
use `.package(path: "../scale")` instead.

## Examples

### Size a heading and its surrounding space

```swift
import AltoScale

let type = try Scale.majorThird(base: 16)
let spacing = try Scale.linear(increment: 4)

let heading = type[2]                      // 25
let padding = spacing[3]                   // 12
let sizes = type.values(in: -1...2)        // [12.8, 16, 20, 25]
let step = try type.step(of: 24)           // 2
let aligned = try type.snap(19.8)          // 20
```

Every scale accepts signed indices. Use `steps(in:)` to retain each index
alongside its value. This sequence evaluates each step as you read it.

| Factory | Values at steps 0 through 4 |
| --- | --- |
| `try Scale.modular(base: 16, ratio: .majorThird)` | 16, 20, 25, 31.25, 39.0625 |
| `try Scale.linear(increment: 4)` | 0, 4, 8, 12, 16 |
| `try Scale.fibonacci(multiplier: 4)` | 0, 4, 4, 8, 12 |
| `try Scale.strands(bases: [10, 12], ratio: 2)` | 10, 12, 20, 24, 40 |

### Recover a scale from a design

```swift
import AltoScale

let samples = [15.9, 20.1, 24.8, 31.5]
let inferred = try Scale.guess(from: samples)
// Base ≈ 15.995, ratio .majorThird

let canonical = try inferred.withBase(16)
let normalized = try ScaleGuesser().align(samples, to: canonical)
// [16, 20, 25, 31.25]
```

Check the proposed ratio before applying it. Missing sizes and outliers
can move the estimate.

### Check a spacing grid

```swift
import AltoScale

let grid = try Scale.linear(increment: 8)
let linter = ScaleLinter(scale: grid, tolerance: 0.5)
let report = try linter.lint([8, 15, 24.2])
for entry in report where !entry.isValid {
    print(entry.original, "→", entry.suggested)  // 15.0 → 16.0
}
let corrected = try linter.fix([8, 15, 0, 24.2])  // [8, 16, 0, 24]
```

## Behaviour and limits

| Area | Behaviour |
| --- | --- |
| Ratios | Choose from 13 decimal presets or pass a literal such as `1.27`. Wrap a computed multiplier in `Ratio(value)`. |
| Rounding | Modular lookup rounds the logarithmic position. Between 16 and 20 the boundary is about 17.889, so 17.9 snaps to 20. |
| Interleaving | Bases are sorted within each cycle. Values can decrease at the boundary between cycles. |
| Inference | Guessing requires two distinct positive values and assumes consecutive steps after sorting. |
| Corrections | Linting skips nonpositive values. Fixing preserves them and snaps all positive values, including those within tolerance. |
| Precision | Sizes use `Double`. Extreme indices can produce zero or infinity. Throwing operations report invalid inputs through `ScaleError`. |

## Documentation

- [Choosing a scale](Sources/AltoScale/AltoScale.docc/Progressions.md)
- [Working with ratios](Sources/AltoScale/AltoScale.docc/Ratios.md)
- [Inferring a scale](Sources/AltoScale/AltoScale.docc/Inference.md)
- [Checking a design](Sources/AltoScale/AltoScale.docc/Analysis.md)
- [Documentation index](docs/llms.txt) and [combined Markdown reference](docs/llms-full.txt)

## Development

```sh
swift build -c release -Xswiftc -warnings-as-errors
swift test
swift format lint --strict --recursive Sources Tests
```

Open `Package.swift` in Xcode to run the tests on an iOS simulator or
build documentation. The [shared documentation workflow](https://github.com/altoswift/.github#documentation)
checks the public API and the Markdown reference.

The tests use reference values from [alto/scale](https://github.com/altophp/scale/tree/a0f1b5590ef779eea83995020e831c7c8898c6b3).
A normal `swift test` reads the bundled JSON and requires no PHP installation.
The [PHP compatibility workflow](.github/workflows/PHP.yml) regenerates the
reference from that commit for pull requests and pushes to `main`. A separate
weekly run checks upstream `main` and reports differences as warnings.

## License

MIT, see [LICENSE](LICENSE).
