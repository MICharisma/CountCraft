import Testing
@testable import CountCraft

struct FreeEntryTests {
    @Test func keypadAcceptsAllPracticeAnswers() {
        for operation in [OperationType.addition, .multiplication, .exponent] {
            for a in operation.operandRange {
                for b in operation.operandRange {
                    let answer = operation.answer(for: MathFact(a: a, b: b))
                    let digits = String(answer).compactMap(\.wholeNumberValue)
                    let entry = digits.reduce("") { GuessFreeEntryView.appending($1, to: $0) }
                    #expect(Int(entry) == answer)
                }
            }
        }
    }

    @Test func keypadIgnoresOverflowAndReplacesLeadingZero() {
        let maximum = String(Int.max)
        #expect(GuessFreeEntryView.appending(0, to: maximum) == maximum)
        #expect(GuessFreeEntryView.appending(4, to: "0") == "4")
    }
}
