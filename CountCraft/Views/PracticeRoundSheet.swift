import SwiftUI

struct PracticeRoundSheet: View {
    let operation: OperationType
    let inputMode: GuessInputMode
    let numberStyle: NumberStyle
    @State var round: PracticeRound
    let onSubmit: (MathFact, Int) -> Bool

    @Environment(\.dismiss) private var dismiss
    @State private var solvedFact: MathFact?

    var body: some View {
        if let solvedFact {
            VStack(spacing: 18) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                Text("Correct!")
                    .font(.largeTitle.bold())
                    .fontDesign(.rounded)
                ExplanationHeaderView(operation: operation, fact: solvedFact, numberStyle: numberStyle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .padding()
            .task {
                AccessibilityNotification.Announcement("Correct!").post()
                try? await Task.sleep(for: .milliseconds(750))
                self.solvedFact = nil
            }
        } else if let fact = round.currentFact {
            GuessSheet(
                operation: operation,
                fact: fact,
                inputMode: inputMode,
                onSubmit: submit,
                progress: (round.results.count + 1, round.facts.count),
                onShowExplanation: { round.showExplanation() }
            )
        } else {
            recap
        }
    }

    private func submit(_ fact: MathFact, answer: Int) -> Bool {
        guard round.currentFact == fact else { return true }
        let correct = onSubmit(fact, answer)
        round.recordAnswer(isCorrect: correct)
        if correct { solvedFact = fact }
        return correct
    }

    private var recap: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.orange)
                        .accessibilityHidden(true)
                    Text("Round complete")
                        .font(.largeTitle.bold())
                        .fontDesign(.rounded)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(round.firstTryCount) of \(round.facts.count) on the first try")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 12) {
                    ForEach(round.results.indices, id: \.self) { index in
                        if index > 0 { Divider() }
                        resultRow(fact: round.facts[index], result: round.results[index])
                    }
                }
                .padding()
                .frame(maxWidth: 380)
                .background(.background, in: .rect(cornerRadius: 20))

                HStack(spacing: 16) {
                    Button("Done") { dismiss() }
                        .buttonStyle(.bordered)
                    Button("New round", systemImage: "shuffle") { round.restart() }
                        .buttonStyle(.borderedProminent)
                }
                .font(.headline)
                .controlSize(.large)
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center, for: .alignment)
    }

    private func resultRow(fact: MathFact, result: PracticeRound.Result) -> some View {
        HStack {
            Group {
                if operation.usesExponentNotation {
                    HStack(spacing: 1) {
                        Text("\(fact.a)")
                        Text("\(fact.b)").font(.caption.bold()).baselineOffset(8)
                    }
                } else {
                    Text("\(fact.a) \(operation.gridSymbol) \(fact.b)")
                }
            }
            .font(numberStyle.font(size: 22))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(operation.accessibleFact(fact))
            Spacer()
            switch result {
            case .firstTry:
                Label("First try", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green.mix(with: .primary, by: 0.32))
            case .retried:
                Label("After a retry", systemImage: "arrow.counterclockwise")
            case .explained:
                Label("With help", systemImage: "lightbulb")
            }
        }
        .accessibilityElement(children: .combine)
    }
}
