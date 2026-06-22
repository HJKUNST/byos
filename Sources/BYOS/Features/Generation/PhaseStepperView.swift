import SwiftUI

struct PhaseStepperView: View {
    var body: some View {
        HStack(spacing: 0) {
            StepItem(label: "Phase 1 완료", state: .done)
            connector
            StepItem(label: "Phase 2 진행 중", state: .active)
            connector
            StepItem(label: "Phase 3 대기", state: .waiting)
        }
        .padding(.horizontal, BYOSTheme.Space.xl)
        .padding(.vertical, BYOSTheme.Space.md)
        .background(BYOSTheme.Color.surface)
        .overlay(alignment: .bottom) {
            Divider()
        }
    }

    private var connector: some View {
        Rectangle()
            .fill(BYOSTheme.Color.border)
            .frame(height: 1)
            .frame(maxWidth: .infinity)
    }
}

private enum StepState { case done, active, waiting }

private struct StepItem: View {
    let label: String
    let state: StepState

    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(circleFill)
                    .frame(width: 24, height: 24)

                switch state {
                case .done:
                    RadixIcon.check(size: 11)
                case .active:
                    Circle()
                        .fill(Color.white)
                        .frame(width: 10, height: 10)
                case .waiting:
                    Circle()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 8, height: 8)
                }
            }

            Text(label)
                .font(.system(size: 12, weight: state == .active ? .semibold : .regular))
                .foregroundStyle(state == .waiting ? BYOSTheme.Color.textMuted : BYOSTheme.Color.textPrimary)
        }
    }

    private var circleFill: Color {
        switch state {
        case .done:    return BYOSTheme.Color.successFg
        case .active:  return BYOSTheme.Color.primary
        case .waiting: return BYOSTheme.Color.border
        }
    }
}
