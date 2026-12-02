local _, ns = ...

local state = {
    frameFound = false,
    compact = nil,
    prompts = nil,
    emptyBars = nil,
    activeModifier = "BASE",
}
local frameHooksInstalled = false
local activeCallbackRegistered = false
local stateListeners = {}

function ns.RegisterGamepadStateListener(callback)
    if type(callback) ~= "function" then return end
    stateListeners[#stateListeners + 1] = callback
end

local function ReadBoolCVar(name)
    local value = GetCVar and GetCVar(name)
    if value == nil then return nil end
    return value == "1"
end

local function RefreshState()
    local frame = _G.GamepadMainActionBarFrame
    state.frameFound = frame ~= nil
    if frame then
        state.compact = frame.useCompactLayout
        state.prompts = frame.showButtonIcons
        state.emptyBars = frame.showEmptyBars

        local pageUnit = frame.PageUnit
        local actionBars = pageUnit and pageUnit.actionBars
        local activeBar = pageUnit and pageUnit.GetActiveBar and pageUnit:GetActiveBar()
        if actionBars and activeBar == actionBars.leftBar then
            state.activeModifier = "LT"
        elseif actionBars and activeBar == actionBars.rightBar then
            state.activeModifier = "RT"
        elseif actionBars and activeBar == actionBars.bottomBar then
            state.activeModifier = "LTRT"
        elseif actionBars and activeBar == actionBars.shortcutsBar then
            state.activeModifier = "SHORTCUTS"
        elseif actionBars and activeBar == actionBars.friendlyTargetingBar then
            state.activeModifier = "FRIENDLY"
        elseif actionBars and activeBar == actionBars.hostileTargetingBar then
            state.activeModifier = "HOSTILE"
        elseif actionBars and activeBar == actionBars.possessBar then
            state.activeModifier = "PET"
        elseif actionBars and activeBar == actionBars.stanceBar then
            state.activeModifier = "STANCE"
        else
            state.activeModifier = "BASE"
        end
    else
        state.compact = nil
        state.prompts = ReadBoolCVar("GamepadShowActionBarButtonPrompts")
        state.emptyBars = ReadBoolCVar("GamepadShowEmptyActionbars")
        state.activeModifier = "BASE"
    end

    for _, callback in ipairs(stateListeners) do
        callback(state)
    end
end

local function InstallActiveBarCallback(owner)
    if activeCallbackRegistered then return end

    local frame = _G.GamepadMainActionBarFrame
    local pageUnit = frame and frame.PageUnit
    if not pageUnit or type(pageUnit.RegisterActiveActionBarUpdatedCallback) ~= "function" then return end

    pageUnit:RegisterActiveActionBarUpdatedCallback(RefreshState, owner)
    activeCallbackRegistered = true
end

local function InstallReadOnlyHooks()
    if frameHooksInstalled then return end

    local frame = _G.GamepadMainActionBarFrame
    if not frame or not hooksecurefunc then return end

    for _, method in ipairs({
        "SetUseCompactLayout",
        "SetShowEmptyBars",
        "SetShowButtonPrompts",
        "SetShowHighlight",
        "SetShouldExpand",
    }) do
        if type(frame[method]) == "function" then
            hooksecurefunc(frame, method, RefreshState)
        end
    end
    frameHooksInstalled = true
end

function ns.GetGamepadState()
    RefreshState()
    return state
end

function ns.InitializeGamepadObserver()
    if ns.gamepadObserver then return end

    local observer = CreateFrame("Frame")
    ns.gamepadObserver = observer
    observer:RegisterEvent("ADDON_LOADED")
    observer:RegisterEvent("CVAR_UPDATE")
    observer:RegisterEvent("PLAYER_ENTERING_WORLD")
    observer:RegisterEvent("PLAYER_REGEN_ENABLED")
    observer:SetScript("OnEvent", function()
        InstallReadOnlyHooks()
        InstallActiveBarCallback(observer)
        RefreshState()
    end)

    InstallReadOnlyHooks()
    InstallActiveBarCallback(observer)
    RefreshState()
end
