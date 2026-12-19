import Foundation

struct MathGridMetrics {
    let gap: CGFloat
    let rowGap: CGFloat
    let rowHeight: CGFloat
    let headerHeight: CGFloat
    let headerWidth: CGFloat
    let columnWidths: [CGFloat]
    let fontSize: CGFloat

    init(
        size: CGSize, rowCount: Int, columnLengths: [Int],
        scale: CGFloat, probabilityFormat: ProbabilityFormat? = nil
    ) {
        let spacing: CGFloat = size.width < 740 || size.height < 740 || probabilityFormat == .decimal ? 4 : 6
        gap = spacing
        let minimum = max(44, 40 * scale)
        headerWidth = max(minimum, (probabilityFormat == nil ? 46 : 56) * scale)

        // In short windows reclaim vertical spacing before sacrificing a whole row.
        let rows = CGFloat(max(1, rowCount))
        let minimumRow = probabilityFormat == .fraction ? max(minimum, 50 * scale) : minimum
        let heading = min(max(minimum, size.height / 18), 58 * scale)
        let spare = size.height - rows * minimumRow
        let fittingGap = floor((spare - 30 * scale) / rows)
        rowGap = fittingGap >= 1 ? min(spacing, fittingGap) : spacing
        headerHeight = fittingGap >= 1 ? min(heading, spare - rows * rowGap) : heading
        let availableHeight = (size.height - headerHeight) / rows - rowGap
        rowHeight = min(max(minimumRow, availableHeight), 76 * scale)
        fontSize = max(18 * scale, min(23 * scale, rowHeight * 0.36))

        // Budget for the widest grouped value in each column, including monospaced digits.
        let widths = columnLengths.map { length in
            if probabilityFormat == .decimal { return max(minimum, 52 * scale) }
            return max(minimum, ceil(CGFloat(length) * 9 * scale) + 10)
        }
        let count = CGFloat(max(1, widths.count))
        let extra = max(0, (size.width - headerWidth - widths.reduce(0, +)) / count - spacing)
        columnWidths = widths.map { $0 + min(extra, 42 * scale) }
    }
}
