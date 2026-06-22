import Foundation
import PDFKit

struct TableRow {
    let cells: [String]
}

struct ExtractedTable {
    let headers: [String]
    let rows: [TableRow]
    var isEmpty: Bool { rows.isEmpty }
    var rowCount: Int { rows.count }
}

struct PDFTableExtractor {

    // 전략 1: page.string 라인 기반 파싱 (구조화된 PDF에서 가장 신뢰도 높음)
    // 전략 2: 좌표 클러스터링 (복잡한 PDF 폴백)
    func extract(from document: PDFDocument) -> ExtractedTable? {
        // 전체 페이지 텍스트 수집
        var fullText = ""
        for i in 0..<document.pageCount {
            if let page = document.page(at: i) {
                fullText += (page.string ?? "") + "\n"
            }
        }
        guard !fullText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }

        // 전략 1: 라인 기반 (정규 표 PDF)
        if let table = parseByLines(fullText) { return table }

        // 전략 2: 좌표 기반 (비정형 PDF)
        return parseByCoordinates(from: document)
    }

    // MARK: - 전략 1: 라인 기반

    private func parseByLines(_ text: String) -> ExtractedTable? {
        let lines = text.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        // 헤더 후보: 알려진 정산 컬럼이 2개 이상 포함된 행
        let knownCols = ["연번","숙소명","업종","지출금액","정산상태",
                         "번호","업체명","금액","단가","수량","내역","항목"]

        var headerIdx: Int? = nil
        var headers: [String] = []

        for (i, line) in lines.enumerated() {
            let tokens = tokenize(line)
            let matchCount = tokens.filter { t in knownCols.contains(where: { t.contains($0) }) }.count
            if matchCount >= 2 {
                headerIdx = i
                headers = tokens
                break
            }
        }

        guard let start = headerIdx, headers.count >= 2 else { return nil }

        // 헤더 이후 행을 데이터로 파싱
        var rows: [TableRow] = []
        for i in (start + 1)..<lines.count {
            let tokens = tokenize(lines[i])
            // 유효 데이터 행: 토큰 수가 헤더 ±1 이내, 합계 행 제외
            if tokens.count >= max(2, headers.count - 1) &&
               !isSumRow(tokens) {
                // 셀 수가 헤더보다 많으면 뒤쪽 토큰 합치기
                let normalized = normalize(tokens, to: headers.count)
                rows.append(TableRow(cells: normalized))
            }
        }

        guard rows.count >= 1 else { return nil }
        return ExtractedTable(headers: headers, rows: rows)
    }

    // "합계"/"소계" 행 감지
    private func isSumRow(_ tokens: [String]) -> Bool {
        tokens.contains { $0.contains("합계") || $0.contains("소계") || $0.contains("합  계") }
    }

    // 공백/탭으로 토큰화 (연속 공백도 단일 구분자로)
    private func tokenize(_ line: String) -> [String] {
        line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
    }

    // 토큰이 targetCount보다 많으면 마지막 초과분을 이전 셀에 합침
    private func normalize(_ tokens: [String], to target: Int) -> [String] {
        guard tokens.count != target else { return tokens }
        if tokens.count < target {
            // 부족하면 뒤에 빈 셀 패딩
            return tokens + Array(repeating: "", count: target - tokens.count)
        }
        // 초과: 2번째 셀(이름)이 공백 포함일 경우 합치기 전략
        var result = tokens
        while result.count > target && result.count > 2 {
            result[1] = result[1] + result[2]
            result.remove(at: 2)
        }
        return Array(result.prefix(target))
    }

    // MARK: - 전략 2: 좌표 클러스터링

    private func parseByCoordinates(from document: PDFDocument) -> ExtractedTable? {
        var allChars: [(char: Character, x: CGFloat, y: CGFloat)] = []
        var pageOffset: CGFloat = 0

        for pageIndex in 0..<document.pageCount {
            guard let page = document.page(at: pageIndex) else { continue }
            let bounds = page.bounds(for: .mediaBox)
            let str = page.string ?? ""
            let n = page.numberOfCharacters
            let scalars = Array(str.unicodeScalars)

            for i in 0..<min(n, scalars.count) {
                let scalar = scalars[i]
                guard scalar.value >= 32 else { continue }
                let rect = page.characterBounds(at: i)
                let y = pageOffset + (bounds.maxY - rect.midY)
                allChars.append((char: Character(scalar), x: rect.midX, y: y))
            }
            pageOffset += bounds.height + 20
        }

        guard !allChars.isEmpty else { return nil }

        // Y 클러스터링 (같은 행 = 5px 이내)
        let yTol: CGFloat = 5
        var lineMap: [CGFloat: [(Character, CGFloat)]] = [:]
        for item in allChars {
            let key = existingKey(for: item.y, in: Array(lineMap.keys), tol: yTol)
            lineMap[key, default: []].append((item.char, item.x))
        }

        let sortedLines = lineMap.sorted { $0.key < $1.key }
            .map { ($0.key, $0.value.sorted { $0.1 < $1.1 }.map { $0.0 }) }

        let textLines = sortedLines
            .map { String($0.1).trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        return parseByLines(textLines.joined(separator: "\n"))
    }

    private func existingKey(for y: CGFloat, in keys: [CGFloat], tol: CGFloat) -> CGFloat {
        keys.first { abs($0 - y) <= tol } ?? y
    }
}
