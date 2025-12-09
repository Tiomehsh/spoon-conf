local obj = {}

-- 元数据
obj.name = "FocusedHighlight"

-- 配置项
obj.config = {
  borderColor = { red = 1, green = 0, blue = 0, alpha = 0.8 },
  borderWidth = 10,
  cornerRadius = 10,
  overlayEnabled = true,
  overlayColor = { red = 0, green = 0, blue = 0, alpha = 0.25 },
  -- 模态窗口虚线配置
  modalDashedBorder = true, -- 是否在模态窗口时使用虚线边框
  dashPattern = { 8, 6 },   -- 虚线模式：[线段长度, 间隙长度]
  dashPhase = 2,            -- 虚线起始偏移
  -- 忽略应用列表
  -- 当这些应用获得焦点时，边框会保持在【上一个】窗口上，防止乱跑。
  ignoredApps = {
    ["Spotlight"] = true,
    ["homerow"] = true,
    ["Raycast"] = true,
    ["LoginWindow"] = true,         -- 登录窗口
    ["ScreenSaverEngine"] = true,   -- 屏保
    ["Notification Center"] = true, -- 通知中心
    ["Control Center"] = true,      -- 控制中心
  }
}

-- 全局状态 (挂载到 obj 防止被垃圾回收)
obj.focusBorder = nil
obj.overlayCanvases = {}
obj.windowFilter = nil
obj.currentWin = nil    -- 记录当前持有边框的窗口
obj.isModalMode = false -- 模态模式状态

--------------------------------------------------------------------------------
-- 辅助函数
--------------------------------------------------------------------------------

-- 检查窗口是否应该被忽略 (例如悬浮窗、系统对话框)
local function shouldIgnoreWindow(win)
  if not win then return true end

  -- 1. 检查忽略列表
  local app = win:application()
  if app then
    local appName = app:name()
    if obj.config.ignoredApps[appName] then
      return true
    end
  end

  -- 2. 检查角色 (忽略系统级对话框)
  if win:role() == "AXSystemDialog" then
    return true
  end

  return false
end

-- 更新所有屏幕上的遮罩层
local function updateOverlay(win)
  if not obj.config.overlayEnabled then
    for _, canvas in pairs(obj.overlayCanvases) do canvas:hide() end
    return
  end

  if not win then return end

  local wf = win:frame()
  local activeScreens = {}

  for _, screen in ipairs(hs.screen.allScreens()) do
    local id = screen:id()
    activeScreens[id] = true

    -- 创建或复用当前屏幕的 Canvas
    local canvas = obj.overlayCanvases[id]
    local sf = screen:fullFrame()

    if not canvas then
      canvas = hs.canvas.new(sf)
      canvas:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)
      -- 降级遮罩层：从 overlay 改为 tornOffMenu
      -- 这样 Raycast/Spotlight (通常是 floating 级) 就会自然浮在遮罩之上，
      -- 而遮罩依然能盖住普通窗口 (normal 级)。
      canvas:level(hs.drawing.windowLevels.tornOffMenu)
      obj.overlayCanvases[id] = canvas
    else
      canvas:frame(sf)
    end

    -- 计算挖孔区域 (窗口位置)
    local x1 = math.max(wf.x, sf.x)
    local y1 = math.max(wf.y, sf.y)
    local x2 = math.min(wf.x + wf.w, sf.x + sf.w)
    local y2 = math.min(wf.y + wf.h, sf.y + sf.h)

    -- 绘制遮罩 (带挖孔)
    local elements = { { action = "fill", type = "rectangle", fillColor = obj.config.overlayColor } }
    if x2 > x1 and y2 > y1 then
      table.insert(elements, {
        action = "fill",
        type = "rectangle",
        frame = { x = x1 - sf.x, y = y1 - sf.y, w = x2 - x1, h = y2 - y1 },
        fillColor = { alpha = 1 },
        compositeRule = "destinationOut", -- 关键：挖孔效果
        roundedRectRadii = { xRadius = obj.config.cornerRadius, yRadius = obj.config.cornerRadius },
      })
    end

    canvas:replaceElements(elements)
    canvas:show()
  end

  -- 清理已断开连接的屏幕的 Canvas
  for id, canvas in pairs(obj.overlayCanvases) do
    if not activeScreens[id] then
      canvas:delete()
      obj.overlayCanvases[id] = nil
    end
  end
end

-- 彻底删除边框并隐藏遮罩
local function deleteBorder()
  if obj.focusBorder then
    obj.focusBorder:delete()
    obj.focusBorder = nil
  end
  for _, canvas in pairs(obj.overlayCanvases) do canvas:hide() end

  -- 重置当前记录的窗口
  obj.currentWin = nil
end

-- 暂停状态标志
obj.isPaused = false

--------------------------------------------------------------------------------
-- 核心逻辑
--------------------------------------------------------------------------------

-- 智能处理窗口销毁事件
local function onWindowDestroyed(win)
  -- 只有当【当前被高亮的窗口】被销毁时，才删除边框。
  if obj.currentWin and win and obj.currentWin:id() == win:id() then
    deleteBorder()
  end
end

