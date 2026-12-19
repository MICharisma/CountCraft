import SwiftUI

struct MathGrid<Cell: View>: View {
    let rows: [Int]
    let columns: [Int]
    let columnLengths: [Int]
    let corner: String
    let tint: Color
    let numberStyle: NumberStyle
    var probabilityFormat: ProbabilityFormat?
    @ViewBuilder let cell: (_ row: Int, _ column: Int) -> Cell

    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        GeometryReader { proxy in
            let metrics = MathGridMetrics(
                size: proxy.size, rowCount: rows.count, columnLengths: columnLengths,
                scale: scale, probabilityFormat: probabilityFormat
            )
            ScrollView([.horizontal, .vertical]) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        Text(corner)
                            .foregroundStyle(.white)
                            .frame(width: metrics.headerWidth, height: metrics.headerHeight)
                            .background(tint.mix(with: .black, by: 0.17), in: .rect(cornerRadius: 11))
                            .fixedColumn(gap: metrics.gap)
                        HStack(spacing: metrics.gap) {
                            ForEach(columns.indices, id: \.self) { index in
                                header(value: columns[index], width: metrics.columnWidths[index], height: metrics.headerHeight)
                            }
                        }
                    }
                    .padding(.bottom, metrics.rowGap)
                    .background(.background)
                    .visualEffect { content, proxy in
                        content.offset(y: max(0, -proxy.frame(in: .scrollView).minY))
                    }
                    .zIndex(1)

                    LazyVStack(alignment: .leading, spacing: metrics.rowGap) {
                        ForEach(rows, id: \.self) { row in
                            HStack(spacing: 0) {
                                header(value: row, width: metrics.headerWidth, height: metrics.rowHeight, isRow: true)
                                    .fixedColumn(gap: metrics.gap)
                                HStack(spacing: metrics.gap) {
                                    ForEach(columns.indices, id: \.self) { index in
                                        cell(row, columns[index])
                                            .frame(width: metrics.columnWidths[index], height: metrics.rowHeight)
                                    }
                                }
                            }
                        }
                    }
                }
                .font(numberStyle.font(size: metrics.fontSize))
                .lineLimit(1)
                .minimumScaleFactor(0.55)
            }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(.top, for: .alignment)
        }
    }

    private func header(value: Int, width: CGFloat, height: CGFloat, isRow: Bool = false) -> some View {
        let digits = NumberFormatting.string(from: value)
        let label = isRow && probabilityFormat != nil ? "≥\(digits)" : digits
        return Group {
            if numberStyle.colorCoded {
                numberStyle.outlinedNumberText(label, value: value)
            } else {
                Text(label)
                    .foregroundStyle(tint.mix(with: .primary, by: 0.35))
            }
        }
        .padding(.horizontal, 3)
        .frame(width: width, height: height)
        .background(tint.opacity(0.13), in: .rect(cornerRadius: 11))
        .numberBorder(numberStyle.borderColor(for: value), cornerRadius: 11)
        .accessibilityAddTraits(.isHeader)
    }
}

private extension View {
    func fixedColumn(gap: CGFloat) -> some View {
        padding(.trailing, gap)
            .background(.background)
            .visualEffect { content, proxy in
                content.offset(x: max(0, -proxy.frame(in: .scrollView).minX))
            }
            .zIndex(1)
    }
}
