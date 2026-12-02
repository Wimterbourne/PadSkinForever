# PadSkinForever — onderzoeks- en ontwikkeloverdracht
Datum: 2026-12-02. Besproken met de eigenaar in ChatGPT; bedoeld voor OpenCode. Dit document beschrijft de gewenste richting, niet reeds geïmplementeerde functionaliteit.

## Doel en scope
Uitsluitend WoW Forever (interface 16001). Eindresultaat: EllesmereUI + PadSkinForever, zonder TriggerBar, ConsolePort of Masque als verplichte dependency. Blizzard blijft eigenaar van actions, bindings, targeting, paging, cooldowns, prompts, flyouts en gameplay. PSF verzorgt uitsluitend layout en presentatie. Eén horizontale actieve balk van acht native toetsen (D-pad en face buttons), optioneel maximaal 24 extra toetsen voor de overige drie lagen. Voorgestelde interpretatie: drie rijen van acht; actieve laag wisselt met BASE/LT/RT/LT+RT, zonder duplicatie van de actieve laag in het extra blok. Exacte plaatsing en zichtbaarheid met eigenaar bevestigen. Native nonbindable actions, pet, stance, possess, targeting en shortcuts behouden. Geen complete UI-vervanging, geen eigen gameplaybindings, geen uitgebreide layout-editor.

## Huidige basis
Bij de laatste inspectie was main versie 0.1.0-alpha, herbouwd als EUI companion voor TriggerBar. TOC bevat Core.lua, Gamepad.lua, Appearance.lua, Badges.lua, Options.lua; verplichte dependencies EUI en TriggerBar. Controleer actuele HEAD voordat wijzigingen worden ontworpen.
- Gamepad.lua observeert GamepadMainActionBarFrame.PageUnit, GetActiveBar en RegisterActiveActionBarUpdatedCallback; onderscheidt BASE, LT, RT, LTRT en speciale bars.
- Appearance.lua ontdekt actionBars en Left/Right.ActionButton1..4, maakt muistransparante childframes en gebruikt S.Panel(border,{noBg=true}). Zichtbaarheid is nog afhankelijk van TriggerBar.
- Badges.lua registreert EUI.RegisterSkin, bewaart facade, gebruikt S.Panel, S.Font, S.GetAccentColor, OnLooksChanged en Unlock Mode.
- Options.lua gebruikt RegisterPlugin. /psf is bewust uitgeschakeld wegens eerder gemelde taint.
- Let op: callbacks kunnen tijdens combat plaatsvinden; bestaande code is geen bewijs van veiligheid. Controleer ook frame discovery, late loading, duplicaten, secret values en herstel.

## Bevestigde EUI Skinning API
Bron: https://github.com/EllesmereGaming/EllesmereUI/blob/main/SKINNING_API.md
API v4: RegisterSkin(name, callback), S.Panel, S.SquareIcon, S.Button, S.Font, S.GetAccentColor, S.GetPanelColor, S.GetFont, S.OnLooksChanged, S.IsEnabled. S.ItemButton is voor item slots, niet native actionbuttons. S.SquareIcon cropt iconen; andere gemaskeerde iconen dan itembuttons blijven gemaskeerd. Geen publieke S.ActionButton gevonden. Gebruik primitives bij voorkeur op PSF-eigen frames; native beschermde frames zijn verantwoordelijkheid van integrator. Primitives zijn idempotent en volgen thema live; OnLooksChanged is vooral voor eigen kleuren via getters. Callback draait bij login of late registratie indien skin enabled. Controleer beschikbaarheid van EllesmereUIBlizzardSkin (engine host), load order en per-addon skin toggle; geen stille afhankelijkheid.
Engine: https://github.com/EllesmereGaming/EllesmereUI/blob/main/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_SkinAPI.lua
Plugin API: https://github.com/EllesmereGaming/EllesmereUI/blob/main/PLUGINS_API.md
Onderzoek nog de specifieke actionbar styling in https://github.com/EllesmereGaming/EllesmereUI/blob/main/EllesmereUIActionBars/EUI_ActionBars_Apply.lua en helpers. Onderscheid publieke API van private interne functies; geen blind hergebruik van reguliere actionbar setup, geen afhankelijkheid van private profielstructuren zonder expliciete afweging. Indien nodig vraag Ellesmere om publieke actionbutton primitive. Volledige actionbar-look is nog niet bewezen.

