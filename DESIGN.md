# Design

## Architecture

PadSkinForever is an EllesmereUI presentation companion for Blizzard's native
gamepad action bars. It uses only EllesmereUI's public extension APIs:

- `EllesmereUI.RegisterPlugin`
- `EllesmereUI.RegisterSkin`
- `EllesmereUI:RegisterUnlockElements`
- `EllesmereUI.MakeUnlockElement`

No EllesmereUI files or private fields are modified. The public skin facade is
optional at runtime because its dispatcher is hosted by EllesmereUI Blizzard
Skins+. PSF-owned borders retain a built-in fallback when that host is absent
or third-party skinning is disabled.

## Ownership

### Blizzard

- actions and paging;
- controller bindings and binding stacks;
- compact/expanded settings;
- action-button prompts;
- empty action bars;
- button contents, visibility, shape, and gameplay state.

### PadSkinForever

- EUI-owned action-button borders;
- visibility of Blizzard's native LT/RT/LT+RT indicators;
- read-only observation of the active native gamepad bar;
- optional secure anchoring of the eight active D-pad and face buttons;
- active-row position in `PadSkinForeverDB`;
- optional independent placement of Blizzard's visual LB/RB targeting
  indicators.

## Taint and license boundary

PadSkinForever must not:

- replace bindings;
- create secure click proxies;
- call `SetAttribute` on native action buttons;
- reparent native buttons;
- alter the binding stack;
- resize native action buttons;
- assign actions or bindings through its secure layout;
- write Blizzard gamepad CVars.

The native pet command and pet ability class-actionbuttons are not moved.
Changing their Blizzard `anchorInfo` layout table taints the class-action path,
which can later call protected gamepad targeting functions. A one-button
prototype produced `ADDON_ACTION_FORBIDDEN` for
`SetPreferredGamepadInteractTarget` and was removed.

The optional active row changes anchors only. Secure wrapped native events
restore those anchors after layer changes, button presses, and flyout closure;
Blizzard's buttons retain their original actions and behavior. Optional
shoulder-indicator movers change only the background, icon, and pressed
highlight texture anchors; targeting and bindings remain native. External All
Rights Reserved source and assets are not copied, modified, or redistributed.

## Delivery sequence

1. Independent EUI plugin, saved settings, read-only observer, badges, and
   PSF-owned borders while Blizzard retains layout.
2. Provide one disabled-by-default horizontal native row with explicit native
   fallback.
3. Securely recover its anchors across modifier changes, button presses,
   paging, targeting, and flyouts.
4. Add the optional remaining 24 native buttons only after their arrangement
   and visibility have been approved.
5. Consider deeper action-button styling only through safe PSF-owned elements
   or a future public EllesmereUI action-button primitive.

Steps 2 and later may not weaken Blizzard's ownership of actions, bindings,
paging, targeting, flyouts, or special bars.

PadSkinForever registers no typed slash command. WoW Forever can attribute
gamepad binding-stack taint to an add-on command entered through chat.

EUI glow engines are reserved for individual button states. Modifier and
shoulder-button layers never place a glow around a complete row.
