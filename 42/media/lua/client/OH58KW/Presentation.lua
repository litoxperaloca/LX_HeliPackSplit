-- LX_HeliPackSplit: reemplaza este archivo de Heli Pack por un cargador que
-- lee el ORIGINAL instalado, le aplica los cambios de pantalla dividida y
-- mando en memoria, y lo ejecuta. Si Heli Pack cambia y un fragmento deja de
-- coincidir, ese parche se omite con aviso en console.txt y el original sigue
-- funcionando igual.
--
-- Heli Pack son cinco copias del mismo codigo, una por helicoptero. Este
-- archivo es el de OH58KW; los otros cuatro llevan los mismos parches.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/OH58KW/Presentation.lua", {
    { id = "vista_desde_el_piloto", count = 1,
      find = [=[            pinOne(s, cell, not mp or (p ~= nil and s.vehicle:isDriver(p)), p, index)]=],
      repl = [=[            local lxp = LXHP.driverOf(s.vehicle) or p
            pinOne(s, cell, not mp or (p ~= nil and s.vehicle:isDriver(p)), lxp, LXHP.numOf(lxp) or index)]=] },
})
