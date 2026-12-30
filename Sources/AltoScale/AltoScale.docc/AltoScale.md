# ``AltoScale``

Generate and analyze numerical scales for typography, spacing and grids.

## Overview

Use ``Scale`` to choose a progression. Read a value by its integer step, snap an existing size, or walk an explicit range.

```swift
import AltoScale

let type = try Scale.majorThird(base: 16)
for (step, size) in type.steps(in: -1...2) {
    print(step, size)
}
```

Step zero gives the body size. Negative indices give smaller sizes for this
ascending scale. To extract proportions from existing measurements, use
``ScaleGuesser``. To check a known spacing grid, use ``ScaleLinter``.

AltoScale requires Swift 6.0 or later and supports Linux, macOS 13, iOS 16,
tvOS 16, watchOS 9 and visionOS 1 or later. The package has no dependencies.

## Topics

### Guides

- <doc:Progressions>
- <doc:Ratios>
- <doc:Inference>
- <doc:Analysis>

### Building scales

- ``Scale``
- ``ScaleProtocol``
- ``Ratio``
- ``ModularScale``
- ``LinearScale``
- ``FibonacciScale``
- ``MultiStrandScale``

### Inference and validation

- ``ScaleGuesser``
- ``ScaleLinter``
- ``ScaleDeviation``
- ``ScaleError``
