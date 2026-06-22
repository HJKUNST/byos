import SwiftUI
import AppKit

/// Radix UI 아이콘 렌더러.
/// Resources/Icons/{name}.svg 를 로드하여 template 모드로 tint 적용.
struct RadixIcon: View {
    let name: String
    var size: CGFloat = 15
    var color: Color = BYOSTheme.Color.textPrimary

    var body: some View {
        if let img = loadIcon() {
            Image(nsImage: img)
                .renderingMode(.template)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(color)
        }
    }

    private func loadIcon() -> NSImage? {
        guard let url = Bundle.module.url(
            forResource: name,
            withExtension: "svg"
        ) else { return nil }
        guard let img = NSImage(contentsOf: url) else { return nil }
        img.isTemplate = true
        return img
    }
}

// MARK: - Convenience aliases (SF Symbol → Radix 매핑 문서화)
extension RadixIcon {
    static func chevronDown(size: CGFloat = 10, color: Color = BYOSTheme.Color.textMuted)  -> RadixIcon { RadixIcon(name: "chevron-down",         size: size, color: color) }
    static func chevronRight(size: CGFloat = 10, color: Color = BYOSTheme.Color.textMuted) -> RadixIcon { RadixIcon(name: "chevron-right",        size: size, color: color) }
    static func check(size: CGFloat = 11, color: Color = .white)                           -> RadixIcon { RadixIcon(name: "check",                size: size, color: color) }
    static func checkCircled(size: CGFloat = 20, color: Color = BYOSTheme.Color.successFg) -> RadixIcon { RadixIcon(name: "check-circled",        size: size, color: color) }
    static func crossCircled(size: CGFloat = 16, color: Color = BYOSTheme.Color.textMuted) -> RadixIcon { RadixIcon(name: "cross-circled",        size: size, color: color) }
    static func cross(size: CGFloat = 10, color: Color = BYOSTheme.Color.textMuted)        -> RadixIcon { RadixIcon(name: "cross-1",              size: size, color: color) }
    static func minus(size: CGFloat = 10, color: Color = BYOSTheme.Color.textMuted)        -> RadixIcon { RadixIcon(name: "minus",                size: size, color: color) }
    static func arrowRight(size: CGFloat = 11, color: Color = BYOSTheme.Color.primary)     -> RadixIcon { RadixIcon(name: "arrow-right",          size: size, color: color) }
    static func download(size: CGFloat = 14, color: Color = BYOSTheme.Color.textMuted)     -> RadixIcon { RadixIcon(name: "download",             size: size, color: color) }
    static func upload(size: CGFloat = 22, color: Color = BYOSTheme.Color.textMuted)       -> RadixIcon { RadixIcon(name: "upload",               size: size, color: color) }
    static func fileText(size: CGFloat = 28, color: Color = BYOSTheme.Color.primary)       -> RadixIcon { RadixIcon(name: "file-text",            size: size, color: color) }
    static func clock(size: CGFloat = 20, color: Color = BYOSTheme.Color.textMuted)        -> RadixIcon { RadixIcon(name: "clock",                size: size, color: color) }
    static func table(size: CGFloat = 28, color: Color = BYOSTheme.Color.primary)          -> RadixIcon { RadixIcon(name: "table",                size: size, color: color) }
    static func update(size: CGFloat = 11, color: Color = BYOSTheme.Color.warningFg)       -> RadixIcon { RadixIcon(name: "update",               size: size, color: color) }
    static func exclamation(size: CGFloat = 20, color: Color = .red)                       -> RadixIcon { RadixIcon(name: "exclamation-triangle",  size: size, color: color) }
    static func magicWand(size: CGFloat = 13, color: Color = BYOSTheme.Color.primary)      -> RadixIcon { RadixIcon(name: "magic-wand",           size: size, color: color) }
    static func lightningBolt(size: CGFloat = 13, color: Color = BYOSTheme.Color.primary)  -> RadixIcon { RadixIcon(name: "lightning-bolt",       size: size, color: color) }
    static func grid(size: CGFloat = 32, color: Color = BYOSTheme.Color.textMuted)         -> RadixIcon { RadixIcon(name: "grid",                 size: size, color: color) }
    static func square(size: CGFloat = 12, color: Color = BYOSTheme.Color.primary)         -> RadixIcon { RadixIcon(name: "square",               size: size, color: color) }
}
