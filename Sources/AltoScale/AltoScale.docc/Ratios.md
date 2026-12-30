# Working with ratios

Choose how quickly sizes grow, then derive related scales without changing the original.

## Compare proportions

A small ratio keeps adjacent sizes close. A larger ratio increases the difference
between headings and body text. Compare the same range before picking a preset.

```swift
import AltoScale

let body = try Scale.majorThird(base: 16)
let compact = try body.withRatio(.majorSecond)
let titles = try body.shifted(by: 2)

print(body.values(in: 0...2))     // [16.0, 20.0, 25.0]
print(compact.values(in: 0...2))  // [16.0, 18.0, 20.25]
print(titles[0])                  // 25.0
```

A shift keeps the ratio. Changing the base keeps the same spacing between
steps in proportional terms. For example, `try body.withBase(20)` starts at
the original first step.

## Select a preset or supply a multiplier

``Ratio/presets`` lists all thirteen named multipliers from smallest to largest.
The preset values match the decimal constants used by Alto Scale for PHP.
The perfect fourth uses 1.333. For a calculated multiplier use
`Ratio(4.0 / 3.0)`. Even a small difference compounds over many steps.

```swift
import AltoScale

let descending = try Scale.modular(base: 25, ratio: 0.8)
let related = descending.areHarmonic(25, 16)  // true
```

The two sizes are two steps apart. Harmonic comparison measures distance
from a whole number of steps. A pair can be harmonic even when neither
size occurs on your scale. To check a size against a particular base, use
``ScaleLinter``.
