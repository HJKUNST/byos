import SwiftUI

struct ResultView: View {
    @Environment(AppFlowViewModel.self) private var flow
    @State private var vm = ResultViewModel()

    var body: some View {
        VStack(spacing: 0) {

            ScrollView {
                VStack(alignment: .leading, spacing: BYOSTheme.Space.md) {
                    // Simulated ".exe" window header
                    ExeWindowHeader()

                    // Cards
                    InputFileCard(
                        fileName: flow.uploadedFileName,
                        fileSize: flow.uploadedFileSize
                    )

                    StatusCard(state: vm.state)

                    if case .done(let result) = vm.state {
                        OutputFileCard(result: result) {
                            vm.downloadFile(result: result)
                        }
                    }

                    // Trust badges
                    TrustBadgeRow()
                }
                .padding(BYOSTheme.Space.lg)
            }
        }
        .background(BYOSTheme.Color.background)
        .onAppear {
            guard let url = flow.uploadedFileURL,
                  let templateID = flow.selectedTemplate?.id else { return }
            vm.run(inputURL: url, templateID: templateID, params: flow.parameters)
        }
    }
}

// MARK: - Subviews

private struct ExeWindowHeader: View {
    var body: some View {
        HStack {
            RadixIcon.square(size: 12)
            Text("정산_변환기.exe")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(BYOSTheme.Color.textPrimary)
            Text("v1.0 · 오프라인")
                .font(.system(size: 11))
                .foregroundStyle(BYOSTheme.Color.textMuted)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(BYOSTheme.Color.background)
                .clipShape(RoundedRectangle(cornerRadius: 4))
            Spacer()
            HStack(spacing: 8) {
                ForEach([("minus", RadixIcon.minus(size: 10)),
                         ("square", RadixIcon.square(size: 10, color: BYOSTheme.Color.textMuted)),
                         ("cross",  RadixIcon.cross(size: 10))], id: \.0) { _, icon in
                    icon
                        .frame(width: 20, height: 20)
                        .background(BYOSTheme.Color.border.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                }
            }
        }
        .padding(.horizontal, BYOSTheme.Space.md)
        .padding(.vertical, BYOSTheme.Space.sm)
        .background(BYOSTheme.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium))
        .overlay(RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium)
            .stroke(BYOSTheme.Color.border, lineWidth: 1))
    }
}

private struct InputFileCard: View {
    let fileName: String
    let fileSize: String

    var body: some View {
        BYOSCard {
            HStack(spacing: BYOSTheme.Space.md) {
                RadixIcon.fileText(size: 28)
                VStack(alignment: .leading, spacing: 4) {
                    Text(fileName.isEmpty ? "정산_2026_06.pdf" : fileName)
                        .font(.system(size: 14, weight: .medium))
                    Text(fileSize.isEmpty ? "불러오기 완료" : "\(fileSize) · 불러오기 완료")
                        .font(.system(size: 12))
                        .foregroundStyle(BYOSTheme.Color.textMuted)
                }
                Spacer()
                StatusBadge(text: "준비됨")
            }
            .padding(BYOSTheme.Space.md)
            .background(BYOSTheme.Color.successBg.opacity(0.3))
        }
    }
}

private struct StatusCard: View {
    let state: ResultState

    var body: some View {
        BYOSCard {
            HStack(spacing: BYOSTheme.Space.md) {
                statusIcon
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BYOSTheme.Color.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(BYOSTheme.Color.textMuted)
                }
                Spacer()

                if case .converting(let p, _) = state {
                    ProgressView(value: p)
                        .progressViewStyle(.linear)
                        .tint(BYOSTheme.Color.primary)
                        .frame(width: 100)
                }
            }
            .padding(BYOSTheme.Space.md)
        }
    }

    private var title: String {
        switch state {
        case .idle: return "대기 중"
        case .converting(_, let msg): return msg
        case .done: return "변환 완료"
        case .failed: return "변환 실패"
        }
    }

    private var subtitle: String {
        switch state {
        case .idle: return ""
        case .converting: return "처리 중..."
        case .done(let r): return r.summaryLine
        case .failed(let msg): return msg
        }
    }

    @ViewBuilder
    private var statusIcon: some View {
        switch state {
        case .idle:
            RadixIcon.clock(size: 20)
        case .converting:
            ProgressView()
                .controlSize(.small)
                .frame(width: 20, height: 20)
        case .done:
            RadixIcon.checkCircled(size: 20)
        case .failed:
            RadixIcon.exclamation(size: 20)
        }
    }
}

private struct OutputFileCard: View {
    let result: ConversionResult
    let onDownload: () -> Void

    var body: some View {
        BYOSCard {
            HStack(spacing: BYOSTheme.Space.md) {
                RadixIcon.table(size: 28)
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.outputFileName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BYOSTheme.Color.textPrimary)
                    Text("\(result.rowCount)행 · 시트: \(result.sheetName) · Excel 2019 호환")
                        .font(.system(size: 12))
                        .foregroundStyle(BYOSTheme.Color.textMuted)
                }
                Spacer()
                Button(action: onDownload) {
                    HStack(spacing: 6) {
                        RadixIcon.download(size: 13, color: .white)
                        Text("다운로드")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(BYOSTheme.Color.primary)
                    .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small))
                }
                .buttonStyle(.plain)
            }
            .padding(BYOSTheme.Space.md)
        }
    }
}

private struct TrustBadgeRow: View {
    var body: some View {
        HStack(spacing: BYOSTheme.Space.sm) {
            TrustBadge(text: "인터넷 연결 없음")
            TrustBadge(text: "API 비용 $0")
            TrustBadge(text: "팀 공유 · 무제한 재사용")
            TrustBadge(text: "행안부 망분리 준수")
            Spacer()
        }
    }
}
