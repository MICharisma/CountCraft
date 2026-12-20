import Testing
@testable import CountCraft

@MainActor
struct PracticeRoundTests {
    @Test func roundDrawsFiveDistinctFactsFromTheSelectedAxes() {
        let rows = [2, 4, 6]
        let columns = [1, 5, 9]
        let round = PracticeRound(rows: rows, columns: columns)

        #expect(round.facts.count == 5)
        #expect(Set(round.facts).count == 5)
        for fact in round.facts {
            #expect(rows.contains(fact.a))
            #expect(columns.contains(fact.b))
        }
    }

    @Test func singleCellRoundFinishesAfterOneCorrectAnswer() {
        var round = PracticeRound(rows: [7], columns: [8])
        #expect(round.currentFact == MathFact(a: 7, b: 8))
        round.recordAnswer(isCorrect: true)
        #expect(round.currentFact == nil)
        #expect(round.firstTryCount == 1)
    }

    @Test func missesAndExplanationsKeepTheQuestionAndOnlyAffectItsScore() throws {
        var round = PracticeRound(rows: [7], columns: [2, 5, 8, 11])
        let facts = round.facts
        try #require(facts.count == 4)

        round.recordAnswer(isCorrect: true)
        #expect(round.firstTryCount == 1)
        round.recordAnswer(isCorrect: false)
        #expect(round.currentFact == facts[1])
        round.recordAnswer(isCorrect: true)
        #expect(round.firstTryCount == 1)

        round.showExplanation()
        #expect(round.currentFact == facts[2])
        round.recordAnswer(isCorrect: true)
        #expect(round.firstTryCount == 1)
        #expect(round.currentFact == facts[3])
        round.recordAnswer(isCorrect: true)
        #expect(round.firstTryCount == 2)
        #expect(round.currentFact == nil)
        #expect(round.results == [.firstTry, .retried, .explained, .firstTry])

        round.restart()
        #expect(round.results.isEmpty)
        #expect(round.currentFact == round.facts.first)
        #expect(Set(round.facts) == Set(facts))
        #expect(round.firstTryCount == 0)
    }
}
