//
//  NumberStyling.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct NumberStyling {
    static let palette: [Color] = [
        .red, .orange, .yellow, .green, .mint, .pink, .cyan, .blue, .indigo, .purple
    ]

    let ones: Int
    let tens: Int?
    let hundreds: Int?

    init?(_ value: Int, enabled: Bool) {
        guard enabled else { return nil }
        let magnitude = value.magnitude
        ones = Int(magnitude % 10)
        // Keep long, grouped answers in a single solid color.
        tens = (10...999).contains(magnitude) ? Int(magnitude / 10 % 10) : nil
        hundreds = (100...999).contains(magnitude) ? Int(magnitude / 100) : nil
    }
}
