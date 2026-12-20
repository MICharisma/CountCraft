//
//  GuessSheet.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/16/26.
//

import SwiftUI

struct GuessSheet: View {
    let operation: OperationType
    let fact: MathFact
    let inputMode: GuessInputMode
    let onSubmit: (MathFact, Int) -> Bool
    var progress: (current: Int, total: Int)?
    var onShowExplanation: () -> Void = {}

    @AppStorage("prefHintsShown") private var hintsShown = true
    @AppStorage("prefColorCodedNumbers") private var colorCodedNumbers = false
    @AppStorage("prefNumberFont") private var numberFontRaw = NumberFontChoice.rounded.rawValue
    @AppStorage("prefChoiceDifficulty") private var difficultyRaw = ChoiceDifficulty.medium.rawValue

    @Environment(\.dismiss) private var dismiss
    @State private var showingExplanation = false
    @State private var incorrectAnswer: Int?
    @State private var entryText = ""
    @State private var options: [Int] = []

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Close", systemImage: "xmark") { dismiss() }
                    .labelStyle(.iconOnly)
                    .buttonBorderShape(.circle)
                    .buttonStyle(.bordered)
                    .tint(.secondary)
                if let progress {
                    Text("Question \(progress.current) of \(progress.total)")
                        .fontDesign(.rounded)
                        .monospacedDigit()
                        .padding(.leading, 4)
                }
                Spacer()
                if showingExplanation {
                    Button("Try again", systemImage: "arrow.counterclockwise") {
                        showingExplanation = false
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("Show me how", systemImage: "lightbulb") {
                        onShowExplanation()
                        showingExplanation = true
                    }
                    .buttonStyle(.bordered)
                }
            }
            .font(.headline)
            .controlSize(.large)
            .padding()

            if showingExplanation {
                ExplanationSheet(operation: operation, fact: fact)
            } else {
                question
            }
        }
    }

    private var question: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 6) {
                    GuessEquationView(operation: operation, fact: fact, numberStyle: numberStyle)
                    if hintsShown {
                        GuessHintView(operation: operation, fact: fact, numberStyle: numberStyle)
                    }
                }
                switch inputMode {
                case .multipleChoice:
                    GuessChoiceListView(
                        options: options,
                        incorrectAnswer: incorrectAnswer,
                        numberStyle: numberStyle,
                        onSelect: submit
                    )
                    .frame(maxWidth: 380)
                case .freeEntry:
                    GuessFreeEntryView(
                        entryText: $entryText,
                        feedback: incorrectAnswer.map(feedback),
                        numberStyle: numberStyle,
                        onSubmit: submit
                    )
                    .onChange(of: entryText) {
                        if !entryText.isEmpty { incorrectAnswer = nil }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding([.horizontal, .bottom])
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center, for: .alignment)
        .onAppear {
            entryText = ""
            incorrectAnswer = nil
            if inputMode == .multipleChoice {
                options = PracticeMath.multipleChoiceOptions(
                    for: operation,
                    fact: fact,
                    maxValue: operation.maxResult,
                    difficulty: choiceDifficulty
                )
            }
        }
    }

    private func feedback(for answer: Int) -> String {
        "\(NumberFormatting.string(from: answer)) isn’t correct. Try again."
    }

    private func submit(_ answer: Int) {
        if !onSubmit(fact, answer) {
            incorrectAnswer = answer
            entryText = ""
            AccessibilityNotification.Announcement(feedback(for: answer)).post()
        }
    }

    private var numberFontChoice: NumberFontChoice {
        NumberFontChoice(rawValue: numberFontRaw) ?? .rounded
    }

    private var numberStyle: NumberStyle {
        NumberStyle(fontChoice: numberFontChoice, colorCoded: colorCodedNumbers)
    }

    private var choiceDifficulty: ChoiceDifficulty {
        ChoiceDifficulty(rawValue: difficultyRaw) ?? .medium
    }
}
