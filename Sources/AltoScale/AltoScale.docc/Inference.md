# Inferring a scale

Estimate the base and ratio behind a set of existing measurements.

## Start with consecutive sizes

```swift
import AltoScale

let sizes = [15.9, 20.1, 24.8, 31.5]
let inferred = try Scale.guess(from: sizes)
print(inferred.base)         // About 15.995
print(inferred.ratio.value)  // 1.25
```

``ScaleGuesser`` keeps each positive size once, sorts the samples and averages
the ratios of neighboring pairs. It chooses the closest preset within the
ratio tolerance, which defaults to 0.05. It then estimates each sample's
step relative to the smallest sample and averages the implied bases.

Provide at least two distinct positive sizes. If the only samples are 16
and 25, the guesser treats them as neighbors. Including 20 reveals the
intermediate step and gives a ratio of 1.25.

## Keep a custom ratio

```swift
import AltoScale

let guesser = ScaleGuesser(tolerance: 0.01)
let type = try guesser.guess(from: [10, 14, 19.6])
let sizes = try guesser.align([10, 13.9, 19.7], to: type)
```

The closest preset to 1.4 is 1.414, outside the tolerance. The inferred
scale keeps the measured multiplier. Passing it to the alignment operation
keeps the original estimate even as new measurements arrive.
