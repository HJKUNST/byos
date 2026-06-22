import SwiftUI

struct ParameterFormView: View {
    let parameters: [TemplateParameter]
    @Binding var values: [String: String]

    var body: some View {
        let chunked = stride(from: 0, to: parameters.count, by: 2).map {
            Array(parameters[$0..<min($0 + 2, parameters.count)])
        }

        VStack(spacing: BYOSTheme.Space.sm) {
            ForEach(Array(chunked.enumerated()), id: \.offset) { _, pair in
                HStack(spacing: BYOSTheme.Space.md) {
                    ForEach(pair) { param in
                        ParameterField(param: param, value: binding(for: param))
                    }
                    if pair.count == 1 { Spacer() }
                }
            }
        }
    }

    private func binding(for param: TemplateParameter) -> Binding<String> {
        Binding(
            get: { values[param.id] ?? param.defaultValue },
            set: { values[param.id] = $0 }
        )
    }
}

private struct ParameterField: View {
    let param: TemplateParameter
    @Binding var value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(param.label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(BYOSTheme.Color.textSecondary)

            switch param.kind {
            case .text:
                TextField("", text: $value)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(BYOSTheme.Color.surface)
                    .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small))
                    .overlay(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small)
                        .stroke(BYOSTheme.Color.border, lineWidth: 1))

            case .dropdown(let options):
                Picker("", selection: $value) {
                    ForEach(options, id: \.self) { opt in
                        Text(opt).tag(opt)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(BYOSTheme.Color.surface)
                .clipShape(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small))
                .overlay(RoundedRectangle(cornerRadius: BYOSTheme.Radius.small)
                    .stroke(BYOSTheme.Color.border, lineWidth: 1))
            }
        }
        .frame(maxWidth: .infinity)
    }
}
