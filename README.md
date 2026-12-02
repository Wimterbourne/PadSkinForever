# PadSkinForever

PadSkinForever is an EllesmereUI theme companion for
[TriggerBar](https://www.curseforge.com/wow/addons/triggerbar) on World of
Warcraft Forever.

The add-on is being rebuilt around a strict ownership boundary:

- Blizzard owns actions, bindings, paging, prompts, flyouts, and gameplay logic.
- TriggerBar owns secure layout, sections, movers, and flyout-safe recovery.
- PadSkinForever owns only its EUI visual overlays and modifier badges.
- EllesmereUI supplies the settings panel, live visual theme, and Unlock Mode.
- Masque may later be used as an optional skin provider for native action
  buttons after an in-game taint-safe prototype has been validated.

## Current alpha

The former Active Row and glyph prototypes have been removed. TriggerBar is
the sole layout owner. PadSkinForever currently adds EUI borders to the native
buttons and movable LT/RT/LT+RT badges without positioning, resizing, or
restyling native protected frames.
The `/psf` commands are also disabled because typed add-on commands can taint
Forever's gamepad binding stack; open PadSkinForever through EllesmereUI.

The initial TriggerBar theme foundation provides:

- EllesmereUI Appearance and Compatibility pages;
- four PadSkinForever-owned modifier badges;
- independent badge placement through EllesmereUI Unlock Mode;
- live EUI skin and font integration for those badges;
- read-only observation of Blizzard's native gamepad frame and relevant CVars;
- EUI borders on TriggerBar's Blizzard-owned action buttons.

BASE intentionally has no badge. EUI glow styles remain reserved for future
individual proc, checked, and highlight states, never for a complete row.

## Requirements

- World of Warcraft Forever, Interface `16001`
- EllesmereUI
- TriggerBar

TriggerBar requires Blizzard **Compact Action Bar** and **Action Bar Scaling**
to be off. PadSkinForever does not change those character settings.

Install the `PadSkinForever` directory in the client's `Interface/AddOns`
directory. The repository can also be symlinked there during development.

## Safety model

PadSkinForever does not create replacement bindings, secure click handlers, or
binding-stack changes. It does not write Blizzard gamepad CVars or position,
resize, reparent, or restyle native action buttons. TriggerBar is an external
dependency and none of its All Rights Reserved code or assets are copied.

## Development checks

Run the dependency-free static checks with:

```bash
python3 -m unittest discover -s tests -v
```

These checks cannot reproduce WoW's taint model. Every change that touches
native gamepad frames must still be tested in-game with taint logging enabled.
