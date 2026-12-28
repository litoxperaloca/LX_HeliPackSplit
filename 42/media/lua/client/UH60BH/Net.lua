-- LX_HeliPackSplit: lee el ORIGINAL de Heli Pack instalado
-- (media/lua/client/UH60BH/Net.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_helipack_split.py: no editar a mano.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/UH60BH/Net.lua", {
    {
        id = "reporte_de_cualquier_piloto_local",
        count = 1,
        find = [=[
    local p = getSpecificPlayer(0)
    if p and s.vehicle:isDriver(p) then return end]=],
        repl = [=[
    if LXHP.driverOf(s.vehicle) ~= nil then return end]=],
    },
})
