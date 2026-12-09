import Testing
import AoCUtilities

/// Peaceful Parlor
/// https://adventofcode.com/2026/day/9

struct Day09: AdventDay {
    struct Part1: AdventDayPart<Day09> {}
    struct Part2: AdventDayPart<Day09> {}

    var mainBoard: MainBoard

    init(_ input: String) async throws {
        self.mainBoard = MainBoard(input)
    }
}

extension Day09.Part1 {
    func calculateResult(for input: Input) -> Any {
        var mainBoard = input.mainBoard
        mainBoard.fillInUnambiguousCells()
        return mainBoard.printDuration
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "290521")
    }

    @Test func exampleMini() async throws {
        let input = """
            F-7
            |#|
            L-J
            """
        try await check(input, yields: "50104")
    }

    @Test func example2() async throws {
        try await check(sampleInput2, yields: "1853455")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "8088006628")
    }
}

extension Day09.Part2 {
    func calculateResult(for input: Input) -> Any {
        var mainBoard = input.mainBoard
        mainBoard.completeRouting()
        return mainBoard.printDuration
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "662985")
    }

    @Test func example2() async throws {
        try await check(sampleInput2, yields: "2663193")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "8770222102")
    }
}

struct MainBoard: CustomStringConvertible {
    var grid: [[UInt8]]
    let expectedRouteLength: Int

    init(_ input: String) {
        let grid = input.lines.map { Array($0.utf8) }
        self.expectedRouteLength = grid.rowWidth * grid.colHeight - grid
            .coordinates
            .count { grid[$0] == .block }
        self.grid = grid
    }

    @discardableResult
    mutating func fillInUnambiguousCells() -> Bool {
        let area = grid.coordinates
        while true {
            var didChange = false
            for coord in area {
                guard grid[coord] == .free else { continue }
                switch cellContent(at: coord) {
                case .badStateDetected:
                    return false
                case .ambiguous:
                    continue
                case .content(let cell):
                    grid[coord] = cell
                    didChange = true
                }
            }
            if !didChange { break }
        }
        return true
    }

    enum CellContent { case badStateDetected, ambiguous, content(UInt8) }

    func cellContent(at coord: Coord) -> CellContent {
        let n = grid[coord.n, default: .block].connectable(from: .s)
        let s = grid[coord.s, default: .block].connectable(from: .n)
        let e = grid[coord.e, default: .block].connectable(from: .w)
        let w = grid[coord.w, default: .block].connectable(from: .e)

        let connectedCount = [n, s, w, e].count { $0 == .connected }
        switch connectedCount {
        case 0, 1: break
        case 2: return .content(fillInTwoConnected())
        default: return .badStateDetected
        }

        let blockedCount = [n, s, w, e].count { $0 == .blocked }
        return switch blockedCount {
        case 0, 1: .ambiguous
        case 2: .content(fillInTwoBlocked())
        default: .badStateDetected
        }

        func fillInTwoConnected() -> UInt8 {
            if n == .connected {
                if s == .connected { .ns }
                else if e == .connected { .ne }
                else { .nw }
            } else if s == .connected {
                if e == .connected { .se }
                else { .sw }
            } else { .ew }
        }

        func fillInTwoBlocked() -> UInt8 {
            if n != .blocked {
                if s != .blocked { .ns }
                else if e != .blocked { .ne }
                else { .nw }
            } else if s != .blocked {
                if e != .blocked { .se }
                else { .sw }
            } else { .ew }
        }
    }

    func connectedCellContents(at coord: Coord) -> [UInt8]? {
        let n = grid[coord.n, default: .block].connectable(from: .s)
        let s = grid[coord.s, default: .block].connectable(from: .n)
        let e = grid[coord.e, default: .block].connectable(from: .w)
        let w = grid[coord.w, default: .block].connectable(from: .e)

        let connectedCount = [n, s, w, e].count { $0 == .connected }
        guard connectedCount == 1 else { return nil }

        let dirs: [(Direction, Connectable)] = [
            (.n, n), (.s, s), (.w, w), (.e, e),
        ]
        let connected = dirs.filter { $0.1 == .connected }[0].0

        return dirs
            .filter { $0.1 == .possible }
            .map { UInt8(from: connected, to: $0.0) }
    }

    func findNextOptions() -> (Coord, [UInt8]) {
        for coord in grid.coordinates where grid[coord] == .free {
            if let options = connectedCellContents(at: coord) {
                return (coord, options)
            }
        }
        fatalError("no options found")
    }

