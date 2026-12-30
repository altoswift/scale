import AltoScale
import Testing

@Suite struct ProgressionTests {
    @Test func defaultsAndLiterals() throws {
        #expect(try Scale.modular() == Scale.perfectFifth())
        #expect(try Scale.majorThird().ratio == 1.25)
        #expect(try Scale.golden().ratio == .goldenRatio)
        #expect(try Scale.modular(ratio: 2).ratio == .octave)
        #expect(try Scale.modular(ratio: Ratio(1.27))[1] == 1.27)
        #expect(try Scale.linear()[1] == 8)
        #expect(try Scale.fibonacci()[10] == 55)
        #expect(try Scale.strands(bases: [10]).ratio == .majorThird)
    }

    @Test func signedStepsKeepTheirIndices() throws {
        let type = try Scale.majorThird(base: 16)
        #expect(type(-1) == 12.8)
        #expect(type[2] == 25)
        #expect(type.values(in: -1...2) == [12.8, 16, 20, 25])
        #expect(type.steps(in: -2...2).map(\.step) == [-2, -1, 0, 1, 2])
        #expect(type.steps(in: 2...2).map(\.value) == [25])
        #expect(type.steps(in: 0...Int.max).prefix(2).map(\.value) == [16, 20])
    }

    @Test func proportionalRoundingAndHarmony() throws {
        let type = try Scale.majorThird(base: 16)
        #expect(try type.snap(17.9) == 20)
        #expect(try type.snap(17.8) == 16)
        #expect(type.areHarmonic(16, 25))
        #expect(type.areHarmonic(25, 16))
        #expect(!type.areHarmonic(16, 24))
        #expect(!type.areHarmonic(-16, 24))
        #expect(!type.areHarmonic(16, .infinity))
        let shifted = try type.shifted(by: 2)
        #expect(shifted.base == 25)
        #expect(try shifted.withBase(16) == type)
        #expect(try type.withRatio(.octave)[1] == 32)
        #expect(type.base == 16)
    }

    @Test(arguments: Ratio.presets + [0.8, 1.27])
    func modularRoundTrips(ratio: Ratio) throws {
        let scale = try Scale.modular(base: 16, ratio: ratio)
        for index in -64...64 {
            let value = scale[index]
            #expect(try scale.step(of: value) == index)
            #expect(try scale.snap(value) == value)
            #expect(scale.areHarmonic(scale[-1], value))
        }
    }

    @Test func linearTiesAndNegativeBase() throws {
        let scale = try Scale.linear(base: -4, increment: 8)
        #expect(try scale.step(of: 0) == 1)
        #expect(try scale.step(of: -8) == -1)
        for index in -100...100 {
            #expect(try scale.step(of: scale[index]) == index)
        }
    }

    @Test func fibonacciSignsAndDuplicate() throws {
        let scale = try Scale.fibonacci()
        #expect(scale.values(in: -5...5) == [5, -3, 2, -1, 1, 0, 1, 1, 2, 3, 5])
        #expect(try scale.step(of: 1) == 2)
        #expect(try scale.step(of: 0.9) == 0)
        #expect(try scale.step(of: -1) == 0)
        #expect(scale[78] == 8_944_394_323_791_464)
        for index in 2...120 {
            #expect(try scale.step(of: scale[index]) == index)
        }
    }

    @Test func interleavedCycles() throws {
        let scale = try Scale.strands(bases: [12, 0, 10, 10, -5], ratio: 2)
        #expect(scale.bases == [10, 12])
        #expect(scale.values(in: -2...5) == [5, 6, 10, 12, 20, 24, 40, 48])
        #expect(try scale.step(of: -2) == 0)
        #expect(try scale.step(of: 11) == 0)
        for index in -64...64 {
            #expect(try scale.step(of: scale[index]) == index)
        }
        let overlap = try Scale.strands(bases: [16, 24])
        #expect(overlap.values(in: 0...4) == [16, 24, 20, 30, 25])
    }

