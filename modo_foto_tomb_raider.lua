--[[
MODO FOTO para Tomb Raider (1996) en BizHawk · PHOTO MODE for Tomb Raider (1996) in BizHawk
LudoAnálisis Crucial · licencia MIT (ver LICENSE)

Congela el mundo y suelta la cámara: puedes moverla por el nivel, hacer fotos y grabar vídeo. Vuelves a pulsar y la
partida sigue donde estaba.
Versiones compatibles (se detectan solas):
  · PlayStation      Tomb Raider (USA) (Rev 1)
  · Sega Saturn      Tomb Raider (USA) — el original de 1996
  · Sega Saturn      Tomb Raider Saturn Remix («Engineering Sample 1»)
Cómo se usa: carga el juego en BizHawk, abre Herramientas → Consola Lua (Tools → Lua Console), abre este archivo y,
ya jugando, pulsa C (o L2+R2 en PlayStation, Z+C en Saturn). Todo en el README.md.

Cómo funciona, en corto: el script cambia unas pocas instrucciones del juego en la memoria para que el bucle que
mueve a Lara, a los enemigos y a la cámara deje de correr, pero el juego siga dibujando cada fotograma con la cámara
que escribimos nosotros. Antes de tocar nada comprueba que cada instrucción es la esperada: con otra versión del
disco no parchea. Al volver (o al parar el script) devuelve el código original.
]]

local IDIOMA = "es"   -- "es" o "en"

-- Lo que sale en la pantalla del emulador va sin tildes ni símbolos: la letra de BizHawk no los tiene.
local TXT = {
  es = {
    jugar = "C (o %s a la vez): modo foto",
    no_se_puede = "Aqui no se puede: %s",
    sin_version = "no reconozco esta version del juego (otro disco, menu o carga?)",
    en_marcha = "Partida en marcha",
    foto = "Foto %d",
    grabando = "   [GRABANDO video %d]",
    video_ok = "Video %d guardado (%d fotogramas)",
    volver = "C (o %s): volver a jugar",
    teclado = "Teclado: W S avanzar | A D de lado | flechas girar y mirar | R F subir/bajar\n" ..
              "         Mayus rapido | Ctrl lento | P foto | V video",
    carpeta = "Fotos y videos en: %s",
    otro_sistema = "Este script es para Tomb Raider de PlayStation o Saturn",
  },
  en = {
    jugar = "C (or %s together): photo mode",
    no_se_puede = "Not here: %s",
    sin_version = "unknown version of the game (another disc, menu or loading?)",
    en_marcha = "Back to the game",
    foto = "Photo %d",
    grabando = "   [RECORDING video %d]",
    video_ok = "Video %d saved (%d frames)",
    volver = "C (or %s): back to the game",
    teclado = "Keyboard: W S move | A D strafe | arrows turn and look | R F up/down\n" ..
              "          Shift fast | Ctrl slow | P photo | V video",
    carpeta = "Photos and videos in: %s",
    otro_sistema = "This script is for Tomb Raider on PlayStation or Saturn",
  },
}
local T = TXT[IDIOMA] or TXT.es

-- ===================================================================================== VERSIONES DEL JUEGO
-- Cada versión: dónde vive la cámara, qué se parchea para congelar y el mando.
-- En las tres, la y crece hacia abajo y 1024 unidades = una casilla del mapa.

local MANDO_SATURN = {adelante = "P1 Up", atras = "P1 Down", izquierda = "P1 Left", derecha = "P1 Right",
                      lado_izq = "P1 L", lado_der = "P1 R", sube = "P1 Y", baja = "P1 B",
                      mira_arriba = "P1 X", mira_abajo = "P1 A", rapido = "P1 Z", lento = "P1 C", foto = "P1 Start",
                      grabar = "-"}
local AYUDA_SATURN = {
  es = "Mando: cruceta avanzar/girar | L R de lado | Y B subir/bajar\n" ..
       "       X A mirar arriba/abajo | Z rapido | C lento | Start foto",
  en = "Pad: D-pad move/turn | L R strafe | Y B up/down\n" ..
       "     X A look up/down | Z fast | C slow | Start photo",
}

