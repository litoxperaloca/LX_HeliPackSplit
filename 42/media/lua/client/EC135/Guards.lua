-- LX_HeliPackSplit: lee el ORIGINAL de Heli Pack instalado
-- (media/lua/client/EC135/Guards.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_helipack_split.py: no editar a mano.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/EC135/Guards.lua", {
    {
        id = "arrancar_motor_con_mando",
        count = 1,
        find = [=[
local function wStart()
    local p = getSpecificPlayer(0)
    local down = p ~= nil and not EC135.typing() and forwardDown()]=],
        repl = [=[
local function wStart()
    local p = LXHP.pilotIn(EC135.isAircraft) or getSpecificPlayer(0)
    -- el teclado es del jugador 1; los demas arrancan con A de su mando
    local down = p ~= nil and not EC135.typing()
        and ((LXHP.numOf(p) == 0 and forwardDown()) or LXHP.button(p, "start"))]=],
    },
    {
        id = "menu_radial_del_piloto",
        count = 1,
        find = [=[
    if inside and v:isDriver(player) and not v:isEngineWorking() then
        local reasons = faultReasons(v)]=],
        repl = [=[
    if inside and v:isDriver(player) then LXHP.pilotSlices(menu, player, v, EC135, "EC135") end
    if inside and v:isDriver(player) and not v:isEngineWorking() then
        local reasons = faultReasons(v)]=],
    },
})
