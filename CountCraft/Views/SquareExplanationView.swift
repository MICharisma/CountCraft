import SwiftUI

struct SquareExplanationView: View {
    let base: Int
    let numberStyle: NumberStyle

    private let squareColor = OperationType.squares.gridTint
    private let borderColor = Color.orange

    var body: some View {
        VStack(spacing: 16) {
            numberStyle.joinedNumbers([base, base], separator: " × ")
                .font(numberStyle.font(size: 24))
                .accessibilityLabel("\(base) times \(base)")

            diagram
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 320)
                .accessibilityLabel(base == 1 ? "One tile" : "\(base) rows of \(base) tiles")

            if base == 1 {
                Text("One tile makes the first square.")
                    .multilineTextAlignment(.center)
            } else {
                let previous = base - 1
                let area = previous * previous
                let added = base + previous
                HStack(spacing: 6) {
                    Text(NumberFormatting.string(from: area))
                        .foregroundStyle(squareColor.mix(with: .primary, by: 0.32))
                    Text("+")
                    Text(NumberFormatting.string(from: added))
                        .foregroundStyle(borderColor.mix(with: .primary, by: 0.4))
                    Text("=")
                    numberStyle.numberText(base * base)
                }
                .font(numberStyle.font(size: 22))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .accessibilityElement(children: .combine)

                Text("Start with \(previous)². Add \(base) tiles along the bottom and \(previous) on the right.")
                    .frame(maxWidth: 340)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var diagram: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let unit = side / CGFloat(base)
            let bounds = CGRect(x: 0, y: 0, width: side, height: side)
            context.fill(Path(bounds), with: .color(base == 1 ? squareColor : borderColor))
            if base > 1 {
                let previous = CGRect(x: 0, y: 0, width: side - unit, height: side - unit)
                context.fill(Path(previous), with: .color(squareColor))
            }

            // Draw grid lines instead of constructing up to 10,000 tile views.
            func gridLines(step: Int) -> Path {
                var lines = Path()
                for index in stride(from: step, to: base, by: step) {
                    let offset = CGFloat(index) * unit
                    lines.move(to: CGPoint(x: offset, y: 0))
                    lines.addLine(to: CGPoint(x: offset, y: side))
                    lines.move(to: CGPoint(x: 0, y: offset))
                    lines.addLine(to: CGPoint(x: side, y: offset))
                }
                return lines
            }
            let ink = GraphicsContext.Shading.color(Color(.systemBackground))
            context.stroke(gridLines(step: 1), with: ink, lineWidth: min(3, unit * 0.16))
            if base >= 20 {
                context.stroke(gridLines(step: 10), with: ink, lineWidth: min(4, unit * 0.4))
            }
        }
    }
}

#Preview("Next square") {
    SquareExplanationView(base: 8, numberStyle: NumberStyle(fontChoice: .rounded, colorCoded: false))
}
