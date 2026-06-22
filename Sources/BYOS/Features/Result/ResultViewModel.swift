import SwiftUI
import Observation

enum ResultState {
    case idle
    case converting(progress: Double, message: String)
    case done(ConversionResult)
    case failed(String)
}

@Observable
final class ResultViewModel {
    var state: ResultState = .idle
    var savedURL: URL? = nil

    func run(inputURL: URL, templateID: String, params: [String: String]) {
        guard let converter = ConverterRegistry.converter(for: templateID) else {
            state = .failed("이 템플릿은 아직 구현되지 않았습니다.")
            return
        }
        state = .converting(progress: 0, message: "변환 준비 중...")

        Task {
            do {
                let result = try await converter.convert(
                    inputURL: inputURL,
                    params: params
                ) { [weak self] progress, msg in
                    Task { @MainActor [weak self] in
                        self?.state = .converting(progress: progress, message: msg)
                    }
                }
                await MainActor.run { state = .done(result) }
            } catch {
                await MainActor.run { state = .failed(error.localizedDescription) }
            }
        }
    }

    func downloadFile(result: ConversionResult) {
        if let dest = FileIOHelper.savePanel(suggestedName: result.outputFileName) {
            do {
                try FileIOHelper.copyAndReveal(source: result.outputURL, to: dest)
                savedURL = dest
            } catch {
                // silently ignore in demo context
            }
        }
    }
}
