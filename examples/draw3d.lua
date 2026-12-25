-- 将本文件内容复制到你的主脚本，在主窗口开启自车前方的 3D 调试标记。
-- 在 manifest.ini 新增 [RENDER_CALLBACKS]，下方写 TRANSPARENT = Draw3D。
-- 修改 distanceAhead 调整距离，也可以用自己的世界坐标替换 marker。
local enabled = false
local distanceAhead = 5

function script.windowMain(dt)
  if ui.checkbox('显示车前调试球', enabled) then
    enabled = not enabled
  end
end

function script.Draw3D(dt)
  if not enabled then return end
  local car = ac.getCar(0)
  if not car then return end

  -- 从自车位置沿车头方向前移，再沿车顶方向抬高半米。距离和半径均以米计。
  local marker = car.position + car.look * distanceAhead + car.up * 0.5
  render.debugSphere(marker, 0.25)
end
