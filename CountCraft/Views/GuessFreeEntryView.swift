//
//  GuessFreeEntryView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct GuessFreeEntryView: View {
    @Binding var entryText: String
    let feedback: String?
    let numberStyle: NumberStyle
    let onSubmit: (Int) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Group {
                if !entryText.isEmpty {
                    numberStyle.outlinedNumberText(entryValue)
                } else if let feedback {
                    Label(feedback, systemImage: "xmark.circle.fill")
                        .font(.headline)
                        .foregroundStyle(.red.mix(with: .primary, by: 0.24))
                } else {
                    Text("Your answer")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .font(numberStyle.font(size: 34, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .padding(.horizontal, 12)
            .frame(maxWidth: 340)
            .frame(height: 56)
            .background(Color(.tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .numberBorder(entryBorderColor, cornerRadius: 12)

            GuessKeypadView(
                numberStyle: numberStyle,
                onDigit: { entryText = Self.appending($0, to: entryText) },
                onDelete: {
                    if !entryText.isEmpty {
                        entryText.removeLast()
                    }
                },
                onClear: {
                    entryText.removeAll()
                }
            )

            Button("Submit") {
                if let answer = Int(entryText) { onSubmit(answer) }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(entryText.isEmpty)
        }
    }

    private var entryValue: Int {
        Int(entryText) ?? 0
    }

    private var entryBorderColor: Color? {
        guard let value = Int(entryText) else { return nil }
        return numberStyle.borderColor(for: value)
    }

    static func appending(_ digit: Int, to text: String) -> String {
        let candidate = text == "0" ? String(digit) : text + String(digit)
        return Int(candidate) == nil ? text : candidate
    }
}
