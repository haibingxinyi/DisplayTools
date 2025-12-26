# DisplayTools / 多屏切换工具

<div align="center">

[English](#english) | [中文](#中文)

**A macOS menu bar utility for easily managing multiple displays - switch between mirror and extended modes with one click.**

**macOS 菜单栏工具，轻松管理多显示器——一键在镜像和扩展模式之间切换。**

[![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-macOS-lightgrey.svg)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

</div>

---

## English {#english}

### 📖 Description

**DisplayTools** (Multi-Screen Switch Tool) is a lightweight macOS menu bar application that makes managing multiple displays effortless. It provides a simple and intuitive interface to toggle between display mirroring and extended mode, select mirror sources, and adjust display layouts—all from your menu bar.

Perfect for developers, designers, presenters, and anyone who regularly works with multiple monitors.

### ✨ Features

- **🔄 One-Click Toggle**: Instantly switch between mirror and extended display modes
- **🔍 Smart Detection**: Automatically detects connected displays and their current configuration state
- **📺 Mirror Source Selection**: In extended mode, easily choose which display to use as the mirror source
- **📐 Visual Layout Editor**: Drag and drop to adjust display positions with visual feedback
- **📊 Real-Time Status**: View current display mode and connected displays at a glance
- **🎯 Menu Bar Integration**: Quick access from menu bar without cluttering your Dock
- **🔔 Auto-Refresh**: Automatically updates when display configuration changes

### 🖥️ System Requirements

- macOS 12.0 (Monterey) or later
- Xcode 14.0 or later (for building from source)
- At least one external display connected (for full functionality)

### 🚀 Installation

#### Option 1: Download Pre-built Binary

1. Go to the [Releases](../../releases) page
2. Download the latest `DisplayTools.dmg` or `.app` file
3. Open the downloaded file
4. Drag `DisplayTools.app` to your Applications folder
5. Launch the app from Applications

#### Option 2: Build from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/DisplayTools.git
   cd DisplayTools
   ```

2. Open the project in Xcode:
   ```bash
   open DisplayTools.xcodeproj
   ```

3. Select your development team in Xcode (Project Settings > Signing & Capabilities)

4. Build and run:
   - Press `Cmd + R` or click the Run button
   - Or create an archive: Product > Archive

### 📖 Usage

1. **Launch the Application**
   - The app will appear as an icon in your menu bar (display icon)
   - Click the menu bar icon to open the control panel

2. **Switch Display Modes**
   - The main window shows your current display mode (Mirror Mode / Extended Mode)
   - In Extended Mode, click any display button to set it as the mirror source
   - In Mirror Mode, click "Stop Mirroring" to return to extended mode

3. **Adjust Display Layout**
   - In Extended Mode, use the visual layout editor
   - Drag display blocks to reposition them
   - Click "Apply Layout" to save your changes
   - Click "Reset" to revert to current layout

4. **Refresh Status**
   - Click the "Refresh Status" button to manually update display information
   - The app automatically detects when displays are connected/disconnected

### 🏗️ Project Structure

```
DisplayTools/
├── DisplayTools/
│   ├── DisplayToolsApp.swift      # App entry point
│   ├── AppDelegate.swift          # Menu bar setup & popover
│   ├── ContentView.swift          # Main UI view
│   ├── DisplayManager.swift       # Display management logic
│   └── Assets.xcassets/           # App icons and assets
├── DisplayToolsTests/             # Unit tests
└── DisplayToolsUITests/           # UI tests
```

### 🔧 Technology Stack

- **Swift 5.0+**: Modern Swift language features
- **SwiftUI**: User interface framework
- **AppKit**: Menu bar integration and system integration
- **CoreGraphics**: Display configuration and management APIs

### 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

### 👤 Author

Created by 杨绪秋 (Yang Xuqiu)

---

## 中文 {#中文}

### 📖 项目简介

**DisplayTools**（多屏切换工具）是一款轻量级 macOS 菜单栏应用，让多显示器管理变得轻松简单。它提供了简洁直观的界面，可以一键切换显示器镜像和扩展模式、选择镜像源以及调整显示器布局——所有这些功能都可以从菜单栏快速访问。

非常适合开发者、设计师、演讲者以及经常使用多显示器的用户。

### ✨ 主要功能

- **🔄 一键切换**：瞬间在镜像和扩展显示模式之间切换
- **🔍 智能检测**：自动检测已连接的显示器及其当前配置状态
- **📺 镜像源选择**：在扩展模式下，轻松选择将哪个显示器作为镜像源
- **📐 可视化布局编辑器**：通过拖拽调整显示器位置，提供可视化反馈
- **📊 实时状态**：一目了然地查看当前显示模式和已连接的显示器
- **🎯 菜单栏集成**：从菜单栏快速访问，不占用 Dock 栏空间
- **🔔 自动刷新**：当显示器配置发生变化时自动更新

### 🖥️ 系统要求

- macOS 12.0 (Monterey) 或更高版本
- Xcode 14.0 或更高版本（从源码构建时）
- 至少连接一个外部显示器（以使用全部功能）

### 🚀 安装方法

#### 方式一：下载预编译版本

1. 前往 [Releases](../../releases) 页面
2. 下载最新的 `DisplayTools.dmg` 或 `.app` 文件
3. 打开下载的文件
4. 将 `DisplayTools.app` 拖拽到应用程序文件夹
5. 从应用程序文件夹启动应用

#### 方式二：从源码构建

1. 克隆仓库：
   ```bash
   git clone https://github.com/yourusername/DisplayTools.git
   cd DisplayTools
   ```

2. 在 Xcode 中打开项目：
   ```bash
   open DisplayTools.xcodeproj
   ```

3. 在 Xcode 中选择您的开发团队（项目设置 > Signing & Capabilities）

4. 构建并运行：
   - 按 `Cmd + R` 或点击运行按钮
   - 或创建归档：Product > Archive

### 📖 使用说明

1. **启动应用**
   - 应用会在菜单栏显示一个图标（显示器图标）
   - 点击菜单栏图标打开控制面板

2. **切换显示模式**
   - 主窗口显示当前显示模式（镜像模式 / 扩展模式）
   - 在扩展模式下，点击任意显示器按钮将其设置为镜像源
   - 在镜像模式下，点击"停止镜像"返回到扩展模式

3. **调整显示器布局**
   - 在扩展模式下，使用可视化布局编辑器
   - 拖拽显示器方块来重新定位
   - 点击"应用布局"保存更改
   - 点击"重置"恢复到当前布局

4. **刷新状态**
   - 点击"刷新状态"按钮手动更新显示器信息
   - 应用会自动检测显示器的连接/断开

### 🏗️ 项目结构

```
DisplayTools/
├── DisplayTools/
│   ├── DisplayToolsApp.swift      # 应用入口点
│   ├── AppDelegate.swift          # 菜单栏设置和弹出窗口
│   ├── ContentView.swift          # 主 UI 视图
│   ├── DisplayManager.swift       # 显示器管理逻辑
│   └── Assets.xcassets/           # 应用图标和资源
├── DisplayToolsTests/             # 单元测试
└── DisplayToolsUITests/           # UI 测试
```

### 🔧 技术栈

- **Swift 5.0+**：现代 Swift 语言特性
- **SwiftUI**：用户界面框架
- **AppKit**：菜单栏集成和系统集成
- **CoreGraphics**：显示器配置和管理 API

### 🤝 贡献

欢迎贡献！请随时提交 Pull Request。

1. Fork 本仓库
2. 创建您的特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交您的更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 打开一个 Pull Request

### 📝 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

### 👤 作者

由 杨绪秋 (Yang Xuqiu) 创建

---

<div align="center">

**如果这个项目对您有帮助，请给一个 ⭐ Star！**

**If this project helps you, please give it a ⭐ Star!**

</div>

