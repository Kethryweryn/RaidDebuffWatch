# Raid Debuff Watch

## 1.0.5
- Demoralizing Roar needs Bear Form, so only druid tanks count for the Shout / Roar spot: group role Tank, or Thick Hide in their talents (every raid tank build takes it, no DPS build does). Druids' talents are read by inspecting them out of combat, one at a time, leaving other addons' inspects alone; a druid not read yet still counts, unless their role is Healer or Damage. Any warrior still counts for the Shout (no stance needed).
- /rdw debug lists each druid's role, Thick Hide rank and whether they count for the Roar.
- The options panel icon follows the addon's folder name.

## 1.0.4
- The options panel title shows the new addon icon too (it still showed Sunder Armor).

## 1.0.3
- New addon icon in the AddOns list (the Raid Debuff Watch shield, replacing the Sunder Armor icon).

## 1.0.2
- Demoralizing Shout and Demoralizing Roar don't stack: their spot now shows Shout over Roar when both are on, and when neither is, the grey icon is half Shout, half Roar (or only the one your group can apply).

## 1.0.1
- Curses and Judgements share spots (with "Only debuffs your group can apply" on, the default): each warlock can keep one curse on a target and each paladin one judgement, so with fewer warlocks (or paladins) than curses (or judgements), the row shows one spot per player, filled by whichever is on. Empty spots all show the same grey icon, meaning "one more can go here".
- Sunder Armor and Expose Armor now share one spot, as they don't stack: Expose Armor shows over Sunder Armor when both are on, and when neither is, the grey icon is half Sunder, half Expose (or only the one your group can apply). Your earlier choice for either is kept (on if either was on).
- Changing the curses and judgements you track reuses the icons already made. If the game refuses a new size or number of icons, that icon stays as it was, instead of the addon stopping.
- /rdw debug lists every layer of a spot.

## 1.0.0
- First release for WoW: Forever.
- A row of raid debuff icons for your hostile target: grey when missing, in colour with time left and stacks when on, whoever cast it.
- Tracks Curse of the Elements, Curse of Recklessness, Curse of Weakness, Sunder Armor, Expose Armor, Faerie Fire, Demoralizing Shout / Roar, Thunder Clap, Hunter's Mark and the paladin Judgements (Crusader, Wisdom, Light).
- Shows only the debuffs your group or raid can apply (based on the classes present).
- Options panel (Esc > Options > AddOns, or /rdw): move, icon size, combat only, always show (off by default), group / raid only, enemies / elites / bosses, grey icons on or off, debuff list.
- Troubleshooting commands: /rdw test (a test row showing your target's debuffs) and /rdw debug (the state of each icon).

### Fixes made before release
- The colour icons are now drawn: each icon slot is sized and dressed the way the game expects, so active debuffs show instead of only the grey icons.
- The icons now follow your target: changing target no longer keeps the previous mob's debuffs on screen.
- No more Lua error when logging in or reloading while in a group.
- Changing the icon size reuses the icons made for that size instead of piling up new ones. If the game refuses a size, that icon keeps its old size and stays aligned.
- "Bosses only" no longer counts ordinary mobs 10+ levels above you, and now counts dungeon bosses (elites 2+ levels above you in a dungeon).
- Changes made in combat (debuff list, group filter, icon size) now say they apply when combat ends.
- In a raid, the row is only rebuilt when the classes present change, so the icons no longer blink when people join, leave or move between groups.
