local SkuFrenchMinimapScanner = {}
local L = Sku.L
local _G = _G

-- Compatibilité avec les versions récentes de WoW (GetTrackingInfo déplacé dans C_Minimap)
local GetNumTrackingTypes = GetNumTrackingTypes or (C_Minimap and C_Minimap.GetNumTrackingTypes)
local GetTrackingInfo = GetTrackingInfo or (C_Minimap and C_Minimap.GetTrackingInfo)
local SetTracking = SetTracking or (C_Minimap and C_Minimap.SetTracking)

-- Handle vers le sous-module MinimapScanner de Sku 42+ (SkuCore.MinimapScanner).
-- Sku est une dépendance obligatoire, donc le module existe déjà au chargement de ce fichier.
local MMS = SkuCore and SkuCore.MinimapScanner

local RessourceTypesFR = {
   chests = {
      [1] = "Coffre endommagé",
      [2] = "Coffre cabossé",
      [3] = "Grand coffre abîmé",
      [4] = "Grand coffre ferré",
      [5] = "Grand coffre en mithril ferré",
      [6] = "Grand coffre solide",
      [7] = "Coffre verrouillé",
      [8] = "Coffre primitif",
      [9] = "Coffre rouillé",
      [10] = "Coffre solide",
      [11] = "Coffre englouti",
      [12] = "Coffre en lambeaux",
      [13] = "Coffre usé",
      [14] = "Coffre en adamantite ferré",
      [15] = "Coffre en gangrefer",
   },
   mining = {
      [1] = "Filon de cuivre",
      [2] = "Filon d'étain",
      [3] = "Filon d'argent",
      [4] = "Filon d'argent couvert de limon",
      [5] = "Gisement de fer",
      [6] = "Filon d'or",
      [7] = "Filon d'or couvert de limon",
      [8] = "Gisement de mithril",
      [9] = "Gisement de mithril couvert de vase",
      [10] = "Gisement de vrai-argent",
      [11] = "Gisement de vrai-argent couvert de vase",
      [12] = "Petit filon de thorium",
      [13] = "Filon de thorium couvert de limon",
      [14] = "Riche filon de thorium",
      [15] = "Riche filon de thorium couvert de limon",
      [16] = "Gisement de sombrefer",
      [17] = "Gisement de gangrefer",
      [18] = "Gisement d'adamantite",
      [19] = "Riche gisement d'adamantite",
      [20] = "Filon de khorium",
      [21] = "Gisement de cobalt",
      [22] = "Riche gisement de cobalt",
      [23] = "Gisement de saronite",
      [24] = "Riche gisement de saronite",
      [25] = "Gisement de saronite pure",
      [26] = "Filon de titane",
      [27] = "Gisement d'adamantite pure",
   },
   gasCollector = {
      [1] = "Vortex arcanique",
      [2] = "Brume gangrénée",
      [3] = "Gaz des marais",
      [4] = "Nuage venteux",
      [5] = "Nuage de vapeur",
      [6] = "Nuage de cendres",
      [7] = "Nuage arctique",
   },
   herbs = {
      [1] = "Pacifique",
      [2] = "Feuillargent",
      [3] = "Terrestrine",
      [4] = "Mage royal",
      [5] = "Eglantine",
      [6] = "Etouffante",
      [7] = "Doulourante",
      [8] = "Aciérite sauvage",
      [9] = "Tombeline",
      [10] = "Sang-royal",
      [11] = "Viétérule",
      [12] = "Pâlerette",
      [13] = "Dorépine",
      [14] = "Moustache de Khadgar",
      [15] = "Hivernale",
      [16] = "Fleur de feu",
      [17] = "Lotus pourpre",
      [18] = "Larme d'Arthas",
      [19] = "Soleillette",
      [20] = "Aveuglette",
      [21] = "Champignon fantôme",
      [22] = "Sang de Grom",
      [23] = "Sansam doré",
      [24] = "Feuille de rêve",
      [25] = "Sauge-argent de montagne",
      [26] = "Peste fleurie",
      [27] = "Cap glacé",
      [28] = "Lotus noir",
      [29] = "Gangreherbe",
      [30] = "Gloire des rêves",
      [31] = "Cône de terre",
      [32] = "Voile-de-raz",
      [33] = "Lichen ancien",
      [34] = "Pétale-de-néant",
      [35] = "Vigne cauchemar",
      [36] = "Chardon de mana",
      [37] = "Gangrelotus",
      [38] = "Trèfle doré",
      [39] = "Lys tigré",
      [40] = "Langue de serpent",
      [41] = "Rose de Talandra",
      [42] = "Fleur-de-liche",
      [43] = "Glacépine",
      [44] = "Lotus givré",
      [45] = "Chardon sanglant",
   },
   -- Bancs de poisson (objets de type "banc de poissons" visibles sur la minicarte
   -- lorsque la traque "Trouver un poisson" est active — Journal érodé par les
   -- intempéries). Noms officiels frFR, vérifiés sur la base de données du jeu.
   -- ORDRE IMPORTANT : le scan s'arrête au PREMIER nom trouvé dans l'infobulle et
   -- la recherche se fait par sous-chaîne. Les variantes qualifiées (grouillant,
   -- abondant, clairsemé, petit, grand...) doivent donc précéder le nom générique
   -- qu'elles contiennent, sinon c'est le nom court qui serait annoncé.
   fishing = {
      -- Classic / Vanilla
      [1] = "Banc grouillant de bouches-noires huileux",
      [2] = "Banc abondant de bouches-noires huileux",
      [3] = "Banc clairsemé de bouches-noires huileux",
      [4] = "Petit banc de bouches-noires huileux",
      [5] = "Banc de bouches-noires huileux",
      [6] = "Banc grouillant de lutjans de nagefeu",
      [7] = "Banc abondant de lutjans de nagefeu",
      [8] = "Banc clairsemé de lutjans de nagefeu",
      [9] = "Banc de lutjans de nagefeu",
      [10] = "Banc de grandes sagerelles",
      [11] = "Petit banc de sagerelles",
      [12] = "Banc de sagerelles",
      [13] = "Banc d'anguilles pierre-écaille",
      [14] = "Banc de poissons déviants",
      [15] = "Banc de courbines",
      [16] = "Nappe de naphte",
      [17] = "Remous d'eau élémentaire",
      [18] = "Eaux troubles et agitées",
      [19] = "Débris de la Voile sanglante",
      [20] = "Débris de goélette",
      [21] = "Débris trempés",
      [22] = "Débris flottants",
      [23] = "Déchets flottants",
      -- Burning Crusade
      [24] = "Banc de poissons-spores",
      [25] = "Banc mixte en eaux saumâtres",
      [26] = "Banc mixte des Hautes-terres",
      [27] = "Banc de dards",
      [28] = "Banc d'éperlans",
      [29] = "Banc de tassergals",
      [30] = "Eau pure",
      [31] = "Détritus de la pompe à vapeur",
      -- Wrath of the Lich King
      [32] = "Banc de rascasses dos-de-moule",
      [33] = "Banc de demoiselles aileron-de-dragon",
      [34] = "Banc de harengs crocs-pointus",
      [35] = "Banc de saumons glaciaires",
      [36] = "Banc de poissons-méduses boréens",
      [37] = "Banc de raies manta impériales",
      [38] = "Banc de baudroies abyssales",
      [39] = "Banc de seiches lueur-de-lune",
      [40] = "Banc de méduses",
      [41] = "Banc de vairons nageverres",
      -- Générique : doit rester EN DERNIER (contenu dans plusieurs noms ci-dessus)
      [42] = "Banc de poissons",
   },
}

