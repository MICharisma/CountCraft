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
        if operation == .squares {
            SquaresGrid(bases: rowValues, numberStyle: numberStyle) { base, prompt in
                factButton(MathFact(a: base, b: 2), prompt: prompt)
            }
        } else {
            MathGrid(
                rows: rowValues, columns: columnValues, columnLengths: columnValues.map(columnLength),
                corner: operation.gridSymbol, tint: operation.gridTint, numberStyle: numberStyle
            ) { row, column in
                factButton(MathFact(a: row, b: column))
            }
        }
    }

    private func factButton(_ fact: MathFact, prompt: Text? = nil) -> some View {
        let stats = statsByFact[FactKey(a: fact.a, b: fact.b)]
        let label = Self.cellLabel(for: operation, fact: fact, answersShown: answersShown)
        return Button {
            onSelectFact(fact)
        } label: {
            FactCell(label: label, status: stats, isInteractive: !answersShown, prompt: prompt)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(operation.accessibleFact(fact))
        .accessibilityValue(Self.accessibleAnswer(label, stats: stats))
        .accessibilityHint(answersShown ? "Show explanation" : "Enter an answer")
    }

    private func columnLength(_ column: Int) -> Int {
        // Reserve space for answers so switching between Practice and Explore keeps the grid aligned.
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

    static func cellLabel(for operation: OperationType, fact: MathFact, answersShown: Bool) -> String {
        guard answersShown else { return "?" }
        let answer = operation.answer(for: fact)
        if operation == .sets, answer == 0 {
            return "∅"
        }
        return NumberFormatting.string(from: answer)
    }
}

extension OperationType {
    func accessibleFact(_ fact: MathFact) -> String {
        switch self {
        case .addition: "\(fact.a) plus \(fact.b)"
        case .multiplication: "\(fact.a) times \(fact.b)"
        case .exponent: "\(fact.a) to the power of \(fact.b)"
        case .squares: "\(fact.a) squared"
        case .sets: "\(fact.b + 1) choose \(fact.a)"
        }
    }

    var gridSymbol: String {
        switch self {
        case .addition: "+"
        case .multiplication: "×"
        case .exponent: "xⁿ"
        case .squares: "x²"
        case .sets: "C"
        }
    }

    var gridTint: Color {
        switch self {
        case .addition: .blue
        case .multiplication: .mint
        case .exponent: .indigo
        case .squares: .purple
        case .sets: .orange
        }
    }
}
