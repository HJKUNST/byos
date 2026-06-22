import SwiftUI

struct RootView: View {
    @Environment(AppFlowViewModel.self) private var flow

    var body: some View {
        HStack(spacing: 0) {
            // 사이드바 — 항상 표시
            PersistentSidebarView()

            Divider()

            // 메인 콘텐츠 — phase에 따라 전환
            mainContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.easeInOut(duration: 0.25), value: flow.phase)
        }
        .frame(width: 900, height: 600)
    }

    @ViewBuilder
    private var mainContent: some View {
        switch flow.phase {
        case .select:
            switch flow.destination {
            case .naturalLanguage:
                NaturalLanguageView()
                    .transition(.opacity)
            case .template:
                TemplateDetailPanel()
                    .transition(.opacity)
            }
        case .generating:
            GenerationView()
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
        case .result:
            ResultView()
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .trailing)
                ))
        }
    }
}
