local _, ns = ...

local registered = false

local function BuildPage(pageName, parent, yOffset)
    local W = EllesmereUI.Widgets
    local db = ns.GetDB()
    local y = yOffset
    local _, h

    if pageName == "Appearance" then
        _, h = W:SectionHeader(parent, "NATIVE ACTION BARS", y); y = y - h
        _, h = W:Toggle(parent, "EUI action-button borders", y,
            function() return db.appearance.flat end,
            function(value)
                db.appearance.flat = value
                ns.RefreshAppearance()
            end,
            "Adds PadSkinForever-owned borders to native gamepad buttons without changing their actions or layout."); y = y - h

        _, h = W:SectionHeader(parent, "MODIFIER INDICATORS", y); y = y - h
        _, h = W:Toggle(parent, "Show Blizzard modifier indicators", y,
            function() return db.nativeModifierIndicators.enabled end,
            function(value)
                db.nativeModifierIndicators.enabled = value
                ns.RefreshModifierIndicators()
            end,
            "Shows or hides Blizzard's native LT, RT, and LT+RT indicators."); y = y - h

        _, h = W:SectionHeader(parent, "SHOULDER TARGETING", y); y = y - h
        _, h = W:Toggle(parent, "Independent LB/RB movers (reload required)", y,
            function() return db.shoulderIndicators.enabled end,
            function(value)
                db.shoulderIndicators.enabled = value
            end,
            "Moves only Blizzard's visual LB/RB targeting indicators. Targeting and bindings remain native."); y = y - h

    elseif pageName == "Compatibility" then
        _, h = W:SectionHeader(parent, "ACTIVE ROW", y); y = y - h
        _, h = W:Toggle(parent, "Experimental active row (reload required)", y,
            function() return db.layout.enabled end,
            function(value)
                db.layout.enabled = value
            end,
            "Moves the active D-pad and face buttons into one secure row. Blizzard keeps actions, bindings, paging, prompts, and flyouts."); y = y - h

        _, h = W:SectionHeader(parent, "NATIVE OWNERSHIP", y); y = y - h
        _, h = W:Toggle(parent, "Preserve Blizzard bindings and actions", y,
            function() return true end, function() end,
            "PadSkinForever never creates replacement bindings or action handlers."); y = y - h
        _, h = W:Toggle(parent, "Preserve native fallback", y,
            function() return true end, function() end,
            "Always enabled. Disabling the experimental row and reloading restores Blizzard's native layout."); y = y - h
        _, h = W:Toggle(parent, "Preserve Blizzard Edit Mode state", y,
            function() return true end, function() end,
            "Always enabled. Native gamepad-frame placement remains owned by Blizzard."); y = y - h

        _, h = W:SectionHeader(parent, "DIAGNOSTICS", y); y = y - h
        _, h = W:Toggle(parent, "Secure event probe (reload required)", y,
            function() return db.diagnostics.secureProbe end,
            function(value)
                db.diagnostics.secureProbe = value
            end,
            "Diagnostic only. Reports secure gamepad events in chat and never changes layout or bindings."); y = y - h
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
                description = "EllesmereUI presentation for native gamepad action bars on WoW Forever.",
                pages = { "Appearance", "Compatibility" },
                buildPage = BuildPage,
                onReset = ns.ResetSettings,
            },
        },
    })
end