-- Scanning states and local variables
local tMinimapYardsMod = 3.125
local tScanResults = {}
local tRange = 15
local tCurrentMMPosX, tCurrentMMPosY = -(tRange / 2), -(tRange / 2)
local tFoundPositions = {}
local tPrevResult = ""
local tInitialCenterMouse
local mmx, mmy

local toptionTypes = {
   "miningNodes",
   "herbs",
   "gasCollector",
   "chests",
   "fishing",
}

local tChildRessourceTypes = {
   RessourceTypesFR.mining,
   RessourceTypesFR.herbs,
   RessourceTypesFR.gasCollector,
   RessourceTypesFR.chests,
   RessourceTypesFR.fishing,
}

-- Catégories absentes des réglages par défaut de Sku : elles n'existent pas dans
-- SkuCore.defaults.ressourceScanning, donc rien n'est enregistré tant que
-- l'utilisateur n'a pas décoché une case → actives par défaut.
local tOptionalCategories = {
   chests = true,
   fishing = true,
}

local tRessourceTypes = tChildRessourceTypes

local tDegFR = {
   [1] = {a = -202.5, f = "sud-est",},
   [2] = {a = -180, f = "sud",},
   [3] = {a = -157.5, f = "sud-ouest",},
   [4] = {a = -112.5, f = "ouest",},
   [5] = {a = -67.5, f = "nord-ouest",},
   [6] = {a = -22.5, f = "nord",},
   [7] = {a = 22.5, f = "nord-est",},
   [8] = {a = 67.5, f = "est",},
   [9] = {a = 112.5, f = "sud-est",},
   [10] = {a = 157.5, f = "sud",},
   [11] = {a = 180, f = "sud-ouest",},
}

