import Testing

/// Fulminating Farmland
/// https://adventofcode.com/2026/day/2

struct Day02 {
    struct Part1: AdventDayPart {}
    struct Part2: AdventDayPart {}
}

extension Day02.Part1 {
    func calculateResult(for input: String) -> Any {
        input
            .compactMap(Color.init)
            .reduce(Distance.start) { $0.advanced(to: $1) }
    }

    @Test func example1() async throws {
        try await check("obbvb", yields: "16")
    }

    @Test func example2() async throws {
        try await check("roygbv", yields: "11")
    }

    @Test func example3() async throws {
        try await check("vbgyor", yields: "30")
    }

    @Test func example4() async throws {
        try await check("vvvvvv", yields: "35")
    }

    @Test func result() async throws {
        try await checkResult()
    }

    var expectedResult: String? { "3337" }
}

extension Day02.Part2 {
    func calculateResult(for input: String) -> Any {
        var countsOfColors = input
            .compactMap(Color.init)
            .counts

        var distance = Distance.start
        while !countsOfColors.isEmpty {
            for offset in 0 ..< Color.count {
                let color = distance.color(atOffset: offset)
                let count = countsOfColors.removeValue(forKey: color)
                if let count {
                    distance.rawValue += count * Color.count - offset
                    break
                }
            }
        }

        return distance
    }

    @Test func example1() async throws {
        try await check("rybryb", yields: "32")
    }

    @Test func example2() async throws {
        try await check("vrvbvg", yields: "33")
    }

    @Test func example3() async throws {
        try await check("groovyyoyo", yields: "55")
    }

    @Test func example4() async throws {
        try await check("roygbvroygbvroygbv", yields: "103")
    }

    @Test func result() async throws {
        try await checkResult()
    }

    var expectedResult: String? { "5539" }
}

fileprivate enum Color: Int, CaseIterable {
    case red, orange, yellow, green, blue, violet

    static let count: Int = allCases.count

    init?(_ character: Character) {
        switch character {
        case "r": self = .red
        case "o": self = .orange
        case "y": self = .yellow
        case "g": self = .green
        case "b": self = .blue
        case "v": self = .violet
        default: return nil
        }
    }

    func advanced(by amount: Int) -> Self {
        var raw = (rawValue + amount)
            .quotientAndRemainder(dividingBy: Self.count)
            .remainder
        if raw < 0 { raw += Self.count }
        return .init(rawValue: raw)!
    }
}

fileprivate struct Distance: RawRepresentable, CustomStringConvertible {
    var rawValue: Int

    static let start: Self = Self(rawValue: 0)

    func advanced(to color: Color) -> Self {
        let distance = color.rawValue - rawValue % Color.count
        var rawValue = self.rawValue + distance
        if distance <= 0 { rawValue += Color.count }
        return .init(rawValue: rawValue)
    }

    func color(atOffset offset: Int) -> Color {
        var rawColor = rawValue % Color.count - offset
        if rawColor < 0 { rawColor += Color.count }
        return Color(rawValue: rawColor)!
    }

    var description: String { String(describing: rawValue) }
}
