import SwiftUI

struct TemplateDetailView: View {
    let template: Template
    @Binding var uploadedURL: URL?
    @Binding var uploadedFileName: String
    @Binding var uploadedFileSize: String
    @Binding var parameters: [String: String]
    let onGenerate: () -> Void

    private var canGenerate: Bool {
        uploadedURL != nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: BYOSTheme.Space.lg) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.name)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(BYOSTheme.Color.textPrimary)
                    Text(template.subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(BYOSTheme.Color.textMuted)
                }

                // Drop zone
                VStack(alignment: .leading, spacing: 6) {
                    Text("파일 업로드")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(BYOSTheme.Color.textSecondary)
                    FileDropZoneView(
                        allowedExtensions: template.inputExtensions,
                        uploadedURL: $uploadedURL,
                        fileName: $uploadedFileName,
                        fileSize: $uploadedFileSize
                    )
                }

                // Parameters
                if !template.parameters.isEmpty {
                    ParameterFormView(
                        parameters: template.parameters,
                        values: $parameters
                    )
                }

                // CTA
                VStack(spacing: 6) {
                    PrimaryButton(
                        title: "자동화 프로그램 생성하기 →",
                        action: onGenerate,
                        isDisabled: !canGenerate
                    )
                    Text("AI 호출: Phase 2에서 1회만 · 이 단계 API 비용 $0")
                        .font(.system(size: 11))
                        .foregroundStyle(BYOSTheme.Color.textMuted)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .padding(BYOSTheme.Space.xl)
        }
        .background(BYOSTheme.Color.surface)
    }
}
