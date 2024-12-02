import Testing
import AoCUtilities

/// <#Title of challenge#>
/// https://adventofcode.com/2026/day/<#day#>

struct Day00: AdventDay {
    struct Part1: AdventDayPart<Day00> {}
    struct Part2: AdventDayPart<Day00> {}

    var lines: [Substring]

    init(_ input: String) async throws {
        self.lines = input.lines
    }
}

extension Day00.Part1 {
    func calculateResult(for input: Input) -> Any {
        "<#calculate result#>"
    }

    @Test func example() async throws {
        try await check("exampleInput", yields: "<#expected result#>")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "<#expected result#>")
    }
}

extension Day00.Part2 {
    func calculateResult(for input: Input) -> Any {
        "<#calculate result#>"
    }

    @Test func example() async throws {
        try await check("exampleInput", yields: "<#expected result#>")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "<#expected result#>")
    }
}
