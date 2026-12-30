import Foundation

/// A sequence of interleaved modular scales sharing a ratio.
///
/// Each cycle visits every base in ascending order. Values can decrease
/// between cycles when the largest base exceeds the next cycle's first value.
public struct MultiStrandScale: ScaleProtocol, Hashable {
    /// The sorted, distinct positive bases in one cycle.
    public let bases: [Double]
    /// The multiplier between cycles.
    public let ratio: Ratio

    /// Discards nonpositive bases and duplicates. Requires a ratio greater than one.
    public init(bases: [Double], ratio: Ratio = .majorThird) throws(ScaleError) {
        guard bases.allSatisfy(\.isFinite), ratio.value.isFinite else { throw .nonFinite }
        guard ratio.value > 1 else { throw .invalidRatio }
        self.bases = Set(bases.filter { $0 > 0 }).sorted()
        guard !self.bases.isEmpty else { throw .noPositiveBases }
        self.ratio = ratio
    }

    /// Evaluates a strand, wrapping negative steps into preceding cycles.
    public subscript(step: Int) -> Double {
        let (cycle, offset) = step.quotientAndRemainder(dividingBy: bases.count)
        if offset < 0 {
            return geometricValue(bases[offset + bases.count], ratio.value, cycle - 1)
        }
        return geometricValue(bases[offset], ratio.value, cycle)
    }

    /// Compares the logarithmically rounded candidate from each strand by absolute distance.
    ///
    /// Nonpositive values map to step zero. Ties favor the smaller base.
    public func step(of value: Double) throws(ScaleError) -> Int {
        guard value.isFinite else { throw .nonFinite }
        guard value > 0 else { return 0 }
        let logMultiplier = log(ratio.value)
        var closest: (cycle: Int, index: Int)?
        var best = Double.infinity
        for (index, base) in bases.enumerated() {
            let cycle = try roundedStep(logRatio(value, base) / logMultiplier)
            let difference = abs(value - geometricValue(base, ratio.value, cycle))
            if difference < best {
                best = difference
                closest = (cycle, index)
            }
        }
        guard let closest else { throw .outOfRange }
        // Only the winning strand needs a representable combined step.
        let (start, overflow) = closest.cycle.multipliedReportingOverflow(by: bases.count)
        let (step, additionOverflow) = start.addingReportingOverflow(closest.index)
        guard !overflow, !additionOverflow else { throw .outOfRange }
        return step
    }
}