local function version_ps1()
  -- PlayStation (USA) (Rev 1). Cámara en la RAM principal: posición 0x89C34, objetivo 0x89C44 (int32 little-endian).
  -- Congelar: en el bucle principal, «jal ControlPhase» pasa a «jal CalculateCamera» (y s1 = 0 para que el bucle
  -- siga), y se anulan las 46 escrituras con las que CalculateCamera recoloca la cámara detrás de Lara.
  local M = {nombre = "Tomb Raider (PlayStation)", ram = "MainRAM", cambio = "L2+R2"}
  local POS, OBJ = 0x89C34, 0x89C44
  local BUCLE = {{0x28048, 0x0C007B0C, 0x0C006CF5},
                 {0x28054, 0x00408821, 0x00008821}}
  local NOP = {
    {0x196B0, 0xAC259C44}, {0x196CC, 0xAC239C48}, {0x196D8, 0xAC229C4C}, {0x196E8, 0xAC229C3C}, {0x19710, 0xAC239C38},
    {0x19814, 0xAC269C3C}, {0x1985C, 0xAC259C38}, {0x199B4, 0xAC229C38}, {0x199BC, 0xAC239C48}, {0x19A20, 0xAC259C48},
    {0x19A7C, 0xAC249C38}, {0x19A84, 0xAC259C48}, {0x19AEC, 0xAC249C3C}, {0x19AF4, 0xAC259C4C}, {0x1ADEC, 0xAC229C4C},
    {0x1ADF8, 0xAC229C44}, {0x1AFC0, 0xAC229C4C}, {0x1AFCC, 0xAC229C44}, {0x1B094, 0xAC229C4C}, {0x1B0F4, 0xAC309C44},
    {0x1B164, 0xAC229C44}, {0x1B170, 0xAC229C4C}, {0x1B19C, 0xAC239C48}, {0x1B2C8, 0xAC279C4C}, {0x1B2D4, 0xAC269C44},
    {0x1B724, 0xAC349C48}, {0x1B754, 0xAC229C48}, {0x1B7BC, 0xAC229C44}, {0x1B7C8, 0xAC229C4C}, {0x1B810, 0xAC229C4C},
    {0x1B83C, 0xAC229C44}, {0x1B860, 0xAC349C48}, {0x1B8A4, 0xAC229C48}, {0x1BB5C, 0xAC229C34}, {0x1BB68, 0xAC229C3C},
    {0x1BB88, 0xAC229C34}, {0x1BB94, 0xAC229C3C}, {0x1C1CC, 0xAC229C34}, {0x1C1D8, 0xAC229C38}, {0x1C1E4, 0xAC229C3C},
    {0x1C430, 0xAC239C38}, {0x1C444, 0xAC329C48}, {0x1C458, 0xAC239C44}, {0x1C46C, 0xAC229C4C}, {0x1C480, 0xAC259C34},
    {0x1C498, 0xAC269C3C}}
  M.botones = {adelante = "P1 D-Pad Up", atras = "P1 D-Pad Down", izquierda = "P1 D-Pad Left",
               derecha = "P1 D-Pad Right", lado_izq = "P1 L1", lado_der = "P1 R1", sube = "P1 △", baja = "P1 X",
               mira_arriba = "P1 □", mira_abajo = "P1 ○", rapido = "P1 R2", lento = "P1 L2", foto = "P1 Start",
               grabar = "P1 Select"}
  M.ayuda = {
    es = "Mando: cruceta avanzar/girar | L1 R1 de lado | Triangulo X subir/bajar\n" ..
         "       Cuadrado Circulo mirar arriba/abajo | R2 rapido | L2 lento\n" ..
         "       Start foto | Select video",
    en = "Pad: D-pad move/turn | L1 R1 strafe | Triangle X up/down\n" ..
         "     Square Circle look up/down | R2 fast | L2 slow\n" ..
         "     Start photo | Select video",
  }
  local function u32(d) return memory.read_u32_le(d, M.ram) end
  local function s32(d) return memory.read_s32_le(d, M.ram) end
  local function w32(d, v) memory.write_s32_le(d, math.floor(v + 0.5), M.ram) end

  function M.comprobar()
    for _, p in ipairs(BUCLE) do
      local v = u32(p[1])
      if v ~= p[2] and v ~= p[3] then return false end
    end
    for _, p in ipairs(NOP) do
      local v = u32(p[1])
      if v ~= p[2] and v ~= 0 then return false end
    end
    return true
  end
  function M.leer()
    return {s32(POS), s32(POS + 4), s32(POS + 8)}, {s32(OBJ), s32(OBJ + 4), s32(OBJ + 8)}
  end
  function M.congelar()
    for _, p in ipairs(BUCLE) do memory.write_u32_le(p[1], p[3], M.ram) end
    for _, p in ipairs(NOP) do memory.write_u32_le(p[1], 0, M.ram) end
  end
  function M.descongelar()
    for _, p in ipairs(BUCLE) do memory.write_u32_le(p[1], p[2], M.ram) end
    for _, p in ipairs(NOP) do memory.write_u32_le(p[1], p[2], M.ram) end
  end
  function M.poner(P, O)
    for k = 1, 3 do w32(POS + (k - 1) * 4, P[k]); w32(OBJ + (k - 1) * 4, O[k]) end
  end
  return M
