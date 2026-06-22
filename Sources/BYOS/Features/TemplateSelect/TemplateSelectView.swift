import SwiftUI

// TemplateDetailPanel: 사이드바 제거, 브라우저 바 제거
// RootView의 메인 콘텐츠 영역에 표시됨
struct TemplateDetailPanel: View {
    @Environment(AppFlowViewModel.self) private var flow

    var body: some View {
        @Bindable var flow = flow

        Group {
            if let template = flow.selectedTemplate {
                TemplateDetailView(
                    template: template,
                    uploadedURL: $flow.uploadedFileURL,
                    uploadedFileName: $flow.uploadedFileName,
                    uploadedFileSize: $flow.uploadedFileSize,
                    parameters: $flow.parameters,
                    onGenerate: flow.startGeneration
                )
            } else {
                emptyState
            }
        }
        .background(BYOSTheme.Color.surface)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: BYOSTheme.Space.sm) {
            RadixIcon.grid(size: 32)
            Text("왼쪽에서 자동화를 선택하세요")
                .font(.system(size: 14))
                .foregroundStyle(BYOSTheme.Color.textMuted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
