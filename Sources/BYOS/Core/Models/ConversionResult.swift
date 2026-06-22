import Foundation

struct ConversionResult {
    let outputURL: URL
    let rowCount: Int
    let elapsed: TimeInterval
    let apiCalls: Int       // always 0 in Phase 3
    let sheetName: String
    let warnings: [String]

    var elapsedDisplay: String {
        if elapsed < 1 { return "< 1초" }
        return "\(Int(elapsed))초"
    }

    var summaryLine: String {
        "소요: \(elapsedDisplay) · 처리 항목: \(rowCount)개 · API 호출: \(apiCalls)건"
    }

    var outputFileName: String {
        outputURL.lastPathComponent
    }

    var fileSizeDisplay: String {
        guard let size = try? outputURL.resourceValues(forKeys: [.fileSizeKey]).fileSize else {
            return ""
        }
        if size < 1024 { return "\(size) B" }
        return "\(size / 1024) KB"
    }
}