-- Lecture des réglages : Sku 42 remplace SkuOptions.db.profile["SkuCore"] par SkuSettings:Sub("SkuCore")
local function tGetSkuCoreSettings()
   return SkuSettings:Sub("SkuCore")
end

local function tIsRessourceEnabled(r, x)
   local tSettings = tGetSkuCoreSettings()
   local tKey = toptionTypes[r]
   local tCategory = tSettings.ressourceScanning[tKey]
   if tOptionalCategories[tKey] then
      if tCategory then
         return tCategory[x] ~= false
      end
      return true
   end
   return tCategory[x] ~= false
end

function SkuFrenchMinimapScanner:GetDirectionToAsStringFR(tx, ty)
   local xa, ya = UnitPosition("player")
   if not xa or not ya or not tx or not ty then
      return ""
   end

   local ep2x = (tx - xa)
   local ep2y = (ty - ya)
   if ep2x == 0 and ep2y == 0 then
      return ""
   end
   local Wa = math.acos(ep2x / math.sqrt(ep2x^2 + ep2y^2)) * (180 / math.pi)

   if ep2y > 0 then
      Wa = Wa * -1
   end

   local tResult = ""
   for x = 1, #tDegFR do
      if Wa > tDegFR[x].a then
         tResult = tDegFR[x].f
      end
   end

   return tResult
end

-- Minimap state capture and apply helpers
local function tCaptureMinimapState()
   local tracking = {}
   pcall(function()
      local tCount = GetNumTrackingTypes()
      for i = 1, tCount do
         local result = GetTrackingInfo(i)
         local active, category
         if type(result) == "table" then
            active   = result.active
            category = result.type or result.category
         else
            local _, _, a, c = GetTrackingInfo(i)
            active   = a
            category = c
         end
         if category ~= "spell" then
            tracking[i] = active and true or false
         end
      end
   end)
   return {
      zoom     = Minimap:GetZoom(),
      rotate   = GetCVar("rotateMinimap"),
      altMode  = GetCVar("minimapAltitudeHintMode"),
      tracking = tracking,
   }
end

local function tApplyMinimapState(s)
   if not s then return end
   if InCombatLockdown() then return end
   pcall(Minimap.SetZoom, Minimap, s.zoom or 0)
   if s.rotate == "1" and GetCVar("rotateMinimap") ~= "1" then
      ToggleMiniMapRotation()
   elseif s.rotate == "0" and GetCVar("rotateMinimap") == "1" then
      ToggleMiniMapRotation()
   end
   if s.altMode then SetCVar("minimapAltitudeHintMode", s.altMode) end
   if s.tracking then
      pcall(function()
         for i, wasActive in pairs(s.tracking) do
            if wasActive then
               SetTracking(i, true)
            end
         end
      end)
   end
end

local function tEnterScanState()
   pcall(Minimap.SetZoom, Minimap, 0)
   if GetCVar("rotateMinimap") == "1" then
      ToggleMiniMapRotation()
   end
   SetCVar("minimapAltitudeHintMode", 0)
end

local function SetMinimapPosition(xOffset, yOffset)
   MinimapCluster:SetFrameLevel(9002)
   MinimapCluster:SetFrameStrata("HIGH")
   pcall(Minimap.SetZoom, Minimap, 0)
   Minimap:SetMouseClickEnabled(false)
   MinimapCluster:SetMouseClickEnabled(false)

   local x, y = GetCursorPosition()
   local uiScale = Minimap:GetEffectiveScale()
   Minimap:ClearAllPoints()
   Minimap:SetPoint('CENTER', nil, 'BOTTOMLEFT', (xOffset or 0) + x / uiScale, (yOffset or 0) + y / uiScale)
   GameTooltip:SetScale(300)
end

-- Re-implemented scanning functions
function SkuFrenchMinimapScanner:MinimapScanChildFrames()
   local tResults = {}
   local mmCX, mmCY = Minimap:GetCenter()
   if not mmCX then return tResults end

   local mmChildren = { Minimap:GetChildren() }
   for _, child in ipairs(mmChildren) do
      if child:IsShown() then
         local script = child:GetScript("OnEnter")
         if script then
            GameTooltip:SetOwner(UIParent, "ANCHOR_NONE")
            local ok = pcall(script, child)
            if ok then
               for i = 1, GameTooltip:NumLines() do
                  local lineFrame = _G['GameTooltipTextLeft' .. i]
                  local lineRaw = lineFrame and lineFrame:GetText()
                  if lineRaw then
                     local line = string.lower(lineRaw)
                     for r = 1, #tChildRessourceTypes do
                        for x = 1, #tChildRessourceTypes[r] do
                           if tIsRessourceEnabled(r, x) then
                              local resourceName = tChildRessourceTypes[r][x]
                              if resourceName and string.find(line, string.lower(resourceName), 1, true) then
                                 local cx, cy = child:GetCenter()
                                 if cx and cy then
                                    local dx = cx - mmCX
                                    local dy = cy - mmCY
                                    if not tResults[resourceName] then
                                       tResults[resourceName] = {dx = dx, dy = dy}
                                    end
                                 end
                              end
                           end
                        end
                     end
                  end
               end
            end
         end
      end
   end
   GameTooltip:Hide()
   return tResults
