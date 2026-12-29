struct LightningPreview {
    enum Mode {
        case explainers, questions
    }

    static let defaultFactCount = 5
    static let defaultSecondsPerFact = 1.5

    let mode: Mode
    let facts: [MathFact]
    let durationPerFact: Duration

    init?(
        mode: Mode, rows: [Int], columns: [Int],
        factCount: Int = Self.defaultFactCount, secondsPerFact: Double = Self.defaultSecondsPerFact
    ) {
        let pool = MathFact.table(rows: rows, columns: columns).shuffled()
        guard !pool.isEmpty, factCount > 0, secondsPerFact > 0 else { return nil }
        self.mode = mode
        durationPerFact = .seconds(secondsPerFact)
        // Small tables repeat only after every selected fact has appeared.
        facts = (0..<factCount).map { pool[$0 % pool.count] }
    }
}
