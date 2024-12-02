import Foundation
import Testing

/// Common input parsing for both parts of one day.
protocol AdventDay {
    init(_ input: String) async throws
}

/// One day of advent usually has two challenges. Each part should adopt this
/// protocol to receive testing support. The type's must be as follows:
/// `<Module>.Day01.Part2` to support access to test data.
protocol AdventDayPart<Input>: Sendable {
    associatedtype Input: AdventDay

    /// Implement the challenge here.
    func calculateResult(for input: Input) async throws -> Any
}

extension AdventDayPart {
    /// Check if `calculateResult` yields the expected result for a given input.
    func checkMainInput(yields expectedResult: String = "<#expected result#>", sourceLocation: SourceLocation = #_sourceLocation) async throws {
        guard let input = readInput() else {
            try Test.cancel("input file not found", sourceLocation: sourceLocation)
        }

        let rawResult = try await calculateResult(for: Input(input))
        let actualResult = String(describing: rawResult)
        if actualResult == "<#calculate result#>" {
            try Test.cancel("calculateResult not implemented", sourceLocation: sourceLocation)
        }
        if expectedResult != "<#expected result#>" {
            #expect(actualResult == expectedResult, sourceLocation: sourceLocation)
        } else {
            try Test.cancel("current result: \(actualResult)", sourceLocation: sourceLocation)
        }
    }

    /// Check if `calculateResult` yields the expected result with the
    /// downloaded test data.
    func check(
        _ inputString: String,
        yields expectedRawResult: Any,
        sourceLocation: SourceLocation = #_sourceLocation,
        inputMod: (inout Input) -> Void = { _ in }
    ) async throws {
        var input = try await Input(inputString)
        inputMod(&input)
        let rawResult = try await calculateResult(for: input)
        let actualResult = String(describing: rawResult)
        if actualResult == "<#calculate result#>" {
            try Test.cancel("calculateResult not implemented", sourceLocation: sourceLocation)
        }
        let expectedResult = String(describing: expectedRawResult)
        #expect(actualResult == expectedResult, sourceLocation: sourceLocation)
    }
}

extension AdventDayPart {
    fileprivate var dataFilename: String {
        let typeName = String(reflecting: Self.self)
        let match = typeName.wholeMatch(of: /\w+\.(?<day>Day\d+)\.Part\d/)
        guard let match else { fatalError("Bad type name: \(typeName)") }
        return String(match.day)
    }

    fileprivate var inputFileURL: URL? {
        Bundle.module.url(
            forResource: dataFilename,
            withExtension: "txt",
            subdirectory: "Input",
        )
    }

    fileprivate func readInput() -> String? {
        inputFileURL.flatMap {
            try? String(contentsOf: $0, encoding: .utf8)
                .replacingOccurrences(of: "\r", with: "")
        }
    }
}
