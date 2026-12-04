import Testing
import Foundation

/// Perilous Pier
/// https://adventofcode.com/2026/day/4

struct Day04 {
    struct Part1: AdventDayPart {}
    struct Part2: AdventDayPart {}
}

extension Day04.Part1 {
    func calculateResult(for input: String) -> Any {
        input
            .lines
            .map { $0.lengthOfShortestInstructionPattern }
            .reduce(0, +)
    }

    @Test func example() async throws {
        for (barcode, expected) in sampleInput {
            try await check(barcode, yields: "\(expected.count)")
        }
    }

    @Test func result() async throws {
        try await checkResult()
    }

    var expectedResult: String? { "8122" }
}

extension Day04.Part2 {
    func calculateResult(for input: String) -> Any {
        let joined = input
            .lines
            .joined()
        return joined[...].lengthOfShortestInstructionPatternPart2
    }

    @Test func example() async throws {
        try await check("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r", yields: "16")
    }

    @Test func result() async throws {
        try await checkResult()
    }

    var expectedResult: String? { "1902" }
}

extension Substring {
    var lengthOfShortestInstructionPattern: Int {
        let symbols = Set(utf8.filter { $0 != .questionMark })
            .sorted()
        let symbolsCount = symbols.count
        if symbolsCount <= 1 { return 1 }
        let characters = Array(utf8)

        for patternLength in 2 ... count {
            let patternCount = Int(pow(Double(symbolsCount), Double(patternLength)))
            patternLoop: for patternID in 0 ..< patternCount {

                var v = patternID
                for index in 0 ..< patternLength {
                    let (q, r) = v.quotientAndRemainder(dividingBy: symbolsCount)
                    v = q
                    var i = index
                    while i < characters.count {
                        defer { i += patternLength }
                        if characters[i] == .questionMark { continue }
                        if characters[i] == symbols[r] { continue }
                        continue patternLoop
                    }
                }
                return patternLength
            }
        }
        fatalError("what?")
    }

    var lengthOfShortestInstructionPatternPart2: Int {
        if Set(utf8.filter { $0 != .questionMark }).count == 1 { return 1 }
        let characters = Array(utf8)

        for patternLength in 2 ... count {
            var pattern = Array(characters.prefix(patternLength))
            func doesItMatch() -> Bool {
                for index in characters.indices {
                    if characters[index] == .questionMark { continue }
                    let p = index % patternLength
                    if pattern[p] == .questionMark {
                        pattern[p] = characters[index]
                    } else if characters[index] != pattern[p] {
                        return false
                    }
                }
                print("pattern:", String(decoding: pattern, as: UTF8.self))
                return true
            }

            if doesItMatch() { return patternLength }
        }
        fatalError("what?")
    }
}

extension UInt8 {
    static let questionMark: Self = 63
}

fileprivate let sampleInput: [String: String] = [
    "o??v???y": "ovyvo",
    "??bg?v??": "bvbg",
    "??b?????": "b",
]
