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
                    VStack(alignment: .leading, spacing: 10) {
                        Text("点击下方按钮，将其他显示器镜像到该显示器：")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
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
                                    .padding()
                                    .frame(maxWidth: .infinity, minHeight: 100)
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

#Preview {
    ContentView()
}
