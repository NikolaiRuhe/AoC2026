import Testing
import AoCUtilities

/// Icy Expanse
/// https://adventofcode.com/2026/day/10

struct Day10: AdventDay {
    struct Part1: AdventDayPart<Day10> {}
    struct Part2: AdventDayPart<Day10> {}

    fileprivate var regions: [Region]

    init(_ input: String) async throws {
        self.regions = input
            .split(separator: "\n\n")
            .map { Region($0) }
    }
}

extension Day10.Part1 {
    func calculateResult(for input: Input) -> Any {
        input
            .regions
            .map { region in
                region.robots
                    .map { region.shortestPath(from: $0) }
                    .reduce(0, +)
            }
            .reduce(1, *)
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "48384")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "36457574400")
    }
}

extension Day10.Part2 {
    func calculateResult(for input: Input) -> Any {
        input
            .regions
            .map { $0.shortestPathInBroadcastMode() }
            .reduce(1, *)
    }

    @Test func exampleRegion1() async throws {
        let region1 = String(sampleInput.split(separator: "\n\n")[0])
        try await check(region1, yields: "21")
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "11424")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "745915392")
    }
}

fileprivate struct Region {
    let walls: [[Bool]]
    var distance: [[Int]]
    var shelters: [Coord] = []
    var robots: [Coord] = []

    init(_ input: Substring) {
        let grid = input.lines.map { Array($0.utf8) }
        for coord in grid.coordinates {
            switch grid[coord] {
            case .atSign: robots.append(coord)
            case .S: shelters.append(coord)
            default: continue
            }
        }
        assert(robots.count == shelters.count)

        self.walls = grid.map { $0.map { $0 == .numberSign } }
        self.distance = makeGrid(of: Int.max, size: walls.coordinates.size)

        // fill the distance map
        for shelter in shelters {
            var toDo: [(Int, Coord)] = [(0, shelter)]
            while !toDo.isEmpty {
                let (step, pos) = toDo.removeLast()
                if distance[pos] < step { continue }
                distance[pos] = step
                assert(shelter == pos || !shelters.contains(pos))

                if !walls[pos.n] { toDo.append((step + 1, pos.n)) }
                if !walls[pos.s] { toDo.append((step + 1, pos.s)) }
                if !walls[pos.e] { toDo.append((step + 1, pos.e)) }
                if !walls[pos.w] { toDo.append((step + 1, pos.w)) }
            }
        }
    }
}

extension Region {
    func printGrid(robotsAt coord: [Coord] = [], _ special: [Coord: Character] = [:]) {
        print(walls.render { c, isWall in
            if let s = special[c] { s }
            else if coord.contains(c) { "🟡" }
            else if robots.contains(c) { "🔸" }
            else if isWall { "🔳"}
            else if shelters.contains(c) { "🌀" }
            else { "⬜️" }
        })
        print("-------------")
    }

    func shortestPath(from start: Coord) -> Int {
        struct Step: Hashable {
            var pos: Coord
            var stepCount: Int = 0
            init(_ coord: Coord, _ stepCount: Int = 0) {
                self.pos = coord
                self.stepCount = stepCount
            }
        }

        var stepsToCoord: [Coord: Int] = [:]
        var minStepsToShelter: Int = .max
        var toDo: [Step] = [Step(start)]

        while !toDo.isEmpty {
            let step = toDo.removeLast()
            if step.stepCount > minStepsToShelter { continue }
            if stepsToCoord[step.pos, default: .max] <= step.stepCount {
                continue
            }
            stepsToCoord[step.pos] = step.stepCount
            if shelters.contains(step.pos) {
                minStepsToShelter = min(minStepsToShelter, step.stepCount)
                continue
            }
            if !walls[step.pos.n] { toDo.append(Step(step.pos.n, step.stepCount + 1)) }
            if !walls[step.pos.s] { toDo.append(Step(step.pos.s, step.stepCount + 1)) }
            if !walls[step.pos.e] { toDo.append(Step(step.pos.e, step.stepCount + 1)) }
            if !walls[step.pos.w] { toDo.append(Step(step.pos.w, step.stepCount + 1)) }
        }

        return minStepsToShelter
    }

    func shortestPathInBroadcastMode() -> Int {
        print("starting region with dimension \(walls.coordinates.size) and \(robots.count) robots")
        var result = (0, 0)
        let duration = ContinuousClock().measure {
            result = _shortestPathInBroadcastMode()
        }
        print("    duration: \(duration), result: \(result.0), iterations: \(result.1)")
        return result.0
    }

    func _shortestPathInBroadcastMode() -> (Int, Int) {
        let start = State(robots, step: 0, region: self)
        var queue = PriorityQueue<State>([start]) { $0.cost < $1.cost }
        var previousStates: Set<[Coord]> = []
        var iterationCount = 0

        while let state = queue.pop() {
            iterationCount += 1
            previousStates.insert(state.positions)

            if state.positions == shelters {
                return (state.stepCount, iterationCount)
            }

            for state in state.nextStates(in: self, seen: previousStates) {
                queue.push(state)
            }
        }
        fatalError("no result")

        struct State: Hashable, CustomStringConvertible {
            var positions: [Coord]
            var stepCount: Int = 0
            var cost: Int

            init(_ pos: [Coord], step: Int, region: Region) {
                self.positions = pos
                self.stepCount = step
                self.cost = pos.map { region.distance[$0] }.max()! + step
            }

            var description: String {
                "\(stepCount): \(cost) [\(positions.map { "\($0)" }.joined(separator: " "))]"
            }

            func nextStates(in region: Region, seen: Set<[Coord]>) -> [Self] {
                Direction
                    .allCases
                    .compactMap { direction in
                        let positions = positions
                            .map { region.walls[$0 + direction] ? $0 : $0 + direction }
                        if seen.contains(positions) { return nil  }
                        return State(positions, step: self.stepCount + 1, region: region)
                    }
            }
        }
    }
}

fileprivate let sampleInput = """
    ###################
    #@#...#@....#@....#
    #.#.#.#.###.#.#####
    #...#.#.#.#.#.#...#
    #.#####.#.#.#.#.#.#
    #....S#...#S#...#S#
    ###################

    #########################
    #@..#.#@....#@..#.#@....#
    #.###.#.#####.#.#.#####.#
    #.....#.#...#.#.#.#.#...#
    #####.#.#.###.###.#.#.###
    #....S#....S#....S#....S#
    #########################

    #########################
    #@..#...#@....#.#@......#
    #.#.#.#.#.#####.#.#.#####
    #.#...#.#.#.....#.#.....#
    #.#######.#.###.#.#####.#
    #...#...#.#...#.#.#...#.#
    #.#.#.###.###.#.#.###.#.#
    #.#....S#.....#S#...#..S#
    #########################
    """
