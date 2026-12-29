--[[
    LX_HeliPackSplit - nucleo.

    LO QUE ENCONTRE EN HELI PACK
    42.269 lineas de Lua, que son CINCO COPIAS del mismo codigo (una por
    helicoptero: UH60BH, AH64AP, MH6LB, EC135, OH58KW), entre 87% y 98%
    identicas entre si. De sus 94 llamadas a getSpecificPlayer, 76 estan
    clavadas en el jugador 0: el 81%.

    En pantalla dividida eso significa dos cosas, y la segunda es peor:

      1. El jugador 2 no puede volar. R.current() pregunta si el JUGADOR 0
         esta en una aeronave; si el que se subio es el 2, para el mod no hay
         nadie en ningun helicoptero.
      2. Peor: el tick simula CADA aeronave pasando el jugador 0. Si tu hijo
         pilotea, su helicoptero se vuela con TUS controles.

    Y de mando no hay absolutamente nada: cero JoypadState, cero getJoypadData
    en las 42.269 lineas. No es un arreglo, es una funcionalidad nueva.

    LO BUENO: ESTA TODO MUY CONCENTRADO
    El control de vuelo entero son cuatro lineas que pasan por un unico lector
    de ejes (keyAxis). Parcheando ese bloque y la linea del tick que elige al
    piloto se arregla el vuelo Y entra el mando, en los cinco helicopteros.

    ADEMAS EL MANDO QUEDA MEJOR QUE EL TECLADO
    keyAxis devuelve -1, 0 o 1. El modelo de vuelo multiplica por ese valor
    (CLIMB_RATE * u.vertical * ...), asi que acepta intermedios: el stick da
    control proporcional, que el teclado no puede dar.

    Nada de Heli Pack se distribuye ni se pisa: sus archivos se leen de tu
    copia instalada, se parchean en memoria y se ejecutan desde ahi.
]]

LXHP = LXHP or {}

require("LXHP_Patch").install(LXHP, require("LXHP_Target"), "LoadPatched")

-- =====================================================================
-- Jugadores locales y sus asientos
-- =====================================================================
-- Heli Pack pregunta por el piloto decenas de veces por tick (cinco copias, cada una con su panel,
-- su mapa, sus armas...). Quien esta sentado donde se averigua una vez por tick y se guarda aca.

local seats = { count = 0, players = {}, vehicles = {}, drives = {} }
local fresh = false

local function forgetSeats() fresh = false end

local function look()
    if fresh then return end
    local n = 0
    for i = 0, 3 do
        local p = getSpecificPlayer(i)
        if p then
            n = n + 1
            local v = p:getVehicle()
            seats.players[n], seats.vehicles[n] = p, v or false
            seats.drives[n] = v ~= nil and v:isDriver(p) == true
        end
    end
    for i = n + 1, seats.count do seats.players[i], seats.vehicles[i], seats.drives[i] = nil, nil, nil end
    seats.count = n
    fresh = true
end

-- Este archivo carga antes que los de Heli Pack, asi que es el primero en cada tick.
Events.OnTick.Add(forgetSeats)

-- Lista de los jugadores de esta maquina. Es siempre la misma tabla: leerla, no guardarla.
function LXHP.localPlayers()
    look()
    return seats.players
end

function LXHP.numOf(player)
    local n = player and player:getPlayerNum()
    return n and n >= 0 and n <= 3 and n or nil
end

-- El jugador local que conduce ESE vehiculo, si hay alguno.
function LXHP.driverOf(vehicle)
    if vehicle == nil then return nil end
    look()
    for i = 1, seats.count do
        if seats.drives[i] and seats.vehicles[i] == vehicle then return seats.players[i] end
    end
    return nil
end