end

function SkuFrenchMinimapScanner:MinimapScanFindActiveRessource(aX, aY)
   for i = 1, GameTooltip:NumLines() do
      local lineFrame = _G['GameTooltipTextLeft' .. i]
      local lineRaw = lineFrame and lineFrame:GetText()
      if lineRaw then
         local line = string.lower(lineRaw)
         for r = 1, #tRessourceTypes do
            for x = 1, #tRessourceTypes[r] do
               if tIsRessourceEnabled(r, x) then
                  local resourceName = tRessourceTypes[r][x]
                  for w in string.gmatch(resourceName, ".+") do
                     if string.find(line, string.lower(w), 1, true) and not string.find(line, string.lower(w .. '|'), 1, true) then
                        if not tFoundPositions[resourceName] then
                           tFoundPositions[resourceName] = {}
                        end
                        if #tFoundPositions[resourceName] == 0 then
                           tFoundPositions[resourceName][1] = {
                              xMin = aX - 1,
                              xMax = aX + 1,
                              yMin = aY - 1,
                              yMax = aY + 1,
                           }
                        else
                           local tFoundIndex
                           for q = 1, #tFoundPositions[resourceName] do
                              local xmax = tFoundPositions[resourceName][q].xMax - aX
                              local ymax = tFoundPositions[resourceName][q].yMax - aY
                              local xmin = tFoundPositions[resourceName][q].xMin - aX
                              local ymin = tFoundPositions[resourceName][q].yMin - aY
                              if xmax < 0 then xmax = xmax * -1 end
                              if ymax < 0 then ymax = ymax * -1 end
                              if xmin < 0 then xmin = xmin * -1 end
                              if ymin < 0 then ymin = ymin * -1 end

                              local tRangeNew = 20
                              if xmax < tRangeNew and ymax < tRangeNew and xmin < tRangeNew and ymin < tRangeNew then
                                 tFoundIndex = q
                              end
                           end
                           if tFoundIndex then
                              if tFoundPositions[resourceName][tFoundIndex].xMin > aX then
                                 tFoundPositions[resourceName][tFoundIndex].xMin = aX
                              end
                              if tFoundPositions[resourceName][tFoundIndex].xMax < aX then
                                 tFoundPositions[resourceName][tFoundIndex].xMax = aX
                              end
                              if tFoundPositions[resourceName][tFoundIndex].yMin > aY then
                                 tFoundPositions[resourceName][tFoundIndex].yMin = aY
                              end
                              if tFoundPositions[resourceName][tFoundIndex].yMax < aY then
                                 tFoundPositions[resourceName][tFoundIndex].yMax = aY
                              end
                           else
                              tFoundPositions[resourceName][#tFoundPositions[resourceName] + 1] = {
                                 xMin = aX - 1,
                                 xMax = aX + 1,
                                 yMin = aY - 1,
                                 yMax = aY + 1,
                              }
                           end
                        end

                        return resourceName
                     end
                  end
               end
            end
         end
      end
   end
   return
end

local function MinimapScanStep()
   -- Drapeaux d'état sur le module MinimapScanner (Sku 42), plus sur SkuCore
   if MMS.IsMMScanning == false and SkuCore.inCombat ~= true then
      MMS:RestoreMinimap()
      MMS.noMouseOverNotification = nil
      C_Timer.After(1.1, function()
         MMS.noMouseOverNotification = nil
      end)
      return
   end

   local tAccuracy = tGetSkuCoreSettings().ressourceScanning.scanAccuracyS
   tCurrentMMPosX = tCurrentMMPosX + tAccuracy
   if tCurrentMMPosX > (tRange / 2) then
      tCurrentMMPosX = -(tRange / 2)
      tCurrentMMPosY = tCurrentMMPosY + tAccuracy
   end

   if tCurrentMMPosY > (tRange / 2) then
      tCurrentMMPosX, tCurrentMMPosY = -(tRange / 2), -(tRange / 2)
      MMS.IsMMScanning = false
      C_Timer.After(1, function()
         MMS.noMouseOverNotification = true
      end)
      MMS:MinimapScanProcessResults()
   end

   SetMinimapPosition(tCurrentMMPosX, tCurrentMMPosY)

   C_Timer.After(0, function()
      local tResultString = MMS:MinimapScanFindActiveRessource(tCurrentMMPosX, tCurrentMMPosY)
      if tResultString then
         if not tScanResults[tResultString] then
            tScanResults[tResultString] = 0
         end
         tScanResults[tResultString] = tScanResults[tResultString] + 1
      end
      if SkuCore.inCombat ~= true then
         MinimapScanStep()
      end
   end)
