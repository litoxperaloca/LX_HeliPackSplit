-- LX_HeliPackSplit: reemplaza este archivo de Heli Pack por un cargador que
-- lee el ORIGINAL instalado, le aplica los cambios de pantalla dividida y
-- mando en memoria, y lo ejecuta. Si Heli Pack cambia y un fragmento deja de
-- coincidir, ese parche se omite con aviso en console.txt y el original sigue
-- funcionando igual.
--
-- Heli Pack son cinco copias del mismo codigo, una por helicoptero. Este
-- archivo es el de UH60BH; los otros cuatro llevan los mismos parches.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/UH60BH/HUD.lua", {
    { id = "panel_medido_en_su_mitad", count = 1,
      find = [=[    local sw, sh = core:getScreenWidth(), core:getScreenHeight()]=],
      repl = [=[    local sw, sh
    L.lxLeft, L.lxTop, sw, sh = LXHP.viewport(HUD.lxPilot)]=] },
    { id = "panel_en_su_mitad", count = 1,
      find = [=[    self:setX(max(0, floor((L.sw - L.W) / 2)))
    self:setY(L.sh - L.H - floor(10 * L.u + 0.5))]=],
      repl = [=[    self:setX(L.lxLeft + max(0, floor((L.sw - L.W) / 2)))
    self:setY(L.lxTop + L.sh - L.H - floor(10 * L.u + 0.5))]=] },
    { id = "aviso_en_su_mitad", count = 1,
      find = [=[    local x = floor((L.sw - w) / 2)]=],
      repl = [=[    local x = L.lxLeft + floor((L.sw - w) / 2)]=] },
    { id = "zoom_del_piloto", count = 1,
      find = [=[core:getZoom(0)]=],
      repl = [=[core:getZoom(HUD.lxNum or 0)]=] },
    { id = "zoom_del_piloto_alejar", count = 1,
      find = [=[core:doZoomScroll(0, 1)]=],
      repl = [=[core:doZoomScroll(HUD.lxNum or 0, 1)]=] },
    { id = "zoom_del_piloto_volver", count = 1,
      find = [=[core:doZoomScroll(0, -1)]=],
      repl = [=[core:doZoomScroll(HUD.lxNum or 0, -1)]=] },
    { id = "tablero_del_piloto", count = 1,
      find = [=[getPlayerVehicleDashboard(0)]=],
      repl = [=[getPlayerVehicleDashboard(HUD.lxNum or 0)]=] },
    { id = "panel_para_quien_pilotea", count = 1,
      find = [=[    local p = getSpecificPlayer(0)
    local v = p and p:getVehicle()
    local pilot = v ~= nil and UH60BH.isAircraft(v) and v:isDriver(p) and R.current() ~= nil
]=],
      repl = [=[    local p, v = LXHP.pilotIn(UH60BH.isAircraft)
    local pilot = v ~= nil and v:isDriver(p) and R.current() ~= nil
    if pilot then LXHP.hudOwner(HUD, p) end
]=] },
})
