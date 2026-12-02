# PadSkinForever

PadSkinForever adds EllesmereUI presentation to Blizzard's native gamepad
action bars on World of Warcraft Forever.

The add-on is being rebuilt around a strict ownership boundary:

- Blizzard owns actions, bindings, paging, prompts, flyouts, and gameplay logic.
- PadSkinForever owns its optional row layout, EUI visual overlays, and modifier
  badges.
- EllesmereUI supplies the settings panel, live visual theme, and Unlock Mode.

## Current alpha

The experimental active row places Blizzard's eight active D-pad and face
buttons in one horizontal row. It is disabled by default and requires a reload
to enable or disable. Blizzard continues to own every action, binding, page,
prompt, flyout, special state, and gameplay decision.
The `/psf` commands are also disabled because typed add-on commands can taint
Forever's gamepad binding stack; open PadSkinForever through EllesmereUI.

The current foundation provides:

- EllesmereUI Appearance and Compatibility pages;
- four PadSkinForever-owned modifier badges;
- independent badge placement through EllesmereUI Unlock Mode;
- one Unlock Mode mover for the complete experimental active row;
- live EUI skin and font integration for those badges;
- read-only observation of Blizzard's native gamepad frame and relevant CVars;
- optional PSF-owned borders on Blizzard's native action buttons.

The public skin facade is hosted by the optional EllesmereUI Blizzard Skins+
module. When that module or third-party skinning is disabled, PadSkinForever
keeps a small built-in border and badge fallback.

BASE intentionally has no badge. EUI glow styles remain reserved for future
individual proc, checked, and highlight states, never for a complete row.

## Requirements

- World of Warcraft Forever, Interface `16001`
- EllesmereUI

Install the `PadSkinForever` directory in the client's `Interface/AddOns`
directory. The repository can also be symlinked there during development.

## Safety model

PadSkinForever does not create replacement bindings, secure action buttons, or
binding-stack changes. It does not write Blizzard gamepad CVars, reparent
native buttons, or assign their actions. The optional row changes only anchors
and securely restores them after Blizzard's modifier, click, and flyout paths.
Disabling it and reloading restores the native layout.

BASE/LT/RT/LT+RT, button presses, targeting, and flyout closure were validated
in game. Vehicle/possess and stance replacement bars remain structurally
covered but were not available for ingame validation. External add-on code and
assets are not copied.

## Development checks

Run the dependency-free static checks with:

```bash
python3 -m unittest discover -s tests -v
```

These checks cannot reproduce WoW's taint model. Every change that touches
native gamepad frames must still be tested in-game with taint logging enabled.
