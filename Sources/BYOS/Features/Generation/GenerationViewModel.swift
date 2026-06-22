import SwiftUI
import Observation

@Observable
final class GenerationViewModel {
    private(set) var visibleSteps: [GenerationStep] = []
    private(set) var progress: Double = 0
    private(set) var isComplete: Bool = false
    private(set) var outputFileName: String = "정산_변환기.exe"

    private var allSteps: [GenerationStep] = []
    private var startTime: Date?

    func start(templateName: String, params: [String: String]) {
        allSteps = GenerationStep.stepsFor(templateName: templateName, params: params)
        visibleSteps = []
        progress = 0
        isComplete = false
        startTime = Date()
    }

    // Called each timer tick (~0.1 s)
    func tick() {
        guard let start = startTime else { return }
        let elapsed = Date().timeIntervalSince(start)
        let totalDuration: Double = 6.0

        // Reveal steps whose delay has passed
        for step in allSteps {
            let alreadyVisible = visibleSteps.contains { $0.id == step.id }
            if !alreadyVisible && elapsed >= step.delay {
                visibleSteps.append(step)
            }
        }

        progress = min(elapsed / totalDuration, 1.0)

        if elapsed >= totalDuration && !isComplete {
            progress = 1.0
            isComplete = true
        }
    }
}
