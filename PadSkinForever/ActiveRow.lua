local _, ns = ...

local EUI = EllesmereUI
local initialized = false
local controller
local wrapped = setmetatable({}, { __mode = "k" })
local BUTTON_ORDER = { 1, 2, 4, 3, 5, 6, 8, 7 }
local defaultPosition = {
    point = "BOTTOM",
    relPoint = "BOTTOM",
    x = 0,
    y = 150,
}

local RELAYOUT = [=[
    local owner = control or self
    for i = 1, 128 do
        local button = owner:GetFrameRef("button" .. i)
        if button then
            local slot = (i - 1) % 8
            local x = (slot * 40) - 140
            button:ClearAllPoints()
            button:SetPoint("CENTER", owner, "CENTER", x, 0)
        end
    end
]=]

local function ActiveRowEnabled()
    local db = ns.GetDB()
    return db and db.layout and db.layout.enabled == true
end

local function PositionIsValid(position)
    return type(position) == "table"
        and type(position.point) == "string"
        and type(position.relPoint) == "string"
        and type(position.x) == "number"
        and type(position.y) == "number"
end

local function ApplyPosition()
    if not controller then return end
    if InCombatLockdown and InCombatLockdown() then return end

    local db = ns.GetDB()
    local position = db and db.layout and db.layout.position or defaultPosition
    if not PositionIsValid(position) then position = defaultPosition end

    controller:ClearAllPoints()
    controller:SetPoint(
        position.point,
        UIParent,
        position.relPoint,
        position.x,
        position.y
    )
end

local function SavePosition(_, point, relPoint, x, y)
    local position = {
        point = point,
        relPoint = relPoint,
        x = x,
        y = y,
    }
    if not PositionIsValid(position) then return end

    ns.GetDB().layout.position = position
    ApplyPosition()
end

local function RegisterUnlockElement()
    if not EUI or not EUI.RegisterUnlockElements
        or not EUI.MakeUnlockElement then return end

    local element = EUI.MakeUnlockElement({
        key = "PadSkinForeverActiveRow",
        label = "Active gamepad row",
        group = "PadSkinForever",
        order = 800,
        noResize = true,
        noSpecLayout = true,
        getFrame = function() return controller end,
        getSize = function() return 320, 40 end,
        isHidden = function() return false end,
        savePos = SavePosition,
        loadPos = function()
            return ns.GetDB().layout.position or defaultPosition
        end,
        clearPos = function()
            ns.GetDB().layout.position = {
                point = defaultPosition.point,
                relPoint = defaultPosition.relPoint,
                x = defaultPosition.x,
                y = defaultPosition.y,
            }
        end,
        applyPos = ApplyPosition,
    })

    EUI:RegisterUnlockElements({ element }, ns.ADDON_NAME)
end

local function WrapRelayout(frame, script)
    if not frame or type(frame.HasScript) ~= "function" or not frame:HasScript(script) then
        return false
    end

    local scripts = wrapped[frame]
    if not scripts then
        scripts = {}
        wrapped[frame] = scripts
    elseif scripts[script] then
        return true
    end

    local preBody = [[return nil, "relayout"]]
    local ok, err = pcall(SecureHandlerWrapScript, frame, script, controller, preBody, RELAYOUT)
    if not ok then
        print(("|cffff5555PadSkinForever active row could not wrap %s:|r %s"):format(
            script,
            tostring(err)
        ))
        return false
    end

    scripts[script] = true
    return true
end

local function RegisterActiveButtons(actionBars)
    local count = 0
    local bars = 0
    local seen = {}

    for _, bar in pairs(actionBars) do
        if bar and not seen[bar] and type(bar.actionButtons) == "table" then
            seen[bar] = true
            bars = bars + 1
            for _, index in ipairs(BUTTON_ORDER) do
                local button = bar.actionButtons[index]
                if button then
                    count = count + 1
                    controller:SetFrameRef("button" .. count, button)
                    if index == 1 then
                        WrapRelayout(button, "OnShow")
                    end
                    WrapRelayout(button, "OnClick")
                end
            end
        end
    end

    return count, bars
end

local function WrapFlyoutButtons()
    local popup = _G.GamepadSpellFlyout
    if not popup or type(popup.buttons) ~= "table" then return end

    for _, button in ipairs(popup.buttons) do
        WrapRelayout(button, "OnClick")
    end
end

local function InstallFlyoutRelayout()
    local popup = _G.GamepadSpellFlyout
    if not popup then return end

    WrapRelayout(popup, "OnHide")

    if type(popup.Toggle) == "function" then
        hooksecurefunc(popup, "Toggle", function()
            if not InCombatLockdown() then
                WrapFlyoutButtons()
            end
        end)
    end
end

function ns.InitializeActiveRow()
    if initialized or not ActiveRowEnabled() then return end
    initialized = true

    if InCombatLockdown and InCombatLockdown() then
        print("|cffff5555PadSkinForever active row:|r reload outside combat")
        return
    end

    local frame = _G.GamepadMainActionBarFrame
    local pageUnit = frame and frame.PageUnit
    local actionBars = pageUnit and pageUnit.actionBars
    if type(actionBars) ~= "table" then
        print("|cffff5555PadSkinForever active row:|r native gamepad action bars were not found")
        return
    end

    controller = CreateFrame(
        "Frame",
        "PadSkinForeverActiveRowAnchor",
        UIParent,
        "SecureHandlerBaseTemplate"
    )
    controller:SetSize(320, 40)
    ApplyPosition()

    local count, bars = RegisterActiveButtons(actionBars)
    if count == 0 then
        print("|cffff5555PadSkinForever active row:|r no native buttons were found")
        return
    end

    InstallFlyoutRelayout()
    controller:Execute(RELAYOUT)
    RegisterUnlockElement()
    print(("|cff0cd29fPadSkinForever active row enabled:|r 8 buttons across %d native bars"):format(bars))
end

ns.RefreshLayoutPosition = ApplyPosition