end

function SkuFrenchMinimapScanner:MinimapScan(aRange)
   if MMS.IsEnabled and not MMS:IsEnabled() then return end
   if Questie then
      Questie.db.global.enableMiniMapIcons = false
   end

   SkuCore.GameWorldObjects:GameWorldObjectsCenterMouseCursor(0.5)
   MMS.tMinimapScanPrevState = tCaptureMinimapState()
   pcall(tEnterScanState)

   aRange = aRange or 20
   tScanResults = {}
   tFoundPositions = {}
   MMS.noMouseOverNotification = true

   local ok, tChildResults = pcall(SkuFrenchMinimapScanner.MinimapScanChildFrames, SkuFrenchMinimapScanner)
   if not ok then tChildResults = {} end
   if next(tChildResults) then
      for name, pos in pairs(tChildResults) do
         tScanResults[name] = 1
         local nx, ny = -pos.dx, -pos.dy
         tFoundPositions[name] = {{xMin=nx-1, xMax=nx+1, yMin=ny-1, yMax=ny+1}}
      end
      pcall(tApplyMinimapState, MMS.tMinimapScanPrevState)
      MMS.tMinimapScanPrevState = nil
      MMS:MinimapScanProcessResults()
      return
   end

   SkuOptions:StartStopBackgroundSound(true, tGetSkuCoreSettings().scanBackgroundSound)
   tRange = aRange
   -- StoreMinimap/RestoreMinimap ne sont pas remplacés : on utilise ceux du module
   MMS:StoreMinimap()
   tCurrentMMPosX, tCurrentMMPosY = (aRange / 2) * -1, (aRange / 2) * -1
   MMS.IsMMScanning = true

   print("Balayage des ressources démarré (" .. aRange .. " unités)")
   MinimapScanStep()
end

function SkuFrenchMinimapScanner:MinimapScanProcessResults()
   SkuOptions.Voice:StopOutputEmptyQueue(true, nil)
   SkuOptions:StartStopBackgroundSound(false)

   if MMS.tMinimapScanPrevState then
      pcall(tApplyMinimapState, MMS.tMinimapScanPrevState)
      MMS.tMinimapScanPrevState = nil
   end

   if next(tScanResults) == nil then
      print("Balayage : Rien trouvé")
      SkuOptions.Voice:OutputStringBTtts("Rien trouvé", false, true, 0.2)
      return
   end

   local tQuickWpNumber = 1
   for i, v in pairs(tScanResults) do
      local xCenter, yCenter
      if tFoundPositions[i] then
         for q = 1, #tFoundPositions[i] do
            local tempX = (tFoundPositions[i][q].xMax + 1000) - (tFoundPositions[i][q].xMin + 1000)
            if tempX < 0 then
               tempX = tempX * -1
            end
            local tempY = (tFoundPositions[i][q].yMax + 1000) - (tFoundPositions[i][q].yMin + 1000)
            if tempY < 0 then
               tempY = tempY * -1
            end
            xCenter = tFoundPositions[i][q].xMin + (tempX / 2) + 2.5
            yCenter = tFoundPositions[i][q].yMin + (tempY / 2) + 0.5
            local xa, ya = UnitPosition("player")
            if xa then
               local tx = xa + (yCenter * -1)
               local ty = ya + xCenter
               -- Sku 42 : les fonctions de géométrie sont sur SkuNav.Geo
               local tDistance = SkuNav.Geo:Distance(0, 0, xCenter, yCenter)

               local directionStr = SkuFrenchMinimapScanner:GetDirectionToAsStringFR(tx, ty)
               local distanceMeter = math.floor(tDistance * tMinimapYardsMod)

               print((tQuickWpNumber or "").." "..i.." "..directionStr.." "..distanceMeter .. " mètres")
               SkuOptions.Voice:OutputStringBTtts((tQuickWpNumber or "").." "..i.." "..directionStr.." "..distanceMeter.." mètres", false, true, 0.2)

               if tQuickWpNumber then
                  local tAreaId = SkuNav.Geo:GetCurrentAreaId()
                  local worldx, worldy = UnitPosition("player")
                  local tPlayerContintentId = select(3, SkuNav.Geo:GetAreaData(SkuNav.Geo:GetCurrentAreaId())) or -1
                  local tTime = GetTime()

                  local quickWpName = Sku.L["Quick waypoint"] .. ";" .. tQuickWpNumber
                  SkuNav:SetWaypoint(quickWpName, {
                     ["contintentId"] = tPlayerContintentId,
                     ["areaId"] = tAreaId,
                     ["worldX"] = worldx + ((yCenter * tMinimapYardsMod)) * -1,
                     ["worldY"] = worldy + ((xCenter * tMinimapYardsMod)),
                     ["createdAt"] = tTime,
                     ["createdBy"] = "SkuCore",
                     ["size"] = 1,
                  })
               end

               tQuickWpNumber = tQuickWpNumber + 1
               if tQuickWpNumber > 4 then
                  tQuickWpNumber = nil
               end
            else
               print(i)
               SkuOptions.Voice:OutputStringBTtts(i, false, true, 0.2)
            end
         end
      end
   end
