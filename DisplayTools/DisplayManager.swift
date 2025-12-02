import Foundation
import CoreGraphics
import Combine

class DisplayManager: ObservableObject {
    @Published var statusMessage: String = "就绪"
    @Published var currentMode: String = "未知"
    
    init() {
        checkCurrentMode()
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
            // Only 1 active display. Check online displays to see if we are in hardware mirror mode
            var onlineCount: UInt32 = 0
            var onlineDisplays = [CGDirectDisplayID](repeating: 0, count: 10)
            CGGetOnlineDisplayList(10, &onlineDisplays, &onlineCount)
            
            if onlineCount >= 2 {
                // We have multiple displays connected but only 1 is active.
                // This usually means they are mirrored (and consolidated).
                currentMode = "镜像模式"
            } else {
                currentMode = "单显示器"
            }
        }
    }
    
    func toggleDisplayMode() {
        var displayCount: UInt32 = 0
        var displays = [CGDirectDisplayID](repeating: 0, count: 10)
        
        // Try active displays first
        CGGetActiveDisplayList(10, &displays, &displayCount)
        
        var usingOnline = false
        if displayCount < 2 {
            // If only 1 active, check online displays
            CGGetOnlineDisplayList(10, &displays, &displayCount)
            usingOnline = true
        }
        
        guard displayCount >= 2 else {
            statusMessage = "需要至少两个显示器才能切换。"
            checkCurrentMode()
            return
        }
        
        let mainDisplay = CGMainDisplayID()
        var secondaryDisplay: CGDirectDisplayID?
        
        for i in 0..<Int(displayCount) {
            if displays[i] != mainDisplay {
                secondaryDisplay = displays[i]
                break
            }
        }
        
        guard let secondDisplay = secondaryDisplay else {
            statusMessage = "无法识别辅助显示器。"
            return
        }
        
        // Determine if we are currently mirroring
        // If we had to fall back to online displays (active < 2), we assume we are in a mirrored state
        // that consolidated the displays.
        let isMirroring = usingOnline || (CGDisplayMirrorsDisplay(secondDisplay) != kCGNullDirectDisplay)
        
        var config: CGDisplayConfigRef?
        let beginResult = CGBeginDisplayConfiguration(&config)
        
        guard beginResult == .success else {
            statusMessage = "无法开始显示配置。"
            return
        }
        
        if isMirroring {
            // Currently mirroring, switch to extended
            CGConfigureDisplayMirrorOfDisplay(config, secondDisplay, kCGNullDirectDisplay)
            statusMessage = "已切换到扩展模式"
        } else {
            // Currently extended, switch to mirror
            CGConfigureDisplayMirrorOfDisplay(config, secondDisplay, mainDisplay)
            statusMessage = "已切换到镜像模式"
        }
        
        let completeResult = CGCompleteDisplayConfiguration(config, .permanently)
        
        if completeResult != .success {
            statusMessage = "应用配置失败。"
        }
        
        // Refresh mode status
        // Add a small delay to allow system to update
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.checkCurrentMode()
        }
    }
}
