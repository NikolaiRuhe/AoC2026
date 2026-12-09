import Testing
import AoCUtilities
import Foundation

/// Word Pass
/// https://adventofcode.com/2026/day/8

struct Day08: AdventDay {
    struct Part1: AdventDayPart<Day08> {}
    struct Part2: AdventDayPart<Day08> {}

    var pass: PassPassword

    init(_ input: String) async throws {
        self.pass = PassPassword(input)
    }
}

extension Day08.Part1 {
    func calculateResult(for input: Input) -> Any {
        input.pass.value
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "dceacbed")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "sjgdckfjgdpsdcsj")
    }
}

extension Day08.Part2 {
    func calculateResult(for input: Input) -> Any {
        let offset = 100_000_000_000_000
        let lowerBound = input.pass.range.lowerBound + offset
        let upperBound = input.pass.range.upperBound + offset
        let pass = PassPassword(
            seed: input.pass.seed,
            range: lowerBound ... upperBound
        )
        return pass.value
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "edebcaac")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "psgcdpskfjjscdps")
    }
}

struct PassPassword {
    var seed: Array<Character>
    var range: ClosedRange<Int>

    init(_ input: String) {
        let words = input.lines.map { $0.split(separator: " ").last! }
        let seed = Array(words[0])
        let start = Int(words[1])! - 1
        let length = Int(words[2])!
        self.init(seed: seed, range: start ... (start + length - 1))
    }

    init(seed: Array<Character>, range: ClosedRange<Int>) {
        self.seed = seed
        self.range = range
    }

    func sourceRange(_ iteration: Int) -> ClosedRange<Int> {
        iteration ... (iteration * 2)
    }

    func targetRange(_ iteration: Int) -> Range<Int> {
        let targetStartIndex = iteration * (iteration + 1) / 2 + seed.count
        let targetEndIndex = targetStartIndex + iteration + 1
        return targetStartIndex ..< targetEndIndex
    }

    func iteration(at targetIndex: Int) -> Int {
        (targetIndex - seed.count).reverseGaussianSum
    }

    subscript(_ targetIndex: Int) -> Character {
        var index = targetIndex
        while index >= seed.count {
            let iteration = iteration(at: index)
            let sourceOffset = sourceRange(iteration).upperBound
            let targetOffset = targetRange(iteration).lowerBound
            index = sourceOffset + targetOffset - index
        }
        return seed[index]
    }

    var value: String {
        String(range.map { self[$0] })
    }
}

extension Int {
    var reverseGaussianSum: Int {
        (Int(sqrt(Double(self) * 8 + 1)) - 1) / 2
    }
}

fileprivate let sampleInput = """
    Seed: abcde
    Password start: 60
    Password length: 8
    """
