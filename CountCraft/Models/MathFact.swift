//
//  MathFact.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import Foundation

struct MathFact: Identifiable, Hashable {
    let a: Int
    let b: Int

    var id: String { "\(a)-\(b)" }

    static func table(rows: [Int], columns: [Int]) -> [MathFact] {
        rows.flatMap { row in
            columns.map { column in MathFact(a: row, b: column) }
        }
    }
}

struct FactKey: Hashable {
    let a: Int
    let b: Int
}
