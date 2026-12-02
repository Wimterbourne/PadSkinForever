local _, ns = ...

local EUI = EllesmereUI
local initialized = false
local holders = {}
local nativePositions = {}
local indicatorKeys = { "LEFT", "RIGHT" }
local indicatorLabels = {
    LEFT = "LB targeting indicator",
    RIGHT = "RB targeting indicator",
}
local indicatorRegions = {
    LEFT = {
        background = "LeftShoulderBackground",
        icon = "LeftShoulderIcon",
        highlight = "LeftShoulderHighlight",
        frameName = "PadSkinForeverLeftShoulderIndicator",
    },
    RIGHT = {
        background = "RightShoulderBackground",
        icon = "RightShoulderIcon",
        highlight = "RightShoulderHighlight",
        frameName = "PadSkinForeverRightShoulderIndicator",
    },
}

local function IndicatorsEnabled()
    local db = ns.GetDB()
    return db and db.shoulderIndicators
        and db.shoulderIndicators.enabled == true
end

local function PositionIsValid(position)
    return type(position) == "table"
        and type(position.point) == "string"
        and type(position.relPoint) == "string"
        and type(position.x) == "number"
        and type(position.y) == "number"
end

local function CapturePosition(region)
    local x, y = region:GetCenter()
    if type(x) ~= "number" or type(y) ~= "number" then return nil end

    local regionScale = region:GetEffectiveScale()
    local parentScale = UIParent:GetEffectiveScale()
    local scale = regionScale / parentScale

    return {
        point = "CENTER",
        relPoint = "BOTTOMLEFT",
        x = x * scale,
        y = (y * scale) - 4,
    }
end

local function GetPosition(key)
    local saved = ns.GetDB().shoulderIndicators.positions[key]
    if PositionIsValid(saved) then return saved end
    return nativePositions[key]
end

local function ApplyPosition(key)
    local holder = holders[key]
    local position = GetPosition(key)
    if not holder or not PositionIsValid(position) then return end
    if InCombatLockdown and InCombatLockdown() then return end

    holder:ClearAllPoints()
    holder:SetPoint(
        position.point,
        UIParent,
        position.relPoint,
        position.x,
        position.y
    )
end

local function SavePosition(key, _, point, relPoint, x, y)
    local position = {
        point = point,
        relPoint = relPoint,
        x = x,
        y = y,
    }
    if not PositionIsValid(position) then return end

    ns.GetDB().shoulderIndicators.positions[key] = position
    ApplyPosition(key)
end

local function AttachRegions(holder, background, icon, highlight)
    for _, region in ipairs({ background, icon, highlight }) do
        region:ClearAllPoints()
        region:SetPoint("CENTER", holder, "CENTER")
    end
end

local function CreateIndicator(key, pageUnit)
    local regions = indicatorRegions[key]
    local background = pageUnit[regions.background]
    local icon = pageUnit[regions.icon]
    local highlight = pageUnit[regions.highlight]
    if not background or not icon or not highlight then return false end

    local position = CapturePosition(background)
    if not position then return false end
    nativePositions[key] = position

    local width, height = background:GetSize()
    local holder = CreateFrame("Frame", regions.frameName, UIParent)
    holder:SetSize(width, height)
    holders[key] = holder

    ApplyPosition(key)
    AttachRegions(holder, background, icon, highlight)
    return true
end

local function RegisterUnlockElements()
    if not EUI or not EUI.RegisterUnlockElements
        or not EUI.MakeUnlockElement then return end

    local elements = {}
    for index, key in ipairs(indicatorKeys) do
        local indicatorKey = key
        elements[#elements + 1] = EUI.MakeUnlockElement({
            key = "PadSkinForever" .. indicatorKey .. "ShoulderIndicator",
            label = indicatorLabels[indicatorKey],
            group = "PadSkinForever Shoulder Indicators",
            order = 820 + index,
            noResize = true,
            noSpecLayout = true,
            getFrame = function() return holders[indicatorKey] end,
            getSize = function()
                return holders[indicatorKey]:GetSize()
            end,
            isHidden = function() return false end,
            savePos = function(...)
                SavePosition(indicatorKey, ...)
            end,
            loadPos = function()
                return GetPosition(indicatorKey)
            end,
            clearPos = function()
                ns.GetDB().shoulderIndicators.positions[indicatorKey] = nil
            end,
            applyPos = function() ApplyPosition(indicatorKey) end,
        })
    end

    EUI:RegisterUnlockElements(elements, ns.ADDON_NAME)
end

function ns.RefreshShoulderIndicatorPositions()
    for _, key in ipairs(indicatorKeys) do
        ApplyPosition(key)
    end
end

function ns.InitializeShoulderIndicators()
    if initialized or not IndicatorsEnabled() then return end
    if InCombatLockdown and InCombatLockdown() then
        print("|cffff5555PadSkinForever shoulder indicators:|r reload outside combat")
        return
    end

    local frame = _G.GamepadMainActionBarFrame
    local pageUnit = frame and frame.PageUnit
    if not pageUnit then
        print("|cffff5555PadSkinForever shoulder indicators:|r native indicators were not found")
        return
    end

    for _, key in ipairs(indicatorKeys) do
        if not CreateIndicator(key, pageUnit) then
            print("|cffff5555PadSkinForever shoulder indicators:|r native indicator regions were not found")
            return
        end
    end

    initialized = true
    RegisterUnlockElements()
end
