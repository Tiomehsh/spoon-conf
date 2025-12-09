PaperWM = hs.loadSpoon("PaperWM")
PaperWM:bindHotkeys({
  focus_left  = { { "alt", "cmd" }, "h" },
  focus_right = { { "alt", "cmd" }, "l" },
  focus_up    = { { "alt", "cmd" }, "k" },
  focus_down  = { { "alt", "cmd" }, "j" },

  focus_next  = { { "alt", "cmd" }, "n" },
  focus_prev  = { { "alt", "cmd" }, "b" },

  swap_left   = { { "alt", "cmd", "shift" }, "h" },
  swap_right  = { { "alt", "cmd", "shift" }, "l" },
  swap_up     = { { "alt", "cmd", "shift" }, "k" },
  swap_down   = { { "alt", "cmd", "shift" }, "j" },



  -- 调整焦点窗口的位置和大小
  center_window        = { { "alt", "cmd" }, "c" },
  full_width           = { { "alt", "cmd" }, "f" },
  cycle_width          = { { "alt", "cmd" }, "r" },
  reverse_cycle_width  = { { "ctrl", "alt", "cmd" }, "r" },
  cycle_height         = { { "alt", "cmd", "shift" }, "r" },
  reverse_cycle_height = { { "ctrl", "alt", "cmd", "shift" }, "r" },

  -- 增加/减少宽度
  increase_width       = { { "alt", "cmd" }, "=" },
  decrease_width       = { { "alt", "cmd" }, "-" },

  -- 将焦点窗口移入/移出列
  slurp_in             = { { "alt", "cmd" }, "i" },
  barf_out             = { { "alt", "cmd" }, "o" },

  -- 将焦点窗口切换浮动/平铺状态
  toggle_floating      = { { "alt", "cmd", "shift" }, "escape" },

  -- 聚焦当前空间的第 1/2/... 个窗口 (Mac 自带 Ctrl+数字)
  --  focus_window_1       = { { "cmd", "shift" }, "1" },
  --  focus_window_2       = { { "cmd", "shift" }, "2" },
  --  focus_window_3       = { { "cmd", "shift" }, "3" },
  --  focus_window_4       = { { "cmd", "shift" }, "4" },
  --  focus_window_5       = { { "cmd", "shift" }, "5" },
  --  focus_window_6       = { { "cmd", "shift" }, "6" },
  --  focus_window_7       = { { "cmd", "shift" }, "7" },
  --  focus_window_8       = { { "cmd", "shift" }, "8" },
  --  focus_window_9       = { { "cmd", "shift" }, "9" },

  -- 切换到新的 Mission Control 空间
  switch_space_l       = { { "alt", "cmd" }, "," },
  switch_space_r       = { { "alt", "cmd" }, "." },

  -- 将焦点窗口移动到新空间并平铺
  move_window_1        = { { "ctrl", "shift" }, "1" },
  move_window_2        = { { "ctrl", "shift" }, "2" },
  move_window_3        = { { "ctrl", "shift" }, "3" },
  move_window_4        = { { "ctrl", "shift" }, "4" },
  move_window_5        = { { "ctrl", "shift" }, "5" },
  move_window_6        = { { "ctrl", "shift" }, "6" },
  move_window_7        = { { "ctrl", "shift" }, "7" },
  move_window_8        = { { "ctrl", "shift" }, "8" },
  move_window_9        = { { "ctrl", "shift" }, "9" }
})


-- 使用 opt + cmd + Enter 进入模态层 (Focus Mode)，按 Escape 退出

local modal = hs.hotkey.modal.new({ "alt", "cmd" }, "return")

function modal:entered()
  -- 进入模态层时切换到虚线边框
  FocusHighlight:enterModal()
end

function modal:exited()
  -- 退出模态层时恢复实线边框
  FocusHighlight:exitModal()
end

local actions = PaperWM.actions.actions()
modal:bind({}, "h", nil, function()
  actions.focus_left()
  -- 延迟一下重绘边框，确保窗口切换完成
  hs.timer.doAfter(0.05, function()
    if FocusHighlight.isModalMode then
      FocusHighlight:enterModal()
    end
  end)
end)
modal:bind({}, "j", nil, function()
  actions.focus_down()
  hs.timer.doAfter(0.05, function()
    if FocusHighlight.isModalMode then
      FocusHighlight:enterModal()
    end
  end)
end)
modal:bind({}, "k", nil, function()
  actions.focus_up()
  hs.timer.doAfter(0.05, function()
    if FocusHighlight.isModalMode then
      FocusHighlight:enterModal()
    end
  end)
end)
modal:bind({}, "l", nil, function()
  actions.focus_right()
  hs.timer.doAfter(0.05, function()
    if FocusHighlight.isModalMode then
      FocusHighlight:enterModal()
    end
  end)
end)
modal:bind({}, "escape", function() modal:exit() end)

-- 四周保留 10px 间隙
PaperWM.window_gap = 10
-- 或者分别设置每边的间隙
PaperWM.window_gap = { top = 10, bottom = 8, left = 12, right = 12 }

-- 按住修饰键 + 鼠标拖动窗口
PaperWM.drag_window = { "alt", "cmd" }          -- 拖动重新排列窗口
PaperWM.lift_window = { "alt", "cmd", "shift" } -- 拖动变成浮动窗口

-- 检测水平滑动的指数量，设为 0 禁用 (默认)
PaperWM.swipe_fingers = 4

-- 增加此数值以在滑动时让窗口移动得更远
PaperWM.swipe_gain = 8.0

PaperWM:start()

-- WarpMouse:鼠标在屏幕边缘自动跳转到相邻屏幕
WarpMouse = hs.loadSpoon("WarpMouse")
WarpMouse.margin = 8 -- 跳转时距离屏幕边缘的像素距离
WarpMouse:start()

-- ActiveSpace:显示状态
ActiveSpace = hs.loadSpoon("ActiveSpace")
ActiveSpace:start()

-- FocusHighlight: 高亮焦点窗口 (原名 HighlightFocusedWindow)
FocusHighlight = hs.loadSpoon("FocusHighlight")
FocusHighlight:setConfig({
  borderColor = { red = 1, green = 0.65, blue = 0, alpha = 0.9 },
  borderWidth = 10,
  cornerRadius = 12,
  overlayEnabled = true,
  overlayColor = { red = 0, green = 0, blue = 0, alpha = 0.28 },
  modalDashedBorder = true, -- 启用模态层虚线边框
  dashPattern = { 10, 6 },  -- 虚线模式：8px线段，6px间隙（更适合圆角）
  dashPhase = 2,            -- 虚线起始偏移，避免圆角处的凸出
})

-- 快捷键切换 Highlight 模式 (全开 -> 仅边框 -> 关闭)
hs.hotkey.bind({ "ctrl", "alt", "cmd" }, "H", function()
  FocusHighlight:toggleMode()
end)
