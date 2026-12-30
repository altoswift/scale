import AltoScale
import Foundation
import Testing

private struct Reference: Decodable {
    struct Series: Decodable {
        let values: [Double]
        let lookups: [[Double]]
    }

    struct Guess: Decodable {
        let input: [Double]
        let base: Double
        let ratio: Double
    }

    struct Entry: Decodable {
        let original: Double
        let suggested: Double
        let step: Int
        let deviation: Double
        let isValid: Bool
    }

    let cases: [String: Series]
    let guesses: [Guess]
    let input: [Double]
    let lint: [Entry]
    let fixed: [Double]

    static func load() throws -> Self {
        let url: URL
        if let path = ProcessInfo.processInfo.environment["ALTO_SCALE_PHP_REFERENCE"] {
            url = URL(fileURLWithPath: path)
        } else {
            url = try #require(Bundle.module.url(forResource: "php", withExtension: "json", subdirectory: "Fixtures"))
        }
        return try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
    }
}

@Suite struct PHPReferenceTests {
    @Test func progressionsAndInverseLookups() throws {
        let reference = try Reference.load()
        var scales: [String: any ScaleProtocol] = [
            "descending": try Scale.modular(base: 32, ratio: 0.8),
            "linear": try Scale.linear(base: -4, increment: 8),
            "fibonacci": try Scale.fibonacci(multiplier: 3),
            "strands": try Scale.strands(bases: [12, 0, 10, 12], ratio: .octave),
            "overlap": try Scale.strands(bases: [16, 24]),
        ]
        let names = [
            "MinorSecond", "MajorSecond", "MinorThird", "MajorThird", "PerfectFourth", "AugmentedFourth",
            "PerfectFifth", "MinorSixth", "GoldenRatio", "MajorSixth", "MinorSeventh", "MajorSeventh", "Octave",
        ]
        #expect(names.count == Ratio.presets.count)
        for (name, ratio) in zip(names, Ratio.presets) {
            scales[name] = try Scale.modular(base: 16, ratio: ratio)
        }
        #expect(Set(scales.keys) == Set(reference.cases.keys))
        for (name, scale) in scales {
            let series = try #require(reference.cases[name])
            #expect(series.values.count == 17)
            for (step, value) in zip(-6...10, series.values) {
                #expect(abs(scale[step] - value) < 1e-9, "\(name), step \(step)")
            }
            #expect(series.lookups.count == 16)
            for row in series.lookups {
                let input = row[0]
                let index = try scale.step(of: input)
                let snapped = try scale.snap(input)
                #expect(index == Int(row[1]), "\(name), input \(input)")
                #expect(abs(snapped - row[2]) < 1e-9, "\(name), input \(input)")
            }
        }
    }

    @Test func inferenceAndCorrections() throws {
        let reference = try Reference.load()
        for guess in reference.guesses {
            let scale = try Scale.guess(from: guess.input)
            #expect(abs(scale.base - guess.base) < 1e-10)
            #expect(abs(scale.ratio.value - guess.ratio) < 1e-10)
        }
        let linter = ScaleLinter(scale: try Scale.linear(), tolerance: 0.5)
        let actual = try linter.lint(reference.input)
        #expect(actual.count == reference.lint.count)
        for (entry, expected) in zip(actual, reference.lint) {
            #expect(entry.original == expected.original)
            #expect(entry.suggested == expected.suggested)
            #expect(entry.step == expected.step)
            #expect(abs(entry.deviation - expected.deviation) < 1e-10)
            #expect(entry.isValid == expected.isValid)
        }
        #expect(try linter.fix(reference.input) == reference.fixed)
    }
}
