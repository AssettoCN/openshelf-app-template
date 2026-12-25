-- 将本文件内容复制到你的主脚本，即可在主窗口切换透明全屏 HUD。
-- 在 manifest.ini 新增 [UI_CALLBACKS]，下方写 IN_GAME = fullscreenUI。
-- 把窗口名 my-lap-tool.hud 换成自己的唯一名称，用 margin 调整右下角边距。
local settings = ac.storage{ showHud = false }
local size = vec2(180, 78)
local margin = vec2(32, 32)
local background = rgbm(0, 0, 0, 0.65)

function script.windowMain(dt)
  if ui.checkbox('显示车速和转速', settings.showHud) then
    settings.showHud = not settings.showHud
  end
end

local function drawHud()
  local car = ac.getCar(0)
  if not car then return end

  ui.drawRectFilled(vec2(), size, background, 8)
  ui.setCursor(vec2(14, 8))
  ui.pushFont(ui.Font.Title)
  ui.text(string.format('%.0f km/h', car.speedKmh))
  ui.popFont()
  ui.setCursor(vec2(14, 46))
  ui.text(string.format('%.0f RPM', car.rpm))
end

function script.fullscreenUI()
  -- 每帧都会调用。关闭时跳过窗口布局和车辆数据读取。
  if not settings.showHud then return end
  local position = ac.getUI().windowSize - size - margin
  ui.transparentWindow('my-lap-tool.hud', position, size, drawHud)
end
