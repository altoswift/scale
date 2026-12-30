import Foundation

/// Estimates a modular scale by averaging ratios between neighboring values.
///
/// Missing steps and outliers can bias the estimate. Inspect the base and ratio
/// before using the inferred scale to change a design.
public struct ScaleGuesser: Sendable {
    /// Maximum absolute distance from a named ratio.
    public let tolerance: Double

    /// Configures the tolerance for matching named ratios, validated during inference.
    public init(tolerance: Double = 0.05) { self.tolerance = tolerance }

    /// Sorts distinct positive inputs and estimates the ratio, then averages implied bases.
    public func guess(from values: [Double]) throws(ScaleError) -> ModularScale {
        guard tolerance.isFinite, values.allSatisfy(\.isFinite) else { throw .nonFinite }
        guard tolerance >= 0 else { throw .invalidTolerance }
        let sorted = Set(values.filter { $0 > 0 }).sorted()
        guard sorted.count >= 2 else { throw .insufficientValues }

        var average = 0.0
        for index in 1..<sorted.count {
            let ratio = sorted[index] / sorted[index - 1]
            guard ratio.isFinite else { throw .outOfRange }
            average += (ratio - average) / Double(index)
        }
        var ratio = Ratio(average)
        var minimum = Double.infinity
        for preset in Ratio.presets {
            let distance = abs(preset.value - average)
            if distance <= tolerance && distance < minimum {
                minimum = distance
                ratio = preset
            }
        }

        let reference = try ModularScale(base: sorted[0], ratio: ratio)
        var base = 0.0
        for (index, value) in sorted.enumerated() {
            let step = try reference.step(of: value)
            let implied = geometricValue(value, ratio.value, -step)
            base += (implied - base) / Double(index + 1)
        }
        return try ModularScale(base: base, ratio: ratio)
    }

    /// Snaps positive values to a supplied or inferred scale and preserves other values in order.
    public func align(_ values: [Double], to scale: (any ScaleProtocol)? = nil) throws(ScaleError) -> [Double] {
        let target: any ScaleProtocol
        if let scale {
            target = scale
        } else {
            target = try guess(from: values)
        }
        var aligned = values
        for (index, value) in values.enumerated() {
            guard value.isFinite else { throw .nonFinite }
            if value > 0 { aligned[index] = try target.snap(value) }
        }
        return aligned
    }
}
