local _, ns = ...

local EUI = EllesmereUI
local badgeOrder = { "BASE", "LT", "RT", "LTRT" }
local badgeLabels = {
    BASE = "B",
    LT = "LT",
    RT = "RT",
    LTRT = "LT+RT",
}
local defaultPositions = {
    BASE = { point = "BOTTOM", relPoint = "BOTTOM", x = -57, y = 190 },
    LT = { point = "BOTTOM", relPoint = "BOTTOM", x = -19, y = 190 },
    RT = { point = "BOTTOM", relPoint = "BOTTOM", x = 19, y = 190 },
    LTRT = { point = "BOTTOM", relPoint = "BOTTOM", x = 57, y = 190 },
}
local badges = {}
local skinFacade
local unlockRegistered = false
local unlockModeActive = false
local activeModifier = "BASE"

local function PositionIsValid(position)
    return type(position) == "table"
        and type(position.point) == "string"
        and type(position.relPoint) == "string"
        and type(position.x) == "number"
        and type(position.y) == "number"
end

local function ApplyPosition(key)
    local badge = badges[key]
    local position = ns.GetDB().badges.positions[key] or defaultPositions[key]
    if not badge or not PositionIsValid(position) then return end

    badge:ClearAllPoints()
    badge:SetPoint(position.point, UIParent, position.relPoint, position.x, position.y)
end

local function SavePosition(key, point, relPoint, x, y)
    if type(point) ~= "string" or type(relPoint) ~= "string"
        or type(x) ~= "number" or type(y) ~= "number" then return end

    ns.GetDB().badges.positions[key] = {
        point = point,
        relPoint = relPoint,
        x = x,
        y = y,
    }
    ApplyPosition(key)
end

local function CreateBadge(key)
    local badge = CreateFrame("Frame", "PadSkinForeverModifier" .. key, UIParent, "BackdropTemplate")
    badge:SetFrameStrata("MEDIUM")
    badge:EnableMouse(false)

    badge.background = badge:CreateTexture(nil, "BACKGROUND")
    badge.background:SetAllPoints()
    badge.background:SetColorTexture(0.035, 0.045, 0.055, 0.92)

    badge.border = CreateFrame("Frame", nil, badge, "BackdropTemplate")
    badge.border:SetAllPoints()
    badge.border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    badge.border:SetBackdropBorderColor(0.25, 0.28, 0.31, 1)

    badge.label = badge:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    badge.label:SetPoint("CENTER")
    badge.label:SetText(badgeLabels[key])
    badge.label:SetTextColor(1, 1, 1)

    badges[key] = badge
    return badge
end

local function ApplyEUISkin()
    for _, key in ipairs(badgeOrder) do
        local badge = badges[key]
        if badge then
            if skinFacade then
                skinFacade.Panel(badge, { noBg = true })
                skinFacade.Font(badge.label, 1, 1, 1)
            end

            if key == activeModifier then
                local r, g, b = 0.05, 0.82, 0.62
                if skinFacade then r, g, b = skinFacade.GetAccentColor() end
                badge.border:SetBackdropBorderColor(r, g, b, 1)
                badge.label:SetTextColor(1, 1, 1)
            else
                badge.border:SetBackdropBorderColor(0.25, 0.28, 0.31, 1)
                badge.label:SetTextColor(0.72, 0.74, 0.76)
            end
        end
    end
end

function ns.RefreshBadges()
    local settings = ns.GetDB().badges

    for _, key in ipairs(badgeOrder) do
        local badge = badges[key]
        if badge then
            badge:SetSize(settings.size, settings.size)
            badge:SetShown(settings.enabled
                and ns.IsTriggerBarLoaded()
                and key ~= "BASE"
                and (unlockModeActive or key == activeModifier))
            ApplyPosition(key)
        end
    end
    ApplyEUISkin()
end

local function OnGamepadStateChanged(state)
    activeModifier = state.activeModifier or "BASE"
    ns.RefreshBadges()
end

local function RegisterUnlockElements()
    if unlockRegistered or not EUI or not EUI.RegisterUnlockElements
        or not EUI.MakeUnlockElement then return end

    local elements = {}
    for index, key in ipairs(badgeOrder) do
        local badgeKey = key
        elements[#elements + 1] = EUI.MakeUnlockElement({
            key = "PadSkinForeverModifier" .. badgeKey,
            label = badgeLabels[badgeKey],
            group = "PadSkinForever Modifiers",
            order = 800 + index,
            noResize = true,
            noSpecLayout = true,
            getFrame = function() return badges[badgeKey] end,
            getSize = function()
                local size = ns.GetDB().badges.size
                return size, size
            end,
            isHidden = function()
                return not ns.GetDB().badges.enabled
                    or not ns.IsTriggerBarLoaded()
                    or badgeKey == "BASE"
            end,
            savePos = function(_, point, relPoint, x, y)
                SavePosition(badgeKey, point, relPoint, x, y)
            end,
            loadPos = function()
                return ns.GetDB().badges.positions[badgeKey] or defaultPositions[badgeKey]
            end,
            clearPos = function()
                local source = defaultPositions[badgeKey]
                ns.GetDB().badges.positions[badgeKey] = {
                    point = source.point,
                    relPoint = source.relPoint,
                    x = source.x,
                    y = source.y,
                }
            end,
            applyPos = function() ApplyPosition(badgeKey) end,
        })
    end

    EUI:RegisterUnlockElements(elements, ns.ADDON_NAME)
    unlockRegistered = true

    if EUI.RegisterUnlockModeListener then
        EUI:RegisterUnlockModeListener(ns.ADDON_NAME, function(active)
            unlockModeActive = active
            ns.RefreshBadges()
        end)
    end
end

function ns.InitializeBadges()
    if next(badges) then return end

    for _, key in ipairs(badgeOrder) do CreateBadge(key) end
    ns.RefreshBadges()
    RegisterUnlockElements()
end

if EUI and EUI.RegisterSkin then
    EUI.RegisterSkin(ns.ADDON_NAME, function(S)
        ns.skinFacade = S
        skinFacade = S
        S.OnLooksChanged(function()
            ns.RefreshBadges()
            if ns.RefreshAppearance then ns.RefreshAppearance() end
        end)
        ApplyEUISkin()
        if ns.ApplyAppearanceSkin then ns.ApplyAppearanceSkin() end
    end)
end

ns.RegisterGamepadStateListener(OnGamepadStateChanged)