end

local function version_saturn_1996()
  -- Saturn (USA), el original de Core Design. Misma estructura de cámara que en PS1, en la Work RAM High
  -- (big-endian): posición 0x06074D70, objetivo 0x06074D80. Congelar: el bucle de control (ControlPhase, 0x0600F66C)
  -- se cambia por un trocito que llama a GetFloor (para que la sala siga a la cámara) y a LookAt con nuestra cámara.
  local M = {nombre = "Tomb Raider (Saturn, 1996)", ram = "Work Ram High", cambio = "Z+C",
             botones = MANDO_SATURN, ayuda = AYUDA_SATURN}
  local POS, OBJ, PASO = 0x74D70, 0x74D80, 0xF66C
  local ORIGINAL = {0x2F86, 0x2F96, 0x2FA6, 0x2FB6, 0x2FE6, 0x4F22, 0x7FFC, 0x6EF3, 0xE10A, 0x3417, 0x8F01, 0x6B53,
                    0x6413, 0xD13C, 0x6112, 0x0417, 0xD33B, 0x6132, 0x021A, 0x312C, 0x4111, 0x8D02, 0x2312, 0xA0D8,
                    0x0009, 0xDA38, 0xD938, 0xD139, 0x6112, 0x2118, 0x8D02, 0xE001, 0xA0D0, 0x0009, 0xD136, 0x410B}
  local TROZO = {0x4F22, 0x2F86, 0xD80D, 0x6482, 0x5581, 0x5682, 0x6783, 0x770C, 0xD00B, 0x400B, 0x0009,
                 0xE100, 0x2F16, 0x5186, 0x2F16, 0x5185, 0x2F16, 0x6482, 0x5581, 0x5682, 0x5784, 0xD006, 0x400B, 0x0009,
                 0x7F0C, 0x68F6, 0x4F26, 0x000B, 0xE000, 0x0009,
                 0x0607, 0x4D70, 0x0600, 0xFCC8, 0x0603, 0xC97C}   -- + direcciones: cámara, GetFloor y LookAt
  local FIRMAS = {{0x3C97C, {0x2F86, 0x2F96, 0x2FA6, 0x2FB6, 0x2FE6, 0x4F22, 0x7FE8, 0x6EF3, 0x6943, 0x6A53}},
                  {0xFCC8, {0x2F86, 0x2F96, 0x2FA6, 0x2FB6, 0x2FC6, 0x2FD6, 0x2FE6, 0x4F22, 0x6EF3, 0x6C43}}}
  local function r16(d) return memory.read_u16_be(d, M.ram) end
  local function s32(d) return memory.read_s32_be(d, M.ram) end

  function M.comprobar()
    for _, f in ipairs(FIRMAS) do
      for i, w in ipairs(f[2]) do
        if r16(f[1] + (i - 1) * 2) ~= w then return false end
      end
    end
    local es_original, es_trozo = true, true
    for i = 1, #ORIGINAL do
      local v = r16(PASO + (i - 1) * 2)
      if v ~= ORIGINAL[i] then es_original = false end
      if v ~= TROZO[i] then es_trozo = false end
    end
    if not (es_original or es_trozo) then return false end
    return not (s32(POS) == 0 and s32(POS + 8) == 0)
  end
  function M.leer()
    return {s32(POS), s32(POS + 4), s32(POS + 8)}, {s32(OBJ), s32(OBJ + 4), s32(OBJ + 8)}
  end
  function M.congelar()
    for i, w in ipairs(TROZO) do memory.write_u16_be(PASO + (i - 1) * 2, w, M.ram) end
  end
  function M.descongelar()
    for i, w in ipairs(ORIGINAL) do memory.write_u16_be(PASO + (i - 1) * 2, w, M.ram) end
  end
  function M.poner(P, O)
    for k = 1, 3 do
      memory.write_s32_be(POS + (k - 1) * 4, math.floor(P[k] + 0.5), M.ram)
      memory.write_s32_be(OBJ + (k - 1) * 4, math.floor(O[k] + 0.5), M.ram)
    end
  end
  return M
