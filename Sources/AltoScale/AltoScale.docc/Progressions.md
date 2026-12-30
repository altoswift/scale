# Choosing a scale

Choose a progression based on how adjacent sizes relate to each other.

## Proportional typography

A ``ModularScale`` multiplies its base by the ratio raised to each signed step. Use a ratio between zero and one to make the sequence descend. A ratio of one has no inverse and throws an error. The thirteen presets match the decimal ratios of Alto Scale for PHP. For a more precise value, supply a custom ratio such as `Ratio(4.0 / 3.0)`.

```swift
import AltoScale

let type = try Scale.majorThird(base: 16)
let headings = try type.shifted(by: 2)
let isRelated = type.areHarmonic(16, 25)  // true
```

The shifted scale starts at 25. Two positive values are harmonic if their ratio is a whole power of the scale ratio within the specified step tolerance.

The inverse rounds logarithmic positions to integers with ties away from zero. The boundary between 16 and 20 is their geometric mean, about 17.889. A value of 17.9 therefore snaps to 20. Inverse lookup requires a positive input.

## Fixed spacing and integer rhythms

A ``LinearScale`` adds a positive increment to a finite base. It supports negative inputs and rounds half steps away from step zero.

A ``FibonacciScale`` starts with 0, 1, 1, 2, 3, 5 before multiplication. Negative indices alternate signs. Inverse lookup uses a logarithmic approximation. Inputs below the multiplier map to zero, and the repeated first positive value maps to step two.

## Multiple bases

A ``MultiStrandScale`` sorts the unique positive bases and visits each once per cycle. The ratio must exceed one. The last base can exceed the first base of the next cycle. For example, bases 16 and 24 at ratio 1.25 give 16, 24, 20, 30, 25. Use a largest base smaller than the first base times the ratio for strictly increasing cycles.

For a positive input, each strand nominates its logarithmically rounded candidate. The smallest absolute difference wins, with ties going to the smaller base. Nonpositive inputs return step zero.

## Numerical limits

All scales use `Double`. The subscript can produce zero or infinity outside the representable range. Check `isFinite` when working with extreme indices. Throwing operations reject nonfinite inputs. An inverse position outside the range of `Int` throws ``ScaleError/outOfRange``. Use the lazy step sequence for large intervals and reserve the array-producing method for ranges that fit in memory.
