//
//  TablePracticeGridView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct TablePracticeGridView: View {
    let operation: OperationType
    let rowValues: [Int]
    let columnValues: [Int]
    let statsByFact: [FactKey: FactStats]
    let answersShown: Bool
    let numberStyle: NumberStyle
    let onSelectFact: (MathFact) -> Void

    var body: some View {
        MathGrid(
            rows: rowValues, columns: columnValues, columnLengths: columnValues.map(columnLength),
            corner: operation.gridSymbol, tint: operation.gridTint, numberStyle: numberStyle
        ) { row, column in
            let fact = MathFact(a: row, b: column)
            let stats = statsByFact[FactKey(a: row, b: column)]
            let label = Self.cellLabel(for: operation, fact: fact, stats: stats, answersShown: answersShown)
            Button {
                onSelectFact(fact)
            } label: {
                FactCell(label: label, status: stats, isInteractive: !answersShown)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibleFact(fact))
            .accessibilityValue(Self.accessibleAnswer(label, stats: stats))
            .accessibilityHint(answersShown ? "Show explanation" : "Enter an answer")
        }
    }

    private func columnLength(_ column: Int) -> Int {
        // Reserve space for revealed answers so a correct guess never shifts the table.
        let maximum = rowValues.last ?? 0
        let row = operation == .sets ? min(maximum, max(rowValues.first ?? 0, (column + 1) / 2)) : maximum
        let answer = operation.answer(for: MathFact(a: row, b: column))
        return NumberFormatting.string(from: answer).count
    }

    static func accessibleAnswer(_ label: String, stats: FactStats?) -> String {
        guard let stats, let correct = stats.lastWasCorrect else {
            return label == "?" ? "Unanswered" : label
        }
        let result = correct ? "Correct" : "Last answer incorrect"
        let answer = label == "?" ? result : "\(label), \(result)"
        return stats.isMastered ? "\(answer), Mastered" : answer
    }

    private func accessibleFact(_ fact: MathFact) -> String {
        switch operation {
        case .addition: "\(fact.a) plus \(fact.b)"
        case .multiplication: "\(fact.a) times \(fact.b)"
        case .exponent: "\(fact.a) to the power of \(fact.b)"
        case .sets: "\(fact.b + 1) choose \(fact.a)"
        }
    }

    static func cellLabel(
        for operation: OperationType,
        fact: MathFact,
        stats: FactStats?,
        answersShown: Bool
    ) -> String {
        if answersShown || stats?.lastWasCorrect == true {
            return displayLabel(for: operation, answer: operation.answer(for: fact))
        }
        return "?"
    }

    static func displayLabel(for operation: OperationType, answer: Int) -> String {
        if operation == .sets, answer == 0 {
            return "∅"
        }
        return NumberFormatting.string(from: answer)
    }
}

extension OperationType {
    var gridSymbol: String {
        switch self {
        case .addition: "+"
        case .multiplication: "×"
        case .exponent: "xⁿ"
        case .sets: "C"
        }
    }

    var gridTint: Color {
        switch self {
        case .addition: .blue
        case .multiplication: .mint
        case .exponent: .indigo
        case .sets: .orange
        }
    }
}