end

local function version_saturn_remix()
  -- Tomb Raider Saturn Remix («Engineering Sample 1»), con su propio motor. La cámara es un objeto en la Work RAM High:
  -- posición 0x06062E70, objetivo 0x06062E80 y dos ángulos de 16 bits (inclinación 0x06062E96, giro 0x06062E98).
  -- La vista la hace LookAt (0x060309F8) con la posición y los ángulos. Congelar: las primeras instrucciones del paso
  -- que mueve todos los objetos (0x0602B5AC) se cambian por un trocito que llama a LookAt con nuestra cámara.
  local M = {nombre = "Tomb Raider Saturn Remix", ram = "Work Ram High", cambio = "Z+C",
             botones = MANDO_SATURN, ayuda = AYUDA_SATURN}
  local POS, INCL, GIRO, PASO = 0x62E70, 0x62E96, 0x62E98, 0x2B5AC
  local ORIGINAL = {0x2F86, 0xD112, 0x4F22, 0x6412, 0x2448, 0x8F0A, 0x6143, 0xD010, 0x400B, 0x0009, 0x2008, 0x8911}
  local TROZO = {0xD403, 0x6043, 0x7026, 0x6505, 0x6601, 0xD102, 0x412B, 0x0009,
                 0x0606, 0x2E70, 0x0603, 0x09F8}   -- + direcciones: cámara y LookAt
  local LOOKAT = {0x309F8, 0x6053}
  local U = 65536 / (2 * math.pi)
  local function r16(d) return memory.read_u16_be(d, M.ram) end
  local function s16(d) return memory.read_s16_be(d, M.ram) end
  local function s32(d) return memory.read_s32_be(d, M.ram) end

  function M.comprobar()
    if r16(LOOKAT[1]) ~= LOOKAT[2] then return false end
    local es_original, es_trozo = true, true
    for i = 1, #ORIGINAL do
      local v = r16(PASO + (i - 1) * 2)
      if v ~= ORIGINAL[i] then es_original = false end
      if v ~= TROZO[i] then es_trozo = false end
    end
    if not (es_original or es_trozo) then return false end
    return not (s32(POS) == 0 and s32(POS + 8) == 0)
  end
  function M.leer()
    local p = {s32(POS), s32(POS + 4), s32(POS + 8)}
    local g, i = s16(GIRO) / U, s16(INCL) / U
    local c = math.cos(i)
    return p, {p[1] + math.sin(g) * c * 2048, p[2] - math.sin(i) * 2048, p[3] + math.cos(g) * c * 2048}
  end
  function M.congelar()
    for i, w in ipairs(TROZO) do memory.write_u16_be(PASO + (i - 1) * 2, w, M.ram) end
  end
  function M.descongelar()
    for i, w in ipairs(ORIGINAL) do memory.write_u16_be(PASO + (i - 1) * 2, w, M.ram) end
  end
  local function ang(v) return math.floor(v * U + 0.5) & 0xFFFF end
  function M.poner(P, O)
    local dx, dy, dz = O[1] - P[1], O[2] - P[2], O[3] - P[3]
    for k = 1, 3 do
      memory.write_s32_be(POS + (k - 1) * 4, math.floor(P[k] + 0.5), M.ram)
      memory.write_s32_be(POS + 16 + (k - 1) * 4, math.floor(O[k] + 0.5), M.ram)
    end
    memory.write_u16_be(GIRO, ang(math.atan(dx, dz)), M.ram)
    memory.write_u16_be(INCL, ang(math.atan(-dy, math.sqrt(dx * dx + dz * dz))), M.ram)
  end
  return M
end

local VERSIONES = {PSX = {version_ps1}, SAT = {version_saturn_remix, version_saturn_1996}}

