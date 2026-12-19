import SwiftUI

struct ProbabilityGridCell: View {
    let fraction: Fraction
    let format: ProbabilityFormat
    let numberStyle: NumberStyle
    @ScaledMetric(relativeTo: .body) private var fractionSize: CGFloat = 15

    var body: some View {
        Group {
            switch format {
            case .fraction:
                VStack(spacing: 1) {
                    Text(NumberFormatting.string(from: fraction.numerator))
                    Rectangle().frame(height: 1)
                    Text(NumberFormatting.string(from: fraction.denominator))
                }
                .font(numberStyle.font(size: fractionSize))
                .padding(.horizontal, 4)
            case .decimal:
                Text(String(format: "%.4f", fraction.value))
                    .font(numberStyle.font(size: fractionSize * 1.12))
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 10))
    }
}
