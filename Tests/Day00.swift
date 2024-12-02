import Testing

/// <Title of challenge>
/// https://adventofcode.com/2026/day/<day>

struct Day00 {
    struct Part1: AdventDayPart {}
    struct Part2: AdventDayPart {}
}

extension Day00.Part1 {
//    func calculateResult(for input: String) -> Any {
//        implement solution for part 1 here
//    }

    @Test func example() async throws {
        try await check("exampleInput", yields: "example result")
    }

    @Test func result() async throws {
        try await checkResult()
    }

//    var expectedResult: String? { "result of part 1" }
}

extension Day00.Part2 {
//    func calculateResult(for input: String) -> Any {
//        implement solution for part 2 here
//    }

    @Test func example() async throws {
        try await check("exampleInput", yields: "example result")
    }

    @Test func result() async throws {
        try await checkResult()
    }

//    var expectedResult: String? { "result of part 2" }
}
