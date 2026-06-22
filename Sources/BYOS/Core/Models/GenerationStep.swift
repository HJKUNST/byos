import Foundation

struct GenerationStep: Identifiable {
    let id = UUID()
    let delay: Double        // seconds from start
    let message: String
    let highlights: [String] // substrings rendered in blue
    let status: Status

    enum Status {
        case done       // ✓
        case running    // →
        case building   // spinner
    }
}

extension GenerationStep {
    static func stepsFor(templateName: String, params: [String: String]) -> [GenerationStep] {
        let sheetName = params["sheet_name"] ?? "변환 결과"
        let amountCol = params["amount_column"] ?? "지출금액"
        return [
            GenerationStep(delay: 0.4, message: "템플릿 분석 완료 — \(templateName)",
                           highlights: [templateName], status: .done),
            GenerationStep(delay: 0.9, message: "파라미터 파싱 — 시트명: \"\(sheetName)\", 열: \"\(amountCol)\"",
                           highlights: ["\"\(sheetName)\"", "\"\(amountCol)\""], status: .done),
            GenerationStep(delay: 1.4, message: "Claude API 호출 중... (1회 · 이 단계만)",
                           highlights: ["Claude API"], status: .running),
            GenerationStep(delay: 3.2, message: "코드 생성 완료 — Python 84줄",
                           highlights: ["Python 84줄"], status: .done),
            GenerationStep(delay: 3.6, message: "스킬 모듈 조립 — skill_pdf.py + skill_excel.py",
                           highlights: ["skill_pdf.py", "skill_excel.py"], status: .done),
            GenerationStep(delay: 4.0, message: "의존성 번들링 — PyInstaller",
                           highlights: ["PyInstaller"], status: .done),
            GenerationStep(delay: 4.4, message: ".exe 빌드 중...",
                           highlights: [], status: .building),
        ]
    }
}
