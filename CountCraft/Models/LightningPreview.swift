struct LightningPreview {
    enum Mode {
        case explainers, questions
    }

    static let count = 5
    static let durationPerFact: Duration = .milliseconds(1_500)

    let mode: Mode
    let facts: [MathFact]

    init?(mode: Mode, rows: [Int], columns: [Int]) {
        let pool = MathFact.table(rows: rows, columns: columns).shuffled()
        guard !pool.isEmpty else { return nil }
        self.mode = mode
        // Small tables repeat only after every selected fact has appeared.
        facts = (0..<Self.count).map { pool[$0 % pool.count] }
    }
}
