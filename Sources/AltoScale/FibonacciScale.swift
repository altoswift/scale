import Foundation

/// The Fibonacci sequence multiplied by a positive constant.
///
/// Negative indices follow F(−n) = (−1)^(n+1) F(n).
public struct FibonacciScale: ScaleProtocol, Hashable {
    /// The value at steps one and two.
    public let multiplier: Double

    /// Creates a scaled Fibonacci sequence.
    public init(multiplier: Double = 1) throws(ScaleError) {
        guard multiplier.isFinite else { throw .nonFinite }
        guard multiplier > 0 else { throw .invalidMultiplier }
        self.multiplier = multiplier
    }

    private static let phi = 1.618033988749895
    private static let rootFive = 5.0.squareRoot()

    /// Evaluates the signed Fibonacci number, with integer arithmetic through step 93.
    public subscript(step: Int) -> Double {
        let n = step.magnitude
        let magnitude: Double
        if n <= 93 {
            var a: UInt64 = 0
            var b: UInt64 = 1
            if n > 1 {
                for _ in 2...n { (a, b) = (b, a + b) }
            }
            magnitude = n == 0 ? 0 : Double(b) * multiplier
        } else {
            // The conjugate term is below Double precision here.
            magnitude = exp(Double(n) * log(Self.phi) - log(Self.rootFive) + log(multiplier))
        }
        return step < 0 && n.isMultiple(of: 2) ? -magnitude : magnitude
    }

    /// Approximates the inverse using the logarithm of the normalized value.
    ///
    /// Inputs below the multiplier map to zero. The first repeated value maps to step two.
    public func step(of value: Double) throws(ScaleError) -> Int {
        guard value.isFinite else { throw .nonFinite }
        guard value >= multiplier else { return 0 }
        return try roundedStep((logRatio(value, multiplier) + log(Self.rootFive)) / log(Self.phi))
    }
}
