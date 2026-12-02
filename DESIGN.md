# Design

## Architecture

PadSkinForever is a separate EllesmereUI theme companion for TriggerBar. It
uses only EllesmereUI's public extension APIs:

- `EllesmereUI.RegisterPlugin`
- `EllesmereUI.RegisterSkin`
- `EllesmereUI:RegisterUnlockElements`
- `EllesmereUI.MakeUnlockElement`

No EllesmereUI or TriggerBar files or private fields are modified. TriggerBar
has no public theme API yet, so PadSkinForever does not inspect its anonymous
frames or local namespace.

## Ownership

### Blizzard

- actions and paging;
- controller bindings and binding stacks;
- compact/expanded settings;
- action-button prompts;
- empty action bars;
- native action buttons and gameplay state.

### TriggerBar

- secure slot layout and post-click recovery;
- four trigger sections and override bars;
- hotbar, section, class-button, guide, and tools movers;
- flyout-safe layout restoration.

### PadSkinForever

- EUI-owned action-button borders;
- LT/RT/LT+RT modifier badges; BASE has no badge;
- badge positions in `PadSkinForeverDB`;
- optional visual adapters for EllesmereUI and Masque.

## Taint and license boundary

PadSkinForever must not:

- replace bindings;
- create secure click proxies;
- call `SetAttribute` on native action buttons;
- reparent native buttons;
- alter the binding stack;
- position or resize native action buttons;
- implement a second secure layout;
- write Blizzard gamepad CVars.

Overlays are PadSkinForever-owned child frames. They inherit visibility,
opacity, and movement from their Blizzard-owned button without changing that
button. TriggerBar's All Rights Reserved source and assets are not copied,
modified, or redistributed.

## Delivery sequence

1. TriggerBar dependency and removal of PSF's secure layout prototype.
2. EUI plugin, saved settings, read-only state observer, and movable badges.
3. EUI-owned per-button borders.
4. Per-button EUI proc, checked, and highlight glow adapter.
5. Consume a future public TriggerBar theme API for plates, labels, and movers.
6. Evaluate optional Masque integration without changing layout ownership.

PadSkinForever registers no typed slash command. WoW Forever can attribute
gamepad binding-stack taint to an add-on command entered through chat.

EUI glow engines are reserved for individual button states. Modifier and
shoulder-button layers never place a glow around a complete row.
