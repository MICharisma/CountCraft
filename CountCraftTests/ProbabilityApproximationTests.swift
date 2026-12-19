import Foundation
import Testing
@testable import CountCraft

struct ProbabilityApproximationTests {
    @Test func rareOutcomesKeepDenominatorsLargerThanInt() {
        for (trials, successes, outcomes) in [(25, 1, 6), (40, 1, 6), (18, 4, 52)] {
            let fraction = Probability.atLeastSuccesses(
                trials: trials,
                successesAtLeast: trials,
                successOutcomes: successes,
                totalOutcomes: outcomes
            )
            let approximation = fraction.simpleApproximation
            #expect(approximation.numerator == 1)
            #expect(approximation.denominator == pow(Decimal(outcomes / successes), trials))
        }
    }

    @Test func approximatesBothSidesOfOneHalfAndHandlesEndpoints() {
        for (value, expected) in [(0, "0/1"), (3, "1/3"), (5, "1/2"), (7, "2/3"), (10, "1/1")] {
            let fraction = Fraction(numerator: value, denominator: 10)
            #expect(fraction.simpleApproximation.formatted == expected)
        }
    }
}
