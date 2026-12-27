--[[
    LX_HeliPackSplit - armas de los tres helicopteros que las tienen (UH60BH, AH64AP, OH58KW).

    LO QUE PASABA
    El gatillo del mando ya se leia, pero no le servia al jugador 2: el Weapons.lua original
    pregunta por el piloto con getSpecificPlayer(0), y si pilotea el 2 no hay piloto y no dispara
    nadie. Ademas la mira es el raton, y las cuentas de pantalla usan la camara del jugador 1.

    LO QUE HACE ESTO
      1. El piloto es quien maneja, sea el jugador que sea.
      2. La mira, el zoom y lo que se ve salen de la camara de ese jugador.
      3. Con mando no hay raton: se apunta con la nariz, al zombi mas cercano a la linea de vuelo
         (es la punteria que Heli Pack ya trae para las vistas 3D sin cursor).
      4. La barra, la R y el clic son del jugador 1: no disparan el helicoptero del otro.

    Los tres archivos son copias, asi que los parches se escriben una sola vez aca.
]]
require "LXHP_Core"

-- id: la tabla global del helicoptero. fireKey / reloadKey: como nombra esa copia sus teclas.
function LXHP.weaponPatches(id, fireKey, reloadKey)
    local function own(text)
        return (string.gsub(string.gsub(string.gsub(text, "HELI", id), "FIREKEY", fireKey), "LOADKEY", reloadKey))
    end
    local patches = {
        { id = "piloto_de_cualquier_jugador", count = 1,
          find = [=[    local player = getSpecificPlayer(0)
    if not player then return nil, nil end
    local vehicle = player:getVehicle()
    if not vehicle or not HELI.isAircraft(vehicle) or not vehicle:isDriver(player) then return nil, nil end
    return player, vehicle]=],
          repl = [=[    local player, vehicle = LXHP.pilotIn(HELI.isAircraft)
    if not player or not vehicle or not vehicle:isDriver(player) then return nil, nil end
    W.lxNum = LXHP.numOf(player) or 0
    return player, vehicle]=] },

        -- la camara de quien pilotea
        { id = "camara_del_piloto_a_mundo_x", count = 1, find = [=[screenToIsoX(0, ]=], repl = [=[screenToIsoX(W.lxNum or 0, ]=] },
        { id = "camara_del_piloto_a_mundo_y", count = 1, find = [=[screenToIsoY(0, ]=], repl = [=[screenToIsoY(W.lxNum or 0, ]=] },
        { id = "camara_del_piloto_a_pantalla_x", count = 3, find = [=[isoToScreenX(0, ]=], repl = [=[isoToScreenX(W.lxNum or 0, ]=] },
        { id = "camara_del_piloto_a_pantalla_y", count = 3, find = [=[isoToScreenY(0, ]=], repl = [=[isoToScreenY(W.lxNum or 0, ]=] },
        { id = "zoom_del_piloto", count = 1, find = [=[getZoom(0)]=], repl = [=[getZoom(W.lxNum or 0)]=] },
        { id = "lo_que_ve_el_piloto", count = 1, find = [=[z:getAlpha(0)]=], repl = [=[z:getAlpha(W.lxNum or 0)]=] },
        { id = "lo_que_ve_el_piloto_3d", count = 1, find = [=[z:getTargetAlpha(0)]=], repl = [=[z:getTargetAlpha(W.lxNum or 0)]=] },

        -- la mira
        { id = "mira_del_piloto", count = 1,
          find = [=[        ax, ay = toGround(getMouseX(), getMouseY(), 0)]=],
          repl = [=[        local lxX, lxY = (W.lxCursor or LXHP.mouse)()
        ax, ay = toGround(lxX, lxY, 0)]=] },
        { id = "mira_del_piloto_edificios", count = 1,
          find = [=[local sx, sy = getMouseX(), getMouseY()]=], repl = [=[local sx, sy = (W.lxCursor or LXHP.mouse)()]=] },
        { id = "mira_del_piloto_altura", count = 1,
          find = [=[local mx, my = getMouseX(), getMouseY()]=], repl = [=[local mx, my = (W.lxCursor or LXHP.mouse)()]=] },
        { id = "nariz_desde_otro_punto", count = 1,
          find = [=[function NOSE.aim(vehicle)
    local fx, fy = forwardVector(vehicle)
    if not fx then return nil end
    local vx, vy = num(vehicle:getX()), num(vehicle:getY())]=],
          repl = [=[function NOSE.aim(vehicle, lxOx, lxOy)
    local fx, fy = forwardVector(vehicle)
    if not fx then return nil end
    local vx, vy = lxOx or num(vehicle:getX()), lxOy or num(vehicle:getY())]=] },
        { id = "nariz_dice_a_quien", count = 1,
          find = [=[    if best then return best.x, best.y, vx, vy end]=],
          repl = [=[    if best then return best.x, best.y, vx, vy, best.z end]=] },
        -- Se mide desde donde el helicoptero SE DIBUJA (en altura esta varias casillas mas arriba en
        -- la pantalla), igual que el alcance de la mira del raton. El zombi se busca 10 veces por
        -- segundo y se sigue en cada cuadro.
        { id = "mira_con_mando", count = 1,
          find = [=[W._noseAim = function(vehicle) return NOSE.aim(vehicle) end]=],
          repl = [=[W._noseAim = function(vehicle) return NOSE.aim(vehicle) end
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
end]=] },

        -- quien dispara con que
        { id = "disparar_con_el_gatillo", count = 1,
          find = [=[    if not vehicle or HELI.typing() or not (gunsHeld or isKeyDown(FIREKEY)) then return end]=],
          repl = [=[    if not vehicle or HELI.typing() or not (gunsHeld or (LXHP.hasKeys(player) and isKeyDown(FIREKEY))
        or LXHP.button(player, "fire")) then return end]=] },
        { id = "recargar_es_del_teclado", count = 1,
          find = [=[    if W.off or key ~= LOADKEY or HELI.typing() then return end]=],
          repl = [=[    if W.off or key ~= LOADKEY or HELI.typing() or not LXHP.hasKeys((pilot())) then return end]=] },
        { id = "clic_es_del_raton", count = 1,
          find = [=[    if not vehicle then return end
    if currentView() == "none" then]=],
          repl = [=[    if not vehicle or not LXHP.hasKeys(player) then return end
    if currentView() == "none" then]=] },
    }
    for _, p in ipairs(patches) do p.find, p.repl = own(p.find), own(p.repl) end
    return patches
end
