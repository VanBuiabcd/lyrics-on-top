import AppKit
import SwiftUI

class FloatingWindowManager {
    private weak var window: NSWindow?

    init(window: NSWindow) {
        self.window = window
        setupWindow()
    }

    private func setupWindow() {
        guard let window = window else { return }

        // Make window floating and always on top
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        // Remove title bar
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.styleMask.insert(.fullSizeContentView)

        // Make window semi-transparent and resizable
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true

        // Set initial size and position
        let screenFrame = NSScreen.main?.visibleFrame ?? .zero
        let windowWidth: CGFloat = 350
        let windowHeight: CGFloat = 500
        let xPos = screenFrame.maxX - windowWidth - 20
        let yPos = screenFrame.midY - windowHeight / 2

        window.setFrame(NSRect(x: xPos, y: yPos, width: windowWidth, height: windowHeight), display: true)

        // Allow window to be moved by clicking anywhere
        window.isMovableByWindowBackground = true
    }

    func toggleAlwaysOnTop() {
        guard let window = window else { return }

        if window.level == .floating {
            window.level = .normal
        } else {
            window.level = .floating
        }
    }
}
