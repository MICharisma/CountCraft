import SwiftUI

struct SquaresGrid<Cell: View>: View {
    let bases: [Int]
    let numberStyle: NumberStyle
    @ViewBuilder let cell: (Int, Text) -> Cell

    @ScaledMetric private var scale: CGFloat = 1

    var body: some View {
        GeometryReader { proxy in
            // Keep each group of ten together, even on a narrow screen.
            let width = proxy.size.width / scale
            let count = width >= 660 ? 10 : (width >= 310 ? 5 : 2)
            let gap: CGFloat = count == 10 ? 6 : 4
            let rows = CGFloat(max(1, bases.count / count))
            let fittingHeight = (proxy.size.height + gap) / rows - gap
            let height = min(84 * scale, max(54 * scale, fittingHeight))
            let columns = Array(repeating: GridItem(.flexible(), spacing: gap), count: count)
            let tint = OperationType.squares.gridTint.mix(with: .primary, by: 0.32)

            ScrollView {
                LazyVGrid(columns: columns, spacing: gap) {
                    ForEach(bases, id: \.self) { base in
                        let number = numberStyle.numberText(base, fallback: tint)
                        let prompt = Text("\(number)²")
                            .font(numberStyle.font(size: 15 * scale))
                            .foregroundStyle(tint)
                        cell(base, prompt)
                            .font(numberStyle.font(size: min(22 * scale, height * 0.34), weight: .bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(height: height)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(.bottom, for: .sizeChanges)
        }
    }
}

#Preview("Squares") {
    TablePracticeView(operation: .squares, guesses: [], profile: nil, onGuess: { _ in })
}
