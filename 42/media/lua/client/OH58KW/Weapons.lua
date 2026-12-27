-- LX_HeliPackSplit: reemplaza este archivo de Heli Pack por un cargador que
-- lee el ORIGINAL instalado, le aplica los cambios de pantalla dividida y
-- mando en memoria, y lo ejecuta. Si Heli Pack cambia y un fragmento deja de
-- coincidir, ese parche se omite con aviso en console.txt y el original sigue
-- funcionando igual.
--
-- Solo tres helicopteros tienen armas y sus Weapons.lua son copias: los parches estan
-- una sola vez en LXHP_Weapons.lua.
require "LXHP_Weapons"

return LXHP.LoadPatched("media/lua/client/OH58KW/Weapons.lua", LXHP.weaponPatches("OH58KW", "fireKey()", "reloadKey()"))
