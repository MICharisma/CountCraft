import SwiftUI

struct LightningPreviewSheet: View {
    let operation: OperationType
    let numberStyle: NumberStyle
    let preview: LightningPreview

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var index = 0

    var body: some View {
        VStack(spacing: 0) {
            header
            card(preview.facts[index])
                .id(index)
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await play()
        }
    }

    private func play() async {
        // Schedule from one clock so rendering an explanation doesn't delay the following cards.
        let clock = ContinuousClock()
        var deadline = clock.now
        for next in (index + 1)...preview.facts.count {
            deadline += LightningPreview.durationPerFact
            do {
                try await clock.sleep(until: deadline, tolerance: .milliseconds(10))
            } catch {
                return
            }
            if next == preview.facts.count {
                dismiss()
            } else {
                index = next
            }
        }
    }

    private var header: some View {
        let tint = operation.gridTint.mix(with: .primary, by: 0.28)
        return VStack(spacing: 12) {
            HStack {
                Label("Lightning preview", systemImage: "bolt.fill")
                    .fontDesign(.rounded)
                    .foregroundStyle(tint)
                Spacer()
                Text("\(index + 1) of \(preview.facts.count)")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                Button("Close", systemImage: "xmark") { dismiss() }
                    .labelStyle(.iconOnly)
                    .buttonBorderShape(.circle)
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .tint(.secondary)
            }
            .font(.headline)
            HStack(spacing: 6) {
                ForEach(1...preview.facts.count, id: \.self) { step in
                    Capsule().fill(step <= index + 1 ? tint : Color(.quaternarySystemFill))
                }
            }
            .frame(height: 5)
            .accessibilityHidden(true)
        }
        .padding()
    }

    @ViewBuilder private func card(_ fact: MathFact) -> some View {
        switch preview.mode {
        case .explainers:
            ExplanationSheet(operation: operation, fact: fact)
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(.center, for: .alignment)
        case .questions:
            GuessEquationView(
                operation: operation, fact: fact, numberStyle: numberStyle,
                scale: sizeClass == .regular ? 2.2 : 1.5
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
