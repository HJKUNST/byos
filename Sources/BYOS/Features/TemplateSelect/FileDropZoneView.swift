import SwiftUI
import AppKit

struct FileDropZoneView: View {
    let allowedExtensions: [String]
    @Binding var uploadedURL: URL?
    @Binding var fileName: String
    @Binding var fileSize: String

    @State private var isTargeted = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium)
                .stroke(
                    isTargeted ? BYOSTheme.Color.primary : BYOSTheme.Color.border,
                    style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])
                )
                .background(
                    RoundedRectangle(cornerRadius: BYOSTheme.Radius.medium)
                        .fill(isTargeted ? BYOSTheme.Color.primary.opacity(0.04) : BYOSTheme.Color.surface)
                )

            if let url = uploadedURL {
                uploadedContent(url: url)
            } else {
                emptyContent
            }
        }
        .frame(height: 90)
        .onDrop(of: [.fileURL], isTargeted: $isTargeted, perform: handleDrop)
        .onTapGesture(perform: openFilePicker)
    }

    private var emptyContent: some View {
        VStack(spacing: 6) {
            RadixIcon.upload(size: 22)
            Text("파일을 끌어다 놓거나 클릭하여 선택")
                .font(.system(size: 12))
                .foregroundStyle(BYOSTheme.Color.textMuted)
            Text(allowedExtensions.map { ".\($0)" }.joined(separator: ", ").uppercased())
                .font(.system(size: 10))
                .foregroundStyle(BYOSTheme.Color.textMuted.opacity(0.7))
        }
    }

    private func uploadedContent(url: URL) -> some View {
        HStack(spacing: BYOSTheme.Space.md) {
            RadixIcon.fileText(size: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(fileName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(BYOSTheme.Color.textPrimary)
                Text(fileSize)
                    .font(.system(size: 11))
                    .foregroundStyle(BYOSTheme.Color.textMuted)
            }

            Spacer()

            StatusBadge(text: "업로드 완료")

            Button {
                uploadedURL = nil
                fileName = ""
                fileSize = ""
            } label: {
                RadixIcon.crossCircled(size: 16)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, BYOSTheme.Space.md)
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, _ in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
            let ext = url.pathExtension.lowercased()
            guard allowedExtensions.contains(ext) else { return }
            DispatchQueue.main.async { setFile(url) }
        }
        return true
    }

    private func openFilePicker() {
        if let url = FileIOHelper.openPanel(allowedExtensions: allowedExtensions) {
            setFile(url)
        }
    }

    private func setFile(_ url: URL) {
        uploadedURL = url
        fileName = url.lastPathComponent
        fileSize = FileIOHelper.formattedFileSize(url: url)
    }
}
