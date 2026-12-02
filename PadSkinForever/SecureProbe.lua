local _, ns = ...

local installed = false
local controller
local wrapped = setmetatable({}, { __mode = "k" })

local function ProbeEnabled()
    local db = ns.GetDB()
    return db and db.diagnostics and db.diagnostics.secureProbe == true
end

local function RecordProbe(_, kind)
    local combat = InCombatLockdown and InCombatLockdown()
    print(("|cff0cd29fPadSkinForever probe:|r %s (%s)"):format(
        kind or "unknown",
        combat and "combat" or "out of combat"
    ))
end

local function Wrap(frame, script, kind)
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

    local preBody = ("return nil, %q"):format(kind)
    local postBody = [[control:CallMethod("RecordProbe", message)]]
    local ok, err = pcall(SecureHandlerWrapScript, frame, script, controller, preBody, postBody)
    if not ok then
        print(("|cffff5555PadSkinForever probe could not wrap %s:|r %s"):format(script, tostring(err)))
        return false
    end

    scripts[script] = true
    return true
end

local function WrapButton(button)
    if not button then return end
    Wrap(button, "OnShow", "native button shown")
    Wrap(button, "OnClick", "native button click")
    Wrap(button.TargetReticleAnimFrame, "OnHide", "targeting ended")
end

local function WrapActionBar(bar)
    if not bar then return end

    Wrap(bar, "OnShow", "active bar shown")
    if type(bar.actionButtons) == "table" then
        for _, button in ipairs(bar.actionButtons) do
            WrapButton(button)
        end
    end
end

local function WrapFlyoutButtons()
    local popup = _G.GamepadSpellFlyout
    if not popup or type(popup.buttons) ~= "table" then return end

    local armed = 0
    for _, button in ipairs(popup.buttons) do
        if Wrap(button, "OnClick", "flyout selection") then
            armed = armed + 1
        end
    end

    if armed > 0 then
        print(("|cff0cd29fPadSkinForever probe:|r %d flyout selections armed"):format(armed))
    end
end

local function InstallFlyoutProbe()
    local popup = _G.GamepadSpellFlyout
    if not popup then return end

    Wrap(popup, "OnHide", "flyout hidden")

    if type(popup.Toggle) == "function" then
        hooksecurefunc(popup, "Toggle", function()
            if not InCombatLockdown() then
                WrapFlyoutButtons()
            end
        end)
    end
end

function ns.InitializeSecureProbe()
    if installed or not ProbeEnabled() then return end
    installed = true

    controller = CreateFrame("Frame", "PadSkinForeverSecureProbe", UIParent, "SecureHandlerBaseTemplate")
    controller.RecordProbe = RecordProbe

    local frame = _G.GamepadMainActionBarFrame
    local pageUnit = frame and frame.PageUnit
    local actionBars = pageUnit and pageUnit.actionBars
    if type(actionBars) ~= "table" then
        print("|cffff5555PadSkinForever probe:|r native gamepad action bars were not found")
        return
    end

    for _, bar in pairs(actionBars) do
        WrapActionBar(bar)
    end
    InstallFlyoutProbe()

    print("|cff0cd29fPadSkinForever probe enabled.|r No layout changes are active.")
end
