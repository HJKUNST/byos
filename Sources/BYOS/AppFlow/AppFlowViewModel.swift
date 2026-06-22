import SwiftUI
import Observation

enum AppPhase {
    case select
    case generating
    case result
}

enum SidebarDestination: Equatable {
    case naturalLanguage
    case template(String)   // template ID
}

@Observable
final class AppFlowViewModel {
    var phase: AppPhase = .select
    var destination: SidebarDestination = .template(Template.catalog.first!.id)

    // S1 state (carried forward)
    var selectedTemplate: Template? = Template.catalog.first
    var uploadedFileURL: URL? = nil
    var uploadedFileName: String = ""
    var uploadedFileSize: String = ""
    var parameters: [String: String] = [:]

    // S3 state
    var conversionResult: ConversionResult? = nil

    func selectTemplate(_ template: Template) {
        destination = .template(template.id)
        selectedTemplate = template
        // 다른 템플릿 선택 시 업로드 초기화
        uploadedFileURL = nil
        uploadedFileName = ""
        uploadedFileSize = ""
        parameters = [:]
        phase = .select
    }

    func startGeneration() {
        if let t = selectedTemplate {
            for p in t.parameters where parameters[p.id] == nil {
                parameters[p.id] = p.defaultValue
            }
        }
        phase = .generating
    }

    func finishGeneration() {
        phase = .result
    }

    func reset() {
        phase = .select
        uploadedFileURL = nil
        uploadedFileName = ""
        uploadedFileSize = ""
        parameters = [:]
        conversionResult = nil
    }
}
