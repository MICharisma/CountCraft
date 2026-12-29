import Testing
@testable import CountCraft

struct ReviewOperandTests {
    @Test func reviewIncludesOneHundredSquaredAndSeparatesItFromExponents() {
        let guess = PracticeGuess(
            operation: .squares, difficulty: .medium, a: 100, b: 2,
            correctAnswer: 10_000, userAnswer: 10_000, isCorrect: true,
            inputMode: .freeEntry, answersShown: false, profile: nil
        )
        let review = ReviewGuessesViewModel(guesses: [guess])
        #expect(review.filteredGuesses == [guess])
        review.operationFilter = .exponent
        #expect(review.filteredGuesses.isEmpty)
        review.operationFilter = .squares
        #expect(review.filteredGuesses == [guess])
    }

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
