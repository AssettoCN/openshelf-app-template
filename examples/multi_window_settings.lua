-- 用两个窗口显示当前和最高车速。替换主脚本内容，按 README 修改 manifest.ini。
-- 主窗口加 FLAGS = SETTINGS，绑定 FUNCTION_SETTINGS、FUNCTION_ON_SHOW 和
-- FUNCTION_ON_HIDE，附加窗口 [WINDOW_1] 绑定 FUNCTION_MAIN = windowPeak。
-- 主窗口 ID 用你的插件标识。改 formatSpeed 即可同时调整两个窗口的显示。
local settings = ac.storage{ useMph = false }
local peakKmh = 0
local tracking = false

local function formatSpeed(kmh)
  if settings.useMph then
    return string.format('%.0f mph', kmh / 1.609344)
  end
  return string.format('%.0f km/h', kmh)
end

function script.onShowWindowMain()
  peakKmh = 0
  tracking = true
end

function script.onHideWindowMain()
  tracking = false
end

function script.windowMain(dt)
  local car = ac.getCar(0)
  if not car then return end
  peakKmh = math.max(peakKmh, car.speedKmh)
  ui.text('当前车速 ' .. formatSpeed(car.speedKmh))
end

function script.windowPeak(dt)
  ui.text('最高车速 ' .. formatSpeed(peakKmh))
  ui.text(tracking and '正在记录' or '打开主窗口开始新记录')
end

function script.windowMainSettings(dt)
  if ui.checkbox('使用英里每小时 (mph)', settings.useMph) then
    settings.useMph = not settings.useMph
  end
end
