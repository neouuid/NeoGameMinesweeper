# NeoMinesweeper

一个用 Godot 4 引擎开发的经典扫雷游戏。

## 功能特性

- 🎮 三种预设难度：简单、中等、困难
- 🛠️ 完全自定义难度（宽度、高度、地雷数）
- 📱 完全自适应的缩放界面（支持任意窗口拉伸）
- 🎨 明亮护眼主题（浅灰蓝色基调搭配高对比度地雷数字）
- ⏱️ 实时计时器
- 💣 剩余地雷计数
- 🚩 右键标记地雷
- 🎯 第一次点击永远安全

## 游戏截图

（待添加）

## 快速开始

### 运行游戏

1. 从 [Releases](https://github.com/neohope/neo-minesweeper/releases) 页面下载最新版本
2. 解压并运行 `NeoMinesweeper.exe`

### 从源码运行

1. 安装 [Godot 4.2+](https://godotengine.org/download)
2. 克隆此仓库：
   ```bash
   git clone https://github.com/neohope/neo-minesweeper.git
   ```
3. 用 Godot 打开项目
4. 点击运行按钮或按 F5

## 游戏说明

### 控制方式

- **左键点击**：翻开格子
- **右键点击**：标记/取消标记地雷

### 游戏规则

1. 目标是找出所有地雷而不踩到任何一个
2. 数字表示周围 8 个格子中的地雷数量
3. 如果翻开一个没有地雷的格子，它会自动展开周围区域
4. 标记所有地雷并翻开所有安全格子即可获胜

### 预设难度

| 难度 | 宽度 × 高度 | 地雷数 |
|------|-------------|--------|
| 简单 | 9 × 9 | 10 |
| 中等 | 16 × 16 | 40 |
| 困难 | 30 × 16 | 99 |

## 开发

### 项目结构

```
neo-minesweeper/
├── scenes/          # 场景文件
│   ├── main.tscn    # 主场景
│   ├── board.tscn   # 棋盘场景
│   └── cell.tscn    # 格子场景
├── scripts/         # 脚本文件
│   ├── main.gd      # 主游戏逻辑
│   ├── board.gd     # 棋盘管理
│   └── cell.gd      # 格子逻辑
├── icon.svg         # 游戏图标
├── project.godot    # 项目配置
└── export_presets.cfg  # 导出配置
```

### 构建

1. 在 Godot 中打开项目
2. 点击 `项目` → `导出`
3. 选择预设并点击 `导出项目`

或使用 GitHub Actions 自动构建（见 [.github/workflows/build.yml](.github/workflows/build.yml)）。

## 贡献

欢迎贡献！请阅读 [CONTRIBUTING.md](.github/CONTRIBUTING.md)（待添加）了解详情。

### 提交问题

- 报告 Bug：[Bug Report](.github/ISSUE_TEMPLATE/bug_report.md)
- 功能请求：[Feature Request](.github/ISSUE_TEMPLATE/feature_request.md)

## 许可证

本项目采用 BSD 3-Clause License 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 致谢

- [Godot Engine](https://godotengine.org/) - 开源游戏引擎
- 经典扫雷游戏

---

Made with ❤️ and Godot
