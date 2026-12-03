import Foundation

/// A rectangular area of coordinates. Can be iterated over in a row first
/// manner.
struct CoordRect: Hashable, RandomAccessCollection {
    typealias Index = Int
    typealias Element = Coord
    typealias SubSequence = Self

    var origin: Coord
    var size: Coord
    var startIndex: Index
    var endIndex: Index

    init(rowWidth: Int, colHeight: Int) {
        self.origin = .zero
        self.size = Coord(row: colHeight, col: rowWidth)
        self.startIndex = 0
        self.endIndex = colHeight * rowWidth
    }

    /// number of columns
    var rowWidth: Int { size.col }

    /// number of rows
    var colHeight: Int { size.row }

    func index(of position: Coord) -> Int? {
        if position.row <  origin.row            { return nil }
        if position.row >= origin.row + size.row { return nil }
        if position.col <  origin.col            { return nil }
        if position.col >= origin.col + size.col { return nil }

        let offset = position - origin
        let index = offset.col * rowWidth + offset.row
        return index >= startIndex && index < endIndex ? index : nil
    }

    func contains(_ position: Coord) -> Bool {
        index(of: position) != nil
    }

    subscript(position: Index) -> Coord {
        Coord(index: position, rowWidth: rowWidth)
    }

    subscript(_ bounds: Range<Index>) -> SubSequence {
        precondition(indices.contains(bounds))
        var copy = self
        copy.startIndex = bounds.lowerBound
        copy.endIndex = bounds.upperBound
        return copy
    }

    func makeIterator() -> Iterator {
        Iterator(self)
    }

    struct Iterator: IteratorProtocol {
        let coordRect: CoordRect
        var position: CoordRect.Index

        init(_ coordRect: CoordRect) {
            self.coordRect = coordRect
            self.position = coordRect.startIndex
        }

        mutating func next() -> Coord? {
            if position == coordRect.endIndex { return nil }
            defer { position += 1 }
            return coordRect[position]
        }
    }
}