end

function SkuFrenchMinimapScanner:MinimapScanFast()
   if MMS.IsEnabled and not MMS:IsEnabled() then return end
   if MMS.MinimapScanFastRunning == true then return end
   if Questie then Questie.db.global.enableMiniMapIcons = false end

   MMS.noMouseOverNotification = true
   MMS.MinimapScanFastRunning = true
   tFoundPositions = {}

   local tPrevState = tCaptureMinimapState()
   local function tFinalize(aResultName)
      pcall(tApplyMinimapState, tPrevState)
      pcall(MMS.MinimapScanFastStop, MMS, aResultName)
   end

   pcall(tEnterScanState)
   local ok, tChildResults = pcall(SkuFrenchMinimapScanner.MinimapScanChildFrames, SkuFrenchMinimapScanner)
   if not ok then tChildResults = {} end
   local nChild = 0
   for _ in pairs(tChildResults) do nChild = nChild + 1 end

   if nChild > 0 then
      local aResult = nil
      for name in pairs(tChildResults) do aResult = name; break end
      tFinalize(aResult)
      return
   end

   if not tInitialCenterMouse then
      tInitialCenterMouse = true
      pcall(SkuCore.GameWorldObjects.GameWorldObjectsCenterMouseCursor, SkuCore.GameWorldObjects, 0.5)
   end

   if Questie then Questie.db.global.enableMiniMapIcons = false end

   pcall(function()
      local tCount = GetNumTrackingTypes()
      for i = 1, tCount do
         local result = GetTrackingInfo(i)
         local category
         if type(result) == "table" then
            category = result.type or result.category
         else
            local _, _, _, c = GetTrackingInfo(i)
            category = c
         end
         if category ~= "spell" then
            SetTracking(i, false)
         end
      end
   end)

   pcall(MMS.StoreMinimap, MMS)

   for k, v in pairs(MMS.minimapChildren) do
      if v:IsShown() then
         pcall(v.Hide, v)
      end
   end
   if _G["MiniMapTrackingFrame"] then
      pcall(_G["MiniMapTrackingFrame"].Hide, _G["MiniMapTrackingFrame"])
   end

   mmx, mmy = Minimap:GetSize()
   Minimap:SetAlpha(0)
   Minimap:SetSize(15, 15)
   Minimap:ClearAllPoints()
   local cx, cy = GetCursorPosition()
   Minimap:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx / UIParent:GetScale(), cy / UIParent:GetScale())

   C_Timer.After(0.1, function()
      GameTooltip:SetAlpha(0)

      local foundResult = nil

      for i = 1, GameTooltip:NumLines() do
         local lineFrame = _G['GameTooltipTextLeft' .. i]
         local lineRaw = lineFrame and lineFrame:GetText()
         if lineRaw then
            -- Sku 42 : Unescape a déménagé de SkuChat vers SkuUtil
            if SkuUtil and SkuUtil.Unescape then
               lineRaw = SkuUtil:Unescape(lineRaw)
            elseif SkuChat and SkuChat.Unescape then
               lineRaw = SkuChat:Unescape(lineRaw)
            end
            local line = string.lower(lineRaw)
            for r = 1, #tRessourceTypes do
               for x = 1, #tRessourceTypes[r] do
                  if tIsRessourceEnabled(r, x) then
                     local resourceName = tRessourceTypes[r][x]
                     for w in string.gmatch(resourceName, ".+") do
                        if string.find(line, string.lower(w), 1, true)
                           and not string.find(line, string.lower(w .. "|"), 1, true) then
                           foundResult = lineRaw
                           break
                        end
                     end
                  end
                  if foundResult then break end
               end
               if foundResult then break end
            end
         end
         if foundResult then break end
      end

      if mmx and mmy then
         pcall(Minimap.SetSize, Minimap, mmx, mmy)
      end
      pcall(MMS.RestoreMinimap, MMS)
      Minimap:SetAlpha(1)
      C_Timer.After(0.1, function() GameTooltip:SetAlpha(1) end)
      pcall(tApplyMinimapState, tPrevState)
      pcall(MMS.MinimapScanFastStop, MMS, foundResult)
   end)
