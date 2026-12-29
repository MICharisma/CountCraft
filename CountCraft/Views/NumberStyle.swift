//
//  NumberStyle.swift
//  CountCraft
//
//  Created by Mike Schwab on 1/17/26.
//

import SwiftUI

struct NumberStyle: Equatable {
    let fontChoice: NumberFontChoice
    let colorCoded: Bool

    func font(size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        fontChoice.font(size: size, weight: weight)
    }

    func color(for value: Int) -> Color? {
        guard let digits = NumberStyling(value, enabled: colorCoded) else { return nil }
        return NumberStyling.palette[digits.ones]
    }

    func secondaryColor(for value: Int) -> Color {
        color(for: value) ?? .secondary
    }

    func numberText(_ value: Int, fallback: Color = .primary) -> Text {
        let label = NumberFormatting.string(from: value)
        guard let digits = NumberStyling(value, enabled: colorCoded) else {
            return Text(label).foregroundStyle(fallback)
        }

        let ink = Self.inks[digits.ones]
        guard let tens = digits.tens else {
            return Text(label).foregroundStyle(ink)
        }

        let sign = Text(String(label.dropLast(digits.hundreds == nil ? 2 : 3))).foregroundStyle(fallback)
        let tensText = Text(String(label.dropLast().suffix(1))).foregroundStyle(Self.stripes[tens])
        let onesText = Text(String(label.suffix(1))).foregroundStyle(ink)
        if let hundreds = digits.hundreds {
            let hundredsText = Text(String(label.dropLast(2).suffix(1))).foregroundStyle(Self.dots[hundreds])
            return Text("\(sign)\(hundredsText)\(tensText)\(onesText)")
        }
        return Text("\(sign)\(tensText)\(onesText)")
    }

    func joinedNumbers(_ values: some Collection<Int>, separator: String, fallback: Color = .primary) -> Text {
        guard let first = values.first else { return Text("") }
        let symbol = Text(separator).foregroundStyle(Color.secondary)
        return values.dropFirst().reduce(numberText(first, fallback: fallback)) { result, value in
            Text("\(result)\(symbol)\(numberText(value, fallback: fallback))")
        }
    }

    // The lighter hues need more contrast on tinted table headers.
    private static let inks = NumberStyling.palette.map { color in
        let amount = switch color {
        case .yellow: 0.40
        case .orange, .green, .mint, .cyan: 0.32
        default: 0.24
        }
        return color.mix(with: .primary, by: amount)
    }

    // Stagger the dots so even a narrow stroke like the stem of a 1 catches them.
    private static let dots = inks.map { ink in
        let size = CGSize(width: 4, height: 6)
        return ImagePaint(image: Image(size: size, opaque: true) { context in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(ink))
            let dot = ink.mix(with: .primary, by: context.environment.colorScheme == .dark ? 0.9 : 0.58)
            context.fill(Path(ellipseIn: CGRect(x: 0, y: 0.5, width: 2, height: 2)), with: .color(dot))
            context.fill(Path(ellipseIn: CGRect(x: 2, y: 3.5, width: 2, height: 2)), with: .color(dot))
        })
    }

    // A small repeating tile keeps the hatch spacing independent of the length of a hint or set.
    private static let stripes = inks.map { ink in
        let size = CGSize(width: 6, height: 6)
        return ImagePaint(image: Image(size: size, opaque: true) { context in
            let stripe = ink.mix(with: .primary, by: context.environment.colorScheme == .dark ? 0.8 : 0.42)
            let gradient = Gradient(stops: [
                .init(color: ink, location: 0.52),
                .init(color: stripe, location: 0.62),
                .init(color: stripe, location: 0.90),
                .init(color: ink, location: 1)
            ])
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .linearGradient(
                    gradient,
                    startPoint: CGPoint(x: 0, y: size.height / 2),
                    endPoint: CGPoint(x: size.width / 2, y: 0),
                    options: .repeat
                )
            )
        })
    }
}
