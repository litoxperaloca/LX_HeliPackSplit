-- LX_HeliPackSplit: lee el ORIGINAL de Heli Pack instalado
-- (media/lua/client/OH58KW/Weapons.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_helipack_split.py: no editar a mano.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/OH58KW/Weapons.lua", {
    {
        id = "piloto_de_cualquier_jugador",
        count = 1,
        find = [=[
    local player = getSpecificPlayer(0)
    if not player then return nil, nil end
    local vehicle = player:getVehicle()
    if not vehicle or not OH58KW.isAircraft(vehicle) or not vehicle:isDriver(player) then return nil, nil end
    return player, vehicle]=],
        repl = [=[
    local player, vehicle = LXHP.pilotIn(OH58KW.isAircraft)
    if not player or not vehicle or not vehicle:isDriver(player) then return nil, nil end
    W.lxNum = LXHP.numOf(player) or 0
    return player, vehicle]=],
    },
    {
        id = "camara_del_piloto_a_mundo_x",
        count = 1,
        find = [=[
screenToIsoX(0, ]=],
        repl = [=[
screenToIsoX(W.lxNum or 0, ]=],
    },
    {
        id = "camara_del_piloto_a_mundo_y",
        count = 1,
        find = [=[
screenToIsoY(0, ]=],
        repl = [=[
screenToIsoY(W.lxNum or 0, ]=],
    },
    {
        id = "camara_del_piloto_a_pantalla_x",
        count = 3,
        find = [=[
isoToScreenX(0, ]=],
        repl = [=[
isoToScreenX(W.lxNum or 0, ]=],
    },
    {
        id = "camara_del_piloto_a_pantalla_y",
        count = 3,
        find = [=[
isoToScreenY(0, ]=],
        repl = [=[
isoToScreenY(W.lxNum or 0, ]=],
    },
    {
        id = "zoom_del_piloto",
        count = 1,
        find = [=[
getZoom(0)]=],
        repl = [=[
getZoom(W.lxNum or 0)]=],
    },
    {
        id = "lo_que_ve_el_piloto",
        count = 1,
        find = [=[
z:getAlpha(0)]=],
        repl = [=[
z:getAlpha(W.lxNum or 0)]=],
    },
    {
        id = "lo_que_ve_el_piloto_3d",
        count = 1,
        find = [=[
z:getTargetAlpha(0)]=],
        repl = [=[
z:getTargetAlpha(W.lxNum or 0)]=],
    },
    {
        id = "mira_del_piloto",
        count = 1,
        find = [=[
        ax, ay = toGround(getMouseX(), getMouseY(), 0)]=],
        repl = [=[
        local lxX, lxY = (W.lxCursor or LXHP.mouse)()
        ax, ay = toGround(lxX, lxY, 0)]=],
    },
    {
        id = "mira_del_piloto_edificios",
        count = 1,
        find = [=[
local sx, sy = getMouseX(), getMouseY()]=],
        repl = [=[
local sx, sy = (W.lxCursor or LXHP.mouse)()]=],
    },
    {
        id = "mira_del_piloto_altura",
        count = 1,
        find = [=[
local mx, my = getMouseX(), getMouseY()]=],
        repl = [=[
local mx, my = (W.lxCursor or LXHP.mouse)()]=],
    },
    {
        id = "nariz_desde_otro_punto",
        count = 1,
        find = [=[
function NOSE.aim(vehicle)
    local fx, fy = forwardVector(vehicle)
    if not fx then return nil end
    local vx, vy = num(vehicle:getX()), num(vehicle:getY())]=],
        repl = [=[
function NOSE.aim(vehicle, lxOx, lxOy)
    local fx, fy = forwardVector(vehicle)
    if not fx then return nil end
    local vx, vy = lxOx or num(vehicle:getX()), lxOy or num(vehicle:getY())]=],
    },
    {
        id = "nariz_dice_a_quien",
        count = 1,
        find = [=[
    if best then return best.x, best.y, vx, vy end]=],
        repl = [=[
    if best then return best.x, best.y, vx, vy, best.z end]=],
    },
    {
        id = "mira_con_mando",
        count = 1,
        find = [=[
W._noseAim = function(vehicle) return NOSE.aim(vehicle) end]=],
        repl = [=[
W._noseAim = function(vehicle) return NOSE.aim(vehicle) end
function W.lxCursor()
    local player, vehicle = pilot()
    if not player or not LXHP.aimsWithPad(player) then return LXHP.mouse() end
    local ox, oy, oz = num(vehicle:getX()), num(vehicle:getY()), vehicleZ(vehicle)
    if oz > 0 then
        local sx, sy = toScreen(ox, oy, oz)
        local gx, gy = toGround(sx, sy, 0)
        if gx then ox, oy = gx, gy end
    end
    local now = getTimestampMs()
    if S.lxAimAt == nil or now < S.lxAimAt or now - S.lxAimAt >= 100 then
        local _, _, _, _, zed = NOSE.aim(vehicle, ox, oy)
        S.lxAimAt, S.lxZed = now, zed
    end
    local zed = S.lxZed
    if zed and not zed:isDead() then return toScreen(zed:getX(), zed:getY(), zed:getZ()) end
    local fx, fy = forwardVector(vehicle)
    if not fx then return LXHP.mouse() end
    return toScreen(ox + fx * NOSE_AHEAD_TILES, oy + fy * NOSE_AHEAD_TILES, 0)
end]=],
    },
    {
        id = "disparar_con_el_mando",
        count = 1,
        find = [=[
    if not vehicle or OH58KW.typing() or not (gunsHeld or isKeyDown(fireKey())) then return end]=],
        repl = [=[
    if vehicle and not OH58KW.typing() then LXHP.padWeapons(OH58KW, player, vehicle) end
    if not vehicle or OH58KW.typing() or not (gunsHeld or (LXHP.hasKeys(player) and isKeyDown(fireKey()))
        or LXHP.button(player, "fire")) then return end]=],
    },
    {
        id = "recargar_es_del_teclado",
        count = 1,
        find = [=[
    if W.off or key ~= reloadKey() or OH58KW.typing() then return end]=],
        repl = [=[
    if W.off or key ~= reloadKey() or OH58KW.typing() or not LXHP.hasKeys((pilot())) then return end]=],
    },
    {
        id = "clic_es_del_raton",
        count = 1,
        find = [=[
    if not vehicle then return end
    if currentView() == "none" then]=],
        repl = [=[
    if not vehicle or not LXHP.hasKeys(player) then return end
    if currentView() == "none" then]=],
    },
})
