import Foundation
import UniformTypeIdentifiers

enum TemplateCategory: String, CaseIterable, Identifiable {
    case documentConvert = "문서 변환"
    case report = "보고서"
    case refine = "정제·변환"
    var id: String { rawValue }
}

struct TemplateParameter: Identifiable {
    let id: String
    let label: String
    let kind: Kind
    let defaultValue: String

    enum Kind {
        case text
        case dropdown([String])
    }
}

struct Template: Identifiable {
    let id: String
    let name: String
    let category: TemplateCategory
    let subtitle: String
    let inputExtensions: [String]
    let parameters: [TemplateParameter]
    let isImplemented: Bool
}

extension Template {
    static let catalog: [Template] = [
        Template(
            id: "settlement_pdf_to_excel",
            name: "정산 PDF → Excel",
            category: .documentConvert,
            subtitle: "행사·사업 정산 PDF의 항목을 Excel 시트로 자동 변환합니다",
            inputExtensions: ["pdf"],
            parameters: [
                TemplateParameter(id: "sheet_name", label: "시트 이름",
                                  kind: .text, defaultValue: "6월 행사 정산"),
                TemplateParameter(id: "amount_column", label: "금액 합계 열",
                                  kind: .text, defaultValue: "지출금액")
            ],
            isImplemented: true
        ),
        Template(
            id: "official_hwp_to_table",
            name: "공문 HWP → 표",
            category: .documentConvert,
            subtitle: "공문·업무계획 HWP의 표를 Excel로 추출합니다",
            inputExtensions: ["hwp"],
            parameters: [
                TemplateParameter(id: "header", label: "표 머리글", kind: .text, defaultValue: ""),
                TemplateParameter(id: "sheet_name", label: "시트명", kind: .text, defaultValue: "Sheet1")
            ],
            isImplemented: false
        ),
        Template(
            id: "scan_to_text",
            name: "스캔본 → 텍스트",
            category: .documentConvert,
            subtitle: "이미지/스캔 PDF를 텍스트로 변환합니다 (OCR)",
            inputExtensions: ["pdf", "png", "jpg", "jpeg"],
            parameters: [
                TemplateParameter(id: "language", label: "언어",
                                  kind: .dropdown(["한국어", "English", "日本語"]),
                                  defaultValue: "한국어")
            ],
            isImplemented: false
        ),
        Template(
            id: "monthly_report",
            name: "월별 실적 정리",
            category: .report,
            subtitle: "월별 실적/일정 데이터를 표로 정리합니다",
            inputExtensions: ["hwp", "xlsx", "csv"],
            parameters: [
                TemplateParameter(id: "month", label: "기준 월", kind: .text, defaultValue: ""),
                TemplateParameter(id: "key", label: "집계 키", kind: .text, defaultValue: "")
            ],
            isImplemented: false
        ),
        Template(
            id: "stats_to_chart",
            name: "통계 → 차트",
            category: .report,
            subtitle: "CSV/Excel 데이터로 차트를 생성합니다",
            inputExtensions: ["csv", "xlsx"],
            parameters: [
                TemplateParameter(id: "chart_type", label: "차트 종류",
                                  kind: .dropdown(["막대", "꺾은선", "원형"]),
                                  defaultValue: "막대")
            ],
            isImplemented: false
        ),
        Template(
            id: "csv_dedup",
            name: "CSV 중복 제거",
            category: .refine,
            subtitle: "CSV 파일의 중복 행을 제거합니다",
            inputExtensions: ["csv"],
            parameters: [
                TemplateParameter(id: "key_column", label: "키 컬럼", kind: .text, defaultValue: "")
            ],
            isImplemented: false
        ),
        Template(
            id: "data_normalize",
            name: "데이터 정규화",
            category: .refine,
            subtitle: "CSV/Excel 데이터를 일관된 형식으로 정규화합니다",
            inputExtensions: ["csv", "xlsx"],
            parameters: [
                TemplateParameter(id: "rules", label: "정규화 규칙", kind: .text, defaultValue: "")
            ],
            isImplemented: false
        ),
    ]

    static func byCategory() -> [(TemplateCategory, [Template])] {
        TemplateCategory.allCases.compactMap { cat in
            let items = catalog.filter { $0.category == cat }
            return items.isEmpty ? nil : (cat, items)
        }
    }
}
