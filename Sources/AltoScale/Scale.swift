/// Creates immutable scales for typography, spacing and grids.
public enum Scale {
    /// Creates a geometric progression. Ratios between zero and one give descending scales.
    public static func modular(base: Double = 1, ratio: Ratio = .perfectFifth) throws(ScaleError) -> ModularScale {
        try ModularScale(base: base, ratio: ratio)
    }

    /// Creates an arithmetic progression with a positive increment.
    public static func linear(base: Double = 0, increment: Double = 8) throws(ScaleError) -> LinearScale {
        try LinearScale(base: base, increment: increment)
    }

    /// Multiplies the Fibonacci sequence by a positive factor.
    public static func fibonacci(multiplier: Double = 1) throws(ScaleError) -> FibonacciScale {
        try FibonacciScale(multiplier: multiplier)
    }

    /// Interleaves positive bases in ascending order, repeating each cycle at the given ratio.
    public static func strands(bases: [Double], ratio: Ratio = .majorThird) throws(ScaleError) -> MultiStrandScale {
        try MultiStrandScale(bases: bases, ratio: ratio)
    }

    /// Creates a modular scale with a ratio of 1.25.
    public static func majorThird(base: Double = 1) throws(ScaleError) -> ModularScale {
        try modular(base: base, ratio: .majorThird)
    }

    /// Creates a modular scale with a ratio of 1.5.
    public static func perfectFifth(base: Double = 1) throws(ScaleError) -> ModularScale {
        try modular(base: base, ratio: .perfectFifth)
    }

    /// Creates a modular scale with a ratio of 1.618.
    public static func golden(base: Double = 1) throws(ScaleError) -> ModularScale {
        try modular(base: base, ratio: .goldenRatio)
    }

    /// Estimates a modular scale from two or more distinct positive values.
    public static func guess(from values: [Double]) throws(ScaleError) -> ModularScale {
        try ScaleGuesser().guess(from: values)
    }
}

/// A progression indexed by signed integer steps.
///
/// Direct evaluations use floating-point arithmetic and may overflow or
/// underflow at extreme steps. Inverse lookup reports unrepresentable indices.
public protocol ScaleProtocol: Sendable {
    /// Evaluates a single step.
    subscript(step: Int) -> Double { get }

    /// Locates a value using the scale's rounding rule.
    func step(of value: Double) throws(ScaleError) -> Int
}

extension ScaleProtocol {
    /// Evaluates a single step using function syntax.
    public func callAsFunction(_ step: Int) -> Double { self[step] }

    /// Returns the value of the step selected by inverse lookup.
    public func snap(_ value: Double) throws(ScaleError) -> Double {
        let result = self[try step(of: value)]
        guard result.isFinite else { throw .outOfRange }
        return result
    }

    /// Returns values in step order, including both endpoints.
    public func values(in range: ClosedRange<Int>) -> [Double] {
        range.map { self[$0] }
    }

    /// Lazily pairs each signed step with its value, including both endpoints.
    public func steps(in range: ClosedRange<Int>) -> some Sequence<(step: Int, value: Double)> {
        range.lazy.map { (step: $0, value: self[$0]) }
    }
}

/// A validation or numerical failure during scale construction, lookup or analysis.
public enum ScaleError: Error, Equatable, Sendable {
    /// A parameter or input was infinite or NaN.
    case nonFinite
    /// A modular base must be positive.
    case invalidBase
    /// The ratio must be positive and different from one, or greater than one for strands.
    case invalidRatio
    /// A linear increment must be positive.
    case invalidIncrement
    /// A Fibonacci multiplier must be positive.
    case invalidMultiplier
    /// Interleaving requires at least one positive base.
    case noPositiveBases
    /// A modular lookup requires a positive input.
    case nonPositiveValue
    /// Analysis requires a nonnegative tolerance.
    case invalidTolerance
    /// Guessing requires at least two distinct positive inputs.
    case insufficientValues
    /// A computed index or result could not be represented.
    case outOfRange
}

func roundedStep(_ value: Double) throws(ScaleError) -> Int {
    guard let step = Int(exactly: value.rounded()) else { throw .outOfRange }
    return step
}
