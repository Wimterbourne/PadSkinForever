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
        self.assertIn("## Dependencies: EllesmereUI, TriggerBar", toc)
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

    def test_triggerbar_is_the_only_loaded_layout_owner(self):
        core = (ADDON / "Core.lua").read_text()
        toc = (ADDON / "PadSkinForever.toc").read_text()
        options = (ADDON / "Options.lua").read_text()
        self.assertNotIn("ActiveRow.lua", toc)
        self.assertNotIn("Glyphs.lua", toc)
        self.assertNotIn("InitializeActiveRow", core)
        self.assertNotIn("RefreshActiveRow", core)
        self.assertIn("IsTriggerBarLoaded", core)
        self.assertIn("TriggerBar owns layout", options)
        self.assertNotIn('"Layout"', options)
        self.assertNotIn("ns.InitializeGlyphs()", core)
        self.assertNotIn("SlashCmdList", core)

    def test_eui_theme_uses_owned_button_overlays(self):
        appearance = (ADDON / "Appearance.lua").read_text()
        self.assertIn("S.Panel", appearance)
        self.assertIn('CreateFrame("Frame", nil, button, "BackdropTemplate")', appearance)
        self.assertIn("SetFixedFrameStrata", appearance)
        self.assertNotIn("SetShapeToSquare", appearance)
        self.assertNotIn("SetShapeToCircle", appearance)
        self.assertNotIn("SetNativeArtAlpha", appearance)


if __name__ == "__main__":
    unittest.main()
