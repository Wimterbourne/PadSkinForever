"""Dependency-free structural checks.

These checks cannot reproduce World of Warcraft's protected-frame or taint
model. Native-frame changes still require in-game testing.
"""

from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "PadSkinForever"


class AddonStructureTests(unittest.TestCase):
    def test_toc_targets_forever_and_loads_existing_files(self):
        toc = (ADDON / "PadSkinForever.toc").read_text()
        self.assertIn("## Interface: 16001", toc)
        self.assertIn("## Dependencies: EllesmereUI", toc)
        self.assertNotIn("TriggerBar", toc)
        self.assertNotIn("Masque", toc)
        self.assertIn("## SavedVariables: PadSkinForeverDB", toc)
        self.assertTrue((ADDON / "Media" / "PSFLogo.svg").is_file())
        self.assertTrue((ADDON / "Media" / "PSFLogo.tga").is_file())

        lua_entries = [
            line.strip()
            for line in toc.splitlines()
            if line.strip().endswith(".lua") and not line.lstrip().startswith("#")
        ]
        self.assertTrue(lua_entries)
        for entry in lua_entries:
            self.assertTrue((ADDON / entry).is_file(), entry)

    def test_public_eui_apis_are_used(self):
        source = "\n".join(path.read_text() for path in ADDON.glob("*.lua"))
        for api in (
            "RegisterPlugin",
            "RegisterSkin",
            "RegisterUnlockElements",
            "MakeUnlockElement",
        ):
            self.assertIn(api, source)

    def test_no_binding_or_secure_action_ownership(self):
        source = "\n".join(path.read_text() for path in ADDON.glob("*.lua"))
        forbidden = (
            r"\bSetBinding\b",
            r"\bSetOverrideBinding",
            r"\bSecureActionButtonTemplate\b",
            r"\bSetAttribute\s*\(",
            r"\bSetCVar\s*\(",
        )
        for pattern in forbidden:
            self.assertIsNone(re.search(pattern, source), pattern)

    def test_native_gamepad_frame_is_not_moved_or_reparented(self):
        gamepad = (ADDON / "Gamepad.lua").read_text()
        for operation in ("SetPoint", "ClearAllPoints", "SetParent", "SetSize"):
            self.assertNotIn(operation, gamepad)

    def test_independent_native_architecture(self):
        core = (ADDON / "Core.lua").read_text()
        toc = (ADDON / "PadSkinForever.toc").read_text()
        options = (ADDON / "Options.lua").read_text()
        self.assertIn("ActiveRow.lua", toc)
        self.assertNotIn("LayoutProof.lua", toc)
        self.assertNotIn("PetFlyoutMovers.lua", toc)
        self.assertNotIn("Glyphs.lua", toc)
        self.assertIn("SecureProbe.lua", toc)
        self.assertIn("InitializeActiveRow", core)
        self.assertNotIn("TriggerBar", core)
        self.assertNotIn("TriggerBar", options)
        self.assertIn("Experimental active row", options)
        self.assertIn("Preserve native fallback", options)
        self.assertNotIn('"Layout"', options)
        self.assertNotIn("ns.InitializeGlyphs()", core)
        self.assertNotIn("SlashCmdList", core)
        source = "\n".join(path.read_text() for path in ADDON.glob("*.lua"))
        self.assertNotIn(".anchorInfo", source)

    def test_secure_probe_is_diagnostic_only(self):
        core = (ADDON / "Core.lua").read_text()
        probe = (ADDON / "SecureProbe.lua").read_text()
        self.assertRegex(core, r"secureProbe\s*=\s*false")
        self.assertRegex(core, r"enabled\s*=\s*false")
        self.assertIn("SecureHandlerWrapScript", probe)
        self.assertIn("SecureHandlerBaseTemplate", probe)
        for operation in (
            "SetPoint",
            "ClearAllPoints",
            "SetParent",
            "SetSize",
            "SetBinding",
            "SetOverrideBinding",
            "RegisterStateDriver",
        ):
            self.assertNotIn(operation, probe)

    def test_eight_button_active_row_does_not_own_gameplay(self):
        row = (ADDON / "ActiveRow.lua").read_text()
        self.assertIn("SecureHandlerWrapScript", row)
        self.assertIn("ClearAllPoints", row)
        self.assertIn("SetPoint", row)
        self.assertIn("InCombatLockdown", row)
        self.assertIn("BUTTON_ORDER = { 1, 2, 4, 3, 5, 6, 8, 7 }", row)
        self.assertIn('WrapRelayout(popup, "OnHide")', row)
        self.assertIn('WrapRelayout(button, "OnClick")', row)
        self.assertIn("EUI.MakeUnlockElement", row)
        self.assertIn("EUI:RegisterUnlockElements", row)
        self.assertIn('key = "PadSkinForeverActiveRow"', row)
        for operation in (
            "SetBinding",
            "SetOverrideBinding",
            "RegisterStateDriver",
            "SecureActionButtonTemplate",
            'SetAttribute("action"',
        ):
            self.assertNotIn(operation, row)

    def test_shoulder_indicator_movers_are_visual_only(self):
        core = (ADDON / "Core.lua").read_text()
        shoulders = (ADDON / "ShoulderIndicators.lua").read_text()
        self.assertRegex(core, r"shoulderIndicators\s*=\s*\{")
        self.assertRegex(shoulders, r"IndicatorsEnabled")
        self.assertIn("LeftShoulderBackground", shoulders)
        self.assertIn("RightShoulderBackground", shoulders)
        self.assertIn("LeftShoulderIcon", shoulders)
        self.assertIn("RightShoulderIcon", shoulders)
        self.assertIn("LeftShoulderHighlight", shoulders)
        self.assertIn("RightShoulderHighlight", shoulders)
        self.assertIn("EUI.MakeUnlockElement", shoulders)
        self.assertIn("InCombatLockdown", shoulders)
        for operation in (
            "SetBinding",
            "SetOverrideBinding",
            "SetAttribute",
            "RegisterStateDriver",
            "SetCVar",
        ):
            self.assertNotIn(operation, shoulders)

    def test_eui_theme_uses_owned_button_overlays(self):
        appearance = (ADDON / "Appearance.lua").read_text()
        self.assertIn("S.Panel", appearance)
        self.assertIn('CreateFrame("Frame", nil, button, "BackdropTemplate")', appearance)
        self.assertIn("SetBackdropBorderColor", appearance)
        self.assertIn("SetFixedFrameStrata", appearance)
        self.assertNotIn("SetShapeToSquare", appearance)
        self.assertNotIn("SetShapeToCircle", appearance)
        self.assertNotIn("SetNativeArtAlpha", appearance)

    def test_modifier_option_controls_only_blizzard_indicators(self):
        toc = (ADDON / "PadSkinForever.toc").read_text()
        core = (ADDON / "Core.lua").read_text()
        options = (ADDON / "Options.lua").read_text()
        indicators = (ADDON / "ModifierIndicators.lua").read_text()
        self.assertNotIn("Badges.lua", toc)
        self.assertIn("ModifierIndicators.lua", toc)
        self.assertIn("nativeModifierIndicators", core)
        self.assertIn("Show Blizzard modifier indicators", options)
        self.assertIn("pageUnit.LeftIcon", indicators)
        self.assertIn("pageUnit.RightIcon", indicators)
        self.assertIn("pageUnit.CenteredIcons", indicators)
        self.assertNotIn("CreateFrame", indicators)
        self.assertNotIn("SetPoint", indicators)


if __name__ == "__main__":
    unittest.main()
