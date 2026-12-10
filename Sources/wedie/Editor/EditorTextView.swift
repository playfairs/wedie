import AppKit
import SwiftUI

struct EditorTextView: NSViewRepresentable {
    @Binding var text: String
    @Binding var cursorPosition: EditorCursorPosition
    let fontSize: CGFloat
    let palette: EditorPalette

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true

        let textView = NSTextView()
        textView.delegate = context.coordinator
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
        textView.textContainerInset = NSSize(width: 4, height: 4)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.lineFragmentPadding = 0
        textView.layoutManager?.allowsNonContiguousLayout = false
        textView.string = text
        configure(textView)
        scrollView.documentView = textView
        context.coordinator.observeScrolling(textView, in: scrollView)

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? NSTextView else {
            return
        }

        if textView.string != text {
            let selection = textView.selectedRange()
            let textLength = (text as NSString).length
            let location = min(selection.location, textLength)
            let length = min(selection.length, textLength - location)
            textView.string = text
            textView.setSelectedRange(NSRange(location: location, length: length))
        }

        configure(textView)
    }

    private func configure(_ textView: NSTextView) {
        let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        if textView.font?.isEqual(font) != true {
            textView.font = font
        }

        let textColor = NSColor(palette.text)
        if textView.textColor?.isEqual(textColor) != true {
            textView.textColor = textColor
        }

        let insertionPointColor = NSColor(palette.accent)
        if !textView.insertionPointColor.isEqual(insertionPointColor) {
            textView.insertionPointColor = insertionPointColor
        }

        let backgroundColor = NSColor(palette.base)
        if !textView.backgroundColor.isEqual(backgroundColor) {
            textView.backgroundColor = backgroundColor
        }
        if !textView.drawsBackground {
            textView.drawsBackground = true
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: EditorTextView
        private var scrollObserver: NSObjectProtocol?

        init(_ parent: EditorTextView) {
            self.parent = parent
        }

        deinit {
            if let scrollObserver {
                NotificationCenter.default.removeObserver(scrollObserver)
            }
        }

        func observeScrolling(_ textView: NSTextView, in scrollView: NSScrollView) {
            scrollView.contentView.postsBoundsChangedNotifications = true
            scrollObserver = NotificationCenter.default.addObserver(
                forName: NSView.boundsDidChangeNotification,
                object: scrollView.contentView,
                queue: .main
            ) { [weak textView] _ in
                guard let textView else {
                    return
                }

                textView.setNeedsDisplay(textView.visibleRect)
            }
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else {
                return
            }

            parent.text = textView.string
            updateCursorPosition(for: textView)
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else {
                return
            }

            updateCursorPosition(for: textView)
        }

        func updateCursorPosition(for textView: NSTextView) {
            parent.cursorPosition = EditorCursorPosition(
                utf16Location: textView.selectedRange().location,
                in: textView.string
            )
        }

    }
}
