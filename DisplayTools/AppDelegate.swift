import Cocoa
import SwiftUI
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from Dock
        NSApp.setActivationPolicy(.accessory)
        
        // Create the status item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "display", accessibilityDescription: "Display Tools")
            button.action = #selector(togglePopover(_:))
        }
        
        // Create the popover
        popover = NSPopover()
        popover.contentSize = NSSize(width: 400, height: 500)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: ContentView())
    }
    
    @objc func togglePopover(_ sender: AnyObject?) {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(sender)
            } else {
                // Refresh data before showing
                // Since ContentView has its own StateObject, it might need a trigger or we rely on its onAppear?
                // ContentView doesn't have onAppear. Let's rely on DisplayManager's init or add onAppear in ContentView.
                // Actually, NSHostingController keeps the view alive.
                
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                
                // Bring to front
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
}
