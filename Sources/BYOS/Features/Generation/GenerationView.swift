import SwiftUI

struct GenerationView: View {
    @Environment(AppFlowViewModel.self) private var flow
    @State private var vm = GenerationViewModel()
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 0) {
            PhaseStepperView()

            // Log area
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        GenerationLogView(steps: vm.visibleSteps)

                        Color.clear
                            .frame(height: 1)
                            .id("bottom")
                    }
                }
                .onChange(of: vm.visibleSteps.count) {
                    withAnimation { proxy.scrollTo("bottom") }
                }
            }

            // Progress bar + status
            VStack(spacing: 0) {
                Divider()
                HStack(spacing: BYOSTheme.Space.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("빌드 진행")
                            .font(.system(size: 11))
                            .foregroundStyle(BYOSTheme.Color.textMuted)
                        ProgressView(value: vm.progress)
                            .progressViewStyle(.linear)
                            .tint(BYOSTheme.Color.primary)
                    }
                    Text("\(Int(vm.progress * 100))%")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(BYOSTheme.Color.textSecondary)
                        .frame(width: 36, alignment: .trailing)
                }
                .padding(.horizontal, BYOSTheme.Space.lg)
                .padding(.vertical, BYOSTheme.Space.md)

                Divider()

                HStack {
                    Text("정산_변환기.exe 생성 중")
                        .font(.system(size: 11))
                        .foregroundStyle(BYOSTheme.Color.textMuted)
                    Spacer()
                    HStack(spacing: 4) {
                        Text("API 호출")
                            .font(.system(size: 11))
                            .foregroundStyle(BYOSTheme.Color.textMuted)
                        Text("1 / 1 회")
                            .font(.system(size: 11, weight: .semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(BYOSTheme.Color.primary.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                            .foregroundStyle(BYOSTheme.Color.primary)
                    }

                    Button("건너뛰기") {
                        finish()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11))
                    .foregroundStyle(BYOSTheme.Color.textMuted)
                    .padding(.leading, BYOSTheme.Space.md)
                }
                .padding(.horizontal, BYOSTheme.Space.lg)
                .padding(.vertical, 8)
                .background(BYOSTheme.Color.background)
            }
        }
        .background(BYOSTheme.Color.surface)
        .onAppear {
            let tName = flow.selectedTemplate?.name ?? "정산 PDF → Excel"
            vm.start(templateName: tName, params: flow.parameters)
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                vm.tick()
                if vm.isComplete {
                    timer?.invalidate()
                    timer = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        finish()
                    }
                }
            }
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
    }

    private func finish() {
        timer?.invalidate()
        timer = nil
        flow.finishGeneration()
    }
}
