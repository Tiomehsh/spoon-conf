# Hammerspoon 配置

这是我的 Hammerspoon 配置，包含窗口管理、焦点高亮、鼠标边缘跳转等功能。

## 主要功能

### 🪟 窗口管理 (PaperWM)
- **焦点切换**: `Alt+Cmd+H/J/K/L` - 左/下/上/右切换窗口
- **窗口交换**: `Alt+Cmd+Shift+H/J/K/L` - 交换窗口位置
- **窗口调整**: 
  - `Alt+Cmd+C` - 居中窗口
  - `Alt+Cmd+F` - 全宽
  - `Alt+Cmd+R` - 循环调整宽度
  - `Alt+Cmd+=/-` - 增加/减少宽度
- **列操作**:
  - `Alt+Cmd+I` - 将窗口拉入列
  - `Alt+Cmd+O` - 将窗口移出列
- **空间切换**: `Alt+Cmd+,/.` - 切换到左/右空间
- **模态模式**: `Alt+Cmd+Enter` 进入焦点模式，使用 HJKL 导航

### ✨ 焦点高亮 (FocusHighlight)
- 自动高亮当前焦点窗口
- 支持边框 + 背景遮罩
- 模态模式下显示虚线边框
- `Ctrl+Alt+Cmd+H` - 切换高亮模式 (全开 -> 仅边框 -> 关闭)

### 🖱️ 鼠标边缘跳转 (WarpMouse)
- 鼠标移动到屏幕边缘时自动跳转到相邻屏幕
- 适合多显示器环境

### 📍 空间状态显示 (ActiveSpace)
- 在菜单栏显示当前 Mission Control 空间信息

## 安装使用

1. 安装 [Hammerspoon](https://www.hammerspoon.org/)
2. 克隆此配置到 `~/.hammerspoon`：
   ```bash
   git clone git@github.com:Tiomehsh/spoon-conf.git ~/.hammerspoon
   ```
3. 重新加载 Hammerspoon 配置

## 文件结构

```
.hammerspoon/
├── init.lua              # 主配置文件
├── .luarc.json          # Lua 语言服务器配置
└── Spoons/              # 功能模块
    ├── PaperWM.spoon/       # 平铺式窗口管理
    ├── FocusHighlight.spoon/ # 焦点窗口高亮
    ├── WarpMouse.spoon/     # 鼠标边缘跳转
    └── ActiveSpace.spoon/   # 空间状态显示
```

## 配置说明

### 窗口间隙
```lua
PaperWM.window_gap = { top = 10, bottom = 8, left = 12, right = 12 }
```

### 焦点高亮样式
```lua
FocusHighlight:setConfig({
  borderColor = { red = 1, green = 0.65, blue = 0, alpha = 0.9 }, -- 橙色边框
  borderWidth = 10,
  cornerRadius = 12,
  overlayEnabled = true, -- 启用背景遮罩
  modalDashedBorder = true, -- 模态模式虚线边框
})
```

## 开发环境

配置包含 `.luarc.json` 文件，为 VS Code 和其他支持 Lua Language Server 的编辑器提供：
- `hs` 全局对象识别
- 代码格式化配置
- 诊断配置

## 许可证

本配置文件遵循各个 Spoon 原有的许可证。