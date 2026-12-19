import SwiftUI

struct TableWorkspace<Controls: View, Grid: View>: View {
    @ViewBuilder let controls: (Bool) -> Controls
    @ViewBuilder let grid: () -> Grid
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            let sideBySide = width >= 900 && width > height * 1.15
            let panelWidth = sideBySide ? min(width * 0.28, 320) : nil
            let inset: CGFloat = width < 760 ? 14 : 22
            let layout = sideBySide
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 26))
                : AnyLayout(VStackLayout(spacing: 20))

            layout {
                if typeSize.isAccessibilitySize || height < 500 {
                    ScrollView {
                        controls(sideBySide)
                    }
                    .frame(width: panelWidth)
                    .frame(maxHeight: sideBySide ? .infinity : height * 0.37)
                } else {
                    controls(sideBySide).frame(width: panelWidth)
                }

                grid()
            }
            .padding(.horizontal, inset)
            .padding(.vertical, sideBySide && height < 680 ? 4 : 12)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
