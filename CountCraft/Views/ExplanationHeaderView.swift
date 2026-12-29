//
//  ExplanationHeaderView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/16/26.
//

import SwiftUI

struct ExplanationHeaderView: View {
    let operation: OperationType
    let fact: MathFact
    let numberStyle: NumberStyle

    var body: some View {
        if operation.usesExponentNotation {
            HStack(spacing: 6) {
                exponentSuperscriptText(
                    base: fact.a,
                    exponent: fact.b,
                    baseSize: 28,
                    exponentSize: 18,
                    exponentOffset: 12
                )
                Text("=")
                    .foregroundColor(.secondary)
                    .font(numberStyle.font(size: 28, weight: .semibold))
                numberStyle.numberText(operation.answer(for: fact))
                    .font(numberStyle.font(size: 28, weight: .semibold))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(operation.accessibleFact(fact)) equals \(operation.answer(for: fact))")
        } else if operation == .sets {
            HStack(spacing: 4) {
                Text("C(")
                    .foregroundColor(.secondary)
                numberStyle.numberText(fact.b + 1)
                Text(",")
                    .foregroundColor(.secondary)
                numberStyle.numberText(fact.a)
                Text(") =")
                    .foregroundColor(.secondary)
                numberStyle.numberText(operation.answer(for: fact))
            }
            .font(numberStyle.font(size: 26, weight: .semibold))
        } else {
            HStack(spacing: 8) {
                numberStyle.numberText(fact.a)
                Text(operation.symbol)
                    .foregroundColor(.secondary)
                numberStyle.numberText(fact.b)
                Text("=")
                    .foregroundColor(.secondary)
                numberStyle.numberText(operation.answer(for: fact))
            }
            .font(numberStyle.font(size: 28, weight: .semibold))
        }
    }

    private func exponentSuperscriptText(
        base: Int,
        exponent: Int,
        baseSize: CGFloat,
        exponentSize: CGFloat,
        exponentOffset: CGFloat
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            numberStyle.numberText(base)
                .font(numberStyle.font(size: baseSize, weight: .semibold))
            numberStyle.numberText(exponent)
                .font(numberStyle.font(size: exponentSize, weight: .semibold))
                .baselineOffset(exponentOffset)
        }
    }
}
