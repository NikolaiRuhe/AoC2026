import Testing
import AoCUtilities

/// Foggy Forest
/// https://adventofcode.com/2026/day/3

struct Day03: AdventDay {
    struct Part1: AdventDayPart<Day03> {}
    struct Part2: AdventDayPart<Day03> {}

    var grid: [[Bool]]

    init(_ input: String) async throws {
        self.grid = input
            .lines
            .map { $0.map { $0 == "#" } }
    }
}

extension Day03.Part1 {

    /// Find squares in grid.
    func calculateResult(for input: Input) -> Any {
        let grid = input.grid
        assert(grid.isSquare)

        var rectCount = 0
        for size in 1 ... grid.count - 1 {
            let rowOffset = Coord(row: size, col: 0)
            let colOffset = Coord(row: 0, col: size)
            let range = CoordRect(
                rowWidth:  grid.count - size,
                colHeight: grid.count - size,
            )
            for coord in range {
                guard grid[coord] else { continue }
                guard grid[coord + rowOffset] else { continue }
                guard grid[coord + colOffset] else { continue }
                guard grid[coord + rowOffset + colOffset] else { continue }
                rectCount += 1
            }
        }
        return rectCount
    }

    @Test func examples() async throws {
        for (numberOfRects, grids) in exampleInput1 {
            for grid in grids {
                try await check(grid, yields: "\(numberOfRects)")
            }
        }
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "411")
    }
}

extension Day03.Part2 {

    /// Find rotated squares in grid.
    func calculateResult(for input: Input) -> Any {
        let grid = input.grid
        var trees = Set(grid.coordinates.filter { grid[$0] })

        var rectCount = 0

        func checkRect(a: Coord, b: Coord, ortho: Coord) {
            guard trees.contains(a + ortho) else { return }
            guard trees.contains(b + ortho) else { return }
            rectCount += 1
        }

        while !trees.isEmpty {
            let cornerA = trees.removeFirst()
            for cornerB in trees {
                let ortho = (cornerB - cornerA).orthogonal
                checkRect(a: cornerA, b: cornerB, ortho: ortho)
                checkRect(a: cornerA, b: cornerB, ortho: -ortho)
            }
        }
        return rectCount / 2
    }

    @Test func examples() async throws {
        for (numberOfRects, grids) in exampleInput2 {
            for grid in grids {
                try await check(grid, yields: "\(numberOfRects)")
            }
        }
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "2730")
    }
}

extension Coord {
    var orthogonal: Coord {
        Coord(row: -col, col: row)
    }
}

fileprivate let exampleInput1: [Int: [String]] = [
    1: [
        """
        #...#
        .....
        .....
        .....
        #...#
        """,

        """
        .#..#
        .....
        .....
        .#..#
        .....
        """,

        """
        .....
        .....
        .##..
        .##..
        .....
        """,

        """
        #.###
        .##.#
        ##.##
        .#.#.
        .##.#
        """,
        ],
    2: [
        """
        #..#
        .##.
        .##.
        #..#
        """,

        """
        #...#
        .....
        ..#.#
        .....
        #.#.#
        """,

        """
        #...#..
        .......
        ..#...#
        .......
        #...#..
        .......
        ..#...#
        """,

        """
        .##..
        .##.#
        .....
        #.##.
        ..##.
        """,
        ],
    5: [
        """
        #.#.#
        .....
        #.#.#
        .....
        #.#.#
        """,
    ],
    30: [
        """
        #####
        #####
        #####
        #####
        #####
        """,
    ],
]

fileprivate let exampleInput2: [Int: [String]] = [
    1: [
        """
        #...#
        .....
        .....
        .....
        #...#
        """,

        """
        .#...
        ....#
        .....
        #....
        ...#.
        """,

        """
        ..#..
        .....
        #...#
        .....
        ..#..
        """,

        """
        ....#..
        .......
        #......
        .......
        ......#
        .......
        ..#....
        """,
    ],
    6: [
        """
        #..#..#
        .......
        .......
        #..#..#
        .......
        .......
        #..#..#
        """,

        """
        ..#....
        ....#..
        .#....#
        ...#...
        #....#.
        ..#....
        ....#..
        """,
    ],
    5: [
        """
        #.###
        .##.#
        ##.##
        .#.#.
        .##.#
        """,
    ],
    196: [
        """
        #######
        #######
        #######
        #######
        #######
        #######
        #######
        """,
    ],
]
