import Foundation
import Testing
@testable import CountCraft

struct MathGridMetricsTests {
    @Test func defaultArithmeticTablesFitPortraitAndLandscape() {
        for size in [CGSize(width: 790, height: 940), CGSize(width: 820, height: 700), CGSize(width: 716, height: 850), CGSize(width: 748, height: 628)] {
            let metrics = MathGridMetrics(
                size: size, rowCount: 13, columnLengths: Array(repeating: 3, count: 13), scale: 1
            )
            let width = metrics.columnWidths.reduce(0, +) + metrics.headerWidth + 13 * metrics.gap
            let height = metrics.headerHeight + 13 * (metrics.rowHeight + metrics.rowGap)
            #expect(abs(width - size.width) < 0.01)
            #expect(abs(height - size.height) < 0.01)
            #expect(metrics.rowHeight >= 44)
            #expect(metrics.columnWidths.allSatisfy { $0 >= 44 })
        }
    }

    @Test func largeTablesScrollInsteadOfShrinkingTargets() {
        let metrics = MathGridMetrics(
            size: CGSize(width: 360, height: 480), rowCount: 41, columnLengths: Array(repeating: 2, count: 41), scale: 1
        )
        #expect(metrics.rowHeight >= 44)
        #expect(metrics.columnWidths.allSatisfy { $0 >= 44 })
    }

    @Test func longNumbersGetMoreSpaceAndScaleWithTypeSize() {
        let lengths = ["1", "1,024", "8,916,100,448,256"].map(\.count)
        let size = CGSize(width: 320, height: 400)
        let normal = MathGridMetrics(size: size, rowCount: 13, columnLengths: lengths, scale: 1)
        let large = MathGridMetrics(size: size, rowCount: 13, columnLengths: lengths, scale: 2)
        #expect(normal.columnWidths[0] < normal.columnWidths[1])
        #expect(normal.columnWidths[1] < normal.columnWidths[2])
        #expect(large.columnWidths[2] > normal.columnWidths[2])
        #expect(large.fontSize > normal.fontSize)
        #expect(large.rowHeight > normal.rowHeight)
    }

    @Test func fractionsHaveRoomForBothLines() {
        let metrics = MathGridMetrics(
            size: CGSize(width: 700, height: 500), rowCount: 41, columnLengths: [1, 12, 40],
            scale: 1, probabilityFormat: .fraction
        )
        #expect(metrics.rowHeight >= 50)
        #expect(metrics.columnWidths[2] > metrics.columnWidths[1])
    }
}
