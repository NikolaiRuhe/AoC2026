import Testing
import AoCUtilities

/// Rhythmic Factory
/// https://adventofcode.com/2026/day/5

struct Day05: AdventDay {
    struct Part1: AdventDayPart<Day05> {}
    struct Part2: AdventDayPart<Day05> {}

    var microwave: Microwave

    init(_ input: String) async throws {
        self.microwave = Microwave(input[...])
    }
}

extension Day05.Part1 {
    func calculateResult(for input: Input) -> Any {
        input
            .microwave
            .threeButtonPressNumbers
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "4268")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "21037")
    }
}

extension Day05.Part2 {
    func calculateResult(for input: Input) -> Any {
        input
            .microwave
            .anyButtonPressNumbers
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "35332647")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "40146633")
    }
}

struct Microwave {
    var buttons: [Button]

    init(_ input: Substring) {
        self.buttons = input
            .matches(of: #/\[[^\]]+\]/#)
            .compactMap { Button($0.output.dropFirst().dropLast()) }
    }

    var threeButtonPressNumbers: Int {
        var numbers: Set<Int> = []
        let c = buttons.count
        let testCount = c * c * c // three button presses
        for i in 0 ..< testCount {
            var result = 0
            buttons[i % c].apply(to: &result)
            buttons[i / c % c].apply(to: &result)
            buttons[i / c / c % c].apply(to: &result)
            numbers.insert(result)
        }
        return numbers.reduce(0, +)
    }

    var anyButtonPressNumbers: Int {
        var done: Set<Int> = []
        var toDo: Set<Int> = [0]

        while !toDo.isEmpty {
            let number = toDo.removeFirst()
            let inserted = done.insert(number).inserted
            assert(inserted)

            for button in buttons {
                var number = number
                button.apply(to: &number)
                if done.contains(number) == false {
                    toDo.insert(number)
                }
            }
        }

        return done.reduce(0, +)
    }

    enum Button {
        case appendDigit(Int)
        case multiply(by: Int)
        case divide(by: Int)
        case exchangeDigits(from: Int, to: Int)
        case octal
        case backspace

        init?(_ input: Substring) {
            if input == "bksp" {
                self = .backspace
            } else if input == "oct" {
                self = .octal
            } else if let m = input.wholeMatch(of: /(?<f>\d)->(?<t>\d)/) {
                self = .exchangeDigits(from: Int(m.f)!, to: Int(m.t)!)
            } else if let m = input.wholeMatch(of: #//(?<d>\d)/#) {
                self = .divide(by: Int(m.d)!)
            } else if let m = input.wholeMatch(of: #/\*(?<f>\d)/#) {
                self = .multiply(by: Int(m.f)!)
            } else if input.wholeMatch(of: #/\d/#) != nil {
                self = .appendDigit(Int(input)!)
            } else {
                return nil
            }
        }

        func apply(to number: inout Int) {
            switch self {
            case .appendDigit(let digit):
                if number < 1000 {
                    number = number * 10 + digit
                }
            case .multiply(by: let factor):
                let r = number * factor
                if r < 10000 { number = r }
            case .divide(by: let divisor):
                number /= divisor
            case .exchangeDigits(from: let from, to: let to):
                let a = String(number)
                    .map { $0 == "\(from)"[0] ? "\(to)"[0] : $0 }
                number = Int(String(a))!
            case .octal:
                let r = Int(String(number, radix: 8))!
                if r < 10000 { number = r }
            case .backspace:
                number /= 10
            }
        }
    }
}

fileprivate let sampleInput = "[9] [*9] [/2] [1->9] [oct] [bksp]"