-- El jugador local que pilotea una aeronave del mod; si nadie pilotea, el primero que
-- vaya sentado en una. Quien maneja va antes: con el jugador 1 de acompanante, el mod
-- lo tomaba a el por piloto y al 2 no le daba panel. isAircraft viene del helicoptero
-- que llama, porque cada copia tiene la suya.
function LXHP.pilotIn(isAircraft)
    look()
    local seated = nil
    for i = 1, seats.count do
        local v = seats.vehicles[i]
        if v and isAircraft(v) then
            if seats.drives[i] then return seats.players[i], v end
            seated = seated or i
        end
    end
    if seated then return seats.players[seated], seats.vehicles[seated] end
    return nil, nil
end

-- De quien es el panel de instrumentos. Se reubica cuando cambia el piloto o cuando la
-- pantalla se divide o se vuelve a unir.
function LXHP.hudOwner(hud, player)
    local n = LXHP.numOf(player) or 0
    local l, t, w, h = LXHP.viewport(player)
    -- cambio de piloto sin bajarse nadie: al anterior se le devuelve el zoom que se le habia alejado
    if hud.lxNum ~= nil and hud.lxNum ~= n and (hud.zoomHeld or 0) > 0 then
        for _ = 1, hud.zoomHeld do getCore():doZoomScroll(hud.lxNum, -1) end
        hud.zoomHeld = 0
    end
    local moved = hud.lxNum ~= n or hud.lxL ~= l or hud.lxT ~= t or hud.lxW ~= w or hud.lxH ~= h
    hud.lxPilot, hud.lxNum = player, n
    if moved then
        hud.lxL, hud.lxT, hud.lxW, hud.lxH = l, t, w, h
        if hud.panel then hud.panel:relayout() end
    end
end

-- =====================================================================
-- Mitad de pantalla
-- =====================================================================

-- Fuera de pantalla dividida es la ventana entera, asi que todo lo que use esto se comporta
-- igual que el original para quien juega solo.
function LXHP.viewport(player)
    local n = LXHP.numOf(player) or 0
    return getPlayerScreenLeft(n), getPlayerScreenTop(n), getPlayerScreenWidth(n), getPlayerScreenHeight(n)
end

-- =====================================================================
-- Mando
-- =====================================================================

-- Mapeo por defecto: el de un helicoptero de verdad.
--   stick izquierdo  Y = colectivo (subir / bajar)     X = pedales (giro)
--   stick derecho    Y = ciclico adelante / atras      X = ciclico lateral
-- Con layout = "juego" se cambia a lo que espera quien viene de un auto:
--   izquierdo Y = adelante / atras, derecho Y = subir / bajar.
-- invertY da vuelta solo subir / bajar. Hasta la 1.1 invertia tambien adelante / atras.
LXHP.cfg = {
    layout   = "helicoptero",
    deadzone = 0.22,   -- los sticks nunca descansan exactamente en cero
    invertY  = false,
}

function LXHP.joypadId(playerNum)
    local data = playerNum and getJoypadData(playerNum)
    return data and data.id or nil
end

-- Zona muerta, reescalando lo que queda para que el recorrido util siga yendo de 0 a 1
-- (si no, el control arranca de golpe en 0.22).
local function trim(v)
    local dz = LXHP.cfg.deadzone
    if v > dz then return math.min(1, (v - dz) / (1 - dz)) end
    if v < -dz then return math.max(-1, (v + dz) / (1 - dz)) end
    return 0
end

--[[
    El eje de vuelo de UN jugador.

    - Si ese jugador tiene mando, manda el stick (analogico).
    - Si no, y es el jugador del teclado, se lee el teclado como siempre.
    - Si no tiene mando y tampoco es el del teclado, no tiene control: es lo
      correcto, no hay con que volar.

    Jugando solo y sin mando el resultado es identico al original.
]]
function LXHP.axis(player, which, posKey, negKey)
    local n = LXHP.numOf(player)
    local id = LXHP.joypadId(n)
    if id then
        if which == "yaw" then return trim(getJoypadMovementAxisX(id)) end
        if which == "strafe" then return trim(getJoypadAimingAxisX(id)) end
        -- en los sticks, Y crece hacia ABAJO
        local left = (which == "vertical") == (LXHP.cfg.layout ~= "juego")
        local value = -trim(left and getJoypadMovementAxisY(id) or getJoypadAimingAxisY(id))
        if which == "vertical" and LXHP.cfg.invertY then return -value end
        return value
    end
    if n ~= nil and n ~= 0 then return 0 end
    return (isKeyDown(posKey) and 1 or 0) - (isKeyDown(negKey) and 1 or 0)
