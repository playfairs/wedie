import AppKit
import SwiftUI

struct CodeEditorTextView: NSViewRepresentable {
    let documentID: UUID
    @Binding var source: String
    @Binding var cursorPosition: CodeCursorPosition
    @Binding var selectedRange: NSRange
    @Binding var scrollFraction: CGFloat
    @Binding var viewportFraction: CGFloat
    @Binding var requestedScrollFraction: CGFloat?
    let language: CodeLanguage
    let fontSize: CGFloat
    let tabWidth: Int
    let theme: CodeEditorTheme
    let useSpacesForTabs: Bool
    let autoIndent: Bool

    private var palette: CodeEditorPalette {
        theme.palette
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        context.coordinator.beginDocumentChange(to: documentID)
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true

        let textView = CodeNSTextView()
        textView.delegate = context.coordinator
        textView.useSpacesForTabs = useSpacesForTabs
        textView.autoIndent = autoIndent
        textView.isRichText = false
        textView.allowsUndo = true
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.textContainerInset = NSSize(width: 12, height: 10)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.lineFragmentPadding = 0
        textView.layoutManager?.allowsNonContiguousLayout = false
        textView.string = source
        let selection = context.coordinator.boundedSelection(selectedRange, in: source)
        textView.setSelectedRange(selection)
        scrollView.documentView = textView
        context.coordinator.configure(textView)
        context.coordinator.updatePosition(for: textView)
        context.coordinator.observeScrollView(scrollView)
        context.coordinator.restoreDocumentScrollPosition(in: scrollView)
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.observeScrollView(scrollView)
        let documentChanged = context.coordinator.currentDocumentID != documentID
        if documentChanged {
            context.coordinator.beginDocumentChange(to: documentID)
        }
        guard let textView = scrollView.documentView as? CodeNSTextView else {
            return
        }

        let sourceChanged = textView.string != source
        if sourceChanged {
            textView.string = source
            context.coordinator.applySyntaxHighlighting(to: textView)
        }

        let selection = context.coordinator.boundedSelection(selectedRange, in: source)
        if textView.selectedRange() != selection {
            textView.setSelectedRange(selection)
            if !documentChanged {
                textView.scrollRangeToVisible(selection)
            }
        }
        context.coordinator.updatePosition(for: textView)
        context.coordinator.configure(textView)
        context.coordinator.updateScrollMetrics(for: scrollView)
        if documentChanged {
            context.coordinator.restoreDocumentScrollPosition(in: scrollView)
        } else {
            context.coordinator.scrollToRequestedPosition(in: scrollView)
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: CodeEditorTextView
        var currentDocumentID: UUID
        private weak var observedScrollView: NSScrollView?
        private var scrollObserver: NSObjectProtocol?
        private var isRestoringDocument = false

        init(_ parent: CodeEditorTextView) {
            self.parent = parent
            currentDocumentID = parent.documentID
        }

        deinit {
            if let scrollObserver {
                NotificationCenter.default.removeObserver(scrollObserver)
            }
        }

        func observeScrollView(_ scrollView: NSScrollView) {
            guard observedScrollView !== scrollView else {
                return
            }
            if let scrollObserver {
                NotificationCenter.default.removeObserver(scrollObserver)
            }
            observedScrollView = scrollView
            scrollView.contentView.postsBoundsChangedNotifications = true
            scrollObserver = NotificationCenter.default.addObserver(
                forName: NSView.boundsDidChangeNotification,
                object: scrollView.contentView,
                queue: .main
            ) { [weak self, weak scrollView] _ in
                guard let self, let scrollView else {
                    return
                }
                self.updateScrollMetrics(for: scrollView)
            }
            updateScrollMetrics(for: scrollView)
        }

        func updateScrollMetrics(for scrollView: NSScrollView) {
            guard !isRestoringDocument else {
                return
            }
            scrollView.layoutSubtreeIfNeeded()
            let visibleHeight = scrollView.contentView.bounds.height
            let documentHeight = max(scrollView.documentView?.bounds.height ?? 0, visibleHeight)
            let scrollableHeight = max(0, documentHeight - visibleHeight)
            let fraction = scrollableHeight == 0
                ? 0
                : scrollView.contentView.bounds.origin.y / scrollableHeight
            let normalizedScrollFraction = min(max(fraction, 0), 1)
            let normalizedViewportFraction = documentHeight == 0
                ? 1
                : min(max(visibleHeight / documentHeight, 0), 1)
            let documentID = currentDocumentID
            scrollView.verticalRulerView?.needsDisplay = true

            DispatchQueue.main.async { [weak self] in
                guard let self,
                      self.currentDocumentID == documentID,
                      !self.isRestoringDocument else {
                    return
                }
                if abs(self.parent.scrollFraction - normalizedScrollFraction) > 0.001 {
                    self.parent.scrollFraction = normalizedScrollFraction
                }
                if abs(self.parent.viewportFraction - normalizedViewportFraction) > 0.001 {
                    self.parent.viewportFraction = normalizedViewportFraction
                }
            }
        }

        func beginDocumentChange(to documentID: UUID) {
            currentDocumentID = documentID
            isRestoringDocument = true
            parent.requestedScrollFraction = nil
        }

        func restoreDocumentScrollPosition(in scrollView: NSScrollView) {
            let documentID = currentDocumentID
            let fraction = min(max(parent.scrollFraction, 0), 1)
            DispatchQueue.main.async { [weak self, weak scrollView] in
                guard let self,
                      let scrollView,
                      self.currentDocumentID == documentID else {
                    return
                }

                if let textView = scrollView.documentView as? NSTextView,
                   let textContainer = textView.textContainer {
                    textView.layoutManager?.ensureLayout(for: textContainer)
                }
                scrollView.layoutSubtreeIfNeeded()
                let visibleHeight = scrollView.contentView.bounds.height
                let documentHeight = max(scrollView.documentView?.bounds.height ?? 0, visibleHeight)
                let scrollableHeight = max(0, documentHeight - visibleHeight)
                scrollView.contentView.scroll(
                    to: NSPoint(x: 0, y: scrollableHeight * fraction)
                )
                scrollView.reflectScrolledClipView(scrollView.contentView)
                self.isRestoringDocument = false
                self.updateScrollMetrics(for: scrollView)
            }
        }

        func scrollToRequestedPosition(in scrollView: NSScrollView) {
            guard let requestedScrollFraction = parent.requestedScrollFraction else {
                return
            }

            let visibleHeight = scrollView.contentView.bounds.height
            let documentHeight = max(scrollView.documentView?.bounds.height ?? 0, visibleHeight)
            let scrollableHeight = max(0, documentHeight - visibleHeight)
            let fraction = min(max(requestedScrollFraction, 0), 1)
            scrollView.contentView.scroll(
                to: NSPoint(x: 0, y: scrollableHeight * fraction)
            )
            scrollView.reflectScrolledClipView(scrollView.contentView)
            updateScrollMetrics(for: scrollView)

            DispatchQueue.main.async { [weak self] in
                guard let self,
                      self.parent.requestedScrollFraction == requestedScrollFraction else {
                    return
                }
                self.parent.requestedScrollFraction = nil
            }
        }

        func configure(_ textView: CodeNSTextView) {
            textView.codeTabWidth = parent.tabWidth
            textView.useSpacesForTabs = parent.useSpacesForTabs
            textView.autoIndent = parent.autoIndent
            let font = NSFont.monospacedSystemFont(ofSize: parent.fontSize, weight: .regular)
            let fontChanged = textView.font?.isEqual(font) != true
            let themeChanged = configuredTheme != parent.theme
            if fontChanged {
                textView.font = font
            }

            if textView.textColor?.isEqual(parent.palette.foreground) != true {
                textView.textColor = parent.palette.foreground
            }
            if !textView.insertionPointColor.isEqual(parent.palette.accent) {
                textView.insertionPointColor = parent.palette.accent
            }
            if !textView.backgroundColor.isEqual(parent.palette.background) {
                textView.backgroundColor = parent.palette.background
            }
            textView.drawsBackground = true
            if fontChanged || themeChanged {
                textView.typingAttributes = [
                    .font: font,
                    .foregroundColor: parent.palette.foreground
                ]
            }
            if fontChanged || configuredLanguage != parent.language || themeChanged {
                applySyntaxHighlighting(to: textView)
                configuredLanguage = parent.language
                configuredTheme = parent.theme
            }
        }

        func textDidChange(_ notification: Notification) {
            guard !isRestoringDocument else {
                return
            }
            guard let textView = notification.object as? NSTextView else {
                return
            }

            parent.source = textView.string
            applySyntaxHighlighting(to: textView)
            updatePosition(for: textView)
            if let scrollView = textView.enclosingScrollView {
                DispatchQueue.main.async { [weak self, weak scrollView] in
                    guard let self, let scrollView else {
                        return
                    }
                    self.updateScrollMetrics(for: scrollView)
                }
            }
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard !isRestoringDocument else {
                return
            }
            guard let textView = notification.object as? NSTextView else {
                return
            }
            updatePosition(for: textView)
        }

        func updatePosition(for textView: NSTextView) {
            let selectedRange = textView.selectedRange()
            if parent.selectedRange != selectedRange {
                parent.selectedRange = selectedRange
            }
            parent.cursorPosition = CodeCursorPosition(
                utf16Location: selectedRange.location,
                in: textView.string
            )
        }

        func boundedSelection(_ selection: NSRange, in source: String) -> NSRange {
            let length = (source as NSString).length
            let location = selection.location == NSNotFound
                ? 0
                : min(max(selection.location, 0), length)
            let selectedLength = min(max(selection.length, 0), length - location)
            return NSRange(location: location, length: selectedLength)
        }

        func applySyntaxHighlighting(to textView: NSTextView) {
            guard let storage = textView.textStorage else {
                return
            }

            let source = textView.string
            let range = NSRange(source.startIndex..., in: source)
            let font = NSFont.monospacedSystemFont(ofSize: parent.fontSize, weight: .regular)
            storage.beginEditing()
            storage.setAttributes(
                [
                    .font: font,
                    .foregroundColor: parent.palette.foreground
                ],
                range: range
            )

            for token in CodeSyntaxHighlighter.tokens(in: source, language: parent.language) {
                storage.addAttribute(
                    .foregroundColor,
                    value: color(for: token.kind),
                    range: token.range
                )
            }
            storage.endEditing()
        }

        private func color(for kind: CodeSyntaxToken.Kind) -> NSColor {
            switch kind {
            case .keyword, .function:
                parent.palette.keyword
            case .declaration, .property, .typeName:
                parent.palette.typeName
            case .string:
                parent.palette.string
            case .comment:
                parent.palette.comment
            case .number:
                parent.palette.number
            }
        }

        private var configuredLanguage: CodeLanguage?
        private var configuredTheme: CodeEditorTheme?
    }
}

final class CodeNSTextView: NSTextView {
    var codeTabWidth = CodeEditorConfiguration.defaultTabWidth
    var useSpacesForTabs = true
    var autoIndent = true

    override func insertTab(_ sender: Any?) {
        let insertion = useSpacesForTabs ? String(repeating: " ", count: codeTabWidth) : "\t"
        insertText(insertion, replacementRange: selectedRange())
    }

    override func insertNewline(_ sender: Any?) {
        guard autoIndent else {
            super.insertNewline(sender)
            return
        }

        let selection = selectedRange()
        let text = string as NSString
        let lineRange = text.lineRange(for: NSRange(location: selection.location, length: 0))
        let prefixRange = NSRange(location: lineRange.location, length: selection.location - lineRange.location)
        let prefix = text.substring(with: prefixRange)
        let indentation = String(prefix.prefix { $0 == " " || $0 == "\t" })
        insertText("\n\(indentation)", replacementRange: selection)
    }
}
