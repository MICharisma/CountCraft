import Testing
@testable import CountCraft

struct ReviewOperandTests {
    @Test func reviewIncludesLargeOperandsByDefaultAndAfterReset() {
        let guesses = [(40, 3), (3, 40)].map { a, b in
            PracticeGuess(
                operation: .multiplication,
                difficulty: .medium,
                a: a,
                b: b,
                correctAnswer: a * b,
                userAnswer: a * b,
                isCorrect: true,
                inputMode: .freeEntry,
                answersShown: false,
                profile: nil
            )
        }
        let viewModel = ReviewGuessesViewModel(guesses: guesses)
        #expect(viewModel.filteredGuesses.count == 2)

        viewModel.operandMaxA = 12
        #expect(viewModel.filteredGuesses.map(\.a) == [3])
        viewModel.operandMaxB = 12
        #expect(viewModel.filteredGuesses.isEmpty)

        viewModel.resetOperandFilter(.a)
        #expect(viewModel.filteredGuesses.map(\.a) == [40])
        viewModel.resetOperandFilter(.b)
        #expect(viewModel.filteredGuesses.count == 2)
    }
}
