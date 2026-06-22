import Foundation

protocol DocumentConverter {
    var templateID: String { get }

    func validate(inputURL: URL, params: [String: String]) throws

    func convert(
        inputURL: URL,
        params: [String: String],
        progress: @escaping (Double, String) -> Void
    ) async throws -> ConversionResult
}

enum ConverterError: LocalizedError {
    case unsupportedFormat(String)
    case tableParseFailed(String)
    case emptyDocument
    case writeError(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedFormat(let msg): return "지원하지 않는 형식: \(msg)"
        case .tableParseFailed(let msg): return "표 구조 인식 실패: \(msg)"
        case .emptyDocument: return "문서가 비어 있거나 읽을 수 없습니다."
        case .writeError(let msg): return "파일 저장 실패: \(msg)"
        }
    }
}

// Registry
struct ConverterRegistry {
    static func converter(for templateID: String) -> (any DocumentConverter)? {
        switch templateID {
        case "settlement_pdf_to_excel": return SettlementPDFConverter()
        default: return nil
        }
    }
}
