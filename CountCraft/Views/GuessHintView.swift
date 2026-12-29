//
//  GuessHintView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct GuessHintView: View {
    let operation: OperationType
    let fact: MathFact
    let numberStyle: NumberStyle

    var body: some View {
        switch operation {
        case .exponent:
            expandedExponentView
        case .squares:
            repeatedText(fact.a, count: 2, separator: " × ")
                .font(numberStyle.font(size: 22))
        case .multiplication:
            expandedMultiplicationView
        case .addition:
            expandedAdditionView
        case .sets:
            EmptyView()
        }
    }

    @ViewBuilder private var expandedExponentView: some View {
        if fact.b == 0 {
            VStack(spacing: 4) {
                numberStyle.numberText(fact.a, fallback: .secondary)
                Rectangle()
                    .frame(width: 40, height: 2)
                    .foregroundStyle(.secondary)
                numberStyle.numberText(fact.a, fallback: .secondary)
            }
            .font(numberStyle.font(size: 22))
        } else {
            repeatedText(fact.a, count: fact.b, separator: " x ")
                .font(numberStyle.font(size: 22))
        }
    }

    @ViewBuilder private var expandedMultiplicationView: some View {
        // Match the explanation's groups without giving away a single value as a hint.
        if fact.a > 1, fact.b > 0 {
            repeatedText(fact.b, count: fact.a, separator: " + ")
                .font(numberStyle.font(size: 22))
        }
    }

    private var expandedAdditionView: some View {
        HStack(spacing: 8) {
            repeatedText(1, count: fact.a, separator: " ")
            Text(" ")
            repeatedText(1, count: fact.b, separator: " ")
        }
        .font(numberStyle.font(size: 20))
    }

    private func repeatedText(_ value: Int, count: Int, separator: String) -> Text {
        guard count > 0 else { return numberStyle.numberText(0, fallback: .secondary) }
        return numberStyle.joinedNumbers(
            repeatElement(value, count: count), separator: separator, fallback: .secondary
        )
    }
}
