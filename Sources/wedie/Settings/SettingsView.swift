import SwiftUI

struct SettingsView: View {
    @AppStorage("hideTitlebarAndTrafficLights")
    private var hideTitlebarAndTrafficLights = false
    @AppStorage("editorTheme")
    private var themeName = EditorTheme.rosePine.rawValue
    @AppStorage("editorFontSize")
    private var editorFontSize = 14.0
    @AppStorage("hideStatusBar")
    private var hideStatusBar = false
    @AppStorage("compactEditorSpacing")
    private var compactEditorSpacing = false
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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Settings")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(palette.text)
                    .padding(.bottom, 8)

                section("Appearance") {
                    Picker("Theme", selection: $themeName) {
                        ForEach(EditorTheme.allCases) { option in
                            Text(option.title).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.menu)
                    .glassDropdown()

                    HStack(spacing: 12) {
                        Text("Text size")
                        Slider(value: $editorFontSize, in: 12...28, step: 1)
                            .frame(maxWidth: 170)
                        Text("\(Int(editorFontSize)) pt")
                            .monospacedDigit()
                            .foregroundStyle(palette.muted)
                            .frame(width: 36, alignment: .trailing)
                    }
                }

                section("New documents") {
                    Picker("Encoding", selection: $defaultEncoding) {
                        ForEach(DocumentEncoding.allCases) { option in
                            Text(option.name).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.menu)
                    .glassDropdown()

                    Picker("Line endings", selection: $defaultLineEnding) {
                        ForEach(LineEnding.allCases) { option in
                            Text(option.name).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.menu)
                    .glassDropdown()
                }

                section("Minimal interface") {
                    settingToggle("Hide status bar", isOn: $hideStatusBar)
                    settingToggle("Compact editor spacing", isOn: $compactEditorSpacing)
                    settingToggle(
                        "Hide title bar and traffic lights",
                        isOn: $hideTitlebarAndTrafficLights
                    )
                }
            }

            .padding(.horizontal, 24)
            .padding(.vertical, 20)
        }
        .frame(width: 440)
        .background(palette.base)
        .tint(palette.accent)
        .foregroundStyle(palette.text)
        .preferredColorScheme(theme.colorScheme)
        .scrollContentBackground(.hidden)
    }

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.callout.weight(.semibold))
                .foregroundStyle(palette.muted)

            VStack(spacing: 10, content: content)
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(palette.separator)
                .frame(height: 1)
        }
    }

    private func settingToggle(
        _ title: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack {
            Text(title)
            Spacer()
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
        }
    }

}

private extension View {
    @ViewBuilder
    func glassDropdown() -> some View {
#if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            glassEffect(.regular, in: RoundedRectangle(cornerRadius: 8))
        } else {
            background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
        }
#else
        background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
#endif
    }
}
