# Raid Debuff Watch

**See at a glance which raid debuffs are on your target, and which are missing.**

Raid Debuff Watch shows a small row of icons for your hostile target, one per raid debuff. A debuff that is **missing** stays **grey**. As soon as **anyone** in your raid puts it on, it lights up **in colour** with its **time left** and **stack count**.

Built for **WoW: Forever** by **Xargos**.

## Features

- **Present and missing at a glance**: grey when missing, in colour when on, whoever cast it.
- **Time left and stacks** on each icon (5 Sunder Armors, for example).
- **Only what your group can apply**: a debuff stays hidden when nobody in your group or raid has the class for it. Solo, you only see your own. The row updates when your group changes.
- **One spot per warlock and per paladin**: each warlock can keep only one curse on a target, and each paladin one judgement. With a single warlock, the row shows one curse spot, filled by whichever curse is on, instead of three icons where two would stay grey for nothing. This follows the "Only debuffs your group can apply" option (on by default).
- **Sunder Armor and Expose Armor share one spot**: they don't stack. When both are on the target, Expose Armor is shown. When neither is, the grey icon is half Sunder Armor, half Expose Armor.
- **Demoralizing Shout and Demoralizing Roar share one spot** in the same way: Shout is shown when both are on, and the grey icon is half Shout, half Roar. Any warrior can shout, but a druid can only roar in Bear Form, so only **druid tanks** count for the Roar: group role Tank, or Thick Hide in their talents (read by inspecting them out of combat, as raid tank builds take it and DPS builds don't). A druid not inspected yet still counts, unless their role is Healer or Damage.
- **Choose when it shows**:
  - only in combat;
  - anywhere, in a group or raid, or in a raid only;
  - on any enemy, on elites and bosses, or on bosses only;
  - or always, even without a target (off by default).
- **Movable and resizable**, with an option to hide the grey icons and keep only the active ones.
- **Works in combat on Forever**. Forever hides the target's auras from addons during combat, so the addon never reads them. It uses the game's own aura containers, and the game itself draws the icons.

## Tracked debuffs

| Debuff | Class |
|---|---|
| Curse of the Elements | Warlock |
| Curse of Recklessness | Warlock |
| Curse of Weakness *(off by default)* | Warlock |
| Sunder Armor / Expose Armor (one spot) | Warrior, Rogue |
| Thunder Clap | Warrior |
| Demoralizing Shout / Roar (one spot) | Warrior, Druid tank |
| Faerie Fire | Druid |
| Hunter's Mark | Hunter |
| Judgement of the Crusader / Wisdom / Light | Paladin |

Each debuff can be turned on or off in the options.

Some debuffs are **personal in Forever**: they only help the player who applies them. This is why Improved Shadow Bolt, Shadow Weaving, Improved Scorch and Winter's Chill are not tracked.

## How to use

- **Options**: *Esc > Options > AddOns > Raid Debuff Watch*, or type **/rdw**.
- **Move it**: in the options, click **Unlock to move**. The row then shows even without a target. Drag it, then click **Lock**. You can also type **/rdw lock**.
- **Size**: use the **−** and **+** buttons in the options.
- **Troubleshooting**: **/rdw test** shows a test row with your target's debuffs, and **/rdw debug** prints the state of each icon. Both are useful in a bug report.

## Feedback

Bug reports and suggestions are welcome in the comments or the issue tracker. A list of debuffs you would like to see added is also very helpful.
