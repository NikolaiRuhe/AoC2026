import Testing
import AoCUtilities

/// Sprawling Warehouse
/// https://adventofcode.com/2026/day/11

struct Day11: AdventDay {
    struct Part1: AdventDayPart<Day11> {}
    struct Part2: AdventDayPart<Day11> {}

    var cpu: NorthPoleCPU

    init(_ input: String) async throws {
        self.cpu = NorthPoleCPU(input)
    }
}

extension Day11.Part1 {
    func calculateResult(for input: Input) -> Any {
        input.cpu.compute(2026)
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "3545")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "27248337")
    }
}

extension Day11.Part2 {
    func calculateResult(for input: Input) -> Any {
        input.cpu.reverseCompute(2026)
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "40")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "207873533846238")
    }
}

struct NorthPoleCPU {
    var instructions: [Instruction]

    init(_ input: String) {
        self.instructions = input
            .lines
            .map { Instruction($0) }
    }

    func compute(_ input: Int) -> Int {
        instructions.reduce(input) { input, instruction in
            instruction.eval(input)
        }
    }

    func reverseCompute(_ output: Int) -> Int {
        var accs: [ClosedRange<Int>] = [output ... output]
        for i in instructions.indices.reversed() {
            let instruction = instructions[i]
            accs = accs.flatMap { instruction.reverseEval($0) }

            print("""
                evaluated \(instructions.count - i) \
                of \(instructions.count) instructions, \
                ranges: \(accs.count), \
                overall: \(accs.reduce(0) { $0 + $1.count })
                """)
        }

        return accs.reduce(0) { $0 + $1.count }
    }
}

struct Instruction: CustomStringConvertible {
    enum Opcode { case add, sub }

    var opcode: Opcode
    var value: Int
    var condition: Condition?

    init(_ input: Substring) {
        let parts = input.split(separator: " ")
        if parts[2] == "acc" {
            self.opcode = .add
            self.value = Int(parts[4])!
        } else {
            self.opcode = .sub
            self.value = Int(parts[2])!
        }
        if parts.count == 9 {
            let cond = Int(parts[8])!
            self.condition = parts[7] == "<" ? .less(cond) : .greater(cond)
        }
    }

    func eval(_ acc: Int) -> Int {
        if condition.map({ $0(acc) }) ?? true {
            switch opcode {
            case .add: value + acc
            case .sub: value - acc
            }
        } else {
            acc
        }
    }

    func reverseEval(_ accs: ClosedRange<Int>) -> [ClosedRange<Int>] {
        let input = switch opcode {
        case .add: accs.lowerBound - value ... accs.upperBound - value
        case .sub: value - accs.upperBound ... value - accs.lowerBound
        }

        guard let condition else { return [ input ] }

        let trueInput = condition(input)
        let falseInput = condition.reversed(accs)

        switch (falseInput, trueInput) {
        case (var a?, var b?):
            if a.lowerBound > b.lowerBound { swap(&a, &b) }
            let gap = b.lowerBound - min(a.upperBound, b.upperBound)
            if gap > 1 { return [a, b] }
            return [a.lowerBound ... max(a.upperBound, b.upperBound) ]
        case (.none, let b?): return [ b ]
        case (let a?, .none): return [ a ]
        case (.none, .none):  return []
        }
    }

    var description: String {
        let ins = switch opcode {
        case .add: "acc + \(value)"
        case .sub: "\(value) - acc"
        }
        guard let condition else { return ins }
        return switch condition {
        case .less(let cond):    "\(ins) if acc < \(cond)"
        case .greater(let cond): "\(ins) if acc > \(cond)"
        }
    }

    enum Condition {
        case less(Int)
        case greater(Int)

        func callAsFunction(_ acc: Int) -> Bool {
            switch self {
            case .less(let than): acc < than
            case .greater(let than): acc > than
            }
        }

        var reversed: Self {
            switch self {
            case .less(let cond): .greater(cond - 1)
            case .greater(let cond): .less(cond + 1)
            }
        }

        func callAsFunction(_ range: ClosedRange<Int>) -> ClosedRange<Int>? {
            switch self {
            case .less(let cond):
                if range.lowerBound >= cond { return nil }
                if range.upperBound < cond { return range }
                return range.lowerBound ... cond - 1
            case .greater(let cond):
                if range.upperBound <= cond { return nil }
                if range.lowerBound > cond { return range }
                return cond + 1 ... range.upperBound
            }
        }
    }
}

fileprivate let sampleInput = """
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359
    """
