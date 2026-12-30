import AltoScale
import Testing

@Suite struct AnalysisTests {
    @Test func guessesNamedAndCustomRatios() throws {
        let named = try Scale.guess(from: [31.5, 20.1, 0, -1, 20.1, 15.9, 24.8])
        #expect(abs(named.base - 15.995) < 1e-10)
        #expect(named.ratio == .majorThird)
        let custom = try ScaleGuesser(tolerance: 0.01).guess(from: [10, 14, 19.6])
        #expect(abs(custom.ratio.value - 1.4) < 1e-12)
        #expect(abs(custom.base - 10) < 1e-12)
    }

    @Test func alignmentPreservesOrder() throws {
        let guesser = ScaleGuesser()
        let input: [Double] = [15.9, 20.1, 0, -1, 24.8, 31.5]
        let scale = try Scale.majorThird(base: 16)
        #expect(try guesser.align(input, to: scale) == [16, 20, 0, -1, 25, 31.25])
        let inferred = try guesser.align(input)
        #expect(abs(inferred[0] - 15.995) < 1e-10)
        #expect(try ScaleLinter().fix(input) == inferred)
    }

    @Test func lintingSkipsNonpositiveValuesAndIncludesBoundary() throws {
        let linter = ScaleLinter(scale: try Scale.linear(), tolerance: 0.5)
        let input: [Double] = [0, -1, 8, 15, 24.5]
        let entries = try linter.lint(input)
        #expect(entries.map(\.isValid) == [true, false, true])
        #expect(entries.map(\.step) == [1, 2, 3])
        #expect(entries.map(\.deviation) == [0, 1, 0.5])
        #expect(try linter.fix(input) == [0, -1, 8, 16, 24])
        #expect(try linter.lint([]).isEmpty)
    }

    @Test func independentRatioTolerance() throws {
        let linter = ScaleLinter(tolerance: 0.5, guesser: ScaleGuesser(tolerance: 0.01))
        #expect(try linter.lint([10, 14, 19.6]).allSatisfy(\.isValid))
        let suggested = try linter.fix([10, 14, 19.6])
        #expect(abs(suggested[1] - 14) < 1e-12)
    }

    @Test func invalidData() throws {
        #expect(throws: ScaleError.insufficientValues) { try Scale.guess(from: [-1, 0, 4, 4]) }
        #expect(throws: ScaleError.insufficientValues) { try ScaleLinter().lint([]) }
        #expect(throws: ScaleError.nonFinite) { try Scale.guess(from: [1, .nan, 2]) }
        #expect(throws: ScaleError.nonFinite) { try ScaleLinter(scale: Scale.linear()).fix([.infinity]) }
        #expect(throws: ScaleError.invalidTolerance) { try ScaleLinter(tolerance: -1).lint([1, 2]) }
        #expect(throws: ScaleError.invalidTolerance) { try ScaleGuesser(tolerance: -1).guess(from: [1, 2]) }
    }

    @Test func documentedTypeScale() throws {
        let type = try Scale.majorThird(base: 16)
        let compact = try type.withRatio(.majorSecond)
        #expect(compact.values(in: 0...2) == [16, 18, 20.25])
        #expect(try type.shifted(by: 2)[0] == 25)
        let descending = try Scale.modular(base: 25, ratio: 0.8)
        #expect(descending.areHarmonic(25, 16))
        let samples = [15.9, 20.1, 24.8, 31.5]
        let canonical = try Scale.guess(from: samples).withBase(16)
        #expect(try ScaleGuesser().align(samples, to: canonical) == [16, 20, 25, 31.25])
    }

    @Test func missingIntermediateStepAffectsInference() throws {
        let endpoints = try Scale.guess(from: [16, 25])
        #expect(endpoints.ratio == .minorSixth)
        let complete = try Scale.guess(from: [16, 20, 25])
        #expect(complete.ratio == .majorThird)
    }
}