-- ===================================================================================== CARPETA DE SALIDA
local DIR = (debug.getinfo(1, "S").source:sub(2):match("^(.*)[/\\]") or "."):gsub("\\", "/")
local SAL = DIR .. "/modo_foto/" .. os.date("%Y-%m-%d_%H%M%S")
local WINDOWS = package.config:sub(1, 1) == "\\"
local function mkdir(ruta)
  if WINDOWS then os.execute('mkdir "' .. ruta:gsub("/", "\\") .. '" 2>nul')
  else os.execute('mkdir -p "' .. ruta .. '" 2>/dev/null') end
end
local carpeta_hecha = false
local function carpeta()
  if not carpeta_hecha then
    mkdir(SAL)
    carpeta_hecha = true
    print(string.format(T.carpeta, SAL))
  end
  return SAL
end
local function existe(ruta)
  local f = io.open(ruta, "r")
  if f then f:close(); return true end
  return false
end

-- ===================================================================================== CÁMARA LIBRE
local sis = emu.getsystemid()
if not VERSIONES[sis] then
  print(T.otro_sistema .. " (" .. tostring(sis) .. ")")
  gui.addmessage(T.otro_sistema)
  return
end

local M                       -- la versión detectada (al pulsar C la primera vez)
local congelado = false
local P, giro, incl           -- posición, giro e inclinación (radianes) de nuestra cámara
local function e(v) return math.floor(v + 0.5) end

local function detectar()
  for _, crear in ipairs(VERSIONES[sis]) do
    local m = crear()
    if m.comprobar() then return m end
  end
  return nil
end

local function tomar_camara()   -- la cámara libre arranca donde estaba la del juego
  local p, t = M.leer()
  local dx, dy, dz = t[1] - p[1], t[2] - p[2], t[3] - p[3]
  P = {p[1], p[2], p[3]}
  giro = math.atan(dx, dz)
  incl = math.atan(-dy, math.sqrt(dx * dx + dz * dz))
end
local function objetivo()
  local c = math.cos(incl)
  return {P[1] + math.sin(giro) * c * 2048, P[2] - math.sin(incl) * 2048, P[3] + math.cos(giro) * c * 2048}
end
local function linea_cam()
  return string.format("x %d y %d z %d giro %.1f incl %.1f", e(P[1]), e(P[2]), e(P[3]), math.deg(giro), math.deg(incl))
end

-- teclado (nombres de input.get() de BizHawk)
local TECLADO = {adelante = {"W"}, atras = {"S"}, lado_izq = {"A"}, lado_der = {"D"},
                 izquierda = {"Left"}, derecha = {"Right"}, mira_arriba = {"Up"}, mira_abajo = {"Down"},
                 sube = {"R", "E"}, baja = {"F", "Q"}, foto = {"P"}, grabar = {"V"}}

-- pruebas automáticas: si antes de cargar este archivo hay una tabla global MODO_FOTO_PRUEBA con `guion` (lista de
-- fotogramas; cada uno, acciones separadas por comas: «cambiar», «adelante», «foto»…), se usa en vez del mando
local guion = MODO_FOTO_PRUEBA and MODO_FOTO_PRUEBA.guion

-- lo pulsado este fotograma, como acciones: {adelante = true, foto = true, …}
local function acciones()
  local a = {}
  if guion then
    local f = table.remove(guion, 1)
    if not f then return nil end
    for nombre in f:gmatch("[^,]+") do a[nombre] = true end
    return a
  end
  local k = input.get() or {}
  for accion, teclas in pairs(TECLADO) do
    for _, tecla in ipairs(teclas) do if k[tecla] then a[accion] = true end end
  end
  for nombre, _ in pairs(k) do
    if nombre:find("Shift") then a.rapido = true end
    if nombre:find("Ctrl") or nombre:find("Control") then a.lento = true end
  end
  if k.C then a.cambiar = true end
  local mando = {}
  for _, f in ipairs({joypad.getimmediate, joypad.get}) do
    local ok, r = pcall(f)
    if ok and type(r) == "table" then
      for b, v in pairs(r) do if v == true then mando[b] = true end end
    end
  end
  local botones = (M and M.botones) or (sis == "PSX" and version_ps1().botones) or MANDO_SATURN
  for accion, boton in pairs(botones) do
    if mando[boton] then a[accion] = true end
  end
  if a.rapido and a.lento and (mando[botones.rapido] and mando[botones.lento]) then a.cambiar = true end
  return a
end

local antes = {}
local function recien(a, k)    -- pulsado este fotograma y no en el anterior
  local r = a[k] and not antes[k]
  return r
