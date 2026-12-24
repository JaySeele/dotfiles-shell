-- Hammerspoon 配置（仅 macOS）
-- 全局热键 cmd+return：kitty 不在前台时打开/聚焦 kitty；
-- kitty 在前台时放行按键，保留 kitty-keymap.conf 里的 cmd+enter 横分屏。

-- 启用 hs 命令行工具（hs -c / hs.ipc）
require("hs.ipc")

local KITTY_BUNDLE_ID = "net.kovidgoyal.kitty"
local logger = hs.logger.new("kitty-hotkey", "info")

-- 主键盘回车与数字键盘 Enter 都算
local returnKeycodes = {}
for _, code in pairs({
  hs.keycodes.map["return"],
  hs.keycodes.map["padenter"],
}) do
  if code then
    returnKeycodes[code] = true
  end
end

local swallowingKeyUp = false

local function kittyIsFrontmost()
  local app = hs.application.frontmostApplication()
  return app ~= nil and app:bundleID() == KITTY_BUNDLE_ID
end

local function openKitty()
  -- 未运行则启动；已运行则激活；无窗口时由 reopen 新建窗口
  hs.execute("/usr/bin/open -a kitty")
end

local function isCmdReturn(event)
  if not returnKeycodes[event:getKeyCode()] then
    return false
  end
  local flags = event:getFlags()
  return flags.cmd and not flags.alt and not flags.ctrl and not flags.shift
end

local cmdReturnTap = hs.eventtap.new({
  hs.eventtap.event.types.keyDown,
  hs.eventtap.event.types.keyUp,
}, function(event)
  if event:getType() == hs.eventtap.event.types.keyUp then
    -- 只吞掉被我们拦截的那次按下的抬起事件
    if swallowingKeyUp then
      swallowingKeyUp = false
      return true
    end
    return false
  end

  if not isCmdReturn(event) then
    return false
  end

  -- kitty 在前台时不拦截，交给 kitty 自己处理（cmd+enter 横分屏）
  if kittyIsFrontmost() then
    swallowingKeyUp = false
    return false
  end

  swallowingKeyUp = true
  local isRepeat = event:getProperty(hs.eventtap.event.properties.keyboardEventAutorepeat) == 1
  if not isRepeat then
    openKitty()
  end
  return true
end)

if cmdReturnTap:start() then
  logger.i("cmd+return hotkey started")
else
  logger.e("cmd+return hotkey failed to start; grant Hammerspoon Accessibility permission and reload")
end

-- 登录时自动启动 Hammerspoon
hs.autoLaunch(true)