end

-- Botones del mando de ese jugador: arrancar el motor, disparar, tirar un cohete.
function LXHP.button(player, which)
    local id = LXHP.joypadId(LXHP.numOf(player))
    if not id then return false end
    if which == "fire" then return isJoypadRTPressed(id) end
    if which == "rocket" then return isJoypadLTPressed(id) end
    return which == "start" and JoypadButton.A:isDown(id)
end

-- El teclado y el raton son del jugador 1. Sin piloto (nil) deja pasar, para que el original
-- siga dando sus avisos.
function LXHP.hasKeys(player)
    return player == nil or LXHP.numOf(player) == 0
end

function LXHP.mouse()
    return getMouseX(), getMouseY()
end

-- Si ese piloto apunta con la nariz del helicoptero en vez del raton. El jugador 1 con mando
-- vuelve al raton en cuanto lo mueve, como hace el juego en sus ventanas.
function LXHP.aimsWithPad(player)
    local n = LXHP.numOf(player)
    if n == nil then return false end
    if n ~= 0 then return true end
    return LXHP.joypadId(0) ~= nil and not wasMouseActiveMoreRecentlyThanJoypad()
end

-- =====================================================================
-- Armas con mando
-- =====================================================================

-- Corre en cada tick con el piloto ya resuelto. RT dispara (lo resuelve el parche); aca va lo demas:
--   LT               cohete del tipo elegido, solo en vuelo: en tierra LT es el freno. Mantenido, salen
--                    de a uno, con la pausa del original.
--   RT sin balas     recarga, una vez por apretada.
function LXHP.padWeapons(heli, player, vehicle)
    local W = heli.Weapons
    if not LXHP.button(player, "rocket") then
        W.lxNoRockets = nil
    elseif not W.lxNoRockets and heli.Runtime.isAirborne(vehicle) then
        local _, why = W.launch(player, vehicle)
        W.lxNoRockets = why == "empty" or nil
    end
    if not LXHP.button(player, "fire") then
        W.lxReloaded = nil
    elseif W.getRounds() <= 0 and not W.lxReloaded then
        W.lxReloaded = true
        W._reload()
    end
end

local function guarded(W, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then W.fail(err) end
end

-- Lo que en teclado son la R, la K y los botones del panel: al menu radial de quien pilotea con mando.
-- heliId: nombre de la tabla global, que es tambien el prefijo de los iconos de esa copia.
function LXHP.pilotSlices(menu, player, vehicle, heli, heliId)
    if not LXHP.joypadId(LXHP.numOf(player)) then return end
    local W = heli.Weapons
    if W and not W.off then
        menu:addSlice(getText("UI_LXHP_reload"), getTexture("media/ui/FirearmRadial_BulletsIntoFirearm.png"),
            guarded, W, W._reload)
        local fire = W.selected() == "FIRE"
        local current = fire and "FIRE" or "HE"
        menu:addSlice(getText("UI_LXHP_rockets", getText("UI_LXHP_rocket_" .. current), tostring(W.missilesLeft(vehicle, current))),
            getTexture("Item_" .. heliId .. (fire and "_RocketFire" or "_RocketHE")),
            guarded, W, W.select, fire and "HE" or "FIRE")
    end
    if heli.Nav and heli.HUD then
        local shown = heli.Nav.isWanted()
        menu:addSlice(getText(shown and "UI_LXHP_map_hide" or "UI_LXHP_map_show"),
            getTexture("media/ui/Sidebar/48/Map_" .. (shown and "On" or "Off") .. "_48.png"), heli.HUD.press, "MAP", player, vehicle)
    end
end
