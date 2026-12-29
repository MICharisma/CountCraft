//
//  FactCell.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/16/26.
//

import SwiftUI

struct FactCell: View {
    let label: String
    let status: FactStats?
    let isInteractive: Bool
    var prompt: Text?

    var body: some View {
        ZStack(alignment: badgeAlignment) {
            VStack(spacing: 1) {
                prompt
                Text(label)
                    .foregroundStyle(label == "∅" ? .secondary : .primary)
            }
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if let correct = status?.lastWasCorrect {
                Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle((correct ? Color.green : .red).mix(with: .primary, by: 0.28))
                    .padding(2)
            }
        }
        .overlay(alignment: .topTrailing) {
            if status?.isMastered == true {
                Image(systemName: "star.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.orange.mix(with: .primary, by: 0.2))
                    .padding(2)
            }
        }
    }

    private var backgroundColor: Color {
        guard isInteractive, let status, let correct = status.lastWasCorrect else {
            return Color(.secondarySystemBackground)
        }
        guard correct else { return .red.opacity(0.2) }
        return .green.opacity(status.isMastered ? 0.36 : 0.2)
    }

    private var badgeAlignment: Alignment {
        if prompt != nil { return .topLeading }
        guard let status, !status.isMastered else { return .bottomTrailing }
        switch status.correct % 4 {
        case 1:
            return .bottomTrailing
        case 2:
            return .bottomLeading
        case 3:
            return .topLeading
        default:
            return .topTrailing
        }
    }
}