end

function SkuFrenchMinimapScanner:MinimapScanFastStop(aResult)
   if aResult then
      if tPrevResult ~= aResult then
         aResult = string.gsub(aResult, "\\", " slash")
         aResult = string.gsub(aResult, "|", " slash")
         SkuOptions.Voice:OutputStringBTtts(aResult, false, true, 0.2)
         tPrevResult = aResult
      end
   else
      tPrevResult = ""
   end
   MMS.noMouseOverNotification = nil
   MMS.IsMMScanning = false
   MMS.MinimapScanFastRunning = false
   if MMS.minimapScannerFrame then
      MMS.minimapScannerFrame.timeCounter = 0
   end
end

function SkuFrenchMinimapScanner:SlashActiveSeekings()
   local found = false
   local numTypes = GetNumTrackingTypes and GetNumTrackingTypes() or 0
   for i = 1, numTypes do
      local name, _, active = GetTrackingInfo(i)
      if type(name) == "table" then
         local t = name
         name   = t.name
         active = t.active
      end
      if active then
         print("|cff00ff00[Actif]|r " .. (name or "?"))
         SkuOptions.Voice:OutputStringBTtts(name or "inconnu", false, true, 0.2)
         found = true
      end
   end
   if not found then
      print("Aucune recherche active.")
      SkuOptions.Voice:OutputStringBTtts("Aucune recherche active", false, true, 0.2)
   end
end

-- Inject locales into SkuCore database
-- Sku 42 : les entrées de RessourceTypes sont des tables multi-locales
-- (deDE/enUS/zhCN/ruRU) lues via Sku.LocP ; sur un client frFR, Sku.LocP
-- retombe sur "enUS". On écrit donc les noms français dans enUS ET frFR :
-- même les chemins de scan d'origine de Sku matcheront alors les tooltips français.
local function InjectFrenchLocales()
   if not SkuCore or not SkuCore.RessourceTypes then return end

   -- Chests
   for x = 1, #RessourceTypesFR.chests do
      if SkuCore.RessourceTypes.chests[x] then
         SkuCore.RessourceTypes.chests[x]["enUS"] = RessourceTypesFR.chests[x]
         SkuCore.RessourceTypes.chests[x]["frFR"] = RessourceTypesFR.chests[x]
      else
         SkuCore.RessourceTypes.chests[x] = {
            enUS = RessourceTypesFR.chests[x],
            frFR = RessourceTypesFR.chests[x],
         }
      end
   end

   -- Mining
   for x = 1, #RessourceTypesFR.mining do
      if SkuCore.RessourceTypes.mining[x] then
         SkuCore.RessourceTypes.mining[x]["enUS"] = RessourceTypesFR.mining[x]
         SkuCore.RessourceTypes.mining[x]["frFR"] = RessourceTypesFR.mining[x]
      end
   end

   -- Herbs
   for x = 1, #RessourceTypesFR.herbs do
      if SkuCore.RessourceTypes.herbs[x] then
         SkuCore.RessourceTypes.herbs[x]["enUS"] = RessourceTypesFR.herbs[x]
         SkuCore.RessourceTypes.herbs[x]["frFR"] = RessourceTypesFR.herbs[x]
      end
   end

   -- Gas
   for x = 1, #RessourceTypesFR.gasCollector do
      if SkuCore.RessourceTypes.gasCollector[x] then
         SkuCore.RessourceTypes.gasCollector[x]["enUS"] = RessourceTypesFR.gasCollector[x]
         SkuCore.RessourceTypes.gasCollector[x]["frFR"] = RessourceTypesFR.gasCollector[x]
      end
   end

   -- Bancs de poisson : catégorie absente de Sku, on la crée entièrement
   SkuCore.RessourceTypes.fishing = SkuCore.RessourceTypes.fishing or {}
   for x = 1, #RessourceTypesFR.fishing do
      if SkuCore.RessourceTypes.fishing[x] then
         SkuCore.RessourceTypes.fishing[x]["enUS"] = RessourceTypesFR.fishing[x]
         SkuCore.RessourceTypes.fishing[x]["frFR"] = RessourceTypesFR.fishing[x]
      else
         SkuCore.RessourceTypes.fishing[x] = {
            enUS = RessourceTypesFR.fishing[x],
            frFR = RessourceTypesFR.fishing[x],
         }
      end
   end
end

