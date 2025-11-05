import SwiftUI
import AppKit

@main
struct LyricsOnTopApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var spotifyService = SpotifyService()
    @StateObject private var lyricsService = LyricsService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(spotifyService)
                .environmentObject(lyricsService)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var floatingWindowManager: FloatingWindowManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApp.setActivationPolicy(.accessory)

        // Setup floating window
        if let window = NSApplication.shared.windows.first {
            floatingWindowManager = FloatingWindowManager(window: window)
        }

        // Setup menu bar
        setupMenuBar()
    }

    func setupMenuBar() {
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "music.note", accessibilityDescription: "Lyrics")
        }

        let menu = NSMenu()

        menu.addItem(NSMenuItem(title: "Show Lyrics", action: #selector(showWindow), keyEquivalent: "l"))
        menu.addItem(NSMenuItem(title: "Hide Lyrics", action: #selector(hideWindow), keyEquivalent: "h"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    @objc func showWindow() {
        NSApplication.shared.windows.first?.makeKeyAndOrderFront(nil)
        NSApplication.shared.windows.first?.orderFrontRegardless()
    }

    @objc func hideWindow() {
        NSApplication.shared.windows.first?.orderOut(nil)
    }
}
