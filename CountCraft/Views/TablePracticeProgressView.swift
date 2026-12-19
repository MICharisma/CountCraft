//
//  TablePracticeProgressView.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct TablePracticeProgressView: View {
    let attempts: Int
    let correct: Int
    let mastered: Int
    let totalFacts: Int

    private var accuracy: Int {
        guard attempts > 0 else { return 0 }
        return Int((Double(correct) / Double(attempts)) * 100)
    }

    var body: some View {
        HStack(spacing: 8) {
            ProgressBadge(title: "Attempts", value: "\(attempts)")
            Divider()
            ProgressBadge(title: "Accuracy", value: "\(accuracy)%")
            Divider()
            ProgressBadge(title: "\(Image(systemName: "star.fill")) Mastered", value: "\(mastered)/\(totalFacts)")
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Progress")
    }
}
