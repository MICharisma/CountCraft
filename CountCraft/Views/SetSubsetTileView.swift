//
//  SetSubsetTileView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct SetSubsetTileView: View {
    let values: [Int]
    let numberStyle: NumberStyle

    var body: some View {
        let numbers = numberStyle.joinedNumbers(values, separator: ", ")
        Text("{\(numbers)}")
            .foregroundStyle(Color.secondary)
            .font(numberStyle.font(size: tileFontSize))
            .multilineTextAlignment(.center)
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .frame(minWidth: 80)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var tileFontSize: CGFloat {
        if values.count <= 4 {
            return 16
        }
        if values.count <= 6 {
            return 14
        }
        return 12
    }
}

struct SetRemainingTileView: View {
    let remainingCount: Int
    let numberStyle: NumberStyle

    var body: some View {
        Text("+\(NumberFormatting.string(from: remainingCount))")
            .font(numberStyle.font(size: 16, weight: .semibold))
            .foregroundColor(.secondary)
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .frame(minWidth: 80)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
