//
//  ContentView.swift
//  DisplayTools
//
//  Created by 杨绪秋 on 2025/12/2.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var displayManager = DisplayManager()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "display.2")
                    .imageScale(.large)
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)
                
                Text("多屏切换工具")
                    .font(.title)
                
                Text("当前模式：\(displayManager.currentMode)")
                    .font(.headline)
                    .foregroundStyle(displayManager.currentMode == "镜像模式" ? .orange : .blue)
                
                if !displayManager.displays.isEmpty {
                    VStack(alignment: .leading) {
                        Text("已连接显示器：")
                            .font(.subheadline)
                            .padding(.top, 5)
                        ForEach(displayManager.displays) { display in
                            HStack {
                                Image(systemName: "display")
                                Text(display.name)
                            }
                        }
                    }
                    .padding(.vertical)
                }
                
                Text(displayManager.statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if displayManager.currentMode == "扩展模式" {
                    VStack(spacing: 10) {
                        Text("点击下方按钮，将其他显示器镜像到该显示器：")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        // Create flexible columns based on display count (max 3 per row) for centered/filled look
                        let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: max(1, min(displayManager.displays.count, 3)))
                        
                        LazyVGrid(columns: gridColumns, spacing: 10) {
                            ForEach(displayManager.displays) { display in
                                Button(action: {
                                    displayManager.startMirroring(sourceId: display.id)
                                }) {
                                    VStack(spacing: 8) {
                                        Image(systemName: "rectangle.on.rectangle")
                                            .font(.system(size: 24))
                                        Text(display.name)
                                            .font(.headline)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                            .minimumScaleFactor(0.8)
                                        Text("作为主镜像源")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(8)
                                    .frame(maxWidth: .infinity, minHeight: 80)
                                    .background(Color(nsColor: .controlBackgroundColor))
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.accentColor.opacity(0.3), lineWidth: 1)
                                    )
                                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding()
                    .background(Color(nsColor: .alternatingContentBackgroundColors[1]))
                    .cornerRadius(12)
                    
                    DisplayLayoutView(displayManager: displayManager)
                    
                } else if displayManager.currentMode == "镜像模式" {
                    Button(action: {
                        displayManager.stopMirroring()
                    }) {
                        Text("停止镜像 (恢复扩展)")
                            .font(.headline)
                            .padding()
                            .frame(minWidth: 200)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                } else {
                    Text("当前无需特殊操作")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                // Manual Refresh Button - Always visible or at least available
                Button(action: {
                    displayManager.refreshDisplays()
                }) {
                    Label("刷新状态", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .padding(.vertical, 5)
                
                Divider()
                    .padding(.vertical)
                
                Button("退出程序") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .frame(minWidth: 400, minHeight: 500)
    }
}

// MARK: - Display Layout View
struct DisplayLayoutView: View {
    @ObservedObject var displayManager: DisplayManager
    @State private var tempDisplays: [Display] = []
    
    // Canvas coordinate space
    private let canvasSize = CGSize(width: 400, height: 200)
    private let scale: CGFloat = 0.05 // Map display pixels to view pixels (e.g., 2000px -> 100px)
    
    @State private var dragOffset: CGSize = .zero
    @State private var draggingDisplayID: CGDirectDisplayID? = nil
    
    var body: some View {
        VStack {
            Text("拖拽方块调整显示器布局")
                .font(.headline)
            
            Text("调整后点击“应用布局”生效")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            ZStack {
                Color.gray.opacity(0.1)
                
                // Draw a center cross reference
                Path { path in
                    path.move(to: CGPoint(x: canvasSize.width / 2, y: 0))
                    path.addLine(to: CGPoint(x: canvasSize.width / 2, y: canvasSize.height))
                    path.move(to: CGPoint(x: 0, y: canvasSize.height / 2))
                    path.addLine(to: CGPoint(x: canvasSize.width, y: canvasSize.height / 2))
                }
                .stroke(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [5]))
                
                ForEach(tempDisplays) { display in
                    let isDragging = (display.id == draggingDisplayID)
                    let currentOffset = isDragging ? dragOffset : .zero
                    let rect = display.bounds
                    
                    // Convert logical coords to canvas coords (centered)
                    // Logical (0,0) -> Canvas Center
                    let canvasX = (rect.origin.x * scale) + (canvasSize.width / 2) + (rect.width * scale / 2)
                    let canvasY = (rect.origin.y * scale) + (canvasSize.height / 2) + (rect.height * scale / 2)
                    
                    Rectangle()
                        .fill(display.isMain ? Color.blue : Color.orange)
                        .overlay(
                            Text(display.name)
                                .font(.caption)
                                .foregroundStyle(.white)
                                .padding(4)
                        )
                        .frame(
                            width: max(40, rect.width * scale),
                            height: max(30, rect.height * scale)
                        )
                        .position(x: canvasX, y: canvasY) // Position is center of view
                        .offset(currentOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    draggingDisplayID = display.id
                                    dragOffset = value.translation
                                }
                                .onEnded { value in
                                    finalizePosition(for: display, translation: value.translation)
                                    dragOffset = .zero
                                    draggingDisplayID = nil
                                }
                        )
                        .zIndex(isDragging ? 1 : 0)
                }
            }
            .frame(width: canvasSize.width, height: canvasSize.height)
            .border(Color.gray.opacity(0.3))
            .padding()
            
            HStack {
                Button("重置") {
                    resetTempDisplays()
                }
                .buttonStyle(.bordered)
                
                Button("应用布局") {
                    displayManager.applyLayout(displays: tempDisplays)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(Color(nsColor: .alternatingContentBackgroundColors[1]))
        .cornerRadius(12)
        .onAppear {
            resetTempDisplays()
        }
        .onChange(of: displayManager.displays) { _ in
            resetTempDisplays()
        }
    }
    
    private func resetTempDisplays() {
        tempDisplays = displayManager.displays
    }
    
    private func finalizePosition(for display: Display, translation: CGSize) {
        if let index = tempDisplays.firstIndex(where: { $0.id == display.id }) {
            var newDisplay = tempDisplays[index]
            
            // Convert translation to logical coords
            let deltaX = translation.width / scale
            let deltaY = translation.height / scale
            
            var newOrigin = CGPoint(
                x: display.bounds.origin.x + deltaX,
                y: display.bounds.origin.y + deltaY
            )
            
            // Snapping Logic
            let threshold: CGFloat = 20.0
            
            // Calculate proposed rect
            var newRect = CGRect(origin: newOrigin, size: display.bounds.size)
            
            for other in tempDisplays where other.id != display.id {
                let otherRect = other.bounds
                
                // Snap X
                // Align Left to Left
                if abs(newRect.minX - otherRect.minX) < threshold {
                    newOrigin.x = otherRect.minX
                } 
                // Align Left to Right
                else if abs(newRect.minX - otherRect.maxX) < threshold {
                    newOrigin.x = otherRect.maxX
                }
                // Align Right to Left
                else if abs(newRect.maxX - otherRect.minX) < threshold {
                    newOrigin.x = otherRect.minX - newRect.width
                }
                // Align Right to Right
                else if abs(newRect.maxX - otherRect.maxX) < threshold {
                    newOrigin.x = otherRect.maxX - newRect.width
                }
                
                // Re-calc rect for Y check (optional, but better to use snapped X?)
                // Let's keep X and Y independent for now to avoid complexity order
                
                // Snap Y
                // Align Top to Top
                if abs(newRect.minY - otherRect.minY) < threshold {
                    newOrigin.y = otherRect.minY
                }
                // Align Top to Bottom
                else if abs(newRect.minY - otherRect.maxY) < threshold {
                    newOrigin.y = otherRect.maxY
                }
                // Align Bottom to Top
                else if abs(newRect.maxY - otherRect.minY) < threshold {
                    newOrigin.y = otherRect.minY - newRect.height
                }
                // Align Bottom to Bottom
                else if abs(newRect.maxY - otherRect.maxY) < threshold {
                    newOrigin.y = otherRect.maxY - newRect.height
                }
            }
            
            // Apply Snapped Position
            newDisplay.bounds.origin = newOrigin
            tempDisplays[index] = newDisplay
        }
    }
}

#Preview {
    ContentView()
}
