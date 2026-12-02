local _, ns = ...

local EUI = EllesmereUI
local borders = setmetatable({}, { __mode = "k" })
local initialized = false

local function GetSettings()
    return ns.GetDB().appearance
end

local function ForEachGamepadButton(callback)
    local frame = _G.GamepadMainActionBarFrame
    local pageUnit = frame and frame.PageUnit
    local actionBars = pageUnit and pageUnit.actionBars
    if type(actionBars) ~= "table" then return false end

    local seen = {}
    for _, bar in pairs(actionBars) do
        if type(bar) == "table" and not seen[bar] then
            seen[bar] = true
            for _, side in ipairs({ "Left", "Right" }) do
                local group = bar[side]
                if type(group) == "table" then
                    for index = 1, 4 do
                        local button = group["ActionButton" .. index]
                        if button then callback(button) end
                    end
                end
            end
        end
    end
    return true
end

local function ApplyEUISkin()
    local S = ns.skinFacade
    if not S then return end
    for _, border in pairs(borders) do
        S.Panel(border, { noBg = true })
    end
end

function ns.ApplyAppearanceSkin()
    ApplyEUISkin()
    ns.RefreshAppearance()
end

local function CreateBorder(button)
    if borders[button] then return end

    local border = CreateFrame("Frame", nil, button, "BackdropTemplate")
    border:SetAllPoints(button)
    border:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    border:SetBackdropBorderColor(0.05, 0.82, 0.62, 1)
    border:SetFrameStrata("MEDIUM")
    if border.SetFixedFrameStrata then border:SetFixedFrameStrata(true) end
    border:SetFrameLevel(button:GetFrameLevel() + 20)
    border:EnableMouse(false)
    borders[button] = border
end

function ns.RefreshAppearance()
    if not initialized then return end
    local shown = GetSettings().flat
    for _, border in pairs(borders) do
        border:SetShown(shown)
    end
    ApplyEUISkin()
end

function ns.InitializeAppearance()
    if initialized then
        ns.RefreshAppearance()
        return
    end

    initialized = ForEachGamepadButton(CreateBorder)
    if not initialized then return end
    ApplyEUISkin()
    ns.RefreshAppearance()
end

ns.RegisterGamepadStateListener(function()
    if not initialized then ns.InitializeAppearance() end
    ns.RefreshAppearance()
end)

if EUI and EUI.RegisterSkin then
    EUI.RegisterSkin(ns.ADDON_NAME, function(S)
        ns.skinFacade = S
        S.OnLooksChanged(function()
            ns.RefreshAppearance()
        end)
        if ns.ApplyAppearanceSkin then ns.ApplyAppearanceSkin() end
    end)
end
