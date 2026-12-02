local _, ns = ...

local initialized = false
local indicators = {}

local function IndicatorsEnabled()
    local db = ns.GetDB()
    return db and db.nativeModifierIndicators
        and db.nativeModifierIndicators.enabled ~= false
end

function ns.RefreshModifierIndicators()
    if not initialized then return end

    local alpha = IndicatorsEnabled() and 1 or 0
    for _, indicator in ipairs(indicators) do
        indicator:SetAlpha(alpha)
    end
end

function ns.InitializeModifierIndicators()
    if initialized then
        ns.RefreshModifierIndicators()
        return
    end

    local frame = _G.GamepadMainActionBarFrame
    local pageUnit = frame and frame.PageUnit
    if not pageUnit then return end

    indicators = {
        pageUnit.LeftIcon,
        pageUnit.RightIcon,
        pageUnit.CenteredIcons,
    }

    for _, indicator in ipairs(indicators) do
        if not indicator then
            indicators = {}
            return
        end
    end

    initialized = true
    ns.RefreshModifierIndicators()
end

ns.RegisterGamepadStateListener(function()
    if not initialized then ns.InitializeModifierIndicators() end
    ns.RefreshModifierIndicators()
end)
