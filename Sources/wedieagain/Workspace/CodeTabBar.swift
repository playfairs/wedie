import SwiftUI
import wedieModeUI

struct CodeTabBar: View {
    @ObservedObject var workspace: CodeWorkspaceModel
    @AppStorage(CodeEditorConfiguration.themeKey)
    private var themeName = SharedEditorSettings.defaultTheme

    private var palette: CodeEditorPalette {
        (CodeEditorTheme(rawValue: themeName) ?? .rosePine).palette
    }

    var body: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(workspace.tabs) { tab in
                        tabView(tab)
                    }
                }
            }
            .scrollIndicators(.hidden)

            Button {
                workspace.newTab()
            } label: {
                Image(systemName: "plus")
                    .frame(width: 34, height: 34)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color(nsColor: palette.muted))
            .help("New Tab")
        }
        .background(Color(nsColor: palette.sidebar))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(nsColor: palette.separator))
                .frame(height: 1)
        }
    }

    private func tabView(_ tab: CodeTab) -> some View {
        let isSelected = tab.id == workspace.selectedTabID

        return HStack(spacing: 0) {
            Button {
                workspace.selectTab(tab.id)
            } label: {
                HStack(spacing: 7) {
                    if tab.isModified {
                        Circle()
                            .fill(Color(nsColor: palette.accent))
                            .frame(width: 6, height: 6)
                    } else {
                        Image(systemName: "doc.text")
                            .font(.system(size: 11))
                    }
                    Text(tab.title)
                        .lineLimit(1)
                        .fixedSize()
                }
                .padding(.leading, 12)
                .padding(.trailing, 5)
                .frame(height: 34)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                workspace.closeTab(tab.id)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .medium))
                    .frame(width: 24, height: 34)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Close Tab")
        }
        .font(.system(size: 11))
        .foregroundStyle(Color(nsColor: isSelected ? palette.foreground : palette.muted))
        .background(Color(nsColor: isSelected ? palette.background : palette.sidebar))
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color(nsColor: palette.separator))
                .frame(width: 1)
        }
        .accessibilityElement(children: .contain)
    }
}
