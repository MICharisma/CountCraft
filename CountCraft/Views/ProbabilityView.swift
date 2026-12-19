//
//  ProbabilityView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct ProbabilityView: View {
    @State private var mode: ProbabilityMode = .dice
    @State private var format: ProbabilityFormat = .fraction
    @State private var focus: CardFocus = .face
    @State private var showingPreferences = false
    let onSwitchOperation: ((OperationType, MathFact) -> Void)?

    init(onSwitchOperation: ((OperationType, MathFact) -> Void)? = nil) {
        self.onSwitchOperation = onSwitchOperation
    }

    private var experiment: (success: String, trials: String, count: Int, total: Int) {
        switch mode {
        case .dice: ("sixes", "rolls", 1, 6)
        case .coin: ("heads", "flips", 1, 2)
        case .cards: (focus.rowLabel, "pulls", focus.successOutcomes, 52)
        }
    }

    var body: some View {
        let event = experiment
        NavigationStack {
            TableWorkspace { sideBySide in
                VStack(alignment: .leading, spacing: sideBySide ? 24 : 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Probability")
                            .font(.largeTitle.bold())
                            .fontDesign(.rounded)
                            .accessibilityAddTraits(.isHeader)
                        Text("At least y \(event.success) after x \(event.trials)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 16) {
                            modePicker.frame(minWidth: 228)
                            formatPicker.frame(minWidth: 208)
                            if mode == .cards { focusPicker.frame(minWidth: 216) }
                        }
                        VStack(spacing: 14) {
                            modePicker
                            formatPicker
                            if mode == .cards { focusPicker }
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } grid: {
                ProbabilityGridView(
                    successName: event.success,
                    trialsName: event.trials,
                    successOutcomes: event.count,
                    totalOutcomes: event.total,
                    format: format,
                    onSwitchOperation: onSwitchOperation
                )
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Preferences", systemImage: "gearshape") {
                        showingPreferences = true
                    }
                }
            }
            .sheet(isPresented: $showingPreferences) {
                PreferencesView()
            }
        }
    }

    private var modePicker: some View {
        Picker("Mode", selection: $mode) {
            ForEach(ProbabilityMode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }
    }

    private var formatPicker: some View {
        Picker("Format", selection: $format) {
            ForEach(ProbabilityFormat.allCases) { format in
                Text(format.title).tag(format)
            }
        }
    }

    private var focusPicker: some View {
        Picker("Card Focus", selection: $focus) {
            ForEach(CardFocus.allCases) { focus in
                Text(focus.title).tag(focus)
            }
        }
    }
}
