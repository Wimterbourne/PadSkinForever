local ADDON_NAME, ns = ...

ns.ADDON_NAME = ADDON_NAME
ns.VERSION = "0.1.0-alpha"

local defaults = {
    appearance = {
        flat = true,
    },
    badges = {
        enabled = true,
        size = 34,
        positions = {
            BASE = { point = "BOTTOM", relPoint = "BOTTOM", x = -57, y = 190 },
            LT = { point = "BOTTOM", relPoint = "BOTTOM", x = -19, y = 190 },
            RT = { point = "BOTTOM", relPoint = "BOTTOM", x = 19, y = 190 },
            LTRT = { point = "BOTTOM", relPoint = "BOTTOM", x = 57, y = 190 },
        },
    },
}

local function CopyDefaults(source, target)
    for key, value in pairs(source) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then target[key] = {} end
            CopyDefaults(value, target[key])
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

function ns.GetDB()
    return PadSkinForeverDB
end

function ns.IsTriggerBarLoaded()
    return C_AddOns and C_AddOns.IsAddOnLoaded
        and C_AddOns.IsAddOnLoaded("TriggerBar") == true
end

function ns.ResetSettings()
    PadSkinForeverDB = {}
    CopyDefaults(defaults, PadSkinForeverDB)
    if ns.RefreshBadges then ns.RefreshBadges() end
    if ns.RefreshAppearance then ns.RefreshAppearance() end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == ADDON_NAME then
        PadSkinForeverDB = type(PadSkinForeverDB) == "table" and PadSkinForeverDB or {}
        CopyDefaults(defaults, PadSkinForeverDB)
        if ns.RegisterOptions then ns.RegisterOptions() end
    elseif event == "PLAYER_LOGIN" then
        if ns.InitializeGamepadObserver then ns.InitializeGamepadObserver() end
        if ns.InitializeAppearance then ns.InitializeAppearance() end
        if ns.InitializeBadges then ns.InitializeBadges() end
    end
end)
