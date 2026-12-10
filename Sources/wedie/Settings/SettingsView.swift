import SwiftUI

struct SettingsView: View {
    @AppStorage("hideTitlebarAndTrafficLights")
    private var hideTitlebarAndTrafficLights = false
    @AppStorage("editorTheme")
    private var themeName = EditorTheme.rosePine.rawValue
    @AppStorage("editorFontSize")
    private var editorFontSize = 14.0
    @AppStorage(DocumentDefaults.encodingKey)
    private var defaultEncoding = DocumentEncoding.utf8.rawValue
    @AppStorage(DocumentDefaults.lineEndingKey)
    private var defaultLineEnding = LineEnding.lf.rawValue

    private var theme: EditorTheme {
        EditorTheme(rawValue: themeName) ?? .rosePine
    }

    private var palette: EditorPalette {
        theme.palette
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Writing space")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(palette.text)
                Text("Personalize your writing space.")
                    .font(.callout)
                    .foregroundStyle(palette.muted)
            }

            VStack(alignment: .leading, spacing: 14) {
                sectionTitle("Appearance")

                Picker("Theme", selection: $themeName) {
                    ForEach(EditorTheme.allCases) { option in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(option.palette.accent)
                                .frame(width: 8, height: 8)
                            Text(option.title)
                        }
                        .tag(option.rawValue)
                    }
                }

                VStack(spacing: 6) {
                    HStack {
                        Text("Editor text size")
                        Spacer()
                        Text("\(Int(editorFontSize)) pt")
                            .monospacedDigit()
                            .foregroundStyle(palette.muted)
                    }
                    Slider(value: $editorFontSize, in: 12...28, step: 1)
                        .accessibilityLabel("Editor text size")
                }
            }
            .padding(16)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 9))

            VStack(alignment: .leading, spacing: 14) {
                sectionTitle("New documents")

                Picker("Encoding", selection: $defaultEncoding) {
                    ForEach(DocumentEncoding.allCases) { option in
                        Text(option.name).tag(option.rawValue)
                    }
                }

                Picker("Line endings", selection: $defaultLineEnding) {
                    ForEach(LineEnding.allCases) { option in
                        Text(option.name).tag(option.rawValue)
                    }
                }
            }
            .padding(16)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 9))

            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("Window")
                Toggle(
                    "Hide title bar and traffic lights",
                    isOn: $hideTitlebarAndTrafficLights
                )
                .toggleStyle(.switch)
            }
            .padding(16)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 9))
        }
        .padding(24)
        .frame(width: 440, alignment: .leading)
        .background(palette.base.ignoresSafeArea())
        .tint(palette.accent)
        .foregroundStyle(palette.text)
        .preferredColorScheme(theme.colorScheme)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundStyle(palette.muted)
    }
}
