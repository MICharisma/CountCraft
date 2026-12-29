//
//  TablePracticeView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/16/26.
//

import SwiftUI

struct TablePracticeView: View {
    private let operation: OperationType
    private let guesses: [PracticeGuess]
    private let profile: Profile?
    private let onGuess: (PracticeGuess) -> Void
    private let onSwitchOperation: ((OperationType, MathFact) -> Void)?

    @AppStorage("prefColorCodedNumbers") private var colorCodedNumbers = false
    @AppStorage("prefNumberFont") private var numberFontRaw = NumberFontChoice.rounded.rawValue
    @AppStorage("prefChoiceDifficulty") private var difficultyRaw = ChoiceDifficulty.medium.rawValue
    private var previewPreferences = LightningPreviewPreferences()
    @AppStorage private var axisMinX: Int
    @AppStorage private var axisMaxX: Int
    @AppStorage private var axisMinY: Int
    @AppStorage private var axisMaxY: Int
    @AppStorage private var axisStepX: Int
    @AppStorage private var axisStepY: Int

    @State private var answersShown = true
    @State private var inputMode: GuessInputMode = .multipleChoice
    @State private var activeSheet: TableSheetItem?
    @State private var showingPreferences = false
    @Binding private var pendingExplanation: MathFact?
    @State private var isAutoExplaining = false
    @State private var autoExplainFact: MathFact?
    @State private var autoExplainTask: Task<Void, Never>?
    @State private var gridData = GridData.empty
    @State private var gridToken = 0

    init(
        operation: OperationType,
        guesses: [PracticeGuess],
        profile: Profile?,
        onGuess: @escaping (PracticeGuess) -> Void,
        onSwitchOperation: ((OperationType, MathFact) -> Void)? = nil,
        pendingExplanation: Binding<MathFact?> = .constant(nil)
    ) {
        self.operation = operation
        self.guesses = guesses
        self.profile = profile
        self.onGuess = onGuess
        self.onSwitchOperation = onSwitchOperation
        self._pendingExplanation = pendingExplanation
        _axisMinX = AppStorage(wrappedValue: 0, "prefAxisMinX-\(operation.rawValue)")
        _axisMaxX = AppStorage(wrappedValue: 12, "prefAxisMaxX-\(operation.rawValue)")
        _axisMinY = AppStorage(wrappedValue: 0, "prefAxisMinY-\(operation.rawValue)")
        _axisMaxY = AppStorage(wrappedValue: 12, "prefAxisMaxY-\(operation.rawValue)")
        _axisStepX = AppStorage(wrappedValue: 1, "prefAxisStepX-\(operation.rawValue)")
        _axisStepY = AppStorage(wrappedValue: 1, "prefAxisStepY-\(operation.rawValue)")
    }

    var body: some View {
        NavigationStack {
            TableWorkspace { sideBySide in
                TablePracticeControlsView(
                    operation: operation,
                    sideBySide: sideBySide,
                    answersShown: $answersShown,
                    inputMode: $inputMode,
                    isAutoExplaining: isAutoExplaining,
                    toggleAutoExplain: toggleAutoExplain,
                    startRound: {
                        let round = PracticeRound(rows: gridData.rowValues, columns: gridData.columnValues)
                        activeSheet = TableSheetItem(mode: .round(round))
                    },
                    progress: TablePracticeProgressView(
                        attempts: gridData.attempts,
                        correct: gridData.correct,
                        mastered: gridData.mastered,
                        totalFacts: gridData.rowValues.count * gridData.columnValues.count
                    )
                )
            } grid: {
                TablePracticeGridHost(
                    token: gridToken,
                    operation: operation,
                    rowValues: gridData.rowValues,
                    columnValues: gridData.columnValues,
                    statsByFact: gridData.statsByFact,
                    answersShown: showGridAnswers,
                    numberStyle: numberStyle,
                    onSelectFact: { fact in
                        stopAutoExplain()
                        activeSheet = TableSheetItem(mode: answersShown ? .explain(fact) : .guess(fact))
                    }
                )
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu("Lightning preview", systemImage: "bolt.fill") {
                        Section(previewPreferences.summary) {
                            Button("Explainers", systemImage: "lightbulb") {
                                startPreview(.explainers)
                            }
                            Button("Questions", systemImage: "questionmark.bubble") {
                                startPreview(.questions)
                            }
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Preferences", systemImage: "gearshape") {
                        showingPreferences = true
                    }
                }
            }
            .sheet(item: $activeSheet) { item in
                switch item.mode {
                case .lightning(let preview):
                    LightningPreviewSheet(operation: operation, numberStyle: numberStyle, preview: preview)
                case .guess(let fact):
                    GuessSheet(
                        operation: operation,
                        fact: fact,
                        inputMode: inputMode,
                        onSubmit: { fact, answer in
                            let correct = recordGuess(for: fact, userAnswer: answer)
                            if correct { activeSheet = nil }
                            return correct
                        }
                    )
                case .round(let round):
                    PracticeRoundSheet(
                        operation: operation,
                        inputMode: inputMode,
                        numberStyle: numberStyle,
                        round: round,
                        onSubmit: recordGuess(for:userAnswer:)
                    )
                case .explain(let fact):
                    ExplanationPager(fact: fact, content: explorableFact)
                        .presentationDragIndicator(operation == .squares ? .visible : .automatic)
                }
            }
            .sheet(isPresented: $showingPreferences) {
                PreferencesView()
            }
        }
        .onAppear {
            refreshGridData()
            openPendingExplanationIfNeeded()
        }
        .onChange(of: guesses) { _, _ in
            refreshGridData()
        }
        .onChange(of: currentAxis) { _, _ in
            refreshGridData()
        }
        .onChange(of: pendingExplanation) { _, _ in
            openPendingExplanationIfNeeded()
        }
        .onDisappear {
            stopAutoExplain()
        }
        .overlay(autoExplainOverlay)
    }

