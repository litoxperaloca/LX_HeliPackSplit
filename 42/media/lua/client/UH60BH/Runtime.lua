-- LX_HeliPackSplit: lee el ORIGINAL de Heli Pack instalado
-- (media/lua/client/UH60BH/Runtime.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_helipack_split.py: no editar a mano.
require "LXHP_Core"

return LXHP.LoadPatched("media/lua/client/UH60BH/Runtime.lua", {
    {
        id = "ejes_de_vuelo_con_mando",
        count = 1,
        find = [=[
        u.fwd = keyAxis(Keyboard.KEY_W, Keyboard.KEY_S)
        u.yaw = keyAxis(Keyboard.KEY_D, Keyboard.KEY_A)
        u.strafe = keyAxis(Keyboard.KEY_RIGHT, Keyboard.KEY_LEFT)
        u.vertical = keyAxis(Keyboard.KEY_UP, Keyboard.KEY_DOWN)]=],
        repl = [=[
        u.fwd = LXHP.axis(p, "fwd", Keyboard.KEY_W, Keyboard.KEY_S)
        u.yaw = LXHP.axis(p, "yaw", Keyboard.KEY_D, Keyboard.KEY_A)
        u.strafe = LXHP.axis(p, "strafe", Keyboard.KEY_RIGHT, Keyboard.KEY_LEFT)
        u.vertical = LXHP.axis(p, "vertical", Keyboard.KEY_UP, Keyboard.KEY_DOWN)]=],
    },
    {
        id = "aeronave_de_cualquier_jugador",
        count = 1,
        find = [=[
function R.current()
    local p = getSpecificPlayer(0)
    local v = p and p:getVehicle()
    if not v or not UH60BH.isAircraft(v) then return nil end
    return lookup(v), p, v
end]=],
        repl = [=[
function R.current()
    local p, v = LXHP.pilotIn(UH60BH.isAircraft)
    if not p or not v then return nil end
    return lookup(v), p, v
end]=],
    },
    {
        id = "descubrir_para_cada_jugador",
        count = 1,
        find = [=[
    discover(p, cell, dt)]=],
        repl = [=[
    for _, lxp in ipairs(LXHP.localPlayers()) do discover(lxp, cell, dt) end]=],
    },
    {
        id = "simular_con_su_piloto",
        count = 1,
        find = [=[
        else
            R.update(s, p, cell, dt)
        end]=],
        repl = [=[
        else
            R.update(s, LXHP.driverOf(s.vehicle) or p, cell, dt)
        end]=],
    },
})
