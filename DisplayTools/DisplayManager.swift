import Foundation
import CoreGraphics
import Combine
import AppKit

struct Display: Identifiable, Equatable {
    let id: CGDirectDisplayID
    let name: String
    var bounds: CGRect
    var isMain: Bool
}

class DisplayManager: NSObject, ObservableObject {
    @Published var statusMessage: String = "就绪"
    @Published var currentMode: String = "未知"
    @Published var displays: [Display] = []
    
    private var nameCache: [CGDirectDisplayID: String] = [:]
    
    override init() {
        super.init()
        refreshDisplays()
        
        // Listen for screen configuration changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenConfigurationChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }
    
    @objc func screenConfigurationChanged() {
        DispatchQueue.main.async { [weak self] in
            self?.refreshDisplays()
        }
    }
    
    func refreshDisplays() {
        checkCurrentMode()
        updateDisplayList()
    }
    
    func updateDisplayList() {
        var displayCount: UInt32 = 0
        var onlineDisplays = [CGDirectDisplayID](repeating: 0, count: 10)
        CGGetOnlineDisplayList(10, &onlineDisplays, &displayCount)
        
        var newDisplays: [Display] = []
        let screens = NSScreen.screens
        
        for i in 0..<Int(displayCount) {
            let id = onlineDisplays[i]
            var name = "显示器 \(id)"
            
            // Try to find name in NSScreen
            if let screen = screens.first(where: {
                ($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID) == id
            }) {
                name = screen.localizedName
                // Update cache
                nameCache[id] = name
            } else if let cachedName = nameCache[id] {
                // Use cache if available (e.g. in mirror mode)
                name = cachedName
            }
            
            let bounds = CGDisplayBounds(id)
            let isMain = (id == CGMainDisplayID())
            newDisplays.append(Display(id: id, name: name, bounds: bounds, isMain: isMain))
        }
        
        self.displays = newDisplays
    }
    
    func checkCurrentMode() {
        var displayCount: UInt32 = 0
        var activeDisplays = [CGDirectDisplayID](repeating: 0, count: 10)
        CGGetActiveDisplayList(10, &activeDisplays, &displayCount)
        
        if displayCount >= 2 {
            // Multiple active displays, check for software mirroring
            let mainDisplay = CGMainDisplayID()
            var isMirroring = false
            
            for i in 0..<Int(displayCount) {
                if activeDisplays[i] != mainDisplay {
                    if CGDisplayMirrorsDisplay(activeDisplays[i]) != kCGNullDirectDisplay {
                        isMirroring = true
                        break
                    }
                }
            }
            
            if CGDisplayMirrorsDisplay(mainDisplay) != kCGNullDirectDisplay {
                isMirroring = true
            }
            
            currentMode = isMirroring ? "镜像模式" : "扩展模式"
        } else {
            // Only 1 active display. Check online displays
            var onlineCount: UInt32 = 0
            var onlineDisplays = [CGDirectDisplayID](repeating: 0, count: 10)
            CGGetOnlineDisplayList(10, &onlineDisplays, &onlineCount)
            
            if onlineCount >= 2 {
                currentMode = "镜像模式"
            } else {
                currentMode = "单显示器"
            }
        }
    }
    
    func toggleDisplayMode() {
        // Default toggle: If extended, mirror main to others. If mirror, stop mirroring.
        if currentMode == "扩展模式" {
            // Mirror Main to others
            let mainDisplay = CGMainDisplayID()
            startMirroring(sourceId: mainDisplay)
        } else if currentMode == "镜像模式" {
            stopMirroring()
        } else {
            refreshDisplays()
        }
    }
    
    func startMirroring(sourceId: CGDirectDisplayID) {
        var displayCount: UInt32 = 0
        var onlineDisplays = [CGDirectDisplayID](repeating: 0, count: 10)
        CGGetOnlineDisplayList(10, &onlineDisplays, &displayCount)
        
        guard displayCount >= 2 else {
            statusMessage = "需要至少两个显示器。"
            return
        }
        
        var config: CGDisplayConfigRef?
        let beginResult = CGBeginDisplayConfiguration(&config)
        
        guard beginResult == .success else {
            statusMessage = "无法开始配置。"
            return
        }
        
        // For all other displays, set them to mirror the source
        for i in 0..<Int(displayCount) {
            let id = onlineDisplays[i]
            if id != sourceId {
                CGConfigureDisplayMirrorOfDisplay(config, id, sourceId)
            }
        }
        
        let completeResult = CGCompleteDisplayConfiguration(config, .permanently)
        
        if completeResult == .success {
            statusMessage = "已开启镜像"
            // Delay refresh
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.refreshDisplays()
            }
        } else {
            statusMessage = "配置失败"
        }
    }
    
    func stopMirroring() {
        var displayCount: UInt32 = 0
        var onlineDisplays = [CGDirectDisplayID](repeating: 0, count: 10)
        CGGetOnlineDisplayList(10, &onlineDisplays, &displayCount)
        
        var config: CGDisplayConfigRef?
        let beginResult = CGBeginDisplayConfiguration(&config)
        
        guard beginResult == .success else { return }
        
        // Stop mirroring for all displays
        for i in 0..<Int(displayCount) {
            let id = onlineDisplays[i]
            CGConfigureDisplayMirrorOfDisplay(config, id, kCGNullDirectDisplay)
        }
        
        let completeResult = CGCompleteDisplayConfiguration(config, .permanently)
        
        if completeResult == .success {
            statusMessage = "已停止镜像"
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.refreshDisplays()
            }
        } else {
            statusMessage = "配置失败"
        }
    }
    func applyLayout(displays: [Display]) {
        var config: CGDisplayConfigRef?
        let beginResult = CGBeginDisplayConfiguration(&config)
        
        guard beginResult == .success else {
            statusMessage = "无法开始配置布局。"
            return
        }
        
        for display in displays {
            let origin = display.bounds.origin
            // Origin must be integers
            let x = Int32(origin.x)
            let y = Int32(origin.y)
            
            CGConfigureDisplayOrigin(config, display.id, x, y)
        }
        
        let completeResult = CGCompleteDisplayConfiguration(config, .permanently)
        
        if completeResult == .success {
            statusMessage = "布局已应用"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.refreshDisplays()
            }
        } else {
            statusMessage = "布局应用失败"
        }
    }
}