    private var currentAxis: AxisValues {
        AxisValues(
            minX: axisMinX,
            maxX: axisMaxX,
            minY: axisMinY,
            maxY: axisMaxY,
            stepX: axisStepX,
            stepY: axisStepY
        )
    }

    private func refreshGridData() {
        gridData = Self.makeGridData(guesses: guesses, operation: operation, axis: currentAxis)
        gridToken &+= 1
    }

    private func recordGuess(for fact: MathFact, userAnswer: Int) -> Bool {
        let difficulty = ChoiceDifficulty(rawValue: difficultyRaw) ?? .medium
        let correctAnswer = operation.answer(for: fact)
        let isCorrect = userAnswer == correctAnswer
        let guess = PracticeGuess(
            operation: operation,
            difficulty: difficulty,
            a: fact.a,
            b: fact.b,
            correctAnswer: correctAnswer,
            userAnswer: userAnswer,
            isCorrect: isCorrect,
            inputMode: inputMode,
            answersShown: answersShown,
            profile: profile
        )
        onGuess(guess)
        return isCorrect
    }

    private var numberFontChoice: NumberFontChoice {
        NumberFontChoice(rawValue: numberFontRaw) ?? .rounded
    }

    private var numberStyle: NumberStyle {
        NumberStyle(fontChoice: numberFontChoice, colorCoded: colorCodedNumbers)
    }

    private func openPendingExplanationIfNeeded() {
        guard let fact = pendingExplanation else { return }
        pendingExplanation = nil
        guard operation.supports(fact) else { return }
        activeSheet = TableSheetItem(mode: .explain(fact))
    }

    private func explorableFact(_ fact: MathFact, onNavigate: @escaping (MathFact) -> Void) -> some View {
        ExplanationSheet(
            operation: operation,
            fact: fact,
            navigation: ExplanationNavigationArrows(
                operation: operation,
                fact: fact,
                rowValues: gridData.rowValues,
                columnValues: gridData.columnValues,
                onNavigate: onNavigate,
                onSwitchOperation: onSwitchOperation.map { switchOperation in
                    { target in
                        activeSheet = nil
                        stopAutoExplain()
                        switchOperation(target, fact)
                    }
                }
            )
        )
    }

    private var autoExplainOverlay: some View {
        Group {
            if isAutoExplaining, let fact = autoExplainFact {
                ZStack {
                    Color.black.opacity(0.2)
                        .ignoresSafeArea()
                        .onTapGesture {
                            stopAutoExplain()
                        }
                    explorableFact(fact) { newFact in
                        autoExplainFact = newFact
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color(.systemBackground))
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .shadow(radius: 16)
                    .padding(24)
                }
                .transition(.opacity)
            }
        }
    }

    private var showGridAnswers: Bool {
        // The edges of the table are still visible behind a sheet on iPad.
        if case .lightning(let preview) = activeSheet?.mode, preview.mode == .questions {
            return false
        }
        return answersShown
    }

    private func startPreview(_ mode: LightningPreview.Mode) {
        guard let preview = LightningPreview(
            mode: mode, rows: gridData.rowValues, columns: gridData.columnValues,
            factCount: previewPreferences.factCount, secondsPerFact: previewPreferences.secondsPerFact
        ) else { return }
        stopAutoExplain()
        // Keep the sheet transition from using part of the first fact’s display time.
        withTransaction(\.disablesAnimations, true) {
            activeSheet = TableSheetItem(mode: .lightning(preview))
        }
    }

