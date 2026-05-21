-- KZ_TranslatorMenu.lua — Botao no minimapa + menu dropdown

local KZT_MINIMAP_RADIUS = 80
local KZT_MINIMAP_POS    = 225
local kzt_isDragging     = false

-- Posiciona o botao ao redor do minimapa
local function KZT_UpdateMinimapPos()
    local angle = KZT_MINIMAP_POS
    if KZT_DB and KZT_DB.minimapPos then
        angle = tonumber(KZT_DB.minimapPos) or KZT_MINIMAP_POS
    end
    local rads = math.rad(angle)
    local x = 53 - (KZT_MINIMAP_RADIUS * math.cos(rads))
    local y = (KZT_MINIMAP_RADIUS * math.sin(rads)) - 55
    KZTMinimapButton:ClearAllPoints()
    KZTMinimapButton:SetPoint("TOPLEFT", Minimap, "TOPLEFT", x, y)
end

-- Botao no minimapa
local btn = CreateFrame("Button", "KZTMinimapButton", Minimap)
btn:SetWidth(33)
btn:SetHeight(33)
btn:SetFrameStrata("MEDIUM")
btn:SetFrameLevel(8)
btn:EnableMouse(true)
btn:SetMovable(true)
btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
btn:RegisterForDrag("LeftButton")

-- Icone
local icon = btn:CreateTexture(nil, "ARTWORK")
icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
icon:SetWidth(20)
icon:SetHeight(20)
icon:SetPoint("CENTER", btn, "CENTER", 0, 0)

-- Borda padrao
local border = btn:CreateTexture(nil, "OVERLAY")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
border:SetWidth(52)
border:SetHeight(52)
border:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)

-- Highlight
local hl = btn:CreateTexture(nil, "HIGHLIGHT")
hl:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
hl:SetWidth(24)
hl:SetHeight(24)
hl:SetPoint("CENTER", btn, "CENTER", 0, 0)
hl:SetBlendMode("ADD")

-- Drag
btn:SetScript("OnDragStart", function()
    kzt_isDragging = true
    this:SetScript("OnUpdate", function()
        local mx, my = Minimap:GetCenter()
        local scale  = Minimap:GetScale()
        local cx, cy = GetCursorPosition()
        local ui     = UIParent:GetScale()
        local angle  = math.deg(math.atan2(cy/(scale*ui) - my/ui, cx/(scale*ui) - mx/ui))
        if not KZT_DB then KZT_DB = {} end
        KZT_DB.minimapPos = angle
        KZT_UpdateMinimapPos()
    end)
end)
btn:SetScript("OnDragStop", function()
    kzt_isDragging = false
    this:SetScript("OnUpdate", nil)
end)

-- Menu dropdown
local KZTMenu = CreateFrame("Frame", "KZTDropdown", UIParent)
KZTMenu:SetWidth(160)
KZTMenu:SetFrameStrata("DIALOG")
KZTMenu:SetBackdrop({
    bgFile="Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=12,
    insets={left=4,right=4,top=4,bottom=4}
})
KZTMenu:SetBackdropColor(0.05,0.05,0.05,0.95)
KZTMenu:SetBackdropBorderColor(0.4,0.4,0.4,1)
KZTMenu:Hide()

local function KZT_MakeBtn(parent, label, y, onclick)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(148)
    b:SetHeight(22)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", 6, y)
    local hl2 = b:CreateTexture(nil, "HIGHLIGHT")
    hl2:SetAllPoints()
    hl2:SetTexture(0.4,0.7,1,0.15)
    local txt = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    txt:SetAllPoints()
    txt:SetJustifyH("LEFT")
    txt:SetText(label)
    b.label = txt
    b:SetScript("OnClick", onclick)
    return b
end

-- Titulo
local title = KZTMenu:CreateFontString(nil,"OVERLAY","GameFontNormal")
title:SetPoint("TOPLEFT",KZTMenu,"TOPLEFT",8,-8)
title:SetText("|cff2ecc40KZ|r Translator")

-- Separador
local sep = KZTMenu:CreateTexture(nil,"ARTWORK")
sep:SetHeight(1)
sep:SetPoint("TOPLEFT",KZTMenu,"TOPLEFT",6,-22)
sep:SetPoint("TOPRIGHT",KZTMenu,"TOPRIGHT",-6,-22)
sep:SetTexture(0.4,0.4,0.4,0.8)

