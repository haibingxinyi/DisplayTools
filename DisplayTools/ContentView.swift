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
            
            Text(displayManager.statusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Button(action: {
                displayManager.toggleDisplayMode()
            }) {
                Text("切换镜像/扩展")
                    .font(.headline)
                    .padding()
                    .frame(minWidth: 200)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .frame(minWidth: 300, minHeight: 200)
    }
}

#Preview {
    ContentView()
}
