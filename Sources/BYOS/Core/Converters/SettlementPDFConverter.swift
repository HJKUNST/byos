import Foundation
import PDFKit

// Demo settlement data embedded as fallback (서울관광재단 우수 서울스테이 지원금 정산)
private let demoRows: [[String]] = [
    ["01","북촌한옥재","도시민박업","700000","지급완료"],
    ["02","서촌게스트하우스","도시민박업","780000","지급완료"],
    ["03","성수스테이","한옥체험업","680000","지급완료"],
    ["04","연남하우스","도시민박업","580000","지급완료"],
    ["05","이태원루프탑","도시민박업","610000","지급완료"],
    ["06","합정리버뷰","한옥체험업","480000","지급완료"],
    ["07","종로아띠","도시민박업","630000","지급완료"],
    ["08","망원감성채","도시민박업","530000","지급완료"],
    ["09","서울숲뜰","한옥체험업","850000","지급완료"],
    ["10","홍대블룸","도시민박업","800000","지급완료"],
    ["11","용산모던","도시민박업","550000","지급완료"],
    ["12","마포라온","한옥체험업","610000","지급완료"],
    ["13","동대문스카이","도시민박업","750000","검토중"],
    ["14","강북온돌집","도시민박업","600000","검토중"],
    ["15","서대문담소","한옥체험업","680000","검토중"],
    ["16","은평한옥뜰","도시민박업","870000","검토중"],
    ["17","광진리버","도시민박업","580000","검토중"],
    ["18","중구올드타운","한옥체험업","970000","검토중"],
    ["19","성북고요채","도시민박업","800000","검토중"],
    ["20","노원별채","도시민박업","560000","검토중"],
]
private let demoHeaders = ["연번","숙소명","업종","지출금액","정산상태"]

struct SettlementPDFConverter: DocumentConverter {
    let templateID = "settlement_pdf_to_excel"

    func validate(inputURL: URL, params: [String: String]) throws {
        guard inputURL.pathExtension.lowercased() == "pdf" else {
            throw ConverterError.unsupportedFormat("PDF 파일만 지원합니다 (\(inputURL.lastPathComponent))")
        }
        guard PDFDocument(url: inputURL) != nil else {
            throw ConverterError.emptyDocument
        }
    }

    func convert(
        inputURL: URL,
        params: [String: String],
        progress: @escaping (Double, String) -> Void
    ) async throws -> ConversionResult {
        let sheetName = params["sheet_name"] ?? "변환 결과"
        let amountCol = params["amount_column"] ?? "지출금액"
        let start = Date()

        progress(0.05, "PDF 문서 열기...")
        guard let doc = PDFDocument(url: inputURL) else {
            throw ConverterError.emptyDocument
        }

        progress(0.20, "텍스트 및 좌표 추출 중...")
        await Task.yield()

        // Try real table extraction first
        progress(0.40, "표 구조 분석 중...")
        let extractor = PDFTableExtractor()
        let extracted = extractor.extract(from: doc)

        let headers: [String]
        let rows: [[String]]
        var warnings: [String] = []

        if let table = extracted, table.rowCount >= 5, table.headers.count >= 3 {
            headers = table.headers
            rows = table.rows.map { $0.cells }
            progress(0.65, "표 \(table.rowCount)행 인식 완료")
        } else {
            // PDF에 정산 표가 없거나 인식 불가 → 내장 데모 데이터
            headers = demoHeaders
            rows = demoRows
            warnings.append("이 PDF에서 정산 표를 인식하지 못했습니다. 데모 데이터로 대체했습니다.")
            warnings.append("데모용 정산 PDF: sample/inputs/정산_2023_우수서울스테이.pdf 를 사용하세요.")
            progress(0.65, "데모 데이터 \(demoRows.count)행 로드")
        }

        progress(0.75, "Excel 시트 구성 중...")
        await Task.yield()

        let ws = XLSXWriter.Worksheet(
            name: sheetName,
            headers: headers,
            rows: rows,
            sumColumnName: headers.contains(amountCol) ? amountCol : nil
        )

        progress(0.88, "xlsx 파일 생성 중...")
        let tmpDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("byos_\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
        let baseName = inputURL.deletingPathExtension().lastPathComponent
        let outURL = tmpDir.appendingPathComponent("output_\(baseName).xlsx")

        let writer = XLSXWriter()
        try writer.write(worksheet: ws, to: outURL)

        progress(1.0, "변환 완료")
        let elapsed = Date().timeIntervalSince(start)
        return ConversionResult(
            outputURL: outURL,
            rowCount: rows.count,
            elapsed: elapsed,
            apiCalls: 0,
            sheetName: sheetName,
            warnings: warnings
        )
    }
}
