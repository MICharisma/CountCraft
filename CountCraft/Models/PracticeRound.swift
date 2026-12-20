struct PracticeRound {
    static let maxQuestions = 5

    enum Result {
        case firstTry, retried, explained
    }

    private let pool: [MathFact]
    private(set) var facts: [MathFact] = []
    private(set) var results: [Result] = []
    private var currentResult = Result.firstTry

    init(rows: [Int], columns: [Int]) {
        pool = rows.flatMap { row in
            columns.map { column in MathFact(a: row, b: column) }
        }
        restart()
    }

    var currentFact: MathFact? {
        facts.dropFirst(results.count).first
    }

    var firstTryCount: Int {
        results.count { $0 == .firstTry }
    }

    mutating func showExplanation() {
        currentResult = .explained
    }

    mutating func recordAnswer(isCorrect: Bool) {
        if isCorrect {
            results.append(currentResult)
            currentResult = .firstTry
        } else if currentResult == .firstTry {
            currentResult = .retried
        }
    }

    mutating func restart() {
        facts = Array(pool.shuffled().prefix(Self.maxQuestions))
        results = []
        currentResult = .firstTry
    }
}
