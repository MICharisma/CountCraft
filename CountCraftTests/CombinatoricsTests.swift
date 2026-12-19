import Testing
@testable import CountCraft

struct CombinatoricsTests {
    @Test func choosingAllButOneReturnsEverySubsetInOrder() {
        let elements = Array(0..<40)
        let subsets = Combinatorics.combinations(of: elements, choose: 39, limit: 40)
        let expected = elements.reversed().map { omitted in
            elements.filter { $0 != omitted }
        }
        #expect(subsets == expected)
    }

    @Test func limitPreservesTheFirstSubsetsInInputOrder() {
        let subsets = Combinatorics.combinations(of: [4, 3, 2, 1], choose: 2, limit: 4)
        #expect(subsets == [[4, 3], [4, 2], [4, 1], [3, 2]])
    }

    @Test func emptySubsetRespectsTheLimit() {
        #expect(Combinatorics.combinations(of: [], choose: 0, limit: 1) == [[]])
        #expect(Combinatorics.combinations(of: [], choose: 0, limit: 0).isEmpty)
    }
}
