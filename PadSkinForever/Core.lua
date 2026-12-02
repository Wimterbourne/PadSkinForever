local ADDON_NAME, ns = ...

ns.ADDON_NAME = ADDON_NAME
ns.VERSION = "0.2.0-alpha"

local defaults = {
    appearance = {
        flat = false,
    },
    diagnostics = {
        secureProbe = false,
    },
    layout = {
        enabled = false,
        position = {
            point = "BOTTOM",
            relPoint = "BOTTOM",
            x = 0,
            y = 150,
        },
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

local function MigrateSettings(db)
    if db.diagnostics and db.diagnostics.layoutProof == true then
        db.layout = type(db.layout) == "table" and db.layout or {}
        db.layout.enabled = true
    end
    if db.diagnostics then db.diagnostics.layoutProof = nil end
end

function ns.GetDB()
    return PadSkinForeverDB
end

function ns.ResetSettings()
    PadSkinForeverDB = {}
    CopyDefaults(defaults, PadSkinForeverDB)
    if ns.RefreshLayoutPosition then ns.RefreshLayoutPosition() end
    if ns.RefreshBadges then ns.RefreshBadges() end
    if ns.RefreshAppearance then ns.RefreshAppearance() end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == ADDON_NAME then
        PadSkinForeverDB = type(PadSkinForeverDB) == "table" and PadSkinForeverDB or {}
        MigrateSettings(PadSkinForeverDB)
        CopyDefaults(defaults, PadSkinForeverDB)
        if ns.RegisterOptions then ns.RegisterOptions() end
    elseif event == "PLAYER_LOGIN" then
        if ns.InitializeGamepadObserver then ns.InitializeGamepadObserver() end
        if ns.InitializeSecureProbe then ns.InitializeSecureProbe() end
        if ns.InitializeActiveRow then ns.InitializeActiveRow() end
        if ns.InitializeAppearance then ns.InitializeAppearance() end
        if ns.InitializeBadges then ns.InitializeBadges() end
    end
end)