    private func toggleAutoExplain() {
        if isAutoExplaining {
            stopAutoExplain()
        } else {
            startAutoExplain()
        }
    }

    private func startAutoExplain() {
        stopAutoExplain(clearFact: false)
        autoExplainFact = randomFact(excluding: nil)
        guard autoExplainFact != nil else { return }
        activeSheet = nil
        isAutoExplaining = true
        autoExplainTask = Task { @MainActor in
            while isAutoExplaining {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                guard isAutoExplaining else { break }
                autoExplainFact = randomFact(excluding: autoExplainFact)
            }
        }
    }

    private func stopAutoExplain(clearFact: Bool = true) {
        isAutoExplaining = false
        autoExplainTask?.cancel()
        autoExplainTask = nil
        if clearFact {
            autoExplainFact = nil
        }
    }

    private func randomFact(excluding fact: MathFact?) -> MathFact? {
        let facts = MathFact.table(rows: gridData.rowValues, columns: gridData.columnValues)
        guard !facts.isEmpty else { return nil }
        guard let fact, facts.count > 1 else { return facts.randomElement() }
        var next = fact
        while next == fact {
            if let candidate = facts.randomElement() {
                next = candidate
            }
        }
        return next
    }

    private static func makeGridData(
        guesses: [PracticeGuess],
        operation: OperationType,
        axis: AxisValues
    ) -> GridData {
        let usesStep = operation == .addition || operation == .multiplication
        let stepX = usesStep ? axis.stepX : 1
        let stepY = usesStep ? axis.stepY : 1
        // Each base pairs with just one exponent, including in rounds and previews.
        let rowValues = operation == .squares ? Array(operation.operandRange)
            : operation.axisValues(minValue: axis.minY, maxValue: axis.maxY, step: stepY)
        let columnValues = operation == .squares ? [2]
            : operation.axisValues(minValue: axis.minX, maxValue: axis.maxX, step: stepX)
        let rowSet = Set(rowValues)
        let columnSet = Set(columnValues)
        var attempts = 0
        var correct = 0
        var stats: [FactKey: FactStats] = [:]

        for guess in guesses where guess.operation == operation.rawValue {
            guard rowSet.contains(guess.a), columnSet.contains(guess.b) else { continue }
            attempts += 1
            if guess.isCorrect {
                correct += 1
            }
            let key = FactKey(a: guess.a, b: guess.b)
            stats[key, default: FactStats()].add(guess: guess)
        }

        let mastered = stats.values.reduce(into: 0) { count, item in
            if item.isMastered { count += 1 }
        }

        return GridData(
            rowValues: rowValues,
            columnValues: columnValues,
            attempts: attempts,
            correct: correct,
            mastered: mastered,
            statsByFact: stats
        )
    }
}

private struct AxisValues: Equatable {
    let minX: Int
    let maxX: Int
    let minY: Int
    let maxY: Int
    let stepX: Int
    let stepY: Int
}

private struct GridData {
    let rowValues: [Int]
    let columnValues: [Int]
    let attempts: Int
    let correct: Int
    let mastered: Int
    let statsByFact: [FactKey: FactStats]

    static let empty = GridData(
        rowValues: [],
        columnValues: [],
        attempts: 0,
        correct: 0,
        mastered: 0,
        statsByFact: [:]
    )
}

private struct TablePracticeGridHost: View, Equatable {
    let token: Int
    let operation: OperationType
    let rowValues: [Int]
    let columnValues: [Int]
    let statsByFact: [FactKey: FactStats]
    let answersShown: Bool
    let numberStyle: NumberStyle
    let onSelectFact: (MathFact) -> Void

    static func == (lhs: TablePracticeGridHost, rhs: TablePracticeGridHost) -> Bool {
        lhs.token == rhs.token
            && lhs.answersShown == rhs.answersShown
            && lhs.numberStyle == rhs.numberStyle
    }

    var body: some View {
        TablePracticeGridView(
            operation: operation,
            rowValues: rowValues,
            columnValues: columnValues,
            statsByFact: statsByFact,
            answersShown: answersShown,
            numberStyle: numberStyle,
            onSelectFact: onSelectFact
        )
    }
}

// Change the fact inside the open sheet so stepping through the grid doesn't present a new sheet.
private struct ExplanationPager<Content: View>: View {
    @State var fact: MathFact
    let content: (MathFact, @escaping (MathFact) -> Void) -> Content

    var body: some View {
        content(fact) { fact = $0 }
            .id(fact)
    }
}

private enum TableSheetMode {
    case lightning(LightningPreview)
    case guess(MathFact)
    case explain(MathFact)
    case round(PracticeRound)
}

private struct TableSheetItem: Identifiable {
    let id = UUID()
    let mode: TableSheetMode
}