    mutating func completeRouting() {
        fillInUnambiguousCells()
        _ = fillInRecursive()
    }

    mutating func fillInRecursive() -> Bool {
        let (coord, options) = findNextOptions()
        let originalGrid = grid
        for option in options {
            grid[coord] = option
            if fillInUnambiguousCells() {
                switch judgeState() {
                case .solved:
                    return true
                case .unsolved:
                    if fillInRecursive() {
                        return true
                    }
                case .unsolvable:
                    break
                }
            }
            grid = originalGrid
        }
        return false
    }

    enum SolvingState {
        case unsolved, solved, unsolvable
    }

    func judgeState() -> SolvingState {
        var seen: Set<Coord> = []
        for coord in grid.coordinates where !seen.contains(coord) {
            let dirs = grid[coord].directions
            if dirs.isEmpty { continue }

            dirLoop: for startDir in dirs {
                var dir = startDir.opposite
                var cursor = coord
                for count in 1... {
                    seen.insert(cursor)

                    let newDir = grid[cursor].exitDirection(entering: dir)
                    guard let newDir else {
                        continue dirLoop
                    }
                    dir = newDir
                    cursor = cursor + dir
                    if cursor == coord {
                        return count == expectedRouteLength ? .solved : .unsolvable
                    }
                }
            }
        }

        return .unsolved
    }

    var printDuration: Int {
        grid.coordinates.reduce(0) {
            $0 + grid[$1].baseCost * $1.positionFactor
        }
    }

    var description: String {
        grid.render { _, cell in
            cell.rendered
        }
    }
}

fileprivate extension Coord {
    var positionFactor: Int {
        row + 1 + col * 1000
    }
}

fileprivate extension UInt8 {
    static let ns:    Self = .verticalBar
    static let ew:    Self = .minus
    static let ne:    Self = .L
    static let nw:    Self = .J
    static let se:    Self = .F
    static let sw:    Self = .seven
    static let block: Self = .numberSign
    static let free:  Self = .dot

    init(from: Direction, to: Direction) {
        switch (from, to) {
        case (.n, .s), (.s, .n): self = .ns
        case (.e, .w), (.w, .e): self = .ew
        case (.e, .n), (.n, .e): self = .ne
        case (.w, .n), (.n, .w): self = .nw
        case (.e, .s), (.s, .e): self = .se
        case (.w, .s), (.s, .w): self = .sw
        default: fatalError("impossible connection")
        }
    }

    var directions: [Direction] {
        switch self {
        case .ns:  [.n, .s]
        case .ew:  [.e, .w]
        case .se:  [.s, .e]
        case .sw:  [.s, .w]
        case .ne:  [.n, .e]
        case .nw:  [.n, .w]
        default:   []
        }
    }

    func exitDirection(entering from: Direction) -> Direction? {
        switch self {
        case .ns:  from == .s ? .s : .n
        case .ew:  from == .w ? .w : .e
        case .se:  from == .n ? .e : .s
        case .sw:  from == .n ? .w : .s
        case .ne:  from == .s ? .e : .n
        case .nw:  from == .s ? .w : .n
        default: nil
        }
    }

    var baseCost: Int {
        switch self {
        case .ns:  2 // |
        case .ew:  3 // -
        case .se:  5 // F
        case .sw:  7 // 7
        case .ne: 11 // L
        case .nw: 13 // J
        default: 0
        }
    }

    func connectable(from direction: Direction) -> Connectable {
        switch self {
        case .ns:    direction.isVertical ? .connected : .blocked
        case .ew:    direction.isHorizontal ? .connected : .blocked
        case .se:    direction == .e || direction == .s ? .connected : .blocked
        case .sw:    direction == .w || direction == .s ? .connected : .blocked
        case .ne:    direction == .e || direction == .n ? .connected : .blocked
        case .nw:    direction == .w || direction == .n ? .connected : .blocked
        case .block: .blocked
        case .free:  .possible
        default:     fatalError("unknown cell")
        }
    }

    var rendered: Character {
        switch self {
        case 124:  "│"
        case  45:  "─"
        case  70:  "┌"
        case  55:  "┐"
        case  76:  "└"
        case  74:  "┘"
        case  35:  "╳"
        default:   "·"
        }
    }
}

fileprivate enum Connectable {
    case blocked
    case possible
    case connected
}

fileprivate let sampleInput = """
    ...#..
    ......
    F...F.
    L..7..
    ......
    ...#..
    """

fileprivate let sampleInput2 = """
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
    """
