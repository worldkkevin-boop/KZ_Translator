-- KZ_Translator — Traducao EN->PTBR no chat
-- Baseado no padrao do WoWTranslate (vanilla 1.12)

KZT_ENABLED = true
KZT_COLOR   = "00ff00"

-- Textos de sistema para nao traduzir (palavras que indicam mensagem de sistema)
local KZT_SKIP_PATTERNS = {
    "attempts to run",
    "attempts to flee",
    "You receive loot",
    "You gain",
    "You lose",
    "gains experience",
    "has died",
    "has been killed",
    "points at",
    "falls to",
    "slain by",
    "is victorious",
    "has captured",
}

local function KZT_IsSystemMsg(text)
    if not text then return false end
    local lower = string.lower(text)
    for i = 1, table.getn(KZT_SKIP_PATTERNS) do
        if string.find(lower, KZT_SKIP_PATTERNS[i], 1, true) then
            return true
        end
    end
    return false
end

local function KZT_Translate(msg)
    if not KZT_ENABLED or not msg then return msg end

    -- 1. Frases completas primeiro
    if KZT_PHRASES then
        local lower = string.lower(msg)
        for phrase, tr in pairs(KZT_PHRASES) do
            if string.find(lower, phrase, 1, true) then
                local pattern = string.gsub(phrase, "%a", function(c)
                    return "[" .. string.lower(c) .. string.upper(c) .. "]"
                end)
                msg = string.gsub(msg, pattern, "[" .. tr .. "]", 1)
            end
        end
    end

    -- 2. Palavras individuais
    msg = string.gsub(msg, "([%a%d']+)", function(word)
        local w = string.lower(word)
        local t = (KZT_DICT and KZT_DICT[w])
               or (KZT_WORDS_EXTRA and KZT_WORDS_EXTRA[w])
               or (KZT_WORDS_COMMON and KZT_WORDS_COMMON[w])
        if t then
            return word .. " (|cff" .. KZT_COLOR .. t .. "|r)"
        end
        return word
    end)

    return msg
end

local function KZT_HookChatFrames()
    local numFrames = NUM_CHAT_WINDOWS or 7
    for i = 1, numFrames do
        local frame = getglobal("ChatFrame" .. i)
        if frame and frame.AddMessage and not frame.KZT_Hooked then
            frame.KZT_Hooked = true
            local _origAdd = frame.AddMessage
            frame.AddMessage = function(self, text, r, g, b, id, holdTime)
                if text and KZT_ENABLED and not KZT_IsSystemMsg(text) then
                    text = KZT_Translate(text)
                end
                return _origAdd(self, text, r, g, b, id, holdTime)
            end
        end
    end
    DEFAULT_CHAT_FRAME:AddMessage("|cff2ecc40[KZ Translator]|r Ativo em " .. (NUM_CHAT_WINDOWS or 7) .. " frames. /kzt para ajuda.")
end

SLASH_KZTRANSLATOR1 = "/kzt"
SLASH_KZTRANSLATOR2 = "/kztranslator"
SlashCmdList["KZTRANSLATOR"] = function(msg)
    if not msg then msg = "" end
    local cmd = string.lower(string.gsub(msg, "^%s*(.-)%s*$", "%1"))
    if cmd == "on" then
        KZT_ENABLED = true
        DEFAULT_CHAT_FRAME:AddMessage("|cff2ecc40[KZ Translator]|r Ativado!")
    elseif cmd == "off" then
        KZT_ENABLED = false
        DEFAULT_CHAT_FRAME:AddMessage("|cffff4444[KZ Translator]|r Desativado.")
    elseif cmd == "test" then
        local test = "one last slot, someone would like join us for zf ty gl"
        DEFAULT_CHAT_FRAME:AddMessage("|cff2ecc40[KZ Translator]|r Teste: " .. KZT_Translate(test))
    elseif string.sub(cmd, 1, 6) == "color " then
        local c = string.sub(cmd, 7)
        if string.len(c) == 6 then
            KZT_COLOR = c
            DEFAULT_CHAT_FRAME:AddMessage("|cff2ecc40[KZ Translator]|r Cor: |cff" .. c .. c .. "|r")
        end
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cff2ecc40[KZ Translator]|r /kzt on|off|test|color RRGGBB")
    end
end

local KZTFrame = CreateFrame("Frame")
KZTFrame:RegisterEvent("PLAYER_LOGIN")
KZTFrame:SetScript("OnEvent", function()
    KZT_HookChatFrames()
    if KZT_MinimapInit then KZT_MinimapInit() end
    KZTFrame:UnregisterAllEvents()
end)
