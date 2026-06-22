import SwiftUI

struct GenerationLogView: View {
    let steps: [GenerationStep]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(steps) { step in
                LogEntryView(step: step)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .top)),
                        removal: .opacity
                    ))
            }
        }
        .animation(.easeOut(duration: 0.3), value: steps.count)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(BYOSTheme.Space.lg)
    }
}

private struct LogEntryView: View {
    let step: GenerationStep
    @State private var spinnerAngle: Double = 0

    var body: some View {
        HStack(alignment: .top, spacing: BYOSTheme.Space.sm) {
            // Status icon
            statusIcon
                .frame(width: 16, height: 16)

            // Message with optional highlights
            RichText(text: step.message, highlights: step.highlights)
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(BYOSTheme.Color.textPrimary)
        }
    }

    private var statusIcon: some View {
        Group {
            switch step.status {
            case .done:
                RadixIcon.check(size: 11, color: BYOSTheme.Color.successFg)
            case .running:
                RadixIcon.arrowRight(size: 11)
            case .building:
                RadixIcon.update(size: 11)
                    .rotationEffect(.degrees(spinnerAngle))
                    .onAppear {
                        withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                            spinnerAngle = 360
                        }
                    }
            }
        }
    }
}

// Renders text with highlighted substrings in blue
private struct RichText: View {
    let text: String
    let highlights: [String]

    var body: some View {
        Text(buildAttributed())
    }

    private func buildAttributed() -> AttributedString {
        var result = AttributedString(text)
        result.foregroundColor = NSColor(BYOSTheme.Color.textSecondary)
        for hl in highlights {
            if let range = result.range(of: hl) {
                result[range].foregroundColor = NSColor(BYOSTheme.Color.highlight)
                result[range].font = .monospacedSystemFont(ofSize: 13, weight: .medium)
            }
        }
        return result
    }
}