    @Test func invalidInputs() throws {
        #expect(throws: ScaleError.invalidBase) { try Scale.modular(base: 0) }
        #expect(throws: ScaleError.invalidBase) { try Scale.golden(base: -1) }
        #expect(throws: ScaleError.invalidRatio) { try Scale.modular(ratio: 1) }
        #expect(throws: ScaleError.invalidRatio) { try Scale.modular(ratio: -1) }
        #expect(throws: ScaleError.invalidRatio) { try Scale.strands(bases: [2], ratio: 0.9) }
        #expect(throws: ScaleError.noPositiveBases) { try Scale.strands(bases: [0, -1]) }
        #expect(throws: ScaleError.invalidMultiplier) { try Scale.fibonacci(multiplier: 0) }
        #expect(throws: ScaleError.invalidIncrement) { try Scale.linear(increment: 0) }
        #expect(throws: ScaleError.nonPositiveValue) { try Scale.modular().snap(0) }
    }

    @Test(arguments: [Double.nan, .infinity, -.infinity])
    func rejectsNonFinite(_ value: Double) throws {
        #expect(throws: ScaleError.nonFinite) { try Scale.modular(base: value) }
        #expect(throws: ScaleError.nonFinite) { try Scale.strands(bases: [1, value]) }
        #expect(throws: ScaleError.nonFinite) { try Scale.linear(increment: value) }
        #expect(throws: ScaleError.nonFinite) { try Scale.fibonacci(multiplier: value) }
        let scales: [any ScaleProtocol] = [
            try Scale.linear(), try Scale.modular(), try Scale.fibonacci(), try Scale.strands(bases: [1]),
        ]
        for scale in scales {
            #expect(throws: ScaleError.nonFinite) { try scale.step(of: value) }
        }
    }

    @Test func extremeIndicesAndValues() throws {
        let huge = Double.greatestFiniteMagnitude
        let tiny = Double.leastNonzeroMagnitude
        let linear = try Scale.linear(base: -huge, increment: huge)
        #expect(try linear.step(of: huge) == 2)
        #expect(linear[2] == huge)
        #expect(throws: ScaleError.outOfRange) { try Scale.linear(increment: tiny).step(of: huge) }
        let close = try Scale.modular(base: tiny, ratio: Ratio(1.0.nextDown))
        #expect(throws: ScaleError.outOfRange) { try close.step(of: huge) }
        let modular = try Scale.modular(base: tiny, ratio: 2)
        #expect(abs(modular[1074] - 1) < 1e-12)
        #expect(try modular.step(of: 1) == 1074)
        #expect(try Scale.fibonacci()[Int.min] == -.infinity)
        #expect(try Scale.strands(bases: [1, 2, 3])[Int.min] == 0)
    }

    @Test func unrepresentableResultsThrow() throws {
        let huge = Double.greatestFiniteMagnitude
        let tiny = Double.leastNonzeroMagnitude
        let scale = try Scale.modular(base: huge * 0.6, ratio: 2)
        #expect(throws: ScaleError.outOfRange) { try scale.snap(huge) }
        #expect(throws: ScaleError.outOfRange) { try ScaleLinter(scale: scale).lint([huge]) }
        #expect(throws: ScaleError.outOfRange) { try Scale.guess(from: [tiny, huge]) }
        let strands = try Scale.strands(bases: [huge * 0.6], ratio: 2)
        #expect(throws: ScaleError.outOfRange) { try strands.step(of: huge) }
        #expect(throws: ScaleError.nonFinite) { try ScaleLinter(tolerance: .nan).lint([]) }
        #expect(throws: ScaleError.nonFinite) { try ScaleLinter(scale: scale).lint([.nan]) }
    }

    @Test func onlyWinningStrandMustFitCombinedIndex() throws {
        let tiny = Double.leastNonzeroMagnitude
        let huge = Double.greatestFiniteMagnitude
        // Fit one cycle index into Int, but overflow when it is doubled.
        let ratio = Ratio(1 + 2048 / Double(Int.max))
        let scale = try Scale.strands(bases: [tiny, huge / 2], ratio: ratio)
        #expect(try scale.step(of: huge / 2) == 1)
        let small = try Scale.strands(bases: [tiny, 2 * tiny], ratio: ratio)
        #expect(throws: ScaleError.outOfRange) { try small.step(of: huge / 2) }
    }
}
