import Foundation

extension RandomAccessCollection where Self: MutableCollection, Element: RandomAccessCollection & MutableCollection, Index == Int, Element.Index == Int {

    subscript(_ coord: Coord) -> Element.Element {
        get { self[coord.row][coord.col] }
        set { self[coord.row][coord.col]  = newValue }
    }

    var dimensions: Coord { .init(row: count, col: first?.count ?? 0) }
    var rowIndices: Range<Int> { startIndex ..< endIndex }
    var colIndices: Range<Int> { 0 ..< (first?.count ?? 0) }

    var coordinates: some Sequence<Coord> {
        rowIndices.lazy.flatMap { row in
            colIndices.map { col in Coord(row: row, col: col) }
        }
    }

    var transposed: [[Element.Element]] {
        if isEmpty { return [] }
        let vertical = indices
        let horizontal = self[0].indices
        precondition(allSatisfy { $0.count == horizontal.count })

        return horizontal.map { h in vertical.map { v in self[v][h] } }
    }

    func render(transform: (Coord, Element.Element) -> Character) -> String {
        enumerated().map { row, line in
            String(line.enumerated().map { col, element in
                transform(Coord(row: row, col: col), element)
            })
        }.joined(separator: "\n")
    }
}

func makeGrid<E>(of element: E, dimensions: Coord) -> [[E]] {
    Array(repeating: Array(repeating: element, count: dimensions.col), count: dimensions.row)
}

extension RandomAccessCollection where Self: MutableCollection, Element: StringProtocol, Index == Int {
    subscript(_ coord: Coord) -> Character {
        get { self[coord.row][coord.col] }
    }

    var rowIndices: Range<Int> { startIndex ..< endIndex }
    var colIndices: Range<Int> { 0 ..< (first?.count ?? 0) }

    var coordinates: some Sequence<Coord> {
        rowIndices.lazy.flatMap { row in
            colIndices.map { col in Coord(row: row, col: col) }
        }
    }

    var transposed: [String] {
        if isEmpty { return [] }
        let vertical = indices
        let horizontal = self[0].indices
        precondition(allSatisfy { $0.count == horizontal.count })

        return horizontal.map { h in String(vertical.map { v in self[v][h] }) }
    }
}