-- Inject Options in French and Chest/Fishing options dynamically
local function InitOptionsFR()
   if not SkuCore or not SkuCore.options or not SkuCore.options.args or not SkuCore.options.args.ressourceScanning then
      return
   end

   local resScanning = SkuCore.options.args.ressourceScanning

   -- Translate group names
   resScanning.name = "Détection des ressources"
   if resScanning.args.miningNodes then
      resScanning.args.miningNodes.name = "Gisements de minerai"
      for x = 1, #RessourceTypesFR.mining do
         if resScanning.args.miningNodes.args[x] then
            resScanning.args.miningNodes.args[x].name = RessourceTypesFR.mining[x]
         end
      end
   end

   if resScanning.args.herbs then
      resScanning.args.herbs.name = "Plantes et herbes"
      for x = 1, #RessourceTypesFR.herbs do
         if resScanning.args.herbs.args[x] then
            resScanning.args.herbs.args[x].name = RessourceTypesFR.herbs[x]
         end
      end
   end

   if resScanning.args.gasCollector then
      resScanning.args.gasCollector.name = "Nuages de gaz"
      for x = 1, #RessourceTypesFR.gasCollector do
         if resScanning.args.gasCollector.args[x] then
            resScanning.args.gasCollector.args[x].name = RessourceTypesFR.gasCollector[x]
         end
      end
   end

   if resScanning.args.scanAccuracyS then
      resScanning.args.scanAccuracyS.name = "Précision du balayage"
   end
   if resScanning.args.notifyOnRessources then
      resScanning.args.notifyOnRessources.name = "Notifier à la détection"
   end

   -- Ajoute et remplit dynamiquement les catégories absentes de Sku
   -- (coffres, bancs de poisson) : cases cochées par défaut.
   local function tAddOptionalCategory(aKey, aName, aOrder, aNames)
      if resScanning.args[aKey] then return end
      resScanning.args[aKey] = {
         name = aName,
         type = "group",
         order = aOrder,
         args = {},
      }
      for x = 1, #aNames do
         resScanning.args[aKey].args[x] = {
            order = x,
            name = aNames[x],
            desc = "",
            type = "toggle",
            set = function(info, val)
               local tSettings = tGetSkuCoreSettings()
               tSettings.ressourceScanning[aKey] = tSettings.ressourceScanning[aKey] or {}
               tSettings.ressourceScanning[aKey][x] = val
            end,
            get = function(info)
               local tSettings = tGetSkuCoreSettings()
               if not tSettings.ressourceScanning[aKey] then
                  return true
               end
               if tSettings.ressourceScanning[aKey][x] == nil then
                  return true
               end
               return tSettings.ressourceScanning[aKey][x]
            end
         }
      end
   end

   tAddOptionalCategory("chests", "Coffres", 3.5, RessourceTypesFR.chests)
   tAddOptionalCategory("fishing", "Bancs de poisson", 3.6, RessourceTypesFR.fishing)
end

-- Hook on PLAYER_LOGIN to set up overrides and configurations
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, ...)
   if event == "PLAYER_LOGIN" then
      if GetLocale() == "frFR" then
         MMS = MMS or (SkuCore and SkuCore.MinimapScanner)
         if not MMS then
            print("|cffff0000SkuMinimapScannerFR : module SkuCore.MinimapScanner introuvable (version de Sku incompatible).|r")
            return
         end

         InjectFrenchLocales()
         InitOptionsFR()

         -- Remplace les méthodes du sous-module MinimapScanner (Sku 42+).
         -- Core.lua et le pilote OnUpdate appellent SkuCore.MinimapScanner:...,
         -- la résolution se fait au moment de l'appel : nos versions FR sont utilisées.
         MMS.MinimapScanChildFrames = function(self) return SkuFrenchMinimapScanner:MinimapScanChildFrames() end
         MMS.MinimapScanFindActiveRessource = function(self, aX, aY) return SkuFrenchMinimapScanner:MinimapScanFindActiveRessource(aX, aY) end
         MMS.MinimapScan = function(self, aRange) return SkuFrenchMinimapScanner:MinimapScan(aRange) end
         MMS.MinimapScanProcessResults = function(self) return SkuFrenchMinimapScanner:MinimapScanProcessResults() end
         MMS.MinimapScanFast = function(self) return SkuFrenchMinimapScanner:MinimapScanFast() end
         MMS.MinimapScanFastStop = function(self, aResult) return SkuFrenchMinimapScanner:MinimapScanFastStop(aResult) end
         MMS.SlashActiveSeekings = function(self) return SkuFrenchMinimapScanner:SlashActiveSeekings() end

         print("|cff00ff00SkuMinimapScannerFR chargé avec succès !|r")
      end
   end
end)
