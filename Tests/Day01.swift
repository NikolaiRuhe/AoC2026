import Testing
import AoCUtilities

/// Dusty Shed
/// https://adventofcode.com/2026/day/1

struct Day01: AdventDay {
    struct Part1: AdventDayPart<Day01> {}
    struct Part2: AdventDayPart<Day01> {}

    var numbersInOrderOfOccurrence: [Int]

    init(_ input: String) async throws {
        self.numbersInOrderOfOccurrence = input
            .lines
            .map { Int($0)! }
            .counts
            .sorted { $0.1 < $1.1 }
            .map { $0.0 }
    }
}

extension Day01.Part1 {
    func calculateResult(for input: Input) -> Any {
        input
            .numbersInOrderOfOccurrence
            .reversed()[0..<3]
            .reduce(1, *)
    }

    @Test func example() async throws {
        try await check(exampleInput, yields: "186276")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "147517440")
    }
}

extension Day01.Part2 {
    func calculateResult(for input: Input) -> Any {
        input
            .numbersInOrderOfOccurrence
            .self[0..<3]
            .reduce(1, *)
    }

    @Test func example() async throws {
        try await check(exampleInput, yields: "193050")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "333520242")
    }
}

fileprivate let exampleInput = """
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """
