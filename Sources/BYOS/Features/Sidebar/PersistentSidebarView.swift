import SwiftUI
import AppKit

// SVG 번들 로드 → NSImage → SwiftUI Image
struct BYOSLogoView: View {
    private var logo: NSImage? {
        guard let url = Bundle.module.url(forResource: "byos-logo", withExtension: "svg") else { return nil }
        return NSImage(contentsOf: url)
    }

    var body: some View {
        if let img = logo {
            Image(nsImage: img)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 48, height: 48)
        } else {
            HStack(spacing: 6) {
                RadixIcon.lightningBolt(size: 13)
                Text("BYOS").font(.system(size: 15, weight: .bold))
            }
        }
    }
}

struct PersistentSidebarView: View {
    @Environment(AppFlowViewModel.self) private var flow
    @State private var makeExpanded    = true
    @State private var historyExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // ── 앱 로고 ──
            BYOSLogoView()
                .padding(.horizontal, BYOSTheme.Space.md)
                .padding(.top, BYOSTheme.Space.lg)
                .padding(.bottom, BYOSTheme.Space.md)

            Divider().padding(.bottom, BYOSTheme.Space.sm)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 2) {

                    // ── 섹션 1: 새로 만들기 ──
                    SectionHeader(label: "새로 만들기", isExpanded: $makeExpanded)
                        .padding(.horizontal, 8)

                    if makeExpanded {
                        NavItem(
                            iconName: "magic-wand",
                            label: "자연어로 설명하기",
                            badge: nil,
                            isSelected: flow.destination == .naturalLanguage && flow.phase == .select
                        ) {
                            flow.destination = .naturalLanguage
                            flow.reset()
                        }
                        .padding(.horizontal, 6)
                    }

                    Spacer().frame(height: BYOSTheme.Space.sm)

                    // ── 섹션 2: 저장된 자동화 ──
                    SectionHeader(label: "저장된 자동화", isExpanded: $historyExpanded)
                        .padding(.horizontal, 8)

                    if historyExpanded {
                        ForEach(Template.byCategory(), id: \.0) { category, templates in
                            CategoryLabel(name: category.rawValue)
                                .padding(.horizontal, BYOSTheme.Space.md)
                                .padding(.top, 4)

                            ForEach(templates) { template in
                                TemplateNavItem(
                                    template: template,
                                    isActive: isActive(template)
                                ) {
                                    flow.selectTemplate(template)
                                }
                                .padding(.horizontal, 6)
                            }
                        }
                    }
                }
                .padding(.top, 4)
            }

            Spacer()
        }
        .frame(width: 210)
        .background(BYOSTheme.Color.background)
    }

    private func isActive(_ template: Template) -> Bool {
        guard case .template(let id) = flow.destination else { return false }
        return id == template.id
    }
}

// MARK: - Section header (collapsible)
private struct SectionHeader: View {
    let label: String
    @Binding var isExpanded: Bool

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) { isExpanded.toggle() }
        } label: {
            HStack(spacing: 4) {
                (isExpanded
                    ? RadixIcon.chevronDown(size: 9)
                    : RadixIcon.chevronRight(size: 9))
                Text(label)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(BYOSTheme.Color.textMuted)
                    .textCase(.uppercase)
                Spacer()
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category label (비클릭)
private struct CategoryLabel: View {
    let name: String
    var body: some View {
        Text(name)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(BYOSTheme.Color.textMuted)
            .padding(.bottom, 1)
    }
}

// MARK: - Generic nav item (자연어 입력 등)
private struct NavItem: View {
    let iconName: String
    let label: String
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                RadixIcon(name: iconName, size: 13,
                          color: isSelected ? .white : BYOSTheme.Color.primary)
                    .frame(width: 16)
                Text(label)
                    .font(.system(size: 13))
                    .foregroundStyle(isSelected ? .white : BYOSTheme.Color.textPrimary)
                Spacer()
                if let badge {
                    Text(badge)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isSelected ? .white : BYOSTheme.Color.primary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color.white.opacity(0.25) : BYOSTheme.Color.primary.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, BYOSTheme.Space.sm)
            .padding(.vertical, 7)
            .background(isSelected ? BYOSTheme.Color.primary : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Template nav item (이름 + 다운로드 버튼)
private struct TemplateNavItem: View {
    let template: Template
    let isActive: Bool
    let onSelect: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 0) {
            // 선택 영역
            Button(action: onSelect) {
                HStack(spacing: 7) {
                    Circle()
                        .fill(dotColor)
                        .frame(width: 6, height: 6)
                    Text(template.name)
                        .font(.system(size: 12))
                        .foregroundStyle(labelColor)
                        .lineLimit(1)
                    Spacer()
                }
                .padding(.leading, BYOSTheme.Space.sm)
                .padding(.trailing, 4)
                .padding(.vertical, 6)
            }
            .buttonStyle(.plain)
            .disabled(!template.isImplemented)

            // 다운로드 버튼 — 항상 표시
            DownloadButton(template: template, isParentActive: isActive)
        }
        .background(isActive ? BYOSTheme.Color.primary : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small))
        .onHover { isHovering = $0 }
    }

    private var dotColor: Color {
        if isActive { return .white }
        if !template.isImplemented { return BYOSTheme.Color.border }
        return BYOSTheme.Color.primary.opacity(0.6)
    }

    private var labelColor: Color {
        if isActive { return .white }
        if !template.isImplemented { return BYOSTheme.Color.textMuted }
        return BYOSTheme.Color.textPrimary
    }
}

// MARK: - 다운로드 버튼
private struct DownloadButton: View {
    let template: Template
    let isParentActive: Bool
    @State private var isHovering = false

    var body: some View {
        Button {
            downloadTemplate()
        } label: {
            RadixIcon(name: "download", size: 12, color: iconColor)
                .padding(5)
                .background(isHovering ? hoverBg : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 4))
        }
        .buttonStyle(.plain)
        .padding(.trailing, 4)
        .help("자동화 프로그램 내려받기")
        .onHover { isHovering = $0 }
    }

    private var iconColor: Color {
        isParentActive ? Color.white.opacity(isHovering ? 1 : 0.7) : BYOSTheme.Color.textMuted
    }

    private var hoverBg: Color {
        isParentActive ? Color.white.opacity(0.2) : BYOSTheme.Color.border.opacity(0.5)
    }

    private func downloadTemplate() {
        // 데모: 해당 템플릿의 샘플 출력 CSV를 다운로드 (실제 제품에서는 .exe)
        let sampleFiles: [String: String] = [
            "settlement_pdf_to_excel": "지원금_정산내역.csv",
            "official_hwp_to_table":   "공모_FAQ.csv",
            "monthly_report":          "사업추진일정.csv",
        ]
        guard let fileName = sampleFiles[template.id] else { return }

        let sampleDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("sample/expected_outputs/\(fileName)")

        if FileManager.default.fileExists(atPath: sampleDir.path) {
            _ = FileIOHelper.savePanel(suggestedName: fileName).map { dest in
                try? FileIOHelper.copyAndReveal(source: sampleDir, to: dest)
            }
        }
    }
}