-- Botao on/off
local btnOnOff = KZT_MakeBtn(KZTMenu, "", -28, function()
    KZT_ENABLED = not KZT_ENABLED
    if KZT_DB then KZT_DB.enabled = KZT_ENABLED end
    if KZT_ENABLED then
        DEFAULT_CHAT_FRAME:AddMessage("|cff2ecc40[KZ Translator]|r Ativado!")
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cffff4444[KZ Translator]|r Desativado.")
    end
    KZTMenu:Hide()
end)

-- Botao cor verde
local btnGreen = KZT_MakeBtn(KZTMenu, "|cff00ff00Cor: Verde|r", -54, function()
    KZT_COLOR = "00ff00"
    if KZT_DB then KZT_DB.color = KZT_COLOR end
    KZTMenu:Hide()
end)

-- Botao cor amarelo
local btnYellow = KZT_MakeBtn(KZTMenu, "|cffFFD700Cor: Amarelo|r", -78, function()
    KZT_COLOR = "FFD700"
    if KZT_DB then KZT_DB.color = KZT_COLOR end
    KZTMenu:Hide()
end)

-- Botao cor ciano
local btnCyan = KZT_MakeBtn(KZTMenu, "|cff00eeffCor: Ciano|r", -102, function()
    KZT_COLOR = "00eeff"
    if KZT_DB then KZT_DB.color = KZT_COLOR end
    KZTMenu:Hide()
end)

KZTMenu:SetHeight(132)

local function KZT_UpdateMenuLabels()
    if KZT_ENABLED then
        btnOnOff.label:SetText("|cffff4444Desativar Traducao|r")
    else
        btnOnOff.label:SetText("|cff00ff00Ativar Traducao|r")
    end
end

-- Clique: esquerdo = toggle on/off rapido, direito = menu
btn:SetScript("OnClick", function()
    if kzt_isDragging then return end
    if arg1 == "RightButton" then
        KZT_UpdateMenuLabels()
        KZTMenu:ClearAllPoints()
        KZTMenu:SetPoint("BOTTOMLEFT", this, "TOPLEFT", 0, 2)
        if KZTMenu:IsShown() then KZTMenu:Hide() else KZTMenu:Show() end
    else
        KZT_ENABLED = not KZT_ENABLED
        if KZT_DB then KZT_DB.enabled = KZT_ENABLED end
        if KZT_ENABLED then
            DEFAULT_CHAT_FRAME:AddMessage("|cff2ecc40[KZ Translator]|r Ativado!")
        else
            DEFAULT_CHAT_FRAME:AddMessage("|cffff4444[KZ Translator]|r Desativado.")
        end
    end
end)

btn:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_LEFT")
    GameTooltip:AddLine("|cff2ecc40KZ|r Translator")
    local status = KZT_ENABLED and "|cff00ff00ATIVO|r" or "|cffff4444INATIVO|r"
    GameTooltip:AddLine("Status: " .. status, 0.8,0.8,0.8)
    GameTooltip:AddLine("Clique: Ativar/Desativar", 0.6,0.6,0.6)
    GameTooltip:AddLine("Clique direito: Menu", 0.6,0.6,0.6)
    GameTooltip:Show()
end)
btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Fecha menu ao clicar fora
local closer = CreateFrame("Frame", nil, UIParent)
closer:SetAllPoints()
closer:SetFrameStrata("DIALOG")
closer:EnableMouse(false)
closer:SetScript("OnMouseDown", function() KZTMenu:Hide() closer:EnableMouse(false) end)
KZTMenu:SetScript("OnShow", function() closer:EnableMouse(true) end)
KZTMenu:SetScript("OnHide", function() closer:EnableMouse(false) end)

-- Inicializa posicao
function KZT_MinimapInit()
    if not KZT_DB then KZT_DB = {} end
    if not KZT_DB.minimapPos then KZT_DB.minimapPos = KZT_MINIMAP_POS end
    if KZT_DB.enabled ~= nil then KZT_ENABLED = KZT_DB.enabled end
    if KZT_DB.color then KZT_COLOR = KZT_DB.color end
    KZT_UpdateMinimapPos()
end