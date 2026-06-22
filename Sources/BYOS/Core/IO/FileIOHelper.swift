import AppKit
import Foundation
import UniformTypeIdentifiers

struct FileIOHelper {

    static func openPanel(allowedExtensions: [String]) -> URL? {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        if !allowedExtensions.isEmpty {
            panel.allowedContentTypes = allowedExtensions.compactMap {
                UTType(filenameExtension: $0)
            }
        }
        return panel.runModal() == .OK ? panel.url : nil
    }

    static func savePanel(suggestedName: String) -> URL? {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = suggestedName
        panel.allowedContentTypes = [UTType(filenameExtension: "xlsx") ?? .data]
        return panel.runModal() == .OK ? panel.url : nil
    }

    static func copyAndReveal(source: URL, to destination: URL) throws {
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: source, to: destination)
        NSWorkspace.shared.activateFileViewerSelecting([destination])
    }

    static func formattedFileSize(url: URL) -> String {
        guard let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize else { return "" }
        let mb = Double(size) / 1_048_576
        if mb >= 1 { return String(format: "%.1f MB", mb) }
        let kb = Double(size) / 1024
        if kb >= 1 { return String(format: "%.0f KB", kb) }
        return "\(size) B"
    }
}
