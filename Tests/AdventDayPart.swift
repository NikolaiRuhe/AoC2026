import Foundation
import Testing

/// One day of advent usually has two challenges. Each part should adopt this
/// protocol to receive testing support. The type's must be as follows:
/// `<Module>.Day01.Part2` to support access to test data.
protocol AdventDayPart: Sendable {
    var expectedResult: String? { get }

    /// Implement the challenge here.
    func calculateResult(for input: String) async throws -> Any
}

fileprivate struct NotImplemented: Error {}

extension AdventDayPart {

    func calculateResult(for input: String) async throws -> Any {
        throw NotImplemented()
    }

    var expectedResult: String? {
        nil
    }

    /// Check if `calculateResult` yields the expected result for a given input.
    func checkResult(sourceLocation: SourceLocation = #_sourceLocation) async throws {
        guard let input = readInput() else {
            try Test.cancel("input file not found", sourceLocation: sourceLocation)
        }

        let rawResult: Any
        do {
            rawResult = try await calculateResult(for: input)
        } catch is NotImplemented {
            try Test.cancel("calculateResult not implemented", sourceLocation: sourceLocation)
        }
        let actualResult = String(describing: rawResult)
        if let expectedResult {
            #expect(actualResult == expectedResult, sourceLocation: sourceLocation)
        } else {
            Issue.record("current result: \(actualResult)", severity: .warning, sourceLocation: sourceLocation)
        }
    }

    /// Check if `calculateResult` yields the expected result with the
    /// downloaded test data.
    func check(_ input: String, yields expectedResult: String, sourceLocation: SourceLocation = #_sourceLocation) async throws {
        let rawResult: Any
        do {
            rawResult = try await calculateResult(for: input)
        } catch is NotImplemented {
            try Test.cancel("calculateResult not implemented", sourceLocation: sourceLocation)
        }
        let actualResult = String(describing: rawResult)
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
