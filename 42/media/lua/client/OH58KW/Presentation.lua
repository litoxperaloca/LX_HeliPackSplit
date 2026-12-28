-- LX_HeliPackSplit: lee el ORIGINAL de Heli Pack instalado
-- (media/lua/client/OH58KW/Presentation.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_helipack_split.py: no editar a mano.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/OH58KW/Presentation.lua", {
    {
        id = "vista_desde_el_piloto",
        count = 1,
        find = [=[
            pinOne(s, cell, not mp or (p ~= nil and s.vehicle:isDriver(p)), p, index)]=],
        repl = [=[
            local lxp = LXHP.driverOf(s.vehicle) or p
            pinOne(s, cell, not mp or (p ~= nil and s.vehicle:isDriver(p)), lxp, LXHP.numOf(lxp) or index)]=],
    },
})
