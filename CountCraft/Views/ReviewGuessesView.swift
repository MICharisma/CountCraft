//
//  ReviewGuessesView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/16/26.
//

import SwiftUI

struct ReviewGuessesView: View {
    let guesses: [PracticeGuess]

    @StateObject private var viewModel: ReviewGuessesViewModel

    init(guesses: [PracticeGuess]) {
        self.guesses = guesses
        _viewModel = StateObject(wrappedValue: ReviewGuessesViewModel(guesses: guesses))
    }

    var body: some View {
        let filteredGuesses = viewModel.filteredGuesses
        NavigationStack {
            List {
                Section {
                    Picker("Date", selection: $viewModel.dateFilter) {
                        ForEach(ReviewDateFilter.allCases) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Correctness", selection: $viewModel.correctnessFilter) {
                        ForEach(CorrectnessFilter.allCases) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("First-time guesses only", isOn: $viewModel.onlyFirstTime)

                    Picker("Most Recent", selection: $viewModel.recentFilter) {
                        ForEach(RecentFilter.allCases) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text("Guesses: \(filteredGuesses.count)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                Section {
                    ReviewHeaderRow(
                        rangeA: viewModel.operandMinA...viewModel.operandMaxA,
                        rangeB: viewModel.operandMinB...viewModel.operandMaxB,
                        operationFilter: $viewModel.operationFilter,
                        sortDescriptors: $viewModel.sortDescriptors,
                        onFilterA: { viewModel.activeOperandFilter = .a },
                        onFilterB: { viewModel.activeOperandFilter = .b }
                    )
                    ForEach(filteredGuesses) { guess in
                        NavigationLink {
                            PairHistoryView(
                                guesses: viewModel.guesses,
                                operation: guess.operation,
                                a: guess.a,
                                b: guess.b
                            )
                        } label: {
                            ReviewGuessRow(guess: guess)
                                .padding(.vertical, 6)
                        }
                    }
                }
            }
            .navigationTitle("Review Guesses")
            .sheet(item: $viewModel.activeOperandFilter) { filter in
                operandFilterSheet(for: filter)
            }
        }
        .onChange(of: guesses) { _, newValue in
            viewModel.guesses = newValue
        }
    }

    private func operandFilterSheet(for filter: OperandFilter) -> some View {
        let lower = filter == .a ? $viewModel.operandMinA : $viewModel.operandMinB
        let upper = filter == .a ? $viewModel.operandMaxA : $viewModel.operandMaxB
        return NavigationStack {
            VStack(spacing: 20) {
                RangeSlider(
                    label: filter == .a ? "A:" : "B:",
                    lowerValue: lower,
                    upperValue: upper,
                    bounds: ReviewGuessesViewModel.operandBounds,
                    onReset: { viewModel.resetOperandFilter(filter) }
                )
                .padding(.horizontal)

                Text("\(lower.wrappedValue)–\(upper.wrappedValue)")
                    .monospacedDigit()

                Spacer()
            }
            .padding(.top, 24)
            .navigationTitle(filter == .a ? "Filter A" : "Filter B")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        viewModel.activeOperandFilter = nil
                    }
                }
            }
        }
    }
}
