import Foundation

/// A geometric progression with a positive base at step zero.
public struct ModularScale: ScaleProtocol, Hashable {
    /// The value at step zero.
    public let base: Double
    /// The multiplier between successive steps.
    public let ratio: Ratio

    /// Creates a scale with a positive ratio other than one.
    public init(base: Double = 1, ratio: Ratio = .perfectFifth) throws(ScaleError) {
        guard base.isFinite, ratio.value.isFinite else { throw .nonFinite }
        guard base > 0 else { throw .invalidBase }
        guard ratio.value > 0, ratio.value != 1 else { throw .invalidRatio }
        self.base = base
        self.ratio = ratio
    }

    /// Returns the base multiplied by the ratio raised to the given step.
    public subscript(step: Int) -> Double {
        geometricValue(base, ratio.value, step)
    }

    /// Rounds the logarithmic position to the closest integer, breaking ties away from zero.
    public func step(of value: Double) throws(ScaleError) -> Int {
        guard value.isFinite else { throw .nonFinite }
        guard value > 0 else { throw .nonPositiveValue }
        return try roundedStep(logRatio(value, base) / log(ratio.value))
    }

    /// Tests whether two positive values are separated by a whole number of steps within epsilon.
    public func areHarmonic(_ a: Double, _ b: Double, epsilon: Double = 0.001) -> Bool {
        guard a > 0, b > 0, a.isFinite, b.isFinite, epsilon.isFinite else { return false }
        let distance = logRatio(b, a) / log(ratio.value)
        return abs(distance - distance.rounded()) < epsilon
    }

    /// Returns a scale with the same ratio and a new base.
    public func withBase(_ base: Double) throws(ScaleError) -> Self {
        try Self(base: base, ratio: ratio)
    }

    /// Returns a scale with the same base and a new ratio.
    public func withRatio(_ ratio: Ratio) throws(ScaleError) -> Self {
        try Self(base: base, ratio: ratio)
    }

    /// Moves step zero to the specified step of the original scale.
    public func shifted(by steps: Int) throws(ScaleError) -> Self {
        try withBase(self[steps])
    }
}

// Avoid losing a representable result when the quotient or power alone overflows.
func logRatio(_ value: Double, _ base: Double) -> Double {
    let relative = value / base
    return relative.isNormal ? log(relative) : log(value) - log(base)
}

func geometricValue(_ base: Double, _ ratio: Double, _ step: Int) -> Double {
    let power = pow(ratio, Double(step))
    if power.isNormal { return base * power }
    return exp(log(base) + Double(step) * log(ratio))
}
