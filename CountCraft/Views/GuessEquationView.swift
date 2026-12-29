//
//  GuessEquationView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct GuessEquationView: View {
    let operation: OperationType
    let fact: MathFact
    let numberStyle: NumberStyle
    var scale: CGFloat = 1
    @AccessibilityFocusState(for: .voiceOver) private var questionFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            if operation.usesExponentNotation {
                numberStyle.numberText(fact.a)
                numberStyle.numberText(fact.b)
                    .font(numberStyle.font(size: 20 * scale, weight: .semibold))
                    .baselineOffset(16 * scale)
            } else if operation == .sets {
                Text("C(")
                    .foregroundColor(.secondary)
                numberStyle.numberText(fact.b + 1)
                Text(",")
                    .foregroundColor(.secondary)
                numberStyle.numberText(fact.a)
                Text(")")
                    .foregroundColor(.secondary)
            } else {
                numberStyle.numberText(fact.a)
                Text(operation.symbol)
                    .foregroundColor(.primary)
                numberStyle.numberText(fact.b)
            }
            Text("=")
                .foregroundColor(.primary)
            Text("?")
                .foregroundColor(.primary)
        }
        .font(numberStyle.font(size: 34 * scale, weight: .semibold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("What is \(operation.accessibleFact(fact))?")
        .accessibilityAddTraits(.isHeader)
        .accessibilityFocused($questionFocused)
        .onAppear { questionFocused = true }
    }
}
