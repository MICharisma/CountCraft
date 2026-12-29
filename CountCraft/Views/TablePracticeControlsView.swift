//
//  TablePracticeControlsView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct TablePracticeControlsView: View {
    let operation: OperationType
    let sideBySide: Bool
    @Binding var answersShown: Bool
    @Binding var inputMode: GuessInputMode
    let isAutoExplaining: Bool
    let toggleAutoExplain: () -> Void
    let startRound: () -> Void
    let progress: TablePracticeProgressView

    var body: some View {
        VStack(alignment: .leading, spacing: sideBySide ? 24 : 16) {
            if sideBySide {
                heading
                if operation != .sets {
                    progress
                    Divider()
                    tableModePicker
                }
                modeControls
                if !answersShown { roundButton }
            } else if operation == .sets {
                ViewThatFits(in: .horizontal) {
                    HStack {
                        heading
                        Spacer()
                        autoButton
                    }
                    VStack(alignment: .leading) {
                        heading
                        autoButton
                    }
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) {
                        heading.fixedSize(horizontal: true, vertical: false)
                        Spacer(minLength: 0)
                        progress.frame(width: 334)
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        heading
                        progress
                    }
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) {
                        tableModePicker.frame(minWidth: 200, maxWidth: 280)
                        Spacer(minLength: 0)
                        modeControls.frame(minWidth: 252, maxWidth: 336, alignment: .trailing)
                        if !answersShown { roundButton.fixedSize() }
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        tableModePicker
                        modeControls
                        if !answersShown { roundButton }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(operation == .squares ? "Squares 1–100" : "\(operation.title) Tables")
                .font(.largeTitle.bold())
                .fontDesign(.rounded)
                .accessibilityAddTraits(.isHeader)
            Text(hint)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var hint: String {
        if !answersShown {
            let count = min(PracticeRound.maxQuestions, progress.totalFacts)
            return "Tap a square or start a \(count)-question round."
        }
        switch operation {
        case .addition: return "Tap a sum to see the two groups."
        case .multiplication: return "Tap a product to see its groups and grid."
        case .exponent: return "Tap a power to explore it in 3D."
        case .squares: return "Tap a square to see how it grows."
        case .sets: return "Tap a count to see the subsets."
        }
    }

    private var tableModePicker: some View {
        Picker("Table mode", selection: $answersShown) {
            Text("Practice").tag(false)
            Text("Explore").tag(true)
        }
        .pickerStyle(.segmented)
    }

    @ViewBuilder private var modeControls: some View {
        if answersShown {
            autoButton
        } else {
            Picker("Guess Mode", selection: $inputMode) {
                ForEach(GuessInputMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var autoButton: some View {
        Button(
            isAutoExplaining ? "Pause explanations" : "Auto explanations",
            systemImage: isAutoExplaining ? "pause.fill" : "play.fill",
            action: toggleAutoExplain
        )
        .buttonStyle(.bordered)
        .tint(operation.gridTint.mix(with: .primary, by: 0.28))
        .font(.headline)
    }

    private var roundButton: some View {
        Button("Start round", systemImage: "shuffle", action: startRound)
            .buttonStyle(.borderedProminent)
            .tint(operation.gridTint.mix(with: .black, by: 0.32))
            .font(.headline)
            .disabled(progress.totalFacts == 0)
    }
}
