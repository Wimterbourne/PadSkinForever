local _, ns = ...

local registered = false

local function BuildPage(pageName, parent, yOffset)
    local W = EllesmereUI.Widgets
    local db = ns.GetDB()
    local y = yOffset
    local _, h

    if pageName == "Appearance" then
        _, h = W:SectionHeader(parent, "TRIGGERBAR THEME", y); y = y - h
        _, h = W:Toggle(parent, "EUI action-button borders", y,
            function() return db.appearance.flat end,
            function(value)
                db.appearance.flat = value
                ns.RefreshAppearance()
            end,
            "Adds PadSkinForever-owned EUI borders. TriggerBar remains the sole layout owner."); y = y - h

        _, h = W:SectionHeader(parent, "MODIFIER BADGES", y); y = y - h
        _, h = W:Toggle(parent, "Show modifier badges", y,
            function() return db.badges.enabled end,
            function(value)
                db.badges.enabled = value
                ns.RefreshBadges()
            end); y = y - h
        _, h = W:Slider(parent, "Badge size", y, 24, 64, 1,
            function() return db.badges.size end,
            function(value)
                db.badges.size = value
                ns.RefreshBadges()
            end); y = y - h
    elseif pageName == "Compatibility" then
        _, h = W:SectionHeader(parent, "TRIGGERBAR INTEGRATION", y); y = y - h
        _, h = W:Toggle(parent, "TriggerBar owns layout", y,
            function() return ns.IsTriggerBarLoaded() end, function() end,
            "Always enabled. PadSkinForever does not position or resize native action buttons."); y = y - h
        _, h = W:Toggle(parent, "Preserve Blizzard bindings and actions", y,
            function() return true end, function() end,
            "PadSkinForever never creates replacement bindings or secure click handlers."); y = y - h
        _, h = W:Toggle(parent, "Preserve Blizzard Edit Mode state", y,
            function() return true end, function() end,
            "Always enabled. Native gamepad-frame placement remains owned by Blizzard."); y = y - h
    end

    return math.abs(y)
end

function ns.RegisterOptions()
    if registered or not EllesmereUI or not EllesmereUI.RegisterPlugin then return end

    registered = EllesmereUI.RegisterPlugin(ns.ADDON_NAME, {
        label = "PadSkinForever",
        position = "bottom",
        modules = {
            {
                key = "GamepadUI",
                title = "Gamepad UI",
                description = "EllesmereUI styling for TriggerBar on WoW Forever.",
                pages = { "Appearance", "Compatibility" },
                buildPage = BuildPage,
                onReset = ns.ResetSettings,
            },
        },
    })
end
