import Testing
import AoCUtilities

/// Obscured Airfield
/// https://adventofcode.com/2026/day/6

struct Day06: AdventDay {
    struct Part1: AdventDayPart<Day06> {}
    struct Part2: AdventDayPart<Day06> {}

    var grid: [[LightID]]
    var knownPositions: [Int: Coord] = [
        1: Coord(row: 47, col: 30),
        2: Coord(row: 29, col: 59),
        3: Coord(row: 56, col: 35)
    ]
    var wantedPosition: Int = 2026

    init(_ input: String) async throws {
        self.grid = GridBuilder(input).grid
    }
}

extension Day06.Part1 {
    func calculateResult(for input: Input) -> Any {
        let area = input.grid.coordinates
        let center = Coord(
            row: area.rowWidth / 2,
            col: area.colHeight / 2
        )
        return input.grid[center]
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "6")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "1365")
    }
}

extension Day06.Part2 {
    func calculateResult(for input: Input) -> Any {
        var grid = input.grid
        let area = grid.coordinates

        func coord(of lightID: LightID) -> Coord {
            area.first { grid[$0] == lightID }!
        }

        func commonOffset() -> Coord? {
            var commonOffset: Coord?
            for id in input.knownPositions.keys.sorted() {
                let pos = input.knownPositions[id]!
                let offset = pos - coord(of: id)
                if let commonOffset {
                    if commonOffset != offset {
                        return nil
                    }
                } else {
                    commonOffset = offset
                }
            }
            return commonOffset!
        }

        for transform in 0 ..< 8 {
            if transform > 0 {
                grid = grid.transposed
                if transform != 4 {
                    grid = grid.verticallyFlipped
                }
            }
            guard let offset = commonOffset() else { continue }
            return coord(of: input.wantedPosition) + offset
        }
        fatalError()
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "12,22") {
            $0.knownPositions = [
                1: Coord(row: 11, col: 20),
                2: Coord(row: 10, col: 22),
                3: Coord(row: 12, col: 20),
            ]
            $0.wantedPosition = 7
        }
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "35,51")
    }
}

typealias LightID = Int

struct GridBuilder {
    var table: [LightID: Light]

    init(_ input: String) {
        let kv = input
            .lines
            .map { Light($0) }
            .map { ($0.id, $0) }

        self.table = Dictionary(uniqueKeysWithValues: kv)

        for (id, light) in table {
            for cID in light.connections {
                table[cID, default: Light(cID)].connections.insert(id)
            }
        }
    }

    subscript(_ id: LightID) -> Light { table[id]! }

    var firstCornerID: LightID {
        table
            .values
            .filter { $0.kind == .corner }
            .map { $0.id }
            .min()!
    }

    var firstRow: [LightID] {
        var currentID = firstCornerID
        var previousID = currentID
        var row: [LightID] = [currentID]
        while true {
            let next = self[currentID]
                .connections
                .first { previousID != $0 && self[$0].kind != .interior }
            guard let next else { fatalError() }
            row.append(next)
            previousID = currentID
            currentID = next
            if self[next].kind == .corner { break }
        }
        return row
    }

    var grid: [[LightID]] {
        var grid: [[LightID]] = []

        var currentRow = self.firstRow
        var usedIDs: Set<LightID> = Set(currentRow)
        grid.append(currentRow)

        while true {
            let prevRow = currentRow
            currentRow = []
            for lightID in prevRow {
                let next = self[lightID]
                    .connections
                    .first { !usedIDs.contains($0) }
                guard let next else { fatalError() }
                currentRow.append(next)
                usedIDs.insert(next)
            }
            grid.append(currentRow)
            if self[currentRow.last!].kind == .corner { break }
        }
        return grid
    }

    struct Light {
        var id: LightID
        var connections: Set<LightID>

        init(_ id: LightID) {
            self.id = id
            self.connections = []
        }

        init(_ line: Substring) {
            let (id, conStr) = line.splitInTwo(at: "-")!
            self.id = LightID(id)!
            let connections = conStr
                .split(separator: ",")
                .map { LightID(String($0))! }
            self.connections = Set(connections)
        }

        var kind: Kind {
            switch connections.count {
            case 2: .corner
            case 3: .edge
            case 4: .interior
            default: fatalError()
            }
        }

        enum Kind {
            case corner, edge, interior
        }
    }
}

fileprivate let sampleInput = """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """
