-- ============================================================
--   AMAR ARDILLAS: VERSIÓN LÓGICA PURA (MOP CLASSIC)
-- ============================================================

print("|cFF00FFFF[Amar Ardillas]|r Cargado. /ardilla")

-- 1. OPTIMIZACIÓN LUA
local UnitName, UnitIsDead, UnitExists = UnitName, UnitIsDead, UnitExists
local InCombatLockdown, IsInInstance = InCombatLockdown, IsInInstance
local GetAchievementNumCriteria, GetAchievementCriteriaInfo = GetAchievementNumCriteria, GetAchievementCriteriaInfo
local C_Map = C_Map
local wipe, tinsert, tsort = table.wipe, table.insert, table.sort
local next, pairs = next, pairs
local UnitFactionGroup = UnitFactionGroup

-- 2. IMPORTAR DATOS EXTERNOS
-- Aseguramos que la tabla exista, si no, creamos una vacía para evitar errores
local DB = AmarArdillasDB or { CriteriaIDs={}, Animales={}, RutasMapas={ Alliance={}, Horde={} } }
local CriteriaIDs = DB.CriteriaIDs
local Animales = DB.Animales
local MiFaccion = UnitFactionGroup("player") 
-- Selección de ruta según facción (Fallback a Horda si falla detección)
local RutasMapas = DB.RutasMapas[MiFaccion] or DB.RutasMapas["Horde"]

-- INDEXAR PARA BÚSQUEDA RÁPIDA
local InfoBichos = {}
for _, d in ipairs(RutasMapas) do InfoBichos[d.n] = d end

-- VARIABLES DE ESTADO
local PuntosActivos = {} 
local AchievementIDs = {1206, 2557, 4827, 6350, 5548} 
local UltimoAviso = nil 
local IndiceSalto = 0 
local CacheLogros, CacheNombres, TablaCandidatos = {}, {}, {}
local AddonHabilitado = true 
local UltimoMacroEscrito = ""
local TimerUpdate = nil
local NombreObjetivoActual = nil

-- DECLARACIÓN ANTICIPADA
local ActualizarInterfaz, ActualizarRuta, CargarFlechas, ApagarAddon, ReconstruirCaches, ActualizarDriver, SolicitarActualizacion, EntrarCombate, SalirCombate

-- LOCALIZACIÓN BÁSICA (Textos de UI)
local L = setmetatable({}, { __index = function(t, k) return k end })
local locale = GetLocale()
if locale ~= "esES" and locale ~= "esMX" then
    L["AMAR"] = "LOVE"; L["LIST"] = "LIST"; L["Desactivado."] = "Disabled."
    L["Activado manualmente."] = "Manually activated."; L["Cargado."] = "Loaded."
    L["¡Todo completo!"] = "All complete!"; L["Ir a: "] = "Go to: "
    L["Zona desconocida"] = "Unknown Zone"; L["Mundo"] = "World"
    L["¡COMPLETADO!"] = "COMPLETED!"; L["OK"] = "OK"; L["FALTA"] = "MISSING"
end
-- Nombres de bichos en inglés para clientes no españoles
if locale ~= "esES" and locale ~= "esMX" then
    L["Rana boreal"] = "Boreal Frog"; L["Pollo"] = "Chicken"; L["Ciervo"] = "Deer"
    L["Cervato"] = "Fawn"; L["Gacela"] = "Gazelle"; L["Loro"] = "Parrot"
    L["Carnero"] = "Ram"; L["Cangrejo de costa"] = "Shore Crab"; L["Ardilla"] = "Squirrel"
    L["Puerco"] = "Swine"; L["Perro de la pradera"] = "Prairie Dog"; L["Gato"] = "Cat"
    L["Vaca"] = "Cow"; L["Borrego"] = "Bighorn Sheep"; L["Rana pequeña"] = "Small Frog"
    L["Liebre"] = "Hare"; L["Oveja"] = "Sheep"; L["Mofeta"] = "Skunk"
    L["Rana de vapor"] = "Steam Frog"; L["Sapo"] = "Toad"; L["Liebre ártica"] = "Arctic Hare"
    L["Pingüino de fiordo"] = "Fjord Penguin"; L["Pingüino glacial"] = "Glacial Penguin"
    L["Sapo gigante"] = "Huge Toad"; L["Mofeta de montaña"] = "Mountain Skunk"
    L["Estornino de Sholazar"] = "Sholazar Tickbird"; L["Marmota boreal"] = "Boreal Marmot"
    L["Pavo de fiordo"] = "Fjord Turkey"; L["Ardilla parda"] = "Grizzly Squirrel"
    L["Cangrejo de lava"] = "Lava Crab"; L["Rana del Cabo Pillastre"] = "Scalawag Frog"
    L["Pingüino de tundra"] = "Tundra Penguin"; L["Ardilla listada alpina"] = "Alpine Chipmunk"
    L["Cachorro de zorro de Baradin"] = "Baradin Fox Kit"; L["Campañol de gruta"] = "Grotto Vole"
    L["Pavo de las Tierras Altas"] = "Highlands Turkey"; L["Mc Rana"] = "Mac Frog"
    L["Polilla de oasis"] = "Oasis Moth"; L["Serpiente de cascabel"] = "Rattlesnake"
    L["Víbora de piedra"] = "Rock Viper"; L["Buccino masticapiedras"] = "Rockshell Whelk"
    L["Gato descarado"] = "Sassy Cat"; L["Pepino de mar"] = "Sea Cucumber"
    L["Rata de muelle"] = "Wharf Rat"; L["Marmota con tripa amarilla"] = "Yellow-Bellied Marmot"
    L["Arañita de amatista"] = "Amethyst Spiderling"; L["Erizo nuboso"] = "Cloud Vermling"
    L["Rayador de agua bailarín"] = "Dancing Water Skimmer"; L["Polilla dorada"] = "Golden Moth"
    L["Rana de árbol con manchas"] = "Mottled Tree Frog"; L["Rataespín malayo"] = "Malayan Quillrat"
    L["Mangosta"] = "Mongoose"; L["Mosca del santuario"] = "Shrine Fly"; L["Ratayak"] = "Yakrat"
    L["Bandipache"] = "Bandicoon"; L["Víboris de coral"] = "Coral Adder"
    L["Cangrejo emperador"] = "Emperor Crab"; L["Civeta dorada"] = "Golden Civet"
    L["Cucaracha resistente"] = "Resilient Roach"; L["Nutria Sifang"] = "Sifang Otter"
    L["Polilla Luyu"] = "Luyu Moth"; L["Cigarra de marisma"] = "Marsh Fiddler"
end

-- ============================================================
--   OPTIMIZACIÓN DE CACHÉ
-- ============================================================
function ReconstruirCaches()
    wipe(CacheLogros)
    wipe(CacheNombres)
    for _, nombreBicho in ipairs(Animales) do
        local nombreLocal = L[nombreBicho]
        CacheNombres[nombreLocal] = nombreBicho
        local completado = false
        local idRequerido = CriteriaIDs[nombreBicho]
        for _, achID in ipairs(AchievementIDs) do
            if completado then break end
            local numCriteria = GetAchievementNumCriteria(achID)
            if numCriteria > 0 then
                for i = 1, numCriteria do
                    local description, _, completed, _, _, _, _, _, _, criteriaID = GetAchievementCriteriaInfo(achID, i)
                    if completed then
                        if (idRequerido and criteriaID == idRequerido) or (description and description == nombreLocal) then
                            completado = true
                            break
                        end
                    end
                end
            end
        end
        CacheLogros[nombreBicho] = completado
    end
end

local function EstaCompletadoRapido(nombreBicho)
    return CacheLogros[nombreBicho]
end

-- ============================================================
--   INTERFAZ GRÁFICA Y BOTONES
-- ============================================================
local btn = CreateFrame("Button", "BotonArdilla", UIParent, "SecureActionButtonTemplate")
btn:SetSize(70, 70) 
btn:SetPoint("CENTER", 0, -50)
btn:SetMovable(true)
btn:EnableMouse(true)
btn:RegisterForDrag("LeftButton")
btn:SetScript("OnDragStart", btn.StartMoving)
btn:SetScript("OnDragStop", btn.StopMovingOrSizing)
RegisterStateDriver(btn, "visibility", "[combat] hide; show")

local bg = btn:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetTexture(0.8, 0, 0, 0.9)
local icon = btn:CreateTexture(nil, "ARTWORK")
icon:SetPoint("TOPLEFT", 5, -5)
icon:SetPoint("BOTTOMRIGHT", -5, 5)
icon:SetTexture(133436) -- TALISMÁN
local text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
text:SetPoint("CENTER", 0, 0)
text:SetText(L["AMAR"])
text:SetTextColor(1, 1, 1)
btn:SetAttribute("type", "macro")

local ListaFrame = CreateFrame("Frame", "AmarArdillasLista", UIParent, "BasicFrameTemplateWithInset")
ListaFrame:SetSize(350, 450)
ListaFrame:SetPoint("CENTER", 200, 0)
ListaFrame:SetMovable(true)
ListaFrame:EnableMouse(true)
ListaFrame:RegisterForDrag("LeftButton")
ListaFrame:SetScript("OnDragStart", ListaFrame.StartMoving)
ListaFrame:SetScript("OnDragStop", ListaFrame.StopMovingOrSizing)
ListaFrame:Hide()
ListaFrame.title = ListaFrame:CreateFontString(nil, "OVERLAY")
ListaFrame.title:SetFontObject("GameFontHighlight")
ListaFrame.title:SetPoint("CENTER", ListaFrame.TitleBg, "CENTER", 0, 0)
ListaFrame.title:SetText("Amar Ardillas - Lista (" .. (MiFaccion == "Alliance" and "Alianza" or "Horda") .. ")")

local Scroll = CreateFrame("ScrollFrame", nil, ListaFrame, "UIPanelScrollFrameTemplate")
Scroll:SetPoint("TOPLEFT", ListaFrame.InsetBg, "TOPLEFT", 5, -5)
Scroll:SetPoint("BOTTOMRIGHT", ListaFrame.InsetBg, "BOTTOMRIGHT", -25, 5)
local Content = CreateFrame("Frame", nil, Scroll)
Content:SetSize(300, 1200)
Scroll:SetScrollChild(Content)
local FontStrings = {}

function ActualizarInterfaz()
    local playerMap = C_Map.GetBestMapForUnit("player")
    local pCont, pWorld = nil, nil
    if playerMap then
        local pPos = C_Map.GetPlayerMapPosition(playerMap, "player")
        if pPos then pCont, pWorld = C_Map.GetWorldPosFromMapPos(playerMap, pPos) end
    end

    wipe(TablaCandidatos)
    
    for _, nombre in ipairs(Animales) do
        local completado = EstaCompletadoRapido(nombre)
        local info = InfoBichos[nombre]
        local zonaNombre = L["Zona desconocida"]
        local distancia = 999999999 -- Distancia infinita por defecto

        if info then
            local mapInfo = C_Map.GetMapInfo(info.m)
            if mapInfo then zonaNombre = mapInfo.name end
            -- Calculamos distancia también para la lista visual
            if pWorld and pCont then
                local tCont, tWorld = C_Map.GetWorldPosFromMapPos(info.m, {x=info.x/100, y=info.y/100})
                if tCont == pCont and tWorld then
                    local dx = pWorld.x - tWorld.x
                    local dy = pWorld.y - tWorld.y
                    distancia = (dx*dx) + (dy*dy)
                end
            end
        end
        tinsert(TablaCandidatos, {n=nombre, c=completado, z=zonaNombre, d=distancia})
    end

    -- ORDEN DINÁMICO: Incompletos -> Distancia -> Nombre
    tsort(TablaCandidatos, function(a, b) 
        if a.c ~= b.c then return not a.c end
        if a.d ~= b.d then return a.d < b.d end
        return a.n < b.n 
    end)

    for i, data in ipairs(TablaCandidatos) do
        if not FontStrings[i] then
            local fs = Content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            fs:SetPoint("TOPLEFT", 10, -((i-1)*15))
            fs:SetJustifyH("LEFT")
            FontStrings[i] = fs
        end
        local texto = ""
        local nombreMostrado = L[data.n] or data.n
        
        -- SISTEMA DE RESALTADO UI
        if data.n == NombreObjetivoActual then
            -- AMARILLO BRILLANTE + FLECHAS PARA EL SELECCIONADO
            texto = "|cFFFFFF00>> " .. nombreMostrado .. " <<|r |cFF888888- " .. data.z .. "|r"
        elseif data.c then
            texto = "|cFF00FF00["..L["OK"].."] " .. nombreMostrado .. "|r |cFF888888- " .. data.z .. "|r"
        else
            texto = "|cFFFF0000["..L["FALTA"].."] " .. nombreMostrado .. "|r |cFFFFFFFF- " .. data.z .. "|r"
        end
        FontStrings[i]:SetText(texto)
        FontStrings[i]:Show()
    end
    for i = #TablaCandidatos + 1, #FontStrings do FontStrings[i]:Hide() end
end

-- ============================================================
--   DRIVER DE VISIBILIDAD
-- ============================================================
function ActualizarDriver()
    if InCombatLockdown() then return end
    local inInstance, instanceType = IsInInstance()
    if not AddonHabilitado or (inInstance and (instanceType == "party" or instanceType == "raid" or instanceType == "pvp" or instanceType == "arena")) then
        UnregisterStateDriver(btn, "visibility")
        btn:Hide()
        ListaFrame:Hide()
    else
        RegisterStateDriver(btn, "visibility", "[combat] hide; show")
    end
end

-- ============================================================
--   LÓGICA GPS
-- ============================================================
function ActualizarRuta()
    if InCombatLockdown() or not AddonHabilitado then return end

    local mapID = C_Map.GetBestMapForUnit("player")
    wipe(TablaCandidatos) 

    for nombre, uid in pairs(PuntosActivos) do
        local info = InfoBichos[nombre]
        local dist = 99999999
        if mapID and info then
            local pPos = C_Map.GetPlayerMapPosition(mapID, "player")
            if pPos then
                local pCont, pWorld = C_Map.GetWorldPosFromMapPos(mapID, pPos)
                local tCont, tWorld = C_Map.GetWorldPosFromMapPos(info.m, {x=info.x/100, y=info.y/100})
                if pCont and pWorld and tCont and tWorld and pCont == tCont then
                    local dx = pWorld.x - tWorld.x
                    local dy = pWorld.y - tWorld.y
                    dist = (dx*dx) + (dy*dy)
                end
            end
        end
        tinsert(TablaCandidatos, {n=nombre, uid=uid, d=dist})
    end

    if #TablaCandidatos > 0 then
        -- Ordenar: Distancia -> Nombre
        tsort(TablaCandidatos, function(a,b) 
            if a.d == b.d then return a.n < b.n end
            return a.d < b.d 
        end)

        local total = #TablaCandidatos
        local index = (IndiceSalto % total) + 1
        local mejor = TablaCandidatos[index]
        NombreObjetivoActual = mejor.n
        
        local nombreTraducido = L[mejor.n]
        local info = InfoBichos[mejor.n]
        local nombreMapa = L["Mundo"]
        if info then
             local mInfo = C_Map.GetMapInfo(info.m)
             if mInfo then nombreMapa = mInfo.name end
        end

        TomTom:SetCrazyArrow(mejor.uid, TomTom.profile.arrow.arrival, nombreTraducido)
        
        if UltimoMacroEscrito ~= L[mejor.n] then
            local macroBody = "/cleartarget\n/tar " .. L[mejor.n] .. "\n/stopmacro [noexists]\n/script DoEmote('LOVE')"
            btn:SetAttribute("macrotext", macroBody)
            UltimoMacroEscrito = L[mejor.n]
        end
        
        text:SetText(L["AMAR"].."\n(" .. total .. ")")

        local mensaje = "|cFF00FF00[Amar Ardillas]|r " .. L["Ir a: "] .. nombreTraducido .. " (" .. nombreMapa .. ")"
        if mensaje ~= UltimoAviso then
            print(mensaje)
            UltimoAviso = mensaje
        end
    else
        NombreObjetivoActual = nil 
        if UltimoMacroEscrito ~= "VACIO" then
            btn:SetAttribute("macrotext", "")
            UltimoMacroEscrito = "VACIO"
        end
        text:SetText(L["AMAR"].."\n(0)")
    end
    
    if ListaFrame:IsShown() then ActualizarInterfaz() end
end

-- ============================================================
--   DEBOUNCE
-- ============================================================
function SolicitarActualizacion()
    if TimerUpdate then return end 
    TimerUpdate = C_Timer.NewTimer(0.5, function()
        if not InCombatLockdown() then
            ActualizarRuta()
        end
        TimerUpdate = nil
    end)
end

-- ============================================================
--   BOTONES
-- ============================================================
local btnLista = CreateFrame("Button", "BotonListaArdilla", btn, "UIPanelButtonTemplate")
btnLista:SetSize(30, 20)
btnLista:SetPoint("BOTTOMLEFT", btn, "TOPLEFT", 0, 2)
btnLista:SetText(L["LIST"])
btnLista:SetScript("OnClick", function() if ListaFrame:IsShown() then ListaFrame:Hide() else ListaFrame:Show(); ActualizarInterfaz() end end)

local btnAtras = CreateFrame("Button", "BotonAtrasArdilla", btn, "UIPanelButtonTemplate")
btnAtras:SetSize(20, 20)
btnAtras:SetPoint("LEFT", btnLista, "RIGHT", 0, 0)
btnAtras:SetText("<")
btnAtras:SetScript("OnClick", function() IndiceSalto = IndiceSalto - 1; UltimoAviso = nil; ActualizarRuta() end)

local btnSaltar = CreateFrame("Button", "BotonSaltarArdilla", btn, "UIPanelButtonTemplate")
btnSaltar:SetSize(20, 20)
btnSaltar:SetPoint("LEFT", btnAtras, "RIGHT", 0, 0)
btnSaltar:SetText(">")
btnSaltar:SetScript("OnClick", function() IndiceSalto = IndiceSalto + 1; UltimoAviso = nil; ActualizarRuta() end)

function ApagarAddon()
    if TomTom then TomTom:ClearAllWaypoints() end
    btn:Hide()
    ListaFrame:Hide()
    PuntosActivos = {}
    AddonHabilitado = false
    ActualizarDriver()
    print("|cFF00FFFF[Amar Ardillas]|r " .. L["Desactivado."])
end
local btnCerrar = CreateFrame("Button", "BotonCerrarArdilla", btn, "UIPanelCloseButton")
btnCerrar:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 5, 5)
btnCerrar:SetSize(24, 24)
btnCerrar:SetScript("OnClick", ApagarAddon)

