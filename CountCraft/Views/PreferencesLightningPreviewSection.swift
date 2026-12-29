import SwiftUI

struct LightningPreviewPreferences: DynamicProperty {
    @AppStorage("prefLightningFactCount") var factCount = LightningPreview.defaultFactCount
    @AppStorage("prefLightningSecondsPerFact") var secondsPerFact = LightningPreview.defaultSecondsPerFact

    var timePerFact: String {
        secondsPerFact == 1 ? "1 second" : "\(secondsPerFact.formatted()) seconds"
    }

    var summary: String {
        factCount == 1 ? "1 fact · \(timePerFact)" : "\(factCount) facts · \(timePerFact) each"
    }
}

struct PreferencesLightningPreviewSection: View {
    private var preferences = LightningPreviewPreferences()

    var body: some View {
        Section("Lightning preview") {
            HStack(spacing: 12) {
                LabeledContent("Number of facts", value: preferences.factCount.formatted())
                    .accessibilityHidden(true)
                Stepper("Number of facts", value: preferences.$factCount, in: 1...20)
                    .labelsHidden()
            }

            HStack(spacing: 12) {
                LabeledContent("Time per fact", value: preferences.timePerFact)
                    .accessibilityHidden(true)
                Stepper("Time per fact", value: preferences.$secondsPerFact, in: 0.5...10, step: 0.5)
                    .labelsHidden()
                    .accessibilityValue(preferences.timePerFact)
            }
        }
        .monospacedDigit()
    }
}
