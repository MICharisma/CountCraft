import Testing
@testable import CountCraft

@MainActor
struct LightningPreviewTests {
    @Test func bothModesShowFiveDistinctFactsFromTheSelectedSteps() throws {
        let rows = [2, 6, 10]
        let columns = [7, 9, 11]
        for mode in [LightningPreview.Mode.explainers, .questions] {
            let preview = try #require(LightningPreview(mode: mode, rows: rows, columns: columns))
            #expect(preview.facts.count == 5)
            #expect(preview.durationPerFact == .milliseconds(1_500))
            #expect(Set(preview.facts).count == 5)
            #expect(preview.facts.allSatisfy { rows.contains($0.a) && columns.contains($0.b) })
        }
    }

    @Test func customLengthAndTimingApplyToBothModes() throws {
        for mode in [LightningPreview.Mode.explainers, .questions] {
            let quick = try #require(LightningPreview(
                mode: mode, rows: [7], columns: [8], factCount: 1, secondsPerFact: 0.5
            ))
            #expect(quick.facts == [MathFact(a: 7, b: 8)])
            #expect(quick.durationPerFact == .milliseconds(500))

            let longer = try #require(LightningPreview(
                mode: mode, rows: [7], columns: [8], factCount: 20, secondsPerFact: 10
            ))
            #expect(longer.facts.count == 20)
            #expect(longer.durationPerFact == .seconds(10))
        }
    }

    @Test func smallScopesCycleWithoutAddingOtherFacts() throws {
        let preview = try #require(LightningPreview(mode: .questions, rows: [4], columns: [3, 8]))
        let expected = Set([MathFact(a: 4, b: 3), MathFact(a: 4, b: 8)])
        #expect(preview.facts.count == 5)
        #expect(Set(preview.facts) == expected)
        for (first, second) in zip(preview.facts, preview.facts.dropFirst()) {
            #expect(first != second)
        }

        let single = try #require(LightningPreview(mode: .explainers, rows: [7], columns: [8]))
        #expect(single.facts == Array(repeating: MathFact(a: 7, b: 8), count: 5))
    }

    @Test func emptyTableCannotStartAPreview() {
        #expect(LightningPreview(mode: .questions, rows: [], columns: [1]) == nil)
        #expect(LightningPreview(mode: .explainers, rows: [1], columns: []) == nil)
    }
}
