-- LX_HeliPackSplit: lee el ORIGINAL de Heli Pack instalado
-- (media/lua/client/OH58KW/Nav.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_helipack_split.py: no editar a mano.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/OH58KW/Nav.lua", {
    {
        id = "piloto_de_cualquier_jugador",
        count = 1,
        find = [=[
local function piloting()
    local p = getSpecificPlayer(0)
    local v = p and p:getVehicle()
    return v ~= nil and OH58KW.isAircraft(v) and v:isDriver(p)
end]=],
        repl = [=[
local function piloting()
    local p, v = LXHP.pilotIn(OH58KW.isAircraft)
    -- la tecla es del jugador 1; quien tiene mando usa el menu radial
    return p ~= nil and v ~= nil and v:isDriver(p) and LXHP.hasKeys(p)
end]=],
    },
    {
        id = "mapa_centrado_en_el_piloto",
        count = 1,
        find = [=[
    if N.inner then pcall(function() N.inner:prerenderHack() end) end]=],
        repl = [=[
    if N.inner then
        N.inner.playerNum = LXHP.numOf((LXHP.pilotIn(OH58KW.isAircraft))) or 0
        pcall(function() N.inner:prerenderHack() end)
    end]=],
    },
})
