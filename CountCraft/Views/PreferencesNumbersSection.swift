//
//  PreferencesNumbersSection.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct PreferencesNumbersSection: View {
    @Binding var colorCodedNumbers: Bool
    @Binding var hintsShown: Bool
    @Binding var numberFontRaw: String

    var body: some View {
        Section("Numbers") {
            Toggle("Color-code numbers", isOn: $colorCodedNumbers)
            if colorCodedNumbers {
                let style = NumberStyle(
                    fontChoice: NumberFontChoice(rawValue: numberFontRaw) ?? .rounded,
                    colorCoded: colorCodedNumbers
                )
                LabeledContent {
                    style.joinedNumbers([7, 17, 317], separator: "   ")
                        .font(style.font(size: 24))
                } label: {
                    Text("Dotted hundreds, striped tens, solid ones")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Toggle("Hints Shown", isOn: $hintsShown)

            Picker("Number Font", selection: $numberFontRaw) {
                ForEach(NumberFontChoice.allCases) { choice in
                    Text(choice.title).tag(choice.rawValue)
                }
            }
        }
    }
}