end

local video, n_video, f_video, cuadro = nil, nil, nil, 0
local function siguiente(patron)
  local n = 1
  while existe(string.format(patron, n)) or existe(string.format(patron, n) .. "/camara.txt") do n = n + 1 end
  return n
end
local function parar_video()
  if video then
    f_video:close(); f_video = nil
    gui.addmessage(string.format(T.video_ok, n_video, cuadro))
    video = nil
  end
end

local function congelar()
  M = M or detectar()
  if not M or not M.comprobar() then
    gui.addmessage(string.format(T.no_se_puede, T.sin_version))
    return
  end
  tomar_camara()
  M.congelar()
  congelado = true
end
local function soltar()
  parar_video()
  M.descongelar()
  congelado = false
  gui.addmessage(T.en_marcha)
end

local function mover(a)
  local paso, giro_paso = 24, math.rad(1)
  if a.rapido and not a.lento then paso, giro_paso = 96, math.rad(3)
  elseif a.lento and not a.rapido then paso, giro_paso = 6, math.rad(0.25) end
  local function avanzar(ang, d) P[1] = P[1] + math.sin(ang) * d; P[3] = P[3] + math.cos(ang) * d end
  if a.adelante then avanzar(giro, paso) end
  if a.atras then avanzar(giro, -paso) end
  if a.lado_izq then avanzar(giro - math.pi / 2, paso) end
  if a.lado_der then avanzar(giro + math.pi / 2, paso) end
  if a.izquierda then giro = giro - giro_paso end
  if a.derecha then giro = giro + giro_paso end
  if a.sube then P[2] = P[2] - paso end     -- la y crece hacia abajo
  if a.baja then P[2] = P[2] + paso end
  if a.mira_arriba then incl = math.min(incl + giro_paso, math.rad(85)) end
  if a.mira_abajo then incl = math.max(incl - giro_paso, math.rad(-85)) end
  M.poner(P, objetivo())
end

local function tras_fotograma(a)
  if recien(a, "grabar") then
    if video then
      parar_video()
    else
      n_video = siguiente(carpeta() .. "/video_%02d")
      video = string.format("%s/video_%02d", SAL, n_video)
      mkdir(video)
      f_video = io.open(video .. "/camara.txt", "w")
      cuadro = 0
    end
  end
  if video and f_video then
    cuadro = cuadro + 1
    client.screenshot(string.format("%s/%06d.png", video, cuadro))
    f_video:write(cuadro .. "\t" .. linea_cam() .. "\n")
  end
  if recien(a, "foto") then
    local n = siguiente(carpeta() .. "/foto_%02d.png")
    client.screenshot(string.format("%s/foto_%02d.png", SAL, n))
    local f = io.open(SAL .. "/fotos.txt", "a")
    if f then f:write(string.format("foto_%02d\t%s\n", n, linea_cam())); f:close() end
    gui.addmessage(string.format(T.foto, n))
  end
end

-- si se para el script o se cierra BizHawk con la cámara suelta, el juego vuelve a su código original
event.onexit(function()
  if f_video then f_video:close(); f_video = nil end
  if congelado and M then M.descongelar() end
end)

local cambio = (sis == "PSX") and "L2+R2" or "Z+C"
local cartel = 60 * 15        -- el aviso «C: modo foto» se ve los primeros 15 s
while true do
  local a = acciones()
  if not a then break end      -- fin del guion de prueba
  if recien(a, "cambiar") then
    if congelado then soltar() else congelar() end
  end
  if congelado then
    mover(a)
    gui.text(4, 2, string.format("MODO FOTO - %s%s\n%s\n%s\n%s\n%s", M.nombre,
      video and string.format(T.grabando, n_video) or "", T.teclado, M.ayuda[IDIOMA] or M.ayuda.es,
      linea_cam(), string.format(T.volver, M.cambio)), "white", "black")
    emu.frameadvance()
    tras_fotograma(a)
  else
    if cartel > 0 then
      gui.text(4, 2, string.format(T.jugar, cambio), "white", "black")
      cartel = cartel - 1
    end
    emu.frameadvance()
  end
  antes = a
end
if MODO_FOTO_PRUEBA then
  if congelado then soltar() end
  if MODO_FOTO_PRUEBA.al_acabar then MODO_FOTO_PRUEBA.al_acabar(SAL) end
end
