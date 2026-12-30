/// An arithmetic progression with a constant positive increment.
public struct LinearScale: ScaleProtocol, Hashable {
    /// The value at step zero, which can be negative.
    public let base: Double
    /// The distance between successive steps.
    public let increment: Double

    /// Creates a scale with a finite base and positive increment.
    public init(base: Double = 0, increment: Double = 8) throws(ScaleError) {
        guard base.isFinite, increment.isFinite else { throw .nonFinite }
        guard increment > 0 else { throw .invalidIncrement }
        self.base = base
        self.increment = increment
    }

    /// Adds the given number of increments to the base.
    public subscript(step: Int) -> Double {
        base.addingProduct(Double(step), increment)
    }

    /// Rounds the signed distance from the base in increments, breaking ties away from zero.
    public func step(of value: Double) throws(ScaleError) -> Int {
        guard value.isFinite else { throw .nonFinite }
        let distance = value - base
        let position = distance.isFinite ? distance / increment : value / increment - base / increment
        return try roundedStep(position)
    }
}
