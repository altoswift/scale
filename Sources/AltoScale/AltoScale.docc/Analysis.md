# Checking a design

Report inconsistent values and decide which corrections to apply.

## Check a known grid

```swift
import AltoScale

let grid = try Scale.linear(increment: 8)
let linter = ScaleLinter(scale: grid, tolerance: 0.5)
let sizes = [8.0, 15, 0, 24.2]
let entries = try linter.lint(sizes)
let changes = entries.filter { !$0.isValid }
let corrected = try linter.fix(sizes)
```

The report contains three entries. Linting skips the zero and keeps the
positive inputs in their original order. Only 15 falls outside the tolerance.

| Original | Suggested | Step | Absolute deviation | Valid |
| --- | --- | --- | --- | --- |
| 8 | 8 | 1 | 0 | Yes |
| 15 | 16 | 2 | 1 | No |
| 24.2 | 24 | 3 | 0.2 | Yes |

Use the report for a review screen. Each ``ScaleDeviation`` includes the
original and suggested value. The batch correction snaps every positive
input, even one within tolerance. It preserves zero and negative values,
so the corrected array is `[8, 16, 0, 24]`.

## Separate ratio matching from size tolerance

``ScaleLinter`` measures absolute differences in the units of the input.
A deviation equal to the tolerance is valid. Omit the scale to infer a
modular scale for each batch. By default the guesser uses the linter's
tolerance as its ratio threshold. Supply a separate guesser to control
the two tolerances independently.

```swift
import AltoScale

let linter = ScaleLinter(tolerance: 0.5, guesser: ScaleGuesser(tolerance: 0.01))
let report = try linter.lint([10, 14, 19.6])
```
