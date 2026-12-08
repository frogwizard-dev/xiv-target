# XIVTarget

## 0.8.1

- **Type where things go**: the Bar and Focus pages have a Position row, x and y of the bar's middle from the middle of the screen (right and up are +), so the target bar can mirror XIV Player's exactly (x 300 against its -300, say). Type a number and press Enter, or use - and + (shift-click for 10); the numbers follow along while you drag. Every number in the settings can be typed now as well as stepped with - and +: click it, type, press Enter (Escape puts it back).

- **Lighter**: a health change redraws only the bar and the texts over it that show health or level, not the name, icons and power too; your target's power is heard only while the power gauge or a text shows it; the target of target is looked at only while the target bar shows, and not at all while there's none; the focus bar listens to nothing while it's off; the status rows are made once and changed in place.
- Hiding your target's nameplate follows the gamepad interface being turned on or off mid-session (under it, plates are left alone).

- **What's new box**: the first login after an update shows what changed since the version you last played, in a box you close with Escape (one box for every Frog Wizard addon that updated); with the gamepad interface on, one line in chat instead ("XIVTarget updated to 0.8.1 - what's new: /xiv"). The settings have a new News page with this version's notes and the two before, and XIVTarget's page in Options > AddOns shows this version's. Nothing on a new install, and in a fight it waits until it's over.

## 0.8.0

- Your focus shows its status effects under its bar, like the target bar: your own debuffs first, then others' debuffs and its buffs (or only your debuffs). Their own icon size and count; set them at the bottom of the Status page. On to start with.

## 0.7.1

- An interrupted channel on your target or focus shows red "Interrupted", and a red bar no longer carries over to your new target.
- Hiding your target's nameplate listens to nothing while it's off, and compares plates rather than asking a question the game can keep secret. It works from login again (it had waited for a setting to change).
- The target of target is drawn in full when it changes and once a second, only its health in between.
- Names in Russian, Korean or Chinese draw in every font.
- Shift-, ctrl- and alt-click on the bars now target too; the gamepad UI's target menu stays open.
- Shared code (FrogLib 1.12.0): see its notes for the rest of what's fixed.

## 0.7.0

- New option on the Bar page: **Hide your target's nameplate**, so the target bar is the only bar showing for it (no second bar floating over its head). Works with Blizzard's nameplates and nameplate addons, and in combat. Off to start with.

## 0.6.1

- Options > AddOns with the gamepad interface: the Frog Wizard pages no longer upset the game's gamepad navigation (which could bring up errors on opening the settings). From FrogLib 1.5.0.

## 0.6.0

### A bar for your focus
- New **Focus** page: a smaller bar for your focus in the target bar's look (its texture, font, colouring and text tint): a thin gauge with a text over each end (the target bar's words: level, name, class, value, percent...), the focus's raid mark before the name, and its casts as a thinner line underneath, the spell's name under its right end and the time left under its left.
- Its own place (drag it while unlocked; a sample shows with no focus), scale, width, bar height and text size. Click it to target your focus, right-click for its menu.
- Blizzard's focus frame is hidden while it's on (can be turned off). On to start with; it only shows while you have a focus.
- The settings window is a little wider to fit the new tab.

### Fixes
- Combo points no longer show twice: with Blizzard's target frame hidden and XIVTarget's own combo points on, Blizzard's combo points go with its frame (they used to stay, and stayed even when another addon, FrogFrames say, hid them).

## 0.5.3

- Combo points right under the bar now, with the target's power gauge under them, so they sit close to its health whether the target has power or not (most enemies don't, and the room kept for it left a gap). "Right under the bar" on the combo points' settings; untick it for the old order.

## 0.5.2

