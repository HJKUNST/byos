import SwiftUI

enum BYOSTheme {
    // MARK: - Colors
    enum Color {
        static let primary         = SwiftUI.Color(hex: "#3B5BDB")
        static let primaryHover    = SwiftUI.Color(hex: "#364FC7")
        static let background      = SwiftUI.Color(hex: "#F8F9FA")
        static let surface         = SwiftUI.Color.white
        static let border          = SwiftUI.Color(hex: "#DEE2E6")
        static let borderLight     = SwiftUI.Color(hex: "#E9ECEF")

        static let textPrimary     = SwiftUI.Color(hex: "#212529")
        static let textSecondary   = SwiftUI.Color(hex: "#495057")
        static let textMuted       = SwiftUI.Color(hex: "#868E96")

        static let successFg       = SwiftUI.Color(hex: "#2F9E44")
        static let successBg       = SwiftUI.Color(hex: "#D3F9D8")
        static let warningFg       = SwiftUI.Color(hex: "#E67700")
        static let warningBg       = SwiftUI.Color(hex: "#FFF3BF")

        static let highlight       = SwiftUI.Color(hex: "#4DABF7") // blue token in logs
    }

    // MARK: - Corner Radii
    enum Radius {
        static let small:  CGFloat = 6
        static let medium: CGFloat = 10
        static let large:  CGFloat = 14
    }

    // MARK: - Spacing
    enum Space {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }
}

// MARK: - Color hex init
extension SwiftUI.Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Shared UI atoms
struct BYOSCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        content
            .background(BYOSTheme.Color.surface)
            .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium)
                    .stroke(BYOSTheme.Color.border, lineWidth: 1)
            )
    }
}

struct StatusBadge: View {
    let text: String
    var color: SwiftUI.Color = BYOSTheme.Color.successFg
    var bgColor: SwiftUI.Color = BYOSTheme.Color.successBg

    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(text).font(.system(size: 11, weight: .medium)).foregroundStyle(color)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(bgColor)
        .clipShape(Capsule())
    }
}

struct TrustBadge: View {
    let text: String

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(BYOSTheme.Color.successFg).frame(width: 7, height: 7)
            Text(text)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(BYOSTheme.Color.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(BYOSTheme.Color.successBg.opacity(0.5))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(BYOSTheme.Color.successFg.opacity(0.3), lineWidth: 1))
    }
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false

    var body: some View {
        Button(action: action) {
            HStack {
                Spacer()
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.vertical, 12)
            .background(isDisabled ? BYOSTheme.Color.primary.opacity(0.4) : BYOSTheme.Color.primary)
            .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small))
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}