-- 主绘图函数
local function drawBorder()
  -- 如果处于暂停状态，直接忽略重绘请求
  if obj.isPaused then return end

  local focusedWin = hs.window.focusedWindow()

  -- 关键检查：如果窗口无效或在忽略列表中，直接退出，保持原状。
  if shouldIgnoreWindow(focusedWin) then
    return
  end

  -- 安全更新：先删除旧边框
  deleteBorder()

  -- 更新当前记录
  obj.currentWin = focusedWin

  -- 绘制新边框
  local frame = focusedWin:frame()

  -- 根据模态模式状态选择边框类型
  if obj.isModalMode and obj.config.modalDashedBorder then
    -- 使用 hs.canvas 绘制虚线边框
    obj.focusBorder = hs.canvas.new(frame)
    obj.focusBorder:replaceElements({
      {
        type = "rectangle",
        action = "stroke",
        strokeColor = obj.config.borderColor,
        strokeWidth = obj.config.borderWidth,
        strokeDashPattern = obj.config.dashPattern,
        strokeDashPhase = obj.config.dashPhase,
        roundedRectRadii = { xRadius = obj.config.cornerRadius, yRadius = obj.config.cornerRadius },
        frame = { x = 0, y = 0, w = "100%", h = "100%" },
        clipToPath = true
      }
    })
    obj.focusBorder:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)
    obj.focusBorder:level(hs.drawing.windowLevels.tornOffMenu)
    obj.focusBorder:show()
  else
    -- 使用 hs.drawing 绘制实线边框
    obj.focusBorder = hs.drawing.rectangle(frame)
    obj.focusBorder:setStrokeColor(obj.config.borderColor)
    obj.focusBorder:setFill(false)
    obj.focusBorder:setStrokeWidth(obj.config.borderWidth)
    obj.focusBorder:setRoundedRectRadii(obj.config.cornerRadius, obj.config.cornerRadius)
    obj.focusBorder:setBehavior(hs.drawing.windowBehaviors.canJoinAllSpaces)
    obj.focusBorder:setLevel(hs.drawing.windowLevels.tornOffMenu)
    obj.focusBorder:show()
  end

  updateOverlay(focusedWin)
end

--------------------------------------------------------------------------------
--- -- 公共接口
--------------------------------------------------------------------------------

function obj:start()
  if not obj.windowFilter then
    obj.windowFilter = hs.window.filter.new()

    -- 仅在这些事件触发时重绘
    obj.windowFilter:subscribe(hs.window.filter.windowFocused, drawBorder)
    obj.windowFilter:subscribe(hs.window.filter.windowMoved, drawBorder)
    obj.windowFilter:subscribe(hs.window.filter.windowUnminimized, drawBorder)
    obj.windowFilter:subscribe(hs.window.filter.windowUnhidden, drawBorder)

    -- 智能销毁处理
    obj.windowFilter:subscribe(hs.window.filter.windowDestroyed, onWindowDestroyed)

    -- 注意：我们故意忽略了 windowUnfocused, windowHidden, windowMinimized
    -- 这是为了防止输入法、临时弹窗导致边框闪烁或消失。
  end
  drawBorder()
end

function obj:stop()
  if obj.windowFilter then
    obj.windowFilter:unsubscribeAll()
    obj.windowFilter = nil
  end
  deleteBorder()
end

function obj:setConfig(cfg)
  if cfg and type(cfg) == "table" then
    for k, v in pairs(cfg) do obj.config[k] = v end
  end
  drawBorder()
  return self
end

-- 模式切换逻辑
-- 状态: "full" (边框+遮罩) -> "border" (仅边框) -> "off" (关闭)
obj.mode = "full"

function obj:toggleMode()
  if obj.mode == "full" then
    -- 切换到：仅边框
    obj.mode = "border"
    obj.config.overlayEnabled = false
    -- 强制刷新移除遮罩
    if obj.currentWin then
      updateOverlay(obj.currentWin)
    end
    hs.alert.show("Highlight: Border Only")
  elseif obj.mode == "border" then
    -- 切换到：关闭
    obj.mode = "off"
    obj:stop()
    hs.alert.show("Highlight: Off")
  else -- mode == "off"
    -- 切换到：全开
    obj.mode = "full"
    obj.config.overlayEnabled = true
    obj:start()
    hs.alert.show("Highlight: Full")
  end
end

-- 延时恢复 (防抖动)
obj.resumeTimer = nil
function obj:resumeDelayed(delay)
  if obj.resumeTimer then
    obj.resumeTimer:stop()
  end
  obj.resumeTimer = hs.timer.doAfter(delay or 0.1, function()
    obj:resume()
    obj.resumeTimer = nil
  end)
end

-- 取消延时恢复 (如果在等待恢复期间又触发了暂停，则取消恢复)
function obj:cancelResume()
  if obj.resumeTimer then
    obj.resumeTimer:stop()
    obj.resumeTimer = nil
  end
end

-- 暂停显示 (用于动画或滑动时临时隐藏)
function obj:pause()
  obj:cancelResume()  -- 如果有待执行的恢复，先取消
  obj.isPaused = true -- 标记为暂停，拦截后续的事件触发
  deleteBorder()
end

-- 恢复显示
function obj:resume()
  -- 只有当不是关闭模式时才恢复
  if obj.mode ~= "off" then
    obj.isPaused = false -- 解除暂停
    drawBorder()
  end
end

-- 进入模态模式
function obj:enterModal()
  obj.isModalMode = true
  drawBorder() -- 重绘边框为虚线
end

-- 退出模态模式
function obj:exitModal()
  obj.isModalMode = false
  drawBorder() -- 重绘边框为实线
end

-- 自动启动
obj:start()

return obj