## Blizzard brononderzoek
https://github.com/Gethe/wow-ui-source/tree/forever/Interface/AddOns/Blizzard_GamepadActionBars
Lees ActionBarStyles.lua, ActionBarButton.xml/lua, PageUnit.lua, MainActionBarFrame.lua/xml, ActionBar.lua, ActionBarTemplates.xml en speciale bars/flyouts. GamepadMainActionBarFrame is bevestigd. GamepadActionBarStyleUtil.ApplyCollapsedActionBarStyle / ApplyExpandedActionBarStyle en RefreshCompactLayout kunnen native posities opnieuw toepassen. XML bevat afzonderlijke circle/square masks, shadows, focus en range indicators. Onderzoek native style hooks en secure execution zelfstandig. Native gamepad gebruikt eigen action storage slots (C_GamepadUI); gewone EUI bars zijn geen automatische spiegel.
EUI behoudt native ActionBarButtonEventsFrame registraties bij gamepad mode om taint en kapotte cooldowns te voorkomen: https://github.com/EllesmereGaming/EllesmereUI/blob/main/EllesmereUIActionBars/EUI_ActionBars_Disposal.lua
Zie ook https://github.com/EllesmereGaming/EllesmereUI/blob/main/EllesmereUIForeverEssentials/EllesmereUIForeverEssentials_Uprank.lua en EUI_ActionBars_Secure.lua. EUI Hide Action Bars betreft eigen bars, niet native gamepadbars. Native Gamepad UI aan laten.

## Externe referenties, geen code overnemen
TriggerBar: https://github.com/cjwhiskers/TriggerBar — bewijst haalbaarheid van 8/32 native slots en herstel na native layoutwijzigingen, inclusief combat. Gebruikt secure wrappers, eigen anchors en visuele alpha; compact layout en scaling moeten daar uit staan. All Rights Reserved: geen code, snippets, assets of afgeleide implementatie kopiëren. Onze oplossing zelfstandig afleiden uit Blizzard API en eigen tests. Geen TriggerBar dependency in eindresultaat.
ConsolePort: https://github.com/seblindfors/ConsolePort/blob/master/ConsolePort_Bar/Controller/Manager/Manager.lua — bar manager beheert secure bindings en state drivers; geen geschikte losse skin-engine voor dit doel.

## Gefaseerde aanpak
1. Inspecteer actuele repo en tests; leg plan voor aan eigenaar. Verwijder TriggerBar-gates/dependency in een afgebakende wijziging; native layout voorlopig intact. Bevestig EUI skin facade op eigen overlays en herstel bij uitschakelen.
2. Eigen Layout.lua: ontdek acht native buttons en plaats horizontaal buiten combat; bewaar oorspronkelijke layout en bied veilige fallback. Geen vervanging van native actions of bindings.
3. Onderzoek native re-layout tijdens trigger/paging/combat. Alleen bewezen veilige secure mechanismen indien noodzakelijk; geen insecure SetPoint/SetParent/Show/Hide op protected frames tijdens combat, geen omzeiling van secret values. Uitstel tot PLAYER_REGEN_ENABLED waar mogelijk. Geen claim van taintvrijheid zonder runtimebewijs.
4. Actieve laag correct tonen; behoud native speciale acties, focus, range, proc, cooldown, charges en flyouts. Optioneel 24 overige slots, geen dubbele actieve laag.
5. EUI Unlock Mode voor eigen movers, thema en instellingen; geen directe private EUI layouttabellen. Minimalistische scope.
6. Regressietests en ingame validatie per fase, met eigenaar.

## Acceptatie en regressies
Test zonder TriggerBar/ConsolePort/Masque, met EUI en PSF. Native gamepad enabled. Test BASE/LT/RT/LT+RT, paging, combat in/uit, targeting, shortcuts, stance/pet/possess, class flyouts, cooldowns/charges/range/procs, native ESC en settings, reload, themawissel, skin toggle, Unlock Mode, lege slots en native fallback. Controleer BugSack/BugGrabber en taint logging, met name ADDON_ACTION_FORBIDDEN en SetPreferredGamepadInteractTarget. Static tests: python3 -m unittest discover -s tests -v (verifieer actuele teststructuur). Mocks bewijzen geen secure runtime gedrag. Geen beschermde frames nieuw aanmaken tijdens combat. Geen bestaande werkende code verwijderen zonder regressieplan.

## Samenwerking
Eigenaar bepaalt scope en test in Forever. OpenCode implementeert en beheert lokale repo/tests. ChatGPT onderzoekt bronnen, beoordeelt architectuur en reviewt GitHub. OpenCode kan ChatGPT als LLM gebruiken, maar gedeelde chatcontext is niet gegarandeerd: gebruik dit bestand en commits als overdracht. Geen parallelle conflicterende edits; git pull en actuele HEAD controleren. Dit document is richtinggevend, geen opdracht om alle fasen tegelijk te implementeren. Begin met broncontrole en voorstel voor fase 1; rapporteer onzekerheden en vraag akkoord voor ingrijpende wijzigingen.
