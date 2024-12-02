import Foundation

extension StringProtocol {
    public subscript(_ position: Int) -> Character {
        get { self[index(startIndex, offsetBy: position)] }
    }
}


extension String {
    var lines: [Substring] { split(separator: "\n") }
}

extension Substring {
    var lines: [Substring] { split(separator: "\n") }
}

extension Dictionary where Value == Int {
    init(countsOf keys: some Sequence<Key>) {
        self = [:]
        for key in keys {
            self[key, default: 0] += 1
        }
    }
}

extension Sequence where Element: Hashable {
    var counts: [Element: Int] {
        Dictionary(countsOf: self)
    }
}
