/// A comparison between one input and its suggested scale value.
public struct ScaleDeviation: Sendable, Equatable {
    /// The original positive input.
    public let original: Double
    /// The corresponding scale value.
    public let suggested: Double
    /// The signed index of the suggestion.
    public let step: Int
    /// Absolute difference in the units of the input.
    public var deviation: Double { abs(original - suggested) }
    /// Whether the deviation is within the inclusive tolerance.
    public let isValid: Bool
}

/// Checks design values against an explicit or inferred scale.
public struct ScaleLinter: Sendable {
    /// The reference scale, or nil to infer one for each input series.
    public let scale: (any ScaleProtocol)?
    /// The largest valid deviation in the units of the input.
    public let tolerance: Double
    /// The ratio matching policy used when the reference scale is omitted.
    public let guesser: ScaleGuesser

    /// Configures the reference and tolerance. By default inference uses the same tolerance as linting.
    public init(scale: (any ScaleProtocol)? = nil, tolerance: Double = 0.05, guesser: ScaleGuesser? = nil) {
        self.scale = scale
        self.tolerance = tolerance
        self.guesser = guesser ?? ScaleGuesser(tolerance: tolerance)
    }

    private func reference(for values: [Double]) throws(ScaleError) -> any ScaleProtocol {
        guard tolerance.isFinite else { throw .nonFinite }
        guard tolerance >= 0 else { throw .invalidTolerance }
        if let scale { return scale }
        return try guesser.guess(from: values)
    }

    /// Reports each positive input in order. Nonpositive values are skipped even for linear scales.
    public func lint(_ values: [Double]) throws(ScaleError) -> [ScaleDeviation] {
        let target = try reference(for: values)
        var entries: [ScaleDeviation] = []
        for value in values {
            guard value.isFinite else { throw .nonFinite }
            guard value > 0 else { continue }
            let step = try target.step(of: value)
            let suggested = target[step]
            guard suggested.isFinite else { throw .outOfRange }
            entries.append(
                ScaleDeviation(
                    original: value, suggested: suggested, step: step,
                    isValid: abs(value - suggested) <= tolerance
                ))
        }
        return entries
    }

    /// Snaps every positive input, including those within tolerance. Keeps other values unchanged.
    public func fix(_ values: [Double]) throws(ScaleError) -> [Double] {
        try guesser.align(values, to: reference(for: values))
    }
}