-- ============================================================
--   CARGA Y EVENTOS (MODO AVIÓN)
-- ============================================================
function CargarFlechas()
    ReconstruirCaches()
    if TomTom then TomTom:ClearAllWaypoints() end
    PuntosActivos = {} 
    UltimoAviso = nil
    IndiceSalto = 0
    local contador = 0
    
    for _, v in ipairs(RutasMapas) do
        if not EstaCompletadoRapido(v.n) then
            pcall(function()
                local nombreFlecha = L[v.n]
                local uid = TomTom:AddWaypoint(v.m, v.x/100, v.y/100, { title = nombreFlecha, persistent = false, minimap = true, world = true })
                PuntosActivos[v.n] = uid
                contador = contador + 1
            end)
        end
    end
    print("|cFF00FF00[Amar Ardillas]|r " .. L["Cargado. Faltan: "] .. contador)
    AddonHabilitado = true
    ActualizarDriver()
    SolicitarActualizacion()
end

SLASH_ARDILLA1 = "/ardilla"
SlashCmdList["ARDILLA"] = function(msg)
    if msg == "limpiar" then ApagarAddon()
    else CargarFlechas(); btn:Show(); print(L["Activado manualmente."]) end
end

local eventFrame = CreateFrame("Frame")
local fTarget = CreateFrame("Frame")

-- FUNCIONES DE ESTADO DE COMBATE
function EntrarCombate()
    eventFrame:UnregisterEvent("CRITERIA_UPDATE")
    eventFrame:UnregisterEvent("ZONE_CHANGED")
    eventFrame:UnregisterEvent("ZONE_CHANGED_NEW_AREA")
    fTarget:UnregisterEvent("PLAYER_TARGET_CHANGED")
    btn:Hide()
    ListaFrame:Hide()
end

function SalirCombate()
    eventFrame:RegisterEvent("CRITERIA_UPDATE")
    eventFrame:RegisterEvent("ZONE_CHANGED")
    eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    fTarget:RegisterEvent("PLAYER_TARGET_CHANGED")
    ActualizarDriver()
    if AddonHabilitado then 
        C_Timer.After(0.5, function()
             SolicitarActualizacion()
        end)
    end
end

-- Función para comprobar logros
function ComprobarLimpieza()
    ReconstruirCaches()
    local huboCambios = false
    local aBorrar = {}
    for nombre, uid in pairs(PuntosActivos) do
        if EstaCompletadoRapido(nombre) then tinsert(aBorrar, nombre) end
    end
    for _, nombre in ipairs(aBorrar) do
        local uid = PuntosActivos[nombre]
        TomTom:RemoveWaypoint(uid)
        PuntosActivos[nombre] = nil
        print("|cFF00FF00["..L["¡COMPLETADO!"].."]|r " .. (L[nombre] or nombre))
        PlaySound(8959)
        UltimoAviso = nil; IndiceSalto = 0; huboCambios = true
    end
    if huboCambios then SolicitarActualizacion() end
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_LOGIN") 
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED") 
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_DISABLED" then
        EntrarCombate()
        return
    end

    if event == "PLAYER_REGEN_ENABLED" then
        SalirCombate()
        return
    end

    if event == "PLAYER_LOGIN" then
        C_Timer.After(4, function() 
            ReconstruirCaches()
            CargarFlechas()
            self:RegisterEvent("CRITERIA_UPDATE")
            self:RegisterEvent("ZONE_CHANGED")
            self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
            fTarget:RegisterEvent("PLAYER_TARGET_CHANGED")
        end)
        return
    end
    
    if event == "CRITERIA_UPDATE" then
        if not InCombatLockdown() then ComprobarLimpieza() end
        
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
        IndiceSalto = 0 
        C_Timer.After(2, function()
            ActualizarDriver()
            if AddonHabilitado then SolicitarActualizacion() end
        end)
    end
end)

fTarget:SetScript("OnEvent", function()
    if InCombatLockdown() or not btn:IsShown() then return end
    if UnitExists("target") and not UnitIsDead("target") then 
        local tName = UnitName("target")
        if CacheNombres[tName] and not EstaCompletadoRapido(CacheNombres[tName]) then 
            DoEmote("LOVE") 
        end
    end
end)