- Font outline: a new "Drop shadow" choice, no outline but a soft black shadow under the text (FrogLib's).

## 0.5.1

- Settings: a dropdown shows the current choice afresh whenever its page opens. The settings controls and window now come from FrogLib, shared with Frog Wizard's other add-ons.
- Where you drag it is now kept only in its own settings, not also in the game's layout file, so the two can't disagree about where it goes.
- New: your **combo points** under the target bar, as a row of small gauges (rogues, and druids in cat form), hidden until you have one. Its height, spacing and colour are on the Power page, and it shows a sample while unlocked.

## 0.5.0

### Class
- New text word **class**: a player's class, in its class colour (the colour can be turned off on the Text page). For monsters and NPCs it shows their creature type instead (Beast, Undead, Demon...), handy for spells that only work on some types. It works in any text: above the bar, your target's target, and the new power text.
- **Class icons**: switch on "Class (players)" on the Icons page to show a player's class icon first in the icon row beside the name. It also shows before your target's target's name (can be turned off), and has its own size setting. Off by default.

### Power
- New text words for the target's mana, rage or energy: **power**, **powermax**, **powerpercent** (**powerpercent.1** for a decimal) and **powertype** (its name, such as "Mana" or "Rage"). They work in any text, including your target's target's.
- A **power bar**, on the new Power page: a slimmer FFXIV gauge under the health bar, in the game's colours for mana, rage and energy. Set its height, its length (as a share of the bar), whether it lines up under the left end, the middle or the right end, the gap below the bar and a left / right nudge. Off by default, so your layout stays as it is.
- The power bar has its own text, under its right end (the power's value by default; any words work, and value, max and percent mean the power there). Empty hides it.
- It hides for targets with no power at all, and while it's empty (an enemy warrior that hasn't built any rage), coming back as soon as there's some. After it empties it waits a few seconds before going. Can be turned off.
- Status effects move down to make room for the power bar when it's on.
- While unlocked, the power bar, its text and the class icon show samples like the rest.

### Options
- Shift-click a setting's + or - to change it ten steps at a time.

### Cast bar
- Casts whose spell the game hides from add-ons now show on the cast bar instead of causing an error.
- While unlocked, the sample cast shows with a target too (not only with nothing targeted), so the cast bar can always be placed.

### Blizzard's target frame
- **Hide Blizzard's target frame** now holds through combat and Edit Mode: it goes at once, even mid-fight, instead of waiting for the fight to end, and stays gone when the game lays it out again. It also works alongside other add-ons that hide it.

### Fixes
- Text with more than six words now keeps updating.
- A level of 0 shows as "??", as the game's own frame shows it.

### Colours
- "Reaction" colours now grey out enemies someone else has tapped and show players in their class colour, as FrogTarget's do.

### Under the hood
- Text, colours, icons and the click buttons are FrogLib's, shared with FrogTarget and FrogFrames.

## 0.4.3

### Under the hood
- Shares its options page and its texture and font lists with the other Frog Wizard add-ons (one copy of the code, so a fix reaches them all at once). Nothing changes in how it looks or works.

## 0.4.2

### Fixes
- Names include the surname on Forever, as the game's own frames show them (it showed only the first name).

### Options
- Listed with the rest of Frog Wizard's add-ons: under a "Frog Wizard" heading in the AddOn list, and in its own "Frog Wizard" section of Options > AddOns, whose page lists them all with a button to each one's settings.

## 0.4.1

### Fixes
- Fixed a "file not found" font error after EllesmereUI is turned off or removed while its font (Expressway) is chosen. The game's standard font is used until you pick another.
- Hiding Blizzard's target frame now works alongside other add-ons that hide it the same way, instead of the two undoing each other.

## 0.4.0

### Blizzard's target frame
- New **Hide Blizzard's target frame** setting (Bar page), off by default. Its target-of-target and cast bar go with it; XIVTarget shows both. Combo points are drawn on Blizzard's target frame, so they stay where they were. Turned on or off in combat, it takes effect once combat ends.

## 0.3.2

- No changes in the game. From this version, releases are published automatically to CurseForge and GitHub.

## 0.3.1

### Options
- Now listed in the game's Options > AddOns, with a button that opens its settings and a list of its slash commands.

### Fixes
- Fixed a "forbidden object" error that could appear when status-effect text updated in restricted content (for example in combat).
