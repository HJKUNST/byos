import SwiftUI
import AppKit

/// macOS TextEditor wrapper — NSTextView를 직접 사용해 포커스를 확실히 잡음.
struct MacTextEditor: NSViewRepresentable {
    @Binding var text: String
    var placeholder: String = ""
    var font: NSFont = .systemFont(ofSize: 14)
    var textColor: NSColor = .labelColor

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let textView = context.coordinator.textView
        textView.delegate = context.coordinator
        textView.font = font
        textView.textColor = text.isEmpty ? NSColor(BYOSTheme.Color.textMuted) : textColor
        textView.string = text.isEmpty ? placeholder : text
        textView.isEditable = true
        textView.isSelectable = true
        textView.isRichText = false
        textView.backgroundColor = .clear
        textView.drawsBackground = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.textContainerInset = NSSize(width: 4, height: 8)

        let scroll = NSScrollView()
        scroll.documentView = textView
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.drawsBackground = false
        scroll.backgroundColor = .clear

        // 뷰가 화면에 나타난 직후 first responder로 설정
        DispatchQueue.main.async {
            textView.window?.makeFirstResponder(textView)
        }
        return scroll
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        if context.coordinator.isEditing { return }

        let newStr = text.isEmpty ? placeholder : text
        if textView.string != newStr {
            textView.string = newStr
        }
        textView.textColor = text.isEmpty ? NSColor(BYOSTheme.Color.textMuted) : textColor
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: MacTextEditor
        var isEditing = false
        let textView = NSTextView()

        init(_ parent: MacTextEditor) { self.parent = parent }

        func textDidBeginEditing(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            isEditing = true
            if tv.string == parent.placeholder {
                tv.string = ""
                tv.textColor = parent.textColor
            }
        }

        func textDidChange(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            parent.text = tv.string
        }

        func textDidEndEditing(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            isEditing = false
            if tv.string.isEmpty {
                tv.string = parent.placeholder
                tv.textColor = NSColor(BYOSTheme.Color.textMuted)
            }
        }
    }
}
