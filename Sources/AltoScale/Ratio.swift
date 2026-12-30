/// A named or custom multiplier. Scales validate the multiplier when constructed.
///
/// Named ratios use the same decimal values as Alto Scale for PHP.
public struct Ratio: Hashable, Sendable, ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral {
    /// The multiplier used for each step.
    public let value: Double

    /// Wraps a custom multiplier.
    public init(_ value: Double) { self.value = value }

    /// Creates a ratio from a decimal literal.
    public init(floatLiteral value: Double) { self.init(value) }

    /// Creates a ratio from an integer literal.
    public init(integerLiteral value: Int) { self.init(Double(value)) }

    /// Minor second (1.067).
    public static let minorSecond = Ratio(1.067)
    /// Major second (1.125).
    public static let majorSecond = Ratio(1.125)
    /// Minor third (1.200).
    public static let minorThird = Ratio(1.200)
    /// Major third (1.250).
    public static let majorThird = Ratio(1.250)
    /// Perfect fourth (1.333).
    public static let perfectFourth = Ratio(1.333)
    /// Augmented fourth (1.414).
    public static let augmentedFourth = Ratio(1.414)
    /// Perfect fifth (1.500).
    public static let perfectFifth = Ratio(1.500)
    /// Minor sixth (1.600).
    public static let minorSixth = Ratio(1.600)
    // swift-format-ignore: DontRepeatTypeInStaticProperties
    /// Golden ratio (1.618).
    public static let goldenRatio = Ratio(1.618)
    /// Major sixth (1.667).
    public static let majorSixth = Ratio(1.667)
    /// Minor seventh (1.778).
    public static let minorSeventh = Ratio(1.778)
    /// Major seventh (1.875).
    public static let majorSeventh = Ratio(1.875)
    /// Octave (2.000).
    public static let octave = Ratio(2.000)

    /// All named ratios in increasing order.
    public static let presets: [Ratio] = [
        .minorSecond, .majorSecond, .minorThird, .majorThird, .perfectFourth, .augmentedFourth, .perfectFifth,
        .minorSixth, .goldenRatio, .majorSixth, .minorSeventh, .majorSeventh, .octave,
    ]
}
