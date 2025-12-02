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
        VStack(spacing: 20) {
            Image(systemName: "display.2")
                .imageScale(.large)
                .font(.system(size: 48))
                .foregroundStyle(.tint)
            
            Text("显示器工具")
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
                Text("选择镜像源：")
                    .font(.caption)
                ForEach(displayManager.displays) { display in
                    Button(action: {
                        displayManager.startMirroring(sourceId: display.id)
                    }) {
                        Text("镜像 \(display.name)")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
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
                Button("刷新状态") {
                    displayManager.refreshDisplays()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .padding()
        .frame(minWidth: 300, minHeight: 300)
    }
}

#Preview {
    ContentView()
}
