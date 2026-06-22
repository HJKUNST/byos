import SwiftUI

struct NaturalLanguageView: View {
    @Environment(AppFlowViewModel.self) private var flow
    @State private var input: String = ""
    @State private var isGenerating = false

    private let placeholder = "예) 매달 받는 정산 Excel에서 업체별 합계를 자동으로 뽑아줘\n예) HWP 공문에서 일정표만 추출해서 CSV로 저장해줘"

    var body: some View {
        VStack(alignment: .leading, spacing: BYOSTheme.Space.lg) {
            // 헤더
            VStack(alignment: .leading, spacing: 6) {
                Text("자연어로 자동화 만들기")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(BYOSTheme.Color.textPrimary)
                Text("원하는 작업을 말로 설명하면 자동화 프로그램을 만들어드립니다")
                    .font(.system(size: 13))
                    .foregroundStyle(BYOSTheme.Color.textMuted)
            }

            // 입력 영역
            MacTextEditor(text: $input, placeholder: placeholder)
                .frame(minHeight: 140, maxHeight: 200)
                .background(BYOSTheme.Color.surface)
                .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium)
                        .stroke(input.isEmpty ? BYOSTheme.Color.border : BYOSTheme.Color.primary.opacity(0.6),
                                lineWidth: 1.5)
                )

            // 예시 칩
            VStack(alignment: .leading, spacing: 8) {
                Text("빠른 예시")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(BYOSTheme.Color.textMuted)

                FlowLayout(spacing: 8) {
                    ForEach(examples, id: \.self) { ex in
                        Button {
                            input = ex
                        } label: {
                            Text(ex)
                                .font(.system(size: 12))
                                .foregroundStyle(BYOSTheme.Color.primary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(BYOSTheme.Color.primary.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // CTA
            PrimaryButton(
                title: "자동화 프로그램 생성하기 →",
                action: { flow.startGeneration() },
                isDisabled: input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )

            Text("AI 호출: 생성 단계에서 1회만 · 이 단계 API 비용 $0")
                .font(.system(size: 11))
                .foregroundStyle(BYOSTheme.Color.textMuted)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer()
        }
        .padding(BYOSTheme.Space.xl)
        .background(BYOSTheme.Color.surface)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private let examples = [
        "정산 PDF → Excel 변환",
        "HWP 공문에서 표만 추출",
        "스캔본 PDF → 텍스트",
        "CSV 중복 행 제거",
    ]
}

// 단순 flow 레이아웃 (칩 줄바꿈용)
private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let width = proposal.width ?? 0
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineH: CGFloat = 0
        for sub in subviews {
            let sz = sub.sizeThatFits(.unspecified)
            if x + sz.width > width && x > 0 { y += lineH + spacing; x = 0; lineH = 0 }
            lineH = max(lineH, sz.height)
            x += sz.width + spacing
        }
        return CGSize(width: width, height: y + lineH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var x = bounds.minX
        var y = bounds.minY
        var lineH: CGFloat = 0
        for sub in subviews {
            let sz = sub.sizeThatFits(.unspecified)
            if x + sz.width > bounds.maxX && x > bounds.minX { y += lineH + spacing; x = bounds.minX; lineH = 0 }
            sub.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(sz))
            lineH = max(lineH, sz.height)
            x += sz.width + spacing
        }
    }
}
