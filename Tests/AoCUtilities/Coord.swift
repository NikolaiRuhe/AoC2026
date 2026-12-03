import Foundation

/// Two dimensional integer coordinate with row and col.
struct Coord: Hashable, Comparable, CustomStringConvertible {
    var row: Int
    var col: Int

    init(row: Int, col: Int) { self.row = row; self.col = col }
    init(index: Int, rowWidth: Int) {
        (self.row, self.col) = index.quotientAndRemainder(dividingBy: rowWidth)
    }

    var transposed: Coord { Self(row: col, col: row) }
    var n: Coord { Self(row: row - 1, col: col) }
    var s: Coord { Self(row: row + 1, col: col) }
    var w: Coord { Self(row: row, col: col - 1) }
    var e: Coord { Self(row: row, col: col + 1) }

    var description: String { "\(row)|\(col)" }

    static func < (lhs: Coord, rhs: Coord) -> Bool {
        lhs.row < rhs.row || (lhs.row == rhs.row && lhs.col < rhs.col)
    }

    prefix static func - (operand: Self) -> Self { Self(row: -operand.row, col: -operand.col) }
    mutating func negate() { self = -self }
    static func + (lhs: Coord, rhs: Coord) -> Coord { Coord(row: lhs.row + rhs.row, col: lhs.col + rhs.col) }
    static func += (lhs: inout Coord, rhs: Coord) { lhs.row = lhs.row + rhs.row; lhs.col = lhs.col + rhs.col }
    static func - (lhs: Coord, rhs: Coord) -> Coord { Coord(row: lhs.row - rhs.row, col: lhs.col - rhs.col) }
    static func -= (lhs: inout Coord, rhs: Coord) { lhs.row = lhs.row - rhs.row; lhs.col = lhs.col - rhs.col }
    static func + (lhs: Coord, rhs: Direction) -> Coord { lhs + rhs.offset }
    static func += (lhs: inout Coord, rhs: Direction) { lhs += rhs.offset }

    static var zero: Self { .init(row: 0, col: 0) }
}
