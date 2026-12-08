# Changelog

<!--
How to write release notes (from the version after 3.14.1; published entries stay as they are).
  * Under the version number: the short title line starting with ">".
  * Sections, only those needed, in this order: Fixed, New, Changed.
  * Every point is one line starting with "- " (dropamine.app reads nothing else), opening with a
    bold sentence saying what it changes for the player, then what happened before and what happens now.
  * When a player reported it, end with: Thanks to NAME for the report.
  * No technical jargon.
Example:
- **The sleeping bag no longer invites the same player twice.** Clicking the macro again could invite someone who had already been invited. Each player now gets one invite. Thanks to NAME for the report.
Same content in CHANGELOG.fr.md. This file is what CurseForge shows.
-->

## 3.20.0

> Share your hunt

### New
- **Shift-click a hunted item to look for a group.** The Hunt tab prepares “LFG dungeon, need item” (the whole line in English, whatever your game language) in your chat box, with the items you hunt there. You pick the channel and press Enter: the addon never sends anything by itself.
- **Brag when the item finally drops.** The “wanted item found” notification now says Shift-click to share, and prepares a line with the item and the number of runs.
- **A dropamine.app link, only if you want it.** A setting in the Hunt section adds it to your hunt line. It is off by default.
- **Creature icons, one box per profession.** Cooking, First Aid and each other crafting profession can be ticked on its own (Options > Professions > Icons on creatures). What you had ticked stays ticked.

### Fixed
- A notification with a very long text (long recipe names, for instance) showed only its icon: the text now scrolls
- Attempts no longer climb outside instances. An item with no known source counted every loot window anywhere (hundreds of “attempts” after a few runs): it now counts once per dungeon run, Brawler’s Leather Helm and Harbinger Boots count only in their dungeons, and the wrong numbers start again from zero

## 3.19.0

> An edit mode like the game’s own

### Changed
- **The edit mode window now looks like the game's own.** It was tall and had its own style. It now uses the game's dialog, sliders and buttons, with one section open at a time.
- **The edit mode window can be moved anywhere.** It was stuck to the panel and followed it. Drag it by its title; it stays where you leave it.
- **The sample notification now has the same box as the game’s edit mode.** It only had a thin border. A blue box named Dropamine Toasts covers it, turns yellow when selected, and drags the notifications.

### Fixed
- **Notifications now stay where you drag them.** Moving them in the game's Edit Mode, or sideways in free position, could send them back next to the panel, sometimes over the minimap. They now keep their place after a reload and stay on screen if your window or UI scale changes. Thanks to XalaMental for the report.
- **Moving notifications now shows a sample to drag.** /drop drops move only showed a label you could not grab. A sample notification now stays on screen until you type the command again.
- **A hidden panel stays hidden.** Closing it with /drop or the minimap button was forgotten, so it came back after a reload. It now stays as you left it.
- **"Full settings" now works in edit mode.** The button of the panel's edit window did nothing. It now opens the full settings window on top.
- **In edit mode, clicking the panel no longer opens a skill.** Clicks went through to the tiles and could open the goal box. The whole panel is now covered, and the settings window stays still while you drag a slider.

## 3.18.0

> Crafter's Journal as a profession guide

### New

- **Crafter's Journal can now tell you what to do next.** Its current step shows in the profession tile tooltip instead of "Next +1", Alt+click puts the map waypoint, and the toast warns you when the next step is a trip. It needs a route started in Crafter's Journal.
- **A new "Profession guide" setting picks who guides you.** Automatic (SkillUp if present, otherwise Crafter's Journal), SkillUp, Crafter's Journal or None. A choice whose addon is missing is greyed out.
- **A short setup step shows the new guide choice once.** Players who already saw the arrow step only get this new step; replay it with /drop setup news.

### Changed

- **The "Link with SkillUp" checkbox is replaced by the "Profession guide" setting.** If you had unticked it, the guide is set to None.

## 3.17.2

> The EZpex arrow look now shows up

### Fixed

- **The EZpex look now appears in "Arrow look" when EZpex is installed.** In 3.17.1 the list was built before EZpex had loaded, so only Chevrons, Tile and Bevelled were offered. The list now updates once EZpex is loaded.

## 3.17.1

> An EZpex look for the arrow

### New

- **A fourth look for the guidance arrow: EZpex.** With EZpex installed, you can pick its own arrow in Options > Display > Guidance arrow, in its colours (turquoise ahead, orange behind). It uses the arrow image from EZpex, so it only appears when that addon is loaded.

### Changed

- **The drop respects EZpex's arrow setting.** If you untick "Show the direction arrow" in EZpex, the drop no longer shows its guidance either, instead of following it anyway. Note that this box is unticked by default in EZpex: tick it to see its guidance in the drop.

## 3.17.0

> The drop becomes a guidance arrow

### New

- **The drop now points the way.** With EZpex, Zygor, Polestar, RestedXP or Lodestar loaded, it follows their guidance (next quest step, or the point you set on the map); without them, it points at the waypoint set from SkillUp (Alt+click). The arrow is as big as a tile, with the distance written on it, and turns green ahead, yellow beside and red behind. It follows your turns smoothly.
- **Three looks to choose from.** Chevrons (the default), gold tile or bevelled arrow, in Options > Display > Guidance arrow.
- **The setup tour now covers the arrow.** New players get a "Guidance arrow" step with the three looks; players who already finished the tour see just that one step, once (Skip or Confirm). `/drop setup news` shows it again.
- **EZpex's own arrow steps aside, then comes back.** While the drop guides you, the arrow of that addon is made transparent so you only see one. Untick the option, or untick the arrow in that addon, and everything goes back to normal at once. If both guide at the same time, the one already shown in the drop stays, otherwise the order is EZpex, Zygor, Polestar, RestedXP, Lodestar. Without them, or with TomTom or Shortest Path, nothing changes.

### Changed

- **The GPS arrow setting moved to Display.** "Guidance arrow in the drop" is no longer in the SkillUp Forever group, and the old small needle is now the tile-sized arrow.

## 3.16.5

> Fishing pole: the last melee weapon still counts

### Fixed

- **Fishing with a pole no longer swaps your melee tile for your best weapon.** With a fishing pole in hand, the Melee tile and your total now count the last melee weapon you wore before the pole, kept for each character even after you log out. Before, the best melee skill was counted, so the total jumped around when you took out the pole. With no weapon remembered yet, nothing changes. Your export line carries the same weapon, so dropamine.app shows the same value.

## 3.16.4

> No more "z" over the hourglass

### Fixed

- **The hourglass no longer shows a "z" on top when you take off from an inn or a capital.** The rest icon stayed visible over the flight hourglass. It is now hidden as soon as the flight pause starts.

## 3.16.3

> Raid names follow your addon language

### Fixed
- **The raid name now follows the language you chose with `/drop lang`.** On a French game client with Dropamine set to English, Onyxia's Lair still showed in French in the kill notification and in the collection log. It now uses the addon language everywhere.

## 3.16.2

> Every rare raid drop in your collection log

### Fixed
- **The raid name now follows your game language, and raid item icons fill in on their own.** Onyxia's Lair showed in English on a French client, and some items showed a question mark until you had seen them in the game. The name is now translated, and the missing icons are asked for and appear a moment later.

### New
- **Rare or better loot received in a raid now goes into your collection log by itself, even when it is not in our lists yet.** It appears under "Other" in that raid, and counts in the totals sent to dropamine.app. Useful from day one of the new raids, before their loot tables are filled in.

## 3.16.1

> Your raid kills and loot on dropamine.app

### New
- **Your raid kills and loot can now be sent to dropamine.app.** Each raid boss kill is saved with its date and time, the number of players and your guild, and so is the rare or better loot you receive in a raid. They go into your export line with the rest, so the site can show your guild's first kills. A new "Raids (kills and loot)" box in `/drop hiscores` lets you leave them out. Only kills from this version on are saved.

## 3.16.0

> Ready for raids

### Fixed
- **Boss names in the Collection log now sit with their own items.** A boss name touched the items of the boss above it. It now stands right above its own.

### New
- **Onyxia's Lair is in your Collection log, as a provisional list.** Raids were missing from the log. Onyxia now shows her loot, with or without Dungeon Journal. The list comes from Classic Era and may differ in Forever: tier 2 helms are left out, and it will be corrected after the raid opens. Barrow Deeps and Hyjal Summit will follow once their loot is known.
- **Raid boss kills are counted and celebrated.** A notification marks your first kill of each raid boss, then the 10th, 25th, 50th, 100th and every 50th after that, also in quiet mode (reduced notifications). Kills are counted per character, starting with this version.
- **Your hunt shows how long you have been waiting.** For a raid item you are hunting and have not seen yet, the list shows the boss kills since you added it, for example "Onyxia: 14 kills, still not found". Items you were already hunting start counting with this version.
- **Boss kills are counted more reliably.** The addon used to guess a kill from the loot shown in chat. It now uses the end of the fight announced by the game, and keeps the loot only as a backup. `/drop boss` lists the last fights it received.

## 3.15.0

> Sync with dropamine.app, no more copy and paste

### Fixed
- **A tile in the compact grid no longer stays stuck on an old value.** With "Animation to the tile" on, several gains in a row in the same notification could leave a skill and the total frozen until you closed the panel. They now always catch up.
- **Two wrong Expert trainers are gone for the Alliance.** Sylvanna Forestmoon was listed for alchemy and Lawrence Schneider for tailoring, but neither teaches the Expert rank. Only the other trainers are shown now.

### New
- **Send your character to dropamine.app without copy and paste.** The addon now saves your export line each time you log out or type `/reload`. On dropamine.app, click "Choose Dropamine.lua" and pick that file in `World of Warcraft/_forever_/WTF/Account/<your account>/SavedVariables`. It holds what `/drop hiscores` shows, with the boxes you ticked. Pasting the line still works.

## 3.14.1

> Sleeping bag: invites while you rest

### Changes
- Sleeping bag: auto-invites now stay open as long as you are resting in the bag (the bag's rest aura, up to 2 hours) instead of 5 minutes. When you get up: "Invites closed." Lie down in the bag again and invites reopen by themselves ("Invites reopened."), with no new /say announcement and without inviting anyone twice, even after a /reload.
- `/drop bag test`: try the auto-invite without putting the bag down (for example while it is on cooldown): 2 minutes as if you were resting, nothing is said in /say. `/drop bag test stop` ends it.
- `/drop bag aura`: tells you whether the addon sees the bag's rest aura on you (green: seen, yellow: not on you, red: unreadable on this client).

### Fixes
- Sleeping bag: a player who was already invited is no longer invited again on your next click on the macro.

## 3.14.0

> The sleeping bag

### New
- Sleeping bag ("Cozy sleeping bag", XP bonus shared with the group): `/drop bag`, or the "Bag" button in the Progression window (shown only if you own the bag), creates a macro to drag onto your bar, with the bag's icon and cooldown. One click puts the bag down at your feet and announces it in /say, in English for everyone: "Sleeping bag down, group XP bonus! /w First Last inv to join · auto-invite by Dropamine".
- For 5 minutes, whoever whispers you "inv" (or "invite", "123"), Battle.net messages included, is invited automatically: only if you are alone or the leader, the group is not full, never in a raid, once per player. If the game required a click to invite, the addon notices and one click on the macro invites everyone waiting.
- If the placement circle opens anyway, put the bag down then click the macro again during the unroll: the announcement goes out. A reminder shows when the unroll ends with nothing announced. `/drop bag open` opens invites without announcing.
- One-time hint the first time the bag is in your bags. Messages in all 7 languages.

## 3.13.0

> Group hunt and a new Progression window

### New
- Hunt shared with your group: Dropamine addons in the same group swap their wanted items (item numbers only, nothing outside the group). At group rolls a chat line says who hunts the item, and the item tooltip shows it too. Settings > Hunt > "Share my hunt with my group".
- PvP week: Dropamine now counts your honorable kills and the estimated honor of each one (read from the game's message, in every language), reset at the weekly reset. `/drop hiscores` has a new "PvP" group that sends them, for the "Honor per kill" ranking on dropamine.app (high = opponents your size or stronger).
- Hunt tab, easier adding: one search box at the bottom; results show while you type, a click adds the item and puts it on its slot (Enter adds the first result or a pasted link). The whole list scrolls with the mouse wheel (no more "7 results, refine your search"), also when you click a slot. Shift+click an item anywhere (bags, chat, loot, AtlasLoot, the Journal) while the Hunt tab is open adds it directly. "Last loot", "Journal favourites" and "From dropamine.app" are under "Import…" (paste the site's "Copy for the game" code in the box, with or without /drop, then Enter); the "%" box and the Add button are gone (drop rates come from the Journal).
- Progression window rebuilt in the game's own frame (the Blizzard window look), whatever the theme: 6 tabs with a page header (Overview, Skills, Farm, Collection, Achievements, Characters).
- Farm tab in three views: Now (your session, "What you're missing", your farm goals), Spots (the best zones) and Efficiency.
- Dropamine.app window (`/drop app`): one place to send your line to the site and to receive its codes (hunt list, group outings), old codes included.
- Guided tour rebuilt (`/drop setup`): game frame, 8 pages, clickable progress dots, a "Rewards" page that groups gains, level and milestones, and a final recap. The "Tiles" page shows a real preview of each theme: the panel frame and tiles styled as in game.

### Changes
- Three themes, one per intent: `/drop theme dropamine` (default: thick bronze border with a diamond line), `neutre` (dark background, thin border) and `leger` (floating tiles, no frame). The theme now only changes the tile panel and the toasts. FlareUI becomes Dropamine, Modern and Classic become Neutral; the old names are still accepted.
- Progression window: points per hour are no longer shown (tracking goes on).
- About, the tour and the Dropamine.app, Options and Progression windows now come in front of the Dungeon Journal instead of staying under it (a click brings them back to the front).

### Fixes
- `/drop hiscores` export for druids: Feral Combat is sent at the right rank (Forever gives it on two lines and the first one could be 1), and the export reads skills even if the panel was never opened.
- Forever-only item names reach dropamine.app in your client's language.

## 3.12.1

> Fixes for every client language

### Fixes
- Clients in other languages: skill-up messages and tooltips recognise the skill name your client uses (learned from the last skill read), and "bags full" is recognised with the game's own text in every language.
- Hunt: items the Dungeon Journal does not know (added from dropamine.app, such as the Mallet of Zul'Farrak) get their equipment slot from the game, so they show on their tile. The dungeon next to the item name now uses the real free space (or just the wing, like "Cathedral"), so it actually shows.
- Skills on German, Spanish, Italian, Portuguese and Russian clients: professions and secondary skills are found by their skill line, not by their French or English name, so their tiles fill in.
- Game client switched to another language: tiles and total level no longer stay frozen on the ranks saved under the old names ("Cuisine" 161 next to "Cooking" 198). Recipe lists saved in the old language are forgotten reliably, and a profession read again merges recipes by number instead of listing them twice.
- `/drop recipe test`: try the "New recipe!" toast on a recipe you already know.
- "New recipe!" toast: clicking it opens the profession on that recipe, like the "recipe possible" toasts (it used to just close). When the chat line has no recipe link, the recipe is found by name, or completed by the game event that follows.

## 3.12.0

> Seven languages

### New
- Dropamine now speaks German, Spanish, Italian, Brazilian Portuguese and Russian, besides English and French. "Auto" follows your game client; Settings > Language or `/drop lang de|es|it|pt|ru` picks one (the interface reloads). Only the language in use is loaded, the others take no memory. These translations are new: tell us on CurseForge or GitHub if a word is off.
- `/drop hiscores` sends codes only for your wanted items (item number, attempts, drops): dropamine.app shows each item's official name in the visitor's language, and no translated name goes through copy and paste.
- Hunt tab: the dungeon is shown next to the item name (in grey, dropped if there is no room); the boss stays on the right.

### Fixes
- Toasts no longer overlap when one grows after it appears (a long recipe name wrapping to two lines, "2 ×" becoming "5 ×"): the stack is laid out again.
- Recipes read while the game client was in another language are forgotten when the client language changes (read again when you open the profession), instead of showing old names or the same recipe twice. The daily challenge shows the profession in the addon's language.
- Hunt and collection log: loot lines in the chat were never recognized on Forever (its item links use a named quality colour, |cnIQ4:, instead of |cffa335ee). Boss kills now count again, so hunt attempts go up after each run, and items you receive from the chat are seen.
- "New recipe!" toast: it now also shows from the game's chat line ("You have learned how to create a new item: …"), for example after buying and reading a pattern, and only once when the game event arrives too. An error while preparing it now shows in the chat instead of hiding the toast.

## 3.11.1

> Collection log and group outings

### New
- BiS hunt can be turned off, for collectors who only want the collection log: Settings > Hunt and collection ("BiS hunt"), the setup tour, or `/drop hunt off` / `on`. Off: no Hunt tab, no attempt counting, no "hunted item" alert or loot frame highlight, nothing about the hunt in `/drop hiscores`. The collection log keeps going and your hunt list is kept.
- Setup tour: the collection log and the BiS hunt now have their own pages, so the two are not mixed up.
- `/drop hiscores`: tick what you share (played time, collection log with the list of owned items, achievements, records, hunt); the window lists what is included. dropamine.app then shows your collection log item by item.
- Hunt list from dropamine.app: tick suggested items on your character page, copy the command and paste it in game (`/drop <code>`: any code from the site works, no need to remember which command). Duplicates are skipped and the 20-item limit is kept.
- Group outings from dropamine.app: the "Reminder in game" button gives a `/drop <code>` command; Dropamine then shows a toast 15 min before and at start time, with the organiser's `/w` (click the toast, or the name in the chat line, to whisper them). `/drop outing` lists your outings, `/drop outing clear` forgets them.
- Profession ranks: the tooltip and the rank toast say where to find the trainer for your faction (for example Leatherworking 150: Darnassus for the Alliance).
- Collection log: right-click an item icon to mark it owned or not owned.
- Reminder, at most once a day: when your collection log has new items since your last `/drop hiscores`, a chat line reminds you to paste the new line on dropamine.app, so players who need the same dungeons can find you.

### Fixes
- Hunt attempts: an item without a single boss (several sources, trash mobs) only counts in a dungeon where it drops, and only once per outing (loot in the same dungeon less than an hour apart is the same outing). Wrong counts from before (for example 54 "attempts" on the Mark of Kern) are reset once.
- Collection log: an item seen in the loot window, or won by someone else in a group roll, is no longer marked as yours; only "You receive loot" or your bags and equipment count.
- Hunt list: item names switch to your game language as soon as the game knows the item (imported items could stay in English).

## 3.11.0

> Your real weapon skills on the Hiscores

### New
- `/drop hiscores`: an export line to paste on dropamine.app (weapon skills, Defense, level, professions, guild), so your Hiscores entry uses your real weapon skills instead of an estimate. Nothing is sent by the add-on: you copy and paste it yourself.

## 3.10.0

> Guild milestones and Hardcore

### New
- Guild milestones (off by default): a guild message when your total level crosses a milestone (Progress > Announcements, with a preview test button).
- Weapon masters: `/drop weapons` also lists the weapons your class can still learn and where (Stormwind, Ironforge, Darnassus, Orgrimmar, Thunder Bluff, Undercity). The "weapon not learned" reminder works even before you have visited a weapon master.
- Hardcore tab (Advanced > Hardcore), ready for the upcoming Forever Hardcore mode: when your target is elite, of unknown level (??) or 3+ levels above you, the panel frame pulses red, a banner says why ("Elite · level ??") and the drop beats red, with a line in its tooltip. Skill tiles keep their usual colours. An alert sound plays once per dangerous target, even with the add-on sounds off (option "Alert sound on target", with a test button). Two sliders set the size and strength of the panel glow and of the drop halo (0% turns each off; moving a slider previews the alert for 4 s). Only active on a Hardcore character; `/drop hc` shows whether Hardcore is official, manual or simulated (`/drop hc simu` simulates it).
- Unofficial Hardcore: "I play Hardcore (unofficial)" in the Hardcore tab (or `/drop hc on|off`) turns the Hardcore helpers on for that character only.
- SkillUp Forever link (only if SkillUp Forever is installed, Professions > SkillUp Forever):
  - The profession tile tooltip shows SkillUp's current and next step, in place of Dropamine's "Next +1".
  - A toast only when the next step sends you somewhere: a recipe trainer, a vendor or a quest giver. Profession ranks keep Dropamine's own rank reminder (no second toast).
  - Alt+click a profession tile to set SkillUp's map waypoint for the step.
  - Read only on hover and at most every 2 s, never in combat.
  - GPS arrow: while that waypoint is active (game waypoint, no TomTom / Shortest Path), the drop turns into an arrow pointing at it: green ahead, yellow to the side, red behind, distance in its tooltip. Within ~10 yd: "Arrived" toast and the waypoint is removed. Alt+click the drop to remove it. Off in dungeons, or with the "GPS arrow in the drop" option.
- Collection log, Professions: with SkillUp Forever (optional), every profession shows its exact recipe total and the list of recipes you are missing, grouped by rank (Apprentice 1-75, Journeyman 76-150, Expert 151-225, Artisan 226-300; click + / – to fold, your current rank open by default), with where to get each one (vendor and zone, quest, drop and chance, world drop, trainer) and whether another of your characters already knows it ("Pattern" when only Questie or AtlasLoot could tell where). The right-hand list has a scroll bar. Without it, Cooking and First Aid stay complete and the other professions suggest SkillUp.
- "New recipe!" toast when your character learns a recipe, with your progress in that profession when SkillUp Forever is installed (Progress > Announcements).
- Fishing ranks: the Artisan quest now asks for Fishing 225 (also Cooking and First Aid), and the rank reminder says where to go: Old Man Heming in Booty Bay for the Expert book, Nat Pagle in Dustwallow Marsh for the Artisan quest.
- English command aliases: `/drop hunt` (and `add` / `remove`), `/drop summary`, `/drop collapse`, `/drop expand`; English help and README now use English commands (`/drop weapons`, `/drop hunt`, `/drop tiers`, `/drop columns`, `/drop lock`, `/drop fade`).
- Setup tour: the theme page also has a "Show the total level" box, and the last page mentions the two optional companions, Dungeon Journal and SkillUp Forever.
- Collection log: the same light highlight under the mouse everywhere (categories, dungeons, recipes, Apprentice / Journeyman / Expert lines); long recipe names are cut with "…" and shown in full, with their source, in the tooltip.
- Copy windows (`/drop debug`, `/drop bug`, profile export / import) use the game's own window style, with the Dropamine portrait.

- Minimap button: when another add-on already loads LibDataBroker and LibDBIcon (Details, Questie, DBM…), Dropamine's button goes through them, so it looks and behaves like the other buttons and button bags pick it up. Dropamine still ships no library; without them, its own button (same size and border) stays.

### Fixes
- Recipe sources refresh as soon as SkillUp Forever has finished loading its data.
- Collection log: the "Sort: level / %" button was stuck on %; dragging the scroll bar stops when you release the mouse, even outside the bar; the hover highlight reaches the scroll bar.

## 3.9.0

### New
- Hunt: your hunted item is spotted in the loot window and in group rolls (gold frame + "Hunted item!"), with a clickable toast for the roll. Option "Spot the item when looting" (Hunt tab).
- Professions: when nothing in your bags gives a point, the tile tooltip suggests the next +1: the most worthwhile known recipe, what is missing, and the monsters of your level that drop it. Option "Suggested next +1" (Tooltips list).
- Weapons: weapon and Defense tiles below max show the monster levels that give points (weapon: below 5 × the monster level, grey ones included; Defense: non-grey monsters). New `/drop weapons` lists weapons to level, furthest behind first, with their levels.
- Collection log: a progress bar under each dungeon, "Sort: level / %", and a Share button that puts "Collection Log · Dungeon 12/39 (31 %)" in your chat.
- Quiet mode turns on automatically in battlegrounds and arenas (option, on by default).
- Test buttons for the hunted-item roll (a sample roll frame with the gold frame, and the toast) and for battleground quiet mode (15 s simulated).
- Settings: a search box at the top (jumps to the setting and highlights it; Enter for the next match), and export / import of all your settings as one line of text (Advanced > Profile, `/drop export`, `/drop import`).
- `/drop bug`: a full report to copy (versions, settings, check, recent errors, loaded add-ons) and a GitHub issue form to paste it into.

- Total level: one tooltip for the droplet, the number and the bar, always shown beside the panel (it no longer covers the bar). Summary by category with percentages; hold Shift (or tick "Total tooltip: always in full") for every detail: how it is counted, your class maximum, every skill, today, history and your other characters, plus the 7-day chart.
- Settings tidy-up: "Quiet mode" is one list (Never / In dungeon or raid / In group or instance) instead of "Never" plus a separate "Auto quiet in dungeons" box that kept it on in dungeons; your current behaviour is kept. "Total tooltip: always in full" moved to Display, "Shift+click: share" to Display > Behaviour; clearer names ("Creatures: short version", "Discoveries: first skinnings and fish", "Toast background (Classic theme)") and up-to-date tab descriptions.

### Fixes
- Target outline on tiles (red Level, blue weapons / Defense, green professions) now has its own setting, "Target outline" (Display > Behaviour). It was tied to the gathering alerts, so unticking those in the Professions tab also switched off the combat outline. The gathering option is now named "Gathering (skinning, mining, herbalism)" in the Tooltips list.
- Icons above creature names only depend on the "Icons on creatures" list. Unticking the gathering alerts used to hide every icon, Skinning and Recipes included.
- Lines added to tile tooltips by the reminders (Defense against grey enemies) never showed up: they were hooked before the tooltip code was loaded.

### Under the hood
- Tests run on GitHub at every push, and a release is only published when they pass. No Python needed anymore (Lua only).
- UI.lua split: the toasts live in Toasts.lua, about 1,000 lines of dead code from the old native Skills tab removed (UI.lua: 7,163 -> 3,885 lines).
- Settings list cached; line endings normalised (LF).

## 3.8.3

### Changes
- Minimap button: same round look as the other minimap buttons (round icon, gold ring), instead of a square plate.
- Profession tiles: a second click closes the profession window (Fishing and Cooking included).
- "N ready" badge setting now hides the badge on the tile too, not only the toast.
- Creatures with ingredients: one checkbox per profession (Cooking, First Aid) in a dropdown, instead of a single "Recipe possible" toggle. One toast per ingredient per session (two creatures dropping the same Silk Cloth gave two identical toasts).
- Toasts with an empty second line: the green line no longer overflows the bottom edge.
- Settings reorganised: about 85 rows down to 50. Families of checkboxes are now one dropdown list with a checkbox per item and "None" on top (Status icons, Gains, Reminders, Celebrations, Sounds, On the tiles, Icons on creatures, Tooltips, Announcements, Tile tooltip, Weapon reminders). Each box is still its own setting: saved choices and /drop commands are unchanged.
- Test buttons on lists play an example of every ticked box, one after another.
- Icons on creatures: Skinning and Recipes can be turned off separately (Professions tab).
- Fishing ground and shopping list options moved to Advanced.
- Themes renamed like in FlareUI: "FlareUI" (was FlareUI New, the chat frame look) and "Modern" (was FlareUI Old School). Your saved theme is kept; `/drop theme flareui|modern` also work.

## 3.8.2

### Fixes
- English client: the rare loot alert title ("Epic loot: …", "Legendary loot: …") was still in French.
- Rare loot alert: no more "nil" item name when the item was not cached yet (the alert now waits for the item data), and the colour follows the real item quality (a legendary is no longer shown as epic).
- English client: the Collection log groups ("Dungeons lvl 10-29"…) and a few `/drop` help lines were still in French.
- Hunt and rare loot toasts: clicking to open the item only worked on the first toast (recycled toasts lost the click), and a rare loot colour could leak onto the next toast. The toast title now always uses the linked item's quality colour.
- English client: the Hunt tab equipment slots were in French, and the waist slot read "Size".
- Characters tab and tile tooltips: class and skill names saved by a client in another language (e.g. "Combat farouche", "Bâtons", "Guerrier") now show in the addon language; a skill description cached in French is replaced by the English one.
- `/drop chasse test`: the sample toast now uses the first item of your hunt list, in your language, and is clickable like a real hunt toast (opens the item card).

### New
- Loot alerts: one dropdown with a checkbox per quality (Rare, Epic, Legendary) and a "None" entry replaces "Rare loot alert" + "Rare loot: from". The toast title uses the quality colour. Your previous choice is kept (default: Epic and Legendary).
- The guided tour opens once for everyone after this update, with a new page about loot alerts. Once finished or skipped, it does not come back (`/drop setup` reopens it).
- Settings: no more empty space at the bottom of each tab, and the mouse wheel scrolls faster.
- Settings: every notification now has its Test button (total milestone, fireworks, rare loot alert, hunt alert, trainer rank toast, daily challenge).

## 3.8.1

### New
- `/drop check`: a quick health check (modules, secret-value protection, data collection, icon state), in a copyable window.
- `/drop resume`: your total on one line, ready to paste (Ctrl+C).
- `/drop paliers`: next total milestone and skills at their cap.
- Overview tab: the duplicate histogram is replaced by a "Today" card (points today by category, vs yesterday, last 7 days); the Charts tab keeps the full chart. The "Last achievement" and "Best spot" cards now open their tab on click.
- Overview tab: a "Next milestone" card with progress, and an estimated time to reach it at your current pace, and a breakdown of where points remain (Level, Weapons & defense, Professions). The session curve moved out of the overview.
- `/drop records`: best session, hour, day and combo, with the current hour compared to your best. The records tooltip in the overview shows the same.
- `/drop collection`: what the scanner has learned (creatures, skinnable, nodes, recipes), as X / Y when the base allows.
- Characters tab redesign: class icon and class-colored name, total points, and bars for Level, top 2 professions and top 2 weapon/defense skills (skills at 0 are hidden). Characters are sorted from highest to lowest level.
- Achievements follow the known milestones: total 1500 and 2250 added (matching 500/1000/1500/2000/2250), and skill achievements at 150, 225 and 300 (new "Journeyman" and "Expert"). "Double gatherer" / "Double crafter" became "Double profession" (two professions at 150) and "Double expert" (two at 225), so any profession pair can complete them.
- New pace-independent achievements: 60-day streak, 10 and 20 active days out of the last 30, and 5 / 10 skills at their cap. They stay reachable at high level, unlike per-session speed records.
- `/drop records` also shows your best day over the last 30 days.
- Achievements list reorganised in a consistent order (sessions, regularity, total, skills, exploration) and the 300 skill achievement is now "Master", completing Journeyman (150) / Expert (225) / Master (300).
- Total level "ding": crossing a total milestone (500, 1000, 1500, 2000, 2250, max) plays the big level-up animation (gold toast, flare, overflowing droplet), once per milestone.
- Hunt tab: an equipment grid. Click a slot to pick the item to hunt from the Dungeon Journal data (read live, nothing bundled; filter by class armor, search by name). Boss kills are detected from loot messages, so attempts are real kills, not opened loot windows. Items can also be added by name, link or ID, or from the last loot.
- Hunt (wanted items, attempts, cumulative drop chance; `/drop chasse`) and Collection (X / Y) are available at every level. Endgame mode (automatic at max level, or `/drop mode endgame` to preview) turns the first two Overview cards into shortcuts to them. The tabs are regrouped: Charts + Weekly, and Spots + Efficiency (now "Farm"), switched from the footer.
- The Collection tab is now a real log: a list with section subtitles (dungeons by level bracket, professions, discoveries), and per dungeon the bosses with item icons (obtained in colour, missing greyed out), read live from Dungeon Journal.
- About page (`?` button in the Progression header, `/drop about`): version, author, GitHub and bug-report links in copyable boxes, inspired by Old School RuneScape for skill tracking and the collection log (unaffiliated); thanks to Flare UI (visual inspiration) and Exehn (Dungeon Journal data and favourites access).
- Rare loot alert: a toast with the item icon when you receive an epic or better item (or rare, in Options > Hunt > "Rare loot: from"). `/drop rare <link or id>` previews it for any item.
- The rare loot toast title uses the item's quality colour (rare blue, epic purple, legendary orange).
- Clicking a "wanted item found" or "rare loot" toast opens the item card (like a chat link, with equipment comparison).
- The Efficiency sub-tab only appears once there is measured data; "Weapons and Defense" is now spelled the same everywhere.
- Total tooltip: a "class maximum" line for classes that lack a second useful weapon skill (paladin and shaman: no ranged weapon; priest, mage, warlock: only the wand levels), as X / 2160 · %.
- Collection log: each boss line shows an approximate kill count (≈N kills), counted from the loot of its tracked items.
- Guided tour on first launch (once, only on accounts with no saved settings): eight short pages presenting the cells, gain toasts, level-up animation and sound, total milestones and fireworks, the Progression window, Hunt and Collection. Each feature can be tried and switched off on its page. `/drop setup` reopens it. The three new switches (total milestone, fireworks, hunt alert) are also in Options > Notifications.
- Milestone ding: the character cheers (/cheer); the maximum total adds a gold fireworks burst. `/drop ding fx` previews the fireworks.
- The "wanted item found" toast shows the item icon.
- `/drop ding [tier|max]` and `/drop chasse test` replay the milestone animation and the "wanted item found" toast, for testing.
- Hunt: removing a tracked item asks for a second click (x then ?, or right-click twice) to avoid accidents.
- Overview (endgame): the first two cards become shortcuts to Hunt and the Collection log (X / Y). `/drop item <id>` shows where an item name comes from (diagnostic).
- Hunt: tracked items (including Journal favourites) are placed on their equipment slot automatically; when several compete for one slot, the best one is shown on the grid.
- Item, dungeon and boss names in Hunt and Collection now follow the game language (read from Dungeon Journal's own translations, items requested from the server when not cached yet).
- Active-time streak: new "Half an hour straight" and "An hour straight" achievements (30 min / 1 h of play without a break longer than 5 minutes) and a "longest active streak" record. Play counts when you fight, move, cast, loot or gain a point (checked every 10 s, never while AFK), so it does not depend on how fast points come and stays reachable at max level.
- Exploration achievements: "Explorer" now asks for 10 zones (gathering or fishing points), and a new "Globetrotter" asks for 25.
- New achievements reachable with any profession choice: Early bird (a point between 5 and 7 AM), Night owl (midnight to 5 AM), Worldwide angler (fishing points in 5 zones), First blood (first wanted item found in Hunt), Persistent (found after more than 50 attempts), and Collector / Great collector / Dream collection (10 / 25 / 50 % of the collection log).
- English translation completed for the new screens (Hunt, Collection log, guided tour, About, `/drop check`, Progression).
- Collection log: a new Home page opens first instead of the first dungeon: overall progress, key figures (dungeons complete, approximate boss kills, items), a progress bar per category (click to open it) and the dungeons closest to completion.
- Collection log: click a category title to fold or unfold it ("+" / "-"); the state is remembered, and each title shows its own X / Y.
- Collection log wording: "Bestiary" and "Skinnable creatures" replace "Creatures / Skinnables learned", "At cap" replaces "Skills at cap" (it was cut off), and the nodes line is removed (no total to compare with).
- Session recap: the cut-off comparison line and its tooltip are replaced by a table (active time, level / h, skill points / h, value / h) with one column per period (this session, previous, 7-day and 30-day average); this session is green above your 30-day average and red below.
- `/drop help` lists the new commands (hunt, collection, setup, about, ding).
- Collection log: the Home list is called "Furthest along" (it is not limited to nearly finished dungeons), and hovering a dungeon in the list shows its full name (several names were cut off alike).
- Collection log: the Cooking and First Aid lines now list the recipes you still lack, by required skill level, with where they come from (trainer, known from the start, or drop / quest / vendor: the database does not say which). Creatures and skinnables learned are broken down by 10-level bracket, with your own bracket highlighted.
- Collection log: a "Recipes" line for each crafting or gathering profession your character has learned (alchemy, blacksmithing, enchanting, engineering, leatherworking, tailoring, mining, herbalism, skinning, fishing, plus cooking and first aid): known recipes out of the total. Open a profession window once so its recipes are read.

### Fixes
- Status icons (bags full, AFK, fishing...) no longer flicker or vanish when hovering the total tile.
- Characters tab: each character is listed once. A character could appear twice (with and without realm) when the realm name was empty at login; the most recent profile is shown and no saved data is deleted.
- Hunt and Collection are full features: their tabs in the Progress window show at every level (no more max-level-only mode), and their settings have their own "Hunt" tab.
- Settings: removed the "Progress window mode" (Auto/Route/Endgame) and "Session goal" sliders to free space; `/drop mode` and `/drop but <n>` still work.
- Removed the "Seasonal tint" option and `/drop saison` (it did nothing useful); toasts keep their standard gold.
- Classic theme: the total bar no longer shows a black gap before its first segment.
- Total tooltip no longer errors for classes without a useful weapon skill (warlock, priest, mage, paladin, shaman), which also garbled the tooltip.
- Collection achievements show whole numbers instead of a long decimal; the "Hunt" wording is now "the Hunt tab".
- `/drop records on|off` and `/drop collection on|off` work again (the new report commands had replaced the switches); without on|off they show the report.
- Clicking a tab while the session recap is open now closes the recap.
- Session recap: the tab you came from is no longer left highlighted while the recap is open, and the bottom sub-page selectors are hidden.
- Characters tab: gold is no longer reset to 0 on login/logout.
- Total tooltip: "Other characters" lists each character once and no longer repeats the current one.
- Level tooltip: both XP percentages now round the same way.

### Other
- Settings panel now has tabs (Display, Toasts, Sounds, Professions, Progress, Advanced): one family at a time, no more endless scrolling.
- Settings reorganised: every section is split into titled sub-groups (Look, Layout, Transparency, Gain toasts, Celebrations, Highlighting, Goals and achievements, Weapon reminders…), each option lives in exactly one place, and the tour/Progress options moved next to their topic. No setting, command or saved value changed.
- Tile and character-tab drop: same clean logo (no more drop inside the drop).
- Progress window: larger, sharper logo in the header (64 px source) and no second drop repeated in the total banner.
- New theme **FlareUI (New)**: the FlareUI chat window frame (thick border and the knotted line along the top and bottom, taken from the game's own art, no header). The previous look is now **FlareUI (Old School)**; existing accounts keep it. `/drop theme flare2`. Border texture from FlareUI (MIT, license in Media/LICENSE-FlareUI-Border.txt).
- Guided tour: the "Cells" page now lets you pick the panel look (Light, FlareUI New/Old, Classic); new installations start with Light, existing accounts keep their theme.
- Logo: the "+1" and the small drop inside the big drop are removed; only the three level layers remain.
- Total tooltip: the 7-day mini chart now uses the same rounded border as the tooltip above it.
- Total tooltip: shows a short summary by default; hold Shift to expand everything (or tick "Full total tooltip" in Options › Professions).
- The guided tour can now be reopened from the Options panel ("Replay the tour") and from the About window, which also gets a "Settings" button; the tour's last page opens the settings.
- Options that have no slash command no longer show "/drop setup" as their command.

## 3.7.3

### Fixes
- Dungeons and raids: fixed Lua errors on protected (secret) text values — NPC names while hovering or targeting, and creature types after a spell cast (skinning check), and AFK / combat state reads.
- Dungeons and raids: calm mode now silences the +1, tile glow and spark too, not just toasts.
- Auto calm mode no longer rewrites your saved setting, so a reload or crash inside an instance can't leave it stuck.

## 3.7.2

### Changes
- Bigger total level number with a smaller, muted “/ max” (like the skill tiles), centered between the icon and the bar.

### Other
- Removed sleeping bag tracking (it did not display reliably).

## 3.7.1

### Fixes
- Much lower memory growth and CPU while idle or resting (especially in capitals): player buffs are read once per aura change instead of up to 40 times per refresh, and travel detection is no longer recomputed several times per poll.
- No more forced garbage-collection steps every 2 seconds.

## 3.7.0
This release is the 3.6.3 work shipped as 3.7.0 (the 3.6.3 tag was never created).

### New
- Dark toast tints in red (XP), blue (weapons and Defense) and green (professions). The toast opacity setting applies to the background, tint and border; at 0% only the icon and text remain.
- A short session recap toast (“Session” plus one compact line).
- A full “New spells / Visit your class trainer” toast.
- A colored +1 flies from the toast’s icon to that skill’s tile. When it lands, a matching colored veil plays on the tile.
- Tiles that will rank up in combat get a thin border in the gain color — no fill and no +1 until the point actually lands.
- The total row shows the drop-vial icon at rest, an hourglass in flight, a combat icon in combat, and a smaller rest “Z” while resting. Eating, fishing, swimming, dead and sleeping-bag states have their own icons too.
- XP milestone toasts at 25%, 50% and 75% of the current level, plus the existing level-up toast. Quest turn-in XP still gets a toast. Ordinary mob kills no longer fire an XP toast. The “next rank at the trainer” toast appears only when you enter a capital city.
- “Delay before rest” can be set to Never.
- The Progression window’s Characters tab is a card layout again, with a snapshot for every character on the account.
- Per-character notification width (Auto follows the panel, or a fixed width). Icons, fonts and bars scale with the panel size.

### Fixes
- Grey-mob Defense reminders no longer show an empty toast (the reminder stays in the tooltip only).
- The session recap toast no longer overflows: text wraps on up to two lines and the toast grows to fit.
- The new-spell toast is a normal full-height toast, not a thin empty bar.
- The panel can no longer shrink smaller than its content. A saved size or scale below the minimum is raised on load.
- Toast opacity at 0% is fully transparent, not a black box.
- Empty title-and-body toasts are no longer shown.

### Other
- At the minimum size, left, right, top and bottom margins are equal. At larger sizes the skill grid stays horizontally centered.
- The total-row vial is a bare drop-vial (no frame or backdrop), aligned with the first tile column. Spacing above and below the total row matches the rest of the panel.
- Memory use is much lower (about 37 MB down to about 12 MB): history keeps 30-day aggregates only, and cleanup runs only out of combat.
- In combat, heavy bag, buff and profession scans are deferred until you leave combat. Animations stay smooth.
- Saved 1-column layouts are migrated to 2 columns (2, 3, 5 or 10 only).
- The campfire vial state and a few obsolete options are removed. The sleeping-bag icon shows only while a charge is in progress.
- The public build no longer includes `/drop test` or the Options Test (DEV) section.

## 3.6.2
- Weapon skill tooltips (tile and native skill list row): hit, crit and glancing values are back, in a short two-tone block ("Hit & crit (same lvl): 4.04% · 5.00%", boss line, "Glancing: 40% · -35% dmg"). The values are read from the game's skill detail pane, never computed; lines that cannot be read are left out. Root cause: the pane reader had been stubbed since 3.2.0, and cached values were looked up under the wrong key (and EN headers were not recognised). The parser now works by position, so colour-split text (Polearms, Feral Combat) reads correctly. The native description is no longer shown twice.
- New **Rested XP animation** on the Level tile (Options › Display, on by default): white-blue z's with a dark shadow (1, 2 or 3 depending on rested XP) only while you are resting, and a translucent blue liquid that fills the portrait up to rested / 1.5 levels, with a clearly visible wave while it is recharging at an inn or in a city; as soon as you leave the rest area it fades (0.8 s) to a light, almost still liquid. Hidden at max level, in combat, in quiet mode or when the option is off. The z's go away when you leave the rest area (events plus a 2 s check that stops on its own when the panel is hidden).
- Level tooltip: "Rested XP: 12,345 (45% of a level)", replacing the old rested line (no duplicate).
- Level tile: the liquid is drawn inside the portrait, under its frame, and clipped by the theme mask, so it no longer spills over the top or bottom of the tile, in all themes and layouts. The z's stay in the portrait's corner.
- Progress window: gridlines and axis labels no longer appear below the window. The scale comes from the actual maximum (for example +98 / +31 / +3) and no longer overwrites the chart's top margin after the first redraw. The chart is clipped to its frame.
- Progress window: the empty-chart and empty-curve messages wrap on 2 lines inside their card instead of overflowing on the right.

---

- Infobulles des armes (case et ligne de la liste native des compétences) : les valeurs de toucher, crit et coups déviés sont de retour, en un bloc court bicolore (« Toucher & crit (même niv.) : 4,04 % · 5,00 % », ligne boss, « Coups déviés : 40 % · -35 % dégâts »). Les valeurs sont lues dans le volet de détail du jeu, jamais calculées ; une ligne illisible est omise. Cause : la lecture du volet était neutralisée depuis la 3.2.0, et les valeurs étaient cherchées sous la mauvaise clé (en-têtes anglais non reconnus). Le parseur travaille désormais par position : le texte découpé par couleurs (Armes d'hast, Combat farouche) est bien lu. La description native n'apparaît plus en double.
- Nouvelle **animation XP de repos** sur la case Niveau (Options › Affichage, active par défaut) : des z blanc bleuté ombrés (1, 2 ou 3 selon l'XP de repos) seulement quand tu te reposes, et un liquide bleu translucide qui remplit le portrait jusqu'à repos / 1,5 niveau, avec une vague bien visible pendant qu'il se recharge à l'auberge ou en ville ; dès que tu sors de la zone de repos, il passe en fondu (0,8 s) à un liquide léger, presque immobile. Caché au niveau maximum, en combat, en mode calme ou si l'option est décochée. Les z disparaissent en quittant la zone de repos (événements + contrôle toutes les 2 s, qui s'arrête de lui-même quand le panneau est caché).
- Infobulle du Niveau : « XP de repos : 12 345 (45 % d'un niveau) », à la place de l'ancienne ligne (pas de doublon).
- Case Niveau : le liquide est dessiné dans le portrait, sous son cadre, et découpé par le masque du thème : il ne déborde plus en haut ni en bas de la case, dans tous les thèmes et dispositions. Les z restent dans le coin du portrait.
- Fenêtre Progression : les lignes de graduation et leurs libellés ne s'affichent plus sous la fenêtre. L'échelle vient du vrai maximum (ex. +98 / +31 / +3) et n'écrase plus la marge haute du graphe après le premier rendu. Le graphe est découpé à son cadre.
- Fenêtre Progression : les messages « aucune donnée » du graphe et de la courbe passent sur 2 lignes dans leur carte au lieu de déborder à droite.

## 3.6.1
- Wide (bar) layout: the total row (flask, "total / max" text and bar) no longer turns white on hover or click. The square tile keeps its usual hover highlight.
- Progress window: the chart title ("7-day progress" / "30-day progress") is fitted to the space and no longer clipped; the records line ("Best session +X · Best hour +X") no longer gets cut off and switches to a short form ("Sess. +X · Hour +X") when space is tight.
- Progress window: chart labels stay inside the frame (right margin, first and last day labels aligned with the edges).

---

- Format allongé (barre) : la rangée du total (fiole, texte « total / max » et barre) ne blanchit plus au survol ni au clic. La case carrée garde sa surbrillance habituelle au survol.
- Fenêtre Progression : le titre du graphe (« Progression sur 7 jours » / « sur 30 jours ») s'ajuste à la place et n'est plus coupé ; la ligne des records (« Max session +X · Max heure +X ») n'est plus rognée et passe en version courte (« Sess. +X · Heure +X ») quand la place manque.
- Fenêtre Progression : les libellés du graphe restent dans le cadre (marge à droite, premier et dernier jour alignés sur les bords).

## 3.6.0
- New **Progress window** (ProgressUI.lua): left-click the flask / total tile (Compact and UI views), the total-level bar (Wide view) or the total banner, or type /drop progress (also /drop progression). The window can be dragged, stays on screen, and closes with the X or Escape. It follows the Flare, Light and Classic themes.
- Header with the flask, your name, class and level, and a **Share** button. Share puts your session recap in the chat input box; nothing is sent until you press Enter. Under it, a total banner (total / max) with the same 3-segment bar as the Wide view (level, weapons & defense, professions, with the same minimum widths) and one badge per category.
- **Overview** tab: 4 cards (XP pace and time to next level, points pace, streak and records, session goal with +5 / +10 / Edit). A 7-day / 30-day / session bar chart with Total / XP/h / Categories views, a session curve (XP/h and pts/h) with the session top 4, your latest achievement and your current best farm spot.
- **Charts** tab: a larger chart. Click a bar for that day's skill-by-skill details, or click a skill to chart it alone.
- **Achievements (N/18)** tab: unlocked achievements in gold with their date; locked ones are muted, with a progress bar.
- **Farm spots** tab: zone / profession / points / pace (min per point), fastest first, with an empty-state message.
- **Weekly recap** tab: Monday–Sunday total, comparison with last week, split by category, best day, streak, day-by-day chart and top skills of the week.
- Total tooltip (Compact, Wide, UI banner): a 7-day mini chart under the tooltip, with day initials and daily points. It hides with the tooltip, never takes the mouse and never stays on screen.
- Options › Progress: new **Open window** button. /drop stats is unchanged; /drop progress text still prints the summary in chat; /drop progress achievements | spots | week opens that tab.
- Also in 3.6.0: the next-point bar resets to 0% on each point and hides in combat; AtlasLoot compatibility safeguards keep the panel from closing or opening off-screen; Edit Mode follows the Settings 2.0 sections; quiet mode in dungeons and groups; per-character display profiles; session goal, daily streak, 18 achievements, gathering spots by zone, weekly recap and /drop share.
- Safe in combat: the Progress window is never built in combat (it opens once combat ends), refreshes are throttled (0.5 s / 2 s in combat for Progress; 0.1 s / 0.5 s combat / 1 s raid for the main panel), and only textures and font strings are used (no CreateLine). All new texts are localized (FR/EN).

---

- Nouvelle **fenêtre Progression** (ProgressUI.lua) : clic gauche sur la fiole / case du total (vues Compacte et UI), sur la barre de niveau total (vue Wide) ou sur le bandeau du total, ou /drop progression (aussi /drop progress). La fenêtre se déplace, reste dans l'écran et se ferme avec le X ou Échap. Elle suit les thèmes Flare, Léger et Classique.
- En-tête avec la fiole, ton nom, ta classe et ton niveau, et un bouton **Partager**. Partager pose le récap de ta session dans la zone de saisie du chat ; rien n'est envoyé tant que tu n'appuies pas sur Entrée. Dessous, un bandeau du total (total / max) avec la même barre 3 segments que la vue Wide (niveau, armes & défense, métiers, mêmes largeurs minimales) et un badge par catégorie.
- Onglet **Vue d'ensemble** : 4 cartes (rythme XP et temps jusqu'au niveau suivant, rythme de points, série et records, objectif de session avec +5 / +10 / Éditer). Un histogramme 7 jours / 30 jours / session en vues Total / XP/h / Catégories, une courbe de session (XP/h et pts/h) avec le top 4 de la session, ton dernier succès et ton meilleur spot de farm actuel.
- Onglet **Graphiques** : un graphique plus grand. Clic sur une barre pour le détail compétence par compétence de ce jour, ou clic sur une compétence pour la tracer seule.
- Onglet **Succès (N/18)** : succès débloqués en or avec leur date ; les verrouillés sont atténués, avec une barre de progression.
- Onglet **Spots de farm** : zone / métier / points / rythme (min par point), du plus rapide au plus lent, avec un message quand c'est vide.
- Onglet **Récap hebdo** : total du lundi au dimanche, comparaison avec la semaine passée, répartition par catégorie, meilleur jour, série, histogramme jour par jour et top des compétences de la semaine.
- Infobulle du total (Compacte, Wide, bandeau UI) : un mini-graphe 7 jours sous l'infobulle, avec les initiales des jours et les points du jour. Il se cache avec l'infobulle, ne prend jamais la souris et ne reste jamais à l'écran.
- Réglages › Progression : nouveau bouton **Ouvrir la fenêtre**. /drop stats ne change pas ; /drop progression texte affiche toujours le résumé dans le chat ; /drop progression succes | spots | semaine ouvre l'onglet voulu.
- Aussi en 3.6.0 : la barre du prochain point repart à 0 % à chaque point et se cache en combat ; garde-fous de compatibilité AtlasLoot (position hors écran ignorée, réouverture propre) ; le mode Édition suit les sections des Réglages 2.0 ; mode discret en donjon et en groupe ; profils d'affichage par personnage ; objectif de session, série quotidienne, 18 succès, spots de récolte par zone, récap hebdomadaire et /drop share.
- Sûr en combat : la fenêtre Progression n'est jamais construite en combat (elle s'ouvre dès la sortie de combat), les rafraîchissements sont regroupés (0,5 s / 2 s en combat pour Progression ; 0,1 s / 0,5 s combat / 1 s raid pour le panneau principal), et seules des textures et des textes sont utilisés (pas de CreateLine). Tous les nouveaux textes sont traduits (FR/EN).


## 3.5.22
- Settings 2.0: the options panel now follows the native Classic look (like LayerSwap). Gold-bordered boxed sections are gone. Section titles are plain gold. Every label is left-aligned, tight against its control — no centered text and no wide fixed widths that left holes in the row.
- One family, one section, most-used first. **Display** gathers every look and transparency setting (theme, language, columns, size, idle transparency, hover background, fade delay, number color, total-level bar, next-point bar, lock). Then **Notifications & toasts**, **Sounds**, **Professions & highlighting**, and **Advanced** (including PvP). Existing settings, /drop commands and SavedVariables keys are unchanged.
- Live preview: while the options panel is open, changing the theme, size or transparency shows and updates the Dropamine panel immediately. In combat the preview waits until you leave combat, and never touches protected frames.
- A **Test** button next to sound and notification settings plays the sound or shows a sample toast, even if that option is still off.
- Each section has its own **Reset**, in addition to the global Defaults button (two-click confirm, language is never reset).

---

- Réglages 2.0 : le panneau d'options reprend le look natif Classic (façon LayerSwap). Plus d'encadrés à bord doré. Les titres de section sont simplement en or. Tous les libellés sont alignés à gauche, collés à leur contrôle — plus de texte centré ni de largeurs fixes qui laissaient des trous.
- Une famille, une section, les plus utilisés en premier. **Affichage** rassemble tous les réglages d'apparence et de transparence (thème, langue, colonnes, taille, transparence au repos, fond au survol, délai avant repos, couleur des chiffres, barre de niveau total, barre du prochain point, verrou). Puis **Notifications et toasts**, **Sons**, **Métiers & surlignage**, et **Avancé** (y compris le JcJ). Les réglages, les commandes /drop et les clés de sauvegarde restent les mêmes.
- Aperçu en direct : tant que les options sont ouvertes, changer le thème, la taille ou la transparence affiche et met à jour le panneau Dropamine tout de suite. En combat, l'aperçu attend la sortie de combat et ne touche jamais un cadre protégé.
- Un bouton **Tester** à côté des sons et des notifications joue le son ou montre un toast d'exemple, même si l'option est encore décochée.
- Chaque section a son propre **Réinitialiser**, en plus du bouton général Valeurs par défaut (confirmation en deux clics, la langue n'est jamais remise à zéro).


## 3.5.21
- Total-level bar: the fill now sits cleanly flush inside the frame on every theme, with per-theme insets, so the Flare rounded corners no longer hide the red (character level) segment or leave a dark gap before it. Flare / Light: 1 px inset all around. Classic: 3 px left and right, 1 px top and bottom.
- The red character-level segment scales its minimum visible width by level (1 px at levels 1–15, 2 px at 16–30, 3 px at 31–45, 4 px at 46–59, 5 px at 60), while weapons/defense (blue) and professions (green) keep a 5 px minimum when non-zero.
- The skills panel (tiles and total-level bar) now updates live in combat. Only protected-frame operations (SetPoint / Show / Hide / SetFrameLevel, opening the native SkillFrame) are deferred until combat ends. FontString text, bar fills and textures on already-laid-out tiles refresh immediately. Unreadable secret values keep the last known rank / level / XP so the grid does not drop to 0.

---

- Barre de niveau total : le remplissage démarre collé au bord intérieur du cadre sur les trois thèmes (marge de 1 px tout autour sur Flare / Léger ; 3 px gauche/droite et 1 px haut/bas sur Classique) pour garder le segment rouge du niveau bien visible sans trou noir avant lui.
- Le segment rouge adapte sa largeur minimale au niveau (1 px du 1 au 15, 2 px du 16 au 30, 3 px du 31 au 45, 4 px du 46 au 59, 5 px au niveau 60), tandis que les armes/défense (bleu) et les métiers (vert) gardent 5 px minimum.
- Le panneau des compétences (cases et barre de niveau total) se met maintenant à jour en combat. Seules les opérations sur les cadres protégés (SetPoint / Show / Hide / SetFrameLevel, ouverture de la fenêtre native) attendent la fin du combat. Les textes, le remplissage des jauges et les textures des cases déjà posées sont rafraîchis tout de suite. Une valeur secrète illisible garde le dernier rang / niveau / XP connu, pour que la grille ne retombe pas à 0.

## 3.5.20
- In-game logo updated to "La Fiole": the minimap button, the addon-list icon (IconTexture), the character skills tab, the total-level tile, the session recap toast and the classic view toggle now use the new flask instead of the old drop / three pillars.
- Textures: Media/Dropamine-Icon.tga is now 128×128 (detailed master, addon list); Media/SkillsTab.tga and SkillsTab.png are 64×64 (simplified master, in-game uses); new Media/Dropamine-Icon-32.tga (32×32, minimap fallback); Media/Dropamine-Logo.png is the 512×512 detailed flask. All TGA files are 32-bit uncompressed, power-of-two, with alpha.
- The flask is drawn with its own transparency: no 8% crop and no round mask on the minimap / total-bar icon, so the tip of the vial is not cut off.

---

- Logo en jeu mis à jour : « La Fiole ». Le bouton de minicarte, l'icône de la liste d'addons (IconTexture), l'onglet Compétences, la case de niveau total, le toast de récap de session et le basculeur de vue classique utilisent maintenant la nouvelle fiole, à la place de l'ancienne goutte / des trois piliers.
- Textures : Media/Dropamine-Icon.tga passe en 128×128 (master détaillé, liste d'addons) ; Media/SkillsTab.tga et SkillsTab.png font 64×64 (master simplifié, usages en jeu) ; nouveau Media/Dropamine-Icon-32.tga (32×32, repli de la minicarte) ; Media/Dropamine-Logo.png est la fiole détaillée en 512×512. Tous les TGA sont 32 bits non compressés, en puissance de 2, avec alpha.
- La fiole est dessinée avec sa propre transparence : plus de recadrage de 8 % ni de masque rond sur l'icône de minicarte / barre total, pour ne pas couper la pointe de la fiole.

## 3.5.19
- All of the addon's own texts now follow the game language: toasts, tooltips, panel and tile labels, session recap, chat messages, /drop help and the options panel. French client → French (word for word as before); English client (enUS / enGB) → English; any other client language → English.
- New setting "Language" (Options › Display & theme) and command /drop lang auto|en|fr (also /drop langue). Saved per account (DropamineDB.ui.lang), "auto" by default; "Defaults" does not reset it. After a change, a popup offers /reload so texts already on screen are translated too.
- Locale tables: Locales/enUS.lua and Locales/frFR.lua (key = original French text, missing keys fall back to French text). 868 texts translated + 39 skill names of the catalog (tiles such as "Skinning", "Two-Handed Swords", "Total level").
- Names given by the game (professions, skills, items, recipes, creatures read from the client) stay exactly as the client returns them. Recipe and item names from the addon's own Forever database follow the client language (English names on non-French clients).
- English aliases for commands, French ones still work: /drop columns, size, opacity, lock, alerts, activity, recipes, links, unlearned, tooltip, open, tiers, reminder, bar, challenge, sounds, sound, fade, bg, pretier, history, milestones, fishing, shopping, share, master, weapon; arguments light, green, yellow, tier, above, below, detach, up, down, full, skill, duration, icons, compact, default, main…
- Parsing of game messages uses the client's own templates first (ERR_SKILL_UP_SI for skill-ups, LOOT_ITEM_SELF / LOOT_ITEM_PUSHED_SELF for loot, ITEM_MIN_SKILL for "Requires Mining (75)"), then the built-in French / English patterns as before.
- Decimal comma only in French (K/D 2,5 / K/D 2.5; character stats).
- /drop debug reports and /drop perf stay in French (developer diagnostics).

---

- Tous les textes propres à l'addon suivent maintenant la langue du jeu : toasts, infobulles, libellés du panneau et des cases, récap de session, messages dans le chat, aide /drop et panneau d'options. Client français → français (mot pour mot comme avant) ; client anglais (enUS / enGB) → anglais ; toute autre langue du client → anglais.
- Nouveau réglage « Langue » (Options › Affichage & thème) et commande /drop lang auto|en|fr (aussi /drop langue). Enregistré par compte (DropamineDB.ui.lang), « auto » par défaut ; « Valeurs par défaut » ne le change pas. Après un changement, une fenêtre propose /reload pour traduire aussi les textes déjà affichés.
- Tables de langue : Locales/enUS.lua et Locales/frFR.lua (clé = texte français d'origine, clé absente → texte français). 868 textes traduits + 39 noms de compétences du catalogue (cases « Skinning », « Two-Handed Swords », « Total level »…).
- Les noms donnés par le jeu (métiers, compétences, objets, recettes, créatures lus dans le client) restent exactement tels que le client les renvoie. Les noms de recettes et d'objets de la base Forever de l'addon suivent la langue du client (noms anglais hors client français).
- Alias anglais des commandes, les commandes françaises restent valables : /drop columns, size, opacity, lock, alerts, activity, recipes, links, unlearned, tooltip, open, tiers, reminder, bar, challenge, sounds, sound, fade, bg, pretier, history, milestones, fishing, shopping, share, master, weapon ; arguments light, green, yellow, tier, above, below, detach, up, down, full, skill, duration, icons, compact, default, main…
- La lecture des messages du jeu utilise d'abord les modèles du client (ERR_SKILL_UP_SI pour les montées de compétence, LOOT_ITEM_SELF / LOOT_ITEM_PUSHED_SELF pour le butin, ITEM_MIN_SKILL pour « Requiert Minage (75) »), puis les motifs français / anglais intégrés comme avant.
- Virgule décimale seulement en français (K/D 2,5 / K/D 2.5 ; caractéristiques).
- Les rapports /drop debug et /drop perf restent en français (diagnostic développeur).

## 3.5.18
- Fix: weapon skill toasts and tiles no longer show the red "?" icon. On Forever weapon skills have singular names ("Masse", "Hache", "Épée", "Dague", "Arc"…), which the catalog did not know (it only had "Masses", "Maces"…), so "Masse +5" fell back to the question mark. Every weapon skill now resolves by exact name (French and English, singular and plural, "à une main" / "one-handed", ’ or ' apostrophes, accents), then by skill line ID (Axes 44, Maces 54, Swords 43, Daggers 173, Bows 45…), then a generic weapon icon: never a "?" and never a blank weapon tile. Dual Wield ("Ambidextrie") has its own icon. All icons checked against the game's file list.
- Weapon skills matched by these names now also feed the melee / ranged tiles (rank of the right weapon).
- /drop debug: "Icônes des armes (3.5.18)" line, each weapon skill read with its skill line, resolved icon and how it was found.

---

- Correctif : les toasts et cases de compétences d'armes n'affichent plus l'icône « ? » rouge. Sur Forever, les compétences d'armes ont des noms au singulier (« Masse », « Hache », « Épée », « Dague », « Arc »…) que le catalogue ne connaissait pas (il n'avait que « Masses », « Maces »…) : « Masse +5 » retombait sur le point d'interrogation. Chaque compétence d'arme est maintenant trouvée par son nom exact (français et anglais, singulier et pluriel, « à une main » / « one-handed », apostrophes ’ ou ', accents), puis par l'identifiant de sa ligne de compétence (Haches 44, Masses 54, Épées 43, Dagues 173, Arcs 45…), puis une icône d'arme générique : jamais de « ? » ni de case d'arme vide. L'Ambidextrie a sa propre icône. Toutes les icônes vérifiées dans la liste des fichiers du jeu.
- Les compétences d'armes reconnues par ces noms alimentent aussi les cases Mêlée / Distance (rang de la bonne arme).
- /drop debug : ligne « Icônes des armes (3.5.18) », chaque compétence d'arme lue avec sa ligne de compétence, l'icône résolue et la façon dont elle a été trouvée.

## 3.5.17 (test build)
- Recipe toast click goes through a secure button: the game runs a macro calling the same function as its own "new recipe" alert, "/run ProfessionsUtil.OpenProfessionFrameToRecipe(<id>)". The ID is Forever's recipe ID, found by NAME in C_TradeSkillUI.GetAllRecipeIDs / GetRecipeInfo when the toast is created (profession window open) or when the toast is hovered, otherwise the toast's spell ID. The button's attributes are set out of combat only, on hover and again at the click. In combat: nothing happens and the toast stays.
- Removed: every insecure selection from the click path (C_TradeSkillUI.OpenRecipe, the verification loop, reading the Professions window). That loop was the likely cause of "Échec d'une action d'interface liée à un programme d'interface personnalisée".
- If ProfessionsUtil is missing, or with /drop toast off: the toast only opens the profession (secure spell), with no selection.
- On by default in this test build. /drop toast on|off.
- /drop debug: "clic toast sécurisé (3.5.17)" line (state, recipe name, resolved ID and its source, macro text, combat).
- 3.5.16 pixel-snap fixes kept.

---

- Le clic sur le toast de recette passe par un bouton sécurisé : le jeu exécute une macro qui appelle la même fonction que sa propre alerte « nouvelle recette », « /run ProfessionsUtil.OpenProfessionFrameToRecipe(<id>) ». L'identifiant est celui de la recette sur Forever, trouvé par le NOM dans C_TradeSkillUI.GetAllRecipeIDs / GetRecipeInfo à la création du toast (fenêtre du métier ouverte) ou au survol, sinon l'identifiant de sort du toast. Les attributs du bouton ne sont posés que hors combat, au survol puis au clic. En combat : rien, et le toast reste.
- Retiré : toute sélection non sécurisée du chemin du clic (C_TradeSkillUI.OpenRecipe, la boucle de vérification, la lecture de la fenêtre Métiers). Cette boucle était la cause probable de « Échec d'une action d'interface liée à un programme d'interface personnalisée ».
- Si ProfessionsUtil est absent, ou avec /drop toast off : le toast ouvre seulement le métier (sort sécurisé), sans sélection.
- Actif par défaut dans cette version de test. /drop toast on|off.
- /drop debug : ligne « clic toast sécurisé (3.5.17) » (état, nom de la recette, id résolu et sa provenance, texte de la macro, combat).
- Corrections au pixel de 3.5.16 conservées.

## 3.5.16
- Recipe toast click: the recipe is now found and checked by NAME. On Forever the Professions window uses a recipe ID different from the spell ID kept by the toast (e.g. 3763 vs 1229432 for "Ceinture élégante en cuir"): the recipe was selected on screen, but our ID check failed and OpenRecipe was called 5 times. Now: when the window is ready, C_TradeSkillUI.GetAllRecipeIDs / GetRecipeInfo find the recipe whose name matches the toast (then the toast's ID, then the crafted item); the recipe shown is read by name (rank "[1]" ignored); we stop as soon as it matches. The first call now waits until the recipe list has been filled (TRADE_SKILL_LIST_UPDATE + 0.25 s, or 1.2 s after the window is ready): before, it could leave before the list and the window stayed on the first recipe ("Tente du camp"). At most 2 tries, 0.35 s apart; far fewer protected calls, to avoid the "interface action failed" message. The toast keeps the recipe name. Every call protected, no writes to the game's frames.
- Main window no longer shifts by a pixel when a recipe toast appears: positions, list offset and size are rounded to whole pixels (PixelUtil at the effective scale); nothing is re-anchored or resized when nothing changed; if the window is anchored by another point than its top-left corner, that corner is put back after a size change; the saved position is stored in whole pixels. The room for the "N prêts" badge above the first row stays reserved once seen (remembered), so its appearance with a recipe toast no longer pushes the grid down.
- /drop debug: "sélection de recette (3.5.16)" line (name searched, toast ID, resolved ID, name shown, tries, result) and a count of top-left re-pins on the Layout line.

---

- Clic sur le toast de recette : la recette est maintenant trouvée et vérifiée par son NOM. Sur Forever, la fenêtre Métiers utilise un identifiant de recette différent de l'identifiant du sort retenu par le toast (ex. 3763 contre 1229432 pour « Ceinture élégante en cuir ») : la recette était bien sélectionnée à l'écran, mais notre vérification par identifiant échouait et OpenRecipe était appelé 5 fois. Désormais : fenêtre prête, C_TradeSkillUI.GetAllRecipeIDs / GetRecipeInfo trouvent la recette dont le nom correspond au toast (puis l'identifiant du toast, puis l'objet fabriqué) ; la recette affichée est lue par son nom (rang « [1] » ignoré) ; arrêt dès qu'elle correspond. Le premier appel attend maintenant que la liste des recettes soit remplie (TRADE_SKILL_LIST_UPDATE + 0,25 s, ou 1,2 s après que la fenêtre est prête) : avant, il pouvait partir avant la liste et la fenêtre restait sur la 1re recette (« Tente du camp »). 2 essais au plus, à 0,35 s d'écart ; beaucoup moins d'appels, pour éviter le message « Échec d'une action d'interface ». Le toast retient le nom de la recette. Chaque appel protégé, aucune écriture dans les cadres du jeu.
- La fenêtre principale ne se décale plus d'un pixel à l'apparition d'un toast de recette : positions, décalage de la liste et taille arrondis au pixel entier (PixelUtil à l'échelle effective) ; rien n'est ré-ancré ni redimensionné quand rien n'a changé ; si la fenêtre est ancrée par un autre point que son coin haut-gauche, ce coin est reposé après un changement de taille ; la position mémorisée est enregistrée en pixels entiers. La place de la pastille « N prêts » au-dessus de la 1re rangée reste réservée une fois vue (mémorisée) : son apparition avec un toast de recette ne pousse plus la grille vers le bas.
- /drop debug : ligne « sélection de recette (3.5.16) » (nom cherché, id du toast, id résolu, nom affiché, tentatives, résultat) et compteur de coin haut-gauche re-fixé sur la ligne Disposition.

## 3.5.15
- Toasts: text always fully readable. After a toast is created (and when its text is updated), every line is measured (GetUnboundedStringWidth, otherwise GetStringWidth). If a line is wider than the space available, it wraps onto 2 lines at most and the toast grows taller; the stack is laid out again. Width, style and fonts unchanged. Applies to every toast (skills, level, recipes, notifications). New file ToastFit.lua.
- "New spells" toast (even levels): shorter title, "Nouveaux sorts", body "Va voir ton maître de classe" (before: "Nouveaux sorts à apprendre  Va voir ton…", cut off).
- /drop debug: "Textes des toasts (3.5.15)" line (toasts measured, lines wrapped, lines still too long, last fit).

---

- Toasts : texte toujours lisible en entier. À la création d'un toast (et quand son texte change), chaque ligne est mesurée (GetUnboundedStringWidth, sinon GetStringWidth). Si elle dépasse la place disponible, elle passe à la ligne (2 lignes au plus) et le toast grandit en hauteur ; la pile est remise en place. Largeur, style et polices inchangés. Vaut pour tous les toasts (compétences, niveau, recettes, notifications). Nouveau fichier ToastFit.lua.
- Toast « nouveaux sorts » (niveaux pairs) : titre raccourci, « Nouveaux sorts », texte « Va voir ton maître de classe » (avant : « Nouveaux sorts à apprendre  Va voir ton… », coupé).
- /drop debug : ligne « Textes des toasts (3.5.15) » (toasts mesurés, lignes passées à la ligne, lignes encore trop longues, dernier ajustement).

## 3.5.14
- Recipe toast ("new recipe" / "N ready"): clicking it opens the profession window AND now selects the recipe on Forever's modern Professions window. Before, the selection was sent as soon as the window appeared, before the window had finished loading and picked its own default recipe, so ours was immediately overwritten.
- Now: wait until the window is shown on the right profession, C_TradeSkillUI.IsTradeSkillReady (when available) and the data source is stable, then a short delay; select with C_TradeSkillUI.OpenRecipe(recipeID) only (public API: the game's own code does the selection); check by reading the recipe shown, and retry a few times if needed.
- The toast now keeps the recipe ID (spell), not the crafted item. If the ID is not in the window's list: lookup by name, then by crafted item (GetRecipeSchematic outputItemID).
- No writes to the game's frames, no filters, no search box: the "Create" button stays safe (no taint).
- /drop debug: "sélection de recette (3.5.14)" line (recipe, recipeID and its source, OpenRecipe calls, game response, recipe shown, result, steps).

---

- Toast de recette (« nouvelle recette » / « N prêts ») : le clic ouvre la fenêtre du métier ET sélectionne maintenant la recette dans la fenêtre Métiers récente de Forever. Avant, la sélection partait dès l'apparition de la fenêtre, avant qu'elle ait fini de charger et choisi sa propre recette par défaut : la nôtre était aussitôt écrasée.
- Désormais : attente que la fenêtre soit affichée sur le bon métier, que C_TradeSkillUI.IsTradeSkillReady (s'il existe) le confirme et que les données soient stables, puis un court délai ; sélection par C_TradeSkillUI.OpenRecipe(recipeID) seulement (API publique : c'est le code du jeu qui sélectionne) ; vérification en lisant la recette affichée, quelques nouveaux essais si besoin.
- Le toast retient maintenant l'identifiant de la recette (sort), pas l'objet fabriqué. Si cet identifiant n'est pas dans la liste de la fenêtre : recherche par le nom, puis par l'objet fabriqué (GetRecipeSchematic outputItemID).
- Aucune écriture dans les cadres du jeu, aucun filtre, aucune zone de recherche : le bouton « Créer » reste sûr (aucune souillure).
- /drop debug : ligne « sélection de recette (3.5.14) » (recette, recipeID et sa provenance, appels à OpenRecipe, réponse du jeu, recette affichée, résultat, étapes).

## 3.5.13
- Window size kept when hiding / showing: the window was built with a frame scale equal to the saved size, while the size is carried by the tiles since 3.3.12: the two mechanisms could disagree and the window could come back to the default size after hiding and showing. Now the window is always built at frame scale 1 with the tiles at the saved size, and every show checks the saved size, columns and list width and restores them if anything changed them (top-left corner kept). The size is still saved as soon as you resize.
- Position kept: the "window back in view" repair no longer forgets the saved position when the window has no rectangle yet right after being shown; it first puts it back at the saved position, and only falls back to the screen centre if that position is itself off-screen.
- Skinning tile (and Herbalism, Fishing): skill lines read from the game, parent line first (before, the first line found could be a child line); the line list is rebuilt while it is empty; if a line does not open the right profession, the next one is tried (then 393 / 182 / 356). "Already open on this profession → close" now compares the profession name (parent or child). A quick double click no longer opens and then closes the window. The profession spell button (Smelting, etc.) left on another tile is put away when the tile's own secure button is placed: never two secure buttons at once.
- /drop debug: "Clics des cases (3.5.13)" line with the tile under the secure button, the profession spell button, the profession shown in the window and, for each gathering profession, the lines tried and the result; Layout line "taille mémorisée (3.5.13)".

---

- Taille de la fenêtre conservée en la masquant / affichant : la fenêtre était construite avec une échelle de cadre égale à la taille mémorisée, alors que la taille passe par les cases depuis 3.3.12 : les deux mécanismes pouvaient se contredire et la fenêtre revenir à la taille par défaut après masquer / afficher. Désormais la fenêtre est toujours construite à l'échelle 1 avec les cases à la taille mémorisée, et chaque affichage vérifie la taille, les colonnes et la largeur de liste mémorisées et les repose si quelque chose les a changées (coin haut-gauche conservé). La taille reste enregistrée dès le redimensionnement.
- Position conservée : la réparation « panneau remis en vue » n'oublie plus la position mémorisée quand la fenêtre n'a pas encore de rectangle juste après l'affichage ; elle la repose d'abord à la position mémorisée, et ne passe au centre de l'écran que si cette position est elle-même hors écran.
- Case Dépeçage (et Herboristerie, Pêche) : lignes de compétence lues dans le jeu, la ligne parente d'abord (avant : la première trouvée, parfois une ligne « enfant ») ; liste refaite tant qu'elle est vide ; si une ligne n'ouvre pas le bon métier, la suivante est essayée (puis 393 / 182 / 356). « Déjà ouverte sur ce métier → fermer » compare maintenant le nom du métier (parent ou enfant). Un double clic rapide n'ouvre plus puis ne referme plus la fenêtre. Le bouton de sort des métiers (Fondre, etc.) resté sur une autre case est rangé quand le bouton sécurisé de la case est posé : jamais deux boutons sécurisés à la fois.
- /drop debug : ligne « Clics des cases (3.5.13) » avec la case sous le bouton sécurisé, le bouton de sort des métiers, le métier affiché dans la fenêtre et, pour chaque métier de récolte, les lignes essayées et le résultat ; ligne Disposition « taille mémorisée (3.5.13) ».

## 3.5.12
- PvP, weapon (melee, ranged, feral) and Defense tiles: a click simply opens the Character frame. The game runs "/click CharacterMicroButton" through the secure button placed over the tile, out of combat. The search for and switching of the PvP / Skills tabs is removed (it did not work on Forever), along with its chat messages, the hooks on the sheet's tabs and the related debug lines. Tooltip: "Clic : fiche du personnage".
- Level tile: unchanged (opens or closes the Character frame).
- Gathering tiles (Skinning, Herbalism, Fishing): on Forever they have their own profession window. A click opens it (C_TradeSkillUI.OpenTradeSkill; skill line read from the game, otherwise 393 / 182 / 356) and closes it if it is already open. Fishing no longer casts. Tooltip: "Clic : ouvrir le métier". Crafting professions and Mining (Smelting) keep their secure spell button.
- "N prêts" badge: Skinning, Herbalism and Fishing are now included when their window has recipes (for example Skinning's "Chaise du camp").
- Still no taint: no ToggleCharacter, ShowUIPanel or spell cast from the addon's code; the secure button's settings are only changed out of combat.
- /drop debug: a single "Clics des cases (3.5.12)" line.

---

- Cases JcJ, armes (mêlée, distance, farouche) et Défense : un clic ouvre simplement la fiche du personnage. Le jeu exécute « /click CharacterMicroButton » par le bouton sécurisé posé sur la case, hors combat. La recherche et le changement des onglets JcJ / Compétences sont retirés (ils ne marchaient pas sur Forever), avec leurs messages dans le chat, les crochets sur les onglets de la fiche et les lignes de debug associées. Infobulle : « Clic : fiche du personnage ».
- Case Niveau : inchangée (ouvre ou ferme la fiche).
- Cases des métiers de récolte (Dépeçage, Herboristerie, Pêche) : sur Forever, elles ont leur propre fenêtre de métier. Un clic l'ouvre (C_TradeSkillUI.OpenTradeSkill ; ligne de compétence lue dans le jeu, sinon 393 / 182 / 356) et la referme si elle est déjà ouverte. La Pêche ne se lance plus. Infobulle : « Clic : ouvrir le métier ». Les métiers de fabrication et le Minage (Fondre) gardent leur bouton de sort sécurisé.
- Pastille « N prêts » : Dépeçage, Herboristerie et Pêche sont pris en compte quand leur fenêtre a des recettes (par exemple « Chaise du camp » au Dépeçage).
- Toujours aucune souillure : ni ToggleCharacter, ni ShowUIPanel, ni lancer de sort depuis le code de l'addon ; les réglages du bouton sécurisé ne changent que hors combat.
- /drop debug : une seule ligne « Clics des cases (3.5.12) ».

## 3.5.11
- Level tile: a click opens or closes the Character frame. The game itself runs "/click CharacterMicroButton" through a secure button placed over the tile on hover, out of combat.
- Fishing tile: a click casts Fishing (secure spell button; the localized spell name is read from its ID, otherwise "Pêche" / "Fishing").
- Weapon skill tiles (melee, ranged, feral) and Defense: a click opens the Character frame on its Skills tab, with the same secure macro as the PvP tab.
- PvP and Skills tabs are now recognised automatically, read-only and without running any game script: from their icon (honor icon = PvP; "jack of all trades" icon, otherwise the stats icon = Skills), their fields, the tooltip seen on hover or your own click (remembered). The macro can only click a tab that is, or contains, a named button. Otherwise the sheet opens and you click the tab yourself.
- Hint messages ("clique sur l'onglet…") are shown only once per session, no longer on every click.
- Tooltips only advertise clicks that work: "Clic : fiche du personnage", "Clic : pêcher", "Clic : onglet Compétences", and "Clic : ouvrir le métier" for professions with a window (Mining = Smelting). Skinning and Herbalism have no click action and show no click line.
- /drop debug: for each side tab, its icon, what it was recognised as and whether /click is possible, plus every named button under the Character frame.
- Still no taint: no ToggleCharacter, ShowUIPanel or spell cast from the addon's code; the secure buttons' settings are only changed out of combat.

---

- Case Niveau : un clic ouvre ou ferme la fiche du personnage. C'est le jeu qui exécute « /click CharacterMicroButton », par un bouton sécurisé posé sur la case au survol, hors combat.
- Case Pêche : un clic lance Pêche (bouton de sort sécurisé ; nom du sort lu par son identifiant, sinon « Pêche » / « Fishing »).
- Cases d'armes (mêlée, distance, farouche) et Défense : un clic ouvre la fiche sur l'onglet Compétences, avec la même macro sécurisée que l'onglet JcJ.
- Les onglets JcJ et Compétences sont maintenant reconnus automatiquement, en lecture seule et sans exécuter de script du jeu : par leur icône (icône honneur = JcJ ; icône « touche-à-tout », sinon l'icône statistiques = Compétences), leurs champs, l'infobulle vue au survol ou ton propre clic (retenu). La macro ne peut cliquer qu'un onglet qui est, ou contient, un bouton nommé. Sinon, la fiche s'ouvre et tu cliques toi-même sur l'onglet.
- Les messages d'aide (« clique sur l'onglet… ») ne s'affichent qu'une fois par session, plus à chaque clic.
- Les infobulles n'annoncent que les clics qui marchent : « Clic : fiche du personnage », « Clic : pêcher », « Clic : onglet Compétences », et « Clic : ouvrir le métier » pour les métiers qui ont une fenêtre (Minage = Fondre). Dépeçage et Herboristerie n'ont pas d'action au clic et n'affichent aucune ligne de clic.
- /drop debug : pour chaque onglet latéral, son icône, ce qu'il a été reconnu comme et si /click est possible, plus tous les boutons nommés sous la fiche.
- Toujours aucune souillure : ni ToggleCharacter, ni ShowUIPanel, ni lancer de sort depuis le code de l'addon ; les réglages des boutons sécurisés ne changent que hors combat.

## 3.5.10
- Fix (taint): the errors "attempt to compare a secret number value (execution tainted by 'Dropamine')" when pressing C or when the mouse leaves the player health bar came from 3.5.8, which opened the Character frame from the addon's own code. Fields written then (lockShow of the health bar) stayed tainted for the whole session. A /reload clears them, and since 3.5.9 the addon never opens the sheet itself.
- Audit: Dropamine no longer runs any script of the Character frame tabs. The PvP tab is no longer clicked by the addon, and its tooltip is no longer forced open. The tooltip is read passively when you hover a tab, and the tab is learned when you click it yourself; both are read-only hooks. That tab is remembered and then clicked by the secure macro when it is a named button. Otherwise the sheet opens and a short message asks you to click the PvP tab once.
- Audit result: no global or Blizzard function is replaced (only post-hooks), no SetScript on game frames, no SetCVar, no UIPanelWindows change, and the panel is never anchored to the Character frame (its position is only read).

---

- Correctif (souillure) : les erreurs « attempt to compare a secret number value (execution tainted by 'Dropamine') » en appuyant sur C ou en quittant la barre de vie du joueur venaient de la 3.5.8, qui ouvrait la fiche depuis le code de l'addon. Les champs écrits à ce moment-là (lockShow de la barre de vie) restaient souillés toute la session. Un /reload les efface, et depuis la 3.5.9 l'addon n'ouvre plus jamais la fiche lui-même.
- Audit : Dropamine n'exécute plus aucun script des onglets de la fiche. L'onglet JcJ n'est plus cliqué par l'addon et son infobulle n'est plus ouverte de force. L'infobulle est lue passivement au survol, et l'onglet est appris quand tu cliques toi-même dessus ; ce sont deux crochets en lecture seule. L'onglet est retenu, puis cliqué par la macro sécurisée s'il s'agit d'un bouton nommé. Sinon, la fiche s'ouvre et un court message te demande de cliquer une fois sur l'onglet JcJ.
- Résultat de l'audit : aucune globale ni fonction du jeu remplacée (seulement des post-crochets), aucun SetScript sur les cadres du jeu, aucun SetCVar, UIPanelWindows jamais modifié, et le panneau n'est jamais ancré à la fiche (sa position est seulement lue).

## 3.5.9
- Fix: clicking the PvP tile no longer triggers the Lua error "attempt to compare a secret number value (execution tainted by 'Dropamine')". The addon itself opened the Character frame (ToggleCharacter), which tainted the game's own opening code. The Character frame is now opened by the game: out of combat, hovering the PvP tile places a secure button over it that runs "/click CharacterMicroButton", then clicks the PvP tab when that tab is a named button. If the sheet is already open, only the tab is switched. With no secure way to open it, a short hint is shown: "ouvre la fiche (C), puis clique à nouveau sur la case JcJ".
- In combat: nothing is opened, just a short message.
- Review of every open path: no more ToggleCharacter, ShowUIPanel or spell cast from the addon's own code. Profession tiles and recipe toasts already use secure buttons, and the direct call into the Professions recipe list is removed (C_TradeSkillUI.OpenRecipe is kept).
- /drop debug: the "Onglet JcJ de la fiche" line shows the secure button, the tab used by /click and the last path taken.

---

- Correctif : un clic sur la case JcJ ne déclenche plus l'erreur Lua « attempt to compare a secret number value (execution tainted by 'Dropamine') ». L'addon ouvrait lui-même la fiche du personnage (ToggleCharacter), ce qui souillait l'ouverture du jeu. La fiche est maintenant ouverte par le jeu : hors combat, au survol de la case JcJ, un bouton sécurisé la recouvre et lance « /click CharacterMicroButton », puis clique sur l'onglet JcJ quand cet onglet est un bouton nommé. Si la fiche est déjà ouverte, seul l'onglet change. Sans moyen sécurisé de l'ouvrir, un court message s'affiche : « ouvre la fiche (C), puis clique à nouveau sur la case JcJ ».
- En combat : rien n'est ouvert, juste un court message.
- Revue de toutes les ouvertures : plus aucun ToggleCharacter, ShowUIPanel ni lancer de sort depuis le code de l'addon. Les cases de métier et les toasts de recette passent déjà par des boutons sécurisés, et l'appel direct à la liste des recettes de la fenêtre Métiers est retiré (C_TradeSkillUI.OpenRecipe est conservé).
- /drop debug : la ligne « Onglet JcJ de la fiche » indique le bouton sécurisé, l'onglet utilisé par /click et le dernier chemin suivi.

## 3.5.8
- Fix: the "N prêts" badge and the craftable recipes in profession tooltips are back on WoW Forever. Since 3.5.0 the profession window was only read through the old API (GetTradeSkillInfo), which this client does not have: nothing was read, so no badge, and the tooltip kept asking to open the profession window. Recipes are now read from the modern Professions window (C_TradeSkillUI): learned recipes, skill-up colour (grey when the game says it no longer gives points), required reagents and the craftable count. Windows of other players, guild or NPC crafting are ignored.
- Profession tiles ("Clic : ouvrir le métier") and recipe toasts: the modern Professions window is now recognised (no second cast that would close it), and the recipe is selected with the game's own C_TradeSkillUI.OpenRecipe.
- /drop debug: new "Lecture des métiers (3.5.8)" line (API used, last window read, result).

---

- Correctif : la pastille « N prêts » et les recettes réalisables dans les infobulles des métiers reviennent sur WoW Forever. Depuis la 3.5.0, la fenêtre du métier n'était lue que par l'ancienne API (GetTradeSkillInfo), absente de ce client : rien n'était lu, donc pas de pastille, et l'infobulle demandait sans fin d'ouvrir la fenêtre du métier. Les recettes sont maintenant lues dans la fenêtre Métiers moderne (C_TradeSkillUI) : recettes apprises, couleur de progression (gris quand le jeu dit qu'elle ne donne plus de points), composants obligatoires et nombre réalisable. Les fenêtres d'un autre joueur, de guilde ou d'un PNJ sont ignorées.
- Cases de métier (« Clic : ouvrir le métier ») et toasts de recette : la fenêtre Métiers moderne est reconnue (pas de second lancer qui la refermerait), et la recette est sélectionnée par la fonction du jeu C_TradeSkillUI.OpenRecipe.
- /drop debug : nouvelle ligne « Lecture des métiers (3.5.8) » (API utilisée, dernière fenêtre lue, résultat).

## 3.5.7
- Fix: clicking the PvP tile no longer says "fenêtre JcJ introuvable". On WoW Forever the PvP window (season, rank, rank points, rewards) is a tab of the Character frame. The click now opens the Character frame (it never closes it if it is already open) and selects its PvP tab. The tab is recognised by its text, its tooltip or, as a last resort, by trying each tab until the sheet's title shows "JcJ" or "points de rang" appears. The tab it finds is remembered for the session.
- In combat nothing is touched: a short message, and the tab opens when combat ends.
- /drop debug: new "Onglet JcJ de la fiche" section (tabs found, the tab chosen and how it was checked).

---

- Correctif : un clic sur la case JcJ ne répond plus « fenêtre JcJ introuvable ». Sur WoW Forever, la fenêtre JcJ (saison, rang, points de rang, récompenses) est un onglet de la fiche du personnage. Le clic ouvre maintenant la fiche (sans la refermer si elle est déjà ouverte) et choisit son onglet JcJ. L'onglet est reconnu par son texte, son infobulle ou, en dernier recours, en essayant chaque onglet jusqu'à ce que le titre de la fiche affiche « JcJ » ou que « points de rang » apparaisse. L'onglet trouvé est retenu pour la session.
- En combat, rien n'est touché : message court, l'onglet s'ouvre à la fin du combat.
- /drop debug : nouvelle section « Onglet JcJ de la fiche » (onglets trouvés, onglet retenu et comment il a été vérifié).

## 3.5.6
- Fix: the panel could stay invisible with /drop and the minimap button (no Lua error). Its default position was anchored to the Character frame, which has no position on screen until it has been opened once (or when another addon such as FlareUI or AtlasLoot moves or hides it). The panel is now always placed on the screen itself: next to the Character frame only when that frame is open, otherwise centred, and always kept on screen.
- Fix: a panel that was "open" but not actually visible is now opened again (and brought back into view) by the next click, instead of being closed.
- /drop debug: the "Ouverture protégée" line now shows whether the panel is on screen and what it is anchored to.

---

- Correctif : le panneau pouvait rester invisible avec /drop et le bouton de minicarte (sans erreur Lua). Sa place par défaut était ancrée sur la fiche du personnage, qui n'a aucune position à l'écran tant qu'elle n'a pas été ouverte une fois (ou quand un autre addon, FlareUI ou AtlasLoot, la déplace ou la cache). Le panneau est désormais toujours placé sur l'écran lui-même : à côté de la fiche seulement si elle est ouverte, sinon au centre, et toujours retenu à l'écran.
- Correctif : un panneau « ouvert » mais pas réellement visible est rouvert (et remis en vue) au clic suivant, au lieu d'être fermé.
- /drop debug : la ligne « Ouverture protégée » indique si le panneau est à l'écran et sur quoi il est ancré.

## 3.5.5
- Toasts de recette : « Clic : ouvrir la recette » fonctionne. Le clic ouvre la fenêtre du métier et sélectionne la recette (catégories repliées dépliées, filtres remis à « Tout » seulement si la recette restait cachée). Sélection en un seul passage borné : aucune boucle ouvre / ferme, jamais deux lancers du sort, rien sur une fenêtre déjà ouverte.
- Cases de métier : « Clic : ouvrir le métier » réactivé (désactivé en 3.5.0), mêmes garde-fous ; option /drop ouvrir on|off.
- Clics sécurisés compatibles avec le réglage « Action à l'appui de la touche » (ActionButtonUseKeyDown) des clients récents : c'est probablement ce qui rendait ces clics muets.
- Case JcJ : « Clic : fenêtre JcJ » essaie l'onglet Honneur puis les autres fenêtres JcJ, vérifie que l'une s'est ouverte, sinon le dit dans le chat ; en combat, ouverture à la fin du combat.
- Infobulles : retrait de « Clic : détail à droite » (plus de volet de détail) ; « Maj + clic : partager » n'apparaît que si l'option est active.
- Ouverture du panneau protégée (bouton de minicarte, /drop) : une erreur n'est plus muette (message dans le chat, détail dans /drop debug) et le panneau s'affiche quand même, remis en vue s'il était invisible ou hors écran. Vise le cas « le panneau ne s'ouvre pas avec AtlasLoot ».
- Bouton de minicarte : un glisser relâché hors du bouton n'avale plus le clic suivant.
- Correctif : /drop hit lisait une variable globale indéfinie.

## 3.5.4
- Records : plus d'enchaînement de « Nouveau record ! » à chaque point. Le record de session ne s'annonce qu'à des paliers croissants (25, 50, 100, 200…) et jamais sous 25 points ; le record horaire une seule fois par heure.
- Niveaux pairs : notif « Nouveaux sorts à apprendre » sous celle du level-up, avec un son.

## 3.5.3
- Performance : plus de micro-gels au survol (cases, barre, infobulles d'unité et d'objet).
- Rangs de compétence lus au plus une fois par seconde pour les infobulles (relus aussitôt après un gain, un niveau ou un changement d'équipement), au lieu d'une relecture complète à chaque ligne.
- Infobulle de case mémorisée (au plus un calcul par seconde, recalculée dès que la grille change).
- Infobulle de créature : mêmes lignes réutilisées pendant 1 s quand le jeu la rafraîchit.
- « À apprendre bientôt » et recettes apprises : résultats mémorisés au lieu d'être recalculés à chaque survol.
- Normalisation des noms mémorisée (des milliers de remplacements de texte en moins par infobulle).
- Passer d'une case à l'autre ne relance plus le repeint du panneau.
- Correctif : la lueur dorée du passage de niveau (toast et case Niveau) fait maintenant tout le tour, sur les 4 côtés, dans les 3 thèmes.

## 3.5.2
- Correctif : la barre Niveau total disparaissait au login alors que l'option était cochée.
- Correctif : erreur Lua « secret string » à l'ouverture de la fenêtre JcJ (textes protégés ignorés).


All notable changes to Dropamine (formerly OSRS Total Level) are documented here. The 3.3.x notes are taken from the addon's in-tree README and test headers. Command names below use `/drop` (also `/dropamine`).

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [3.5.1] — 2026-11-17

### Added
- **Segmented total-level bar.** The thin “Niveau total” gauge (all themes and layouts) is split into three sources, in native order: character level (muted red `#9D473A`), weapon skills + Defence including Feral Combat (muted blue `#54689A`), and professions, primary and secondary (muted green `#4F7F3E`). Colors are sampled from the three pillars of the total-level icon (`Media/SkillsTab`), desaturated ~40 %, slightly darkened, and warmed with a parchment-gold tint. Hovering the bar shows each source as points / max. No click action.
- **Toast direction in free position.** Edit mode → Notifications now adds “Sens des notifs”: Vers le haut (default when the toasts are freely placed — the newest stays at the anchor, older ones move up), Vers le bas (previous downward stack), and Sur place (a card pile at the anchor, 4 px up and right, at most 3 visible, slightly faded and darkened by depth). Saved in the profile (`dropDir`). Anchored above or below the panel is unchanged. `/drop drops sens haut|bas|place`.

## [3.5.0] — 2026-11-17

### Fixed
- **Profession windows no longer hitch when switching tabs.** `TRADE_SKILL_*`, `CRAFT_*` and frame `OnShow` hooks share one deferred job (`C_Timer.After` ~0.25 s, a single pending flag). Recipes are scanned only when the key (profession, recipe count, skill rank) changes, in batches of about 25 per frame. Tiles are repainted only when their highlight level actually changes. Nothing is scanned in combat, and the batch `OnUpdate` is cleared when the job ends. `/drop perf` reports scan count and milliseconds per scan.
- **Enemy players light up.** An honorable target (`UnitIsPlayer` or a `Player` GUID, `UnitIsEnemy` / `UnitCanAttack`, `UnitIsPVP` when that function exists, not a trivial level) turns the PvP tile green — subtle on target, strong while you are in combat with them. Equipped weapons and Defence follow the same rules as for creatures. Players are not treated as creatures (no skinning, loot or XP highlight; `UnitCreatureType` is nil). The nameplate marker is green when the player is worth honor, grey when the level is trivial.
- **Toast progress bar no longer runs under the round icon.** On every toast and in all three themes, the thin bar starts at the title’s left edge and ends at the same right inset as the text.
- **An open profession window highlights its tile only when a recipe can still gain a point.** If every visible recipe is grey, the green “window open” highlight stays off. Linked professions are unchanged. If the recipe list cannot be read, the previous behaviour is kept. The result is cached for one second.
- **The profession-tile spell button no longer flickers the tooltip.** Moving onto the secure button does not re-fire the tile’s `OnEnter`, and the tile’s `OnLeave` runs only when the pointer actually leaves the button.

### Added
- **Session combo.** Each skill point within 60 s of the previous raises a shown multiplier (x2, x3…). It steps down after you stop. The best combo is saved. `/drop combo`.
- **OSRS-style dings.** A short built-in sound on a skill point, another on a profession tier (75 / 150 / 225 / 300). No audio files are shipped. `/drop son point`, `/drop son palier`.
- **Max celebration.** A large golden animation when a profession or weapon skill reaches its maximum. `/drop max`, `/drop son max`.
- **Daily challenge.** One stable goal per day among the character’s skills (for example “+5 en Dépeçage”), progress in the tooltip, a visual reward once on completion. `/drop defi`.
- **Personal records.** Most points in a session and best hour, with a “Nouveau record !” toast. `/drop records`.
- **Next-point bar.** A thin bar under the active tile when a measured estimate exists. The `OnUpdate` runs only while that bar is showing, and not in combat. `/drop barre`.
- **Collection.** First-time skinned creature types and fished items, per character, with an “N découverts” line in the tooltip. `/drop collection`.
- **Master sound switch.** `/drop sons` gates every sound. Each sound has its own toggle, default off. Existing sound defaults (level-up, scanner) are unchanged.
- **Click a profession tile to open it** (out of combat). A secure spell button (`SecureActionButtonTemplate`, `type1` only) is placed at absolute coordinates over the hovered tile — First Aid, Cooking, Tailoring, Leatherworking, Blacksmithing, Engineering, Alchemy, Enchanting, and Mining (Smelting). The same click still selects the tile. Right-click and Shift-click are unchanged. In combat the click only selects. Tooltip: « Clic : ouvrir le métier ». Setting « Clic : ouvrir le métier » in Métiers (default on), `/drop ouvrir`.

## [3.4.3] — 2026-11-17

### Fixed
- **No profession highlight while crafting (First Aid window open, bandage being cast).** Most likely cause: on `TRADE_SKILL_SHOW` our handler ran before the game showed the window, and detection required `TradeSkillFrame:IsShown()`. Forever's profession UI may also be a different frame, and the recipe being cast was not in the recipe cache, so neither the window nor the cast was ever mapped. Detection now uses several independent sources. **Window:** `TRADE_SKILL_*` / `CRAFT_*` events (the open state is trusted from the event), `OnShow` / `OnHide` hooks on `TradeSkillFrame`, `CraftFrame` and `ProfessionsFrame` (also when loaded on demand), and a re-read one frame later. **Name:** `GetTradeSkillLine` / `C_TradeSkillUI`, then the window title, then the skill bar ("Secourisme 139/150"), matched to tile names. **Cast:** event args plus `UnitCastingInfo` / `UnitChannelInfo` (position-agnostic), recipe cache, `C_TradeSkillUI.GetTradeSkillLineForRecipe`, a trade-skill cast while the window is open, and finally the "Votre compétence en …" chat message (remembered for the session). Rendering goes through the same highlight path as combat. No text lookups in combat.

### Added
- `/drop debug` opens a copyable window (themed, scrollable, text pre-selected, Ctrl+C, Esc / ✕). Profession diagnostics come first (frames found / hooked, detected window, name source, last cast name + spellID, mapping source, tile and highlight state). `/drop debug metier` shows only that part. The chat now just says "Debug copié dans la fenêtre".

## [3.4.2] — 2026-11-17

### Removed
- **Micro-menu / floating launcher button** (`DropamineMicroButton`), by request: the minimap button is now the only button (it also works docked in a minimap button tray). Removed with it: its drag / snap code, the background segment drawn under it, the `/drop lanceur reset` command and help entries, and the 0.5 s micro-menu visibility check (no OnUpdate left while idle). The old saved `launcherPos` key is ignored and cleared on load; no other setting is touched. There were no launcher entries in the settings panel or Edit Mode.

### Changed
- Minimap button tooltip: “Niveau total : X / 2460”, then “Clic : ouvrir / fermer”. Look unchanged from 3.4.1.
- `/drop help` mentions the minimap button and `/drop minimap`; the panel lock message only mentions the panel.

## [3.4.1] — 2026-11-17

### Fixed
- **Launcher hover glow was offset upward.** Cause: the button still used the native micro-button highlight texture (`UI-MicroButton-Hilight`), whose glow is drawn for the tall native art, and the hit rect still covered the whole 28 × 58 button. The native highlight is now hidden (alpha 0, re-applied on every re-skin) and Dropamine draws its own hover/pressed states exactly on the square plate: Flare / Léger get a 1 px light edge + a faint additive veil; Classic uses the action-button hover (`ButtonHilight-Square`) on the icon and `UI-Quickslot-Depress` when pressed. Pressed darkens the icon in every theme. Same for the minimap button. `SetHitRectInsets` now limits hover/click to the plate.

## [3.4.0] — 2026-11-17 (pre-release)

### Fixed
- **Launcher icon poked out above its frame.** Cause: the icon was placed in the native Character micro-button *portrait* area (tall, high up) while the dark frame you see is the plate at the bottom of the native art. The launcher (and minimap button) now draws its own square plate (bottom-aligned, side = button width) and centres the icon in it with the same inset as the total-bar icon (3 px + 3 px bevel), in all three themes (Classic uses the action-button frame).
- **Fishing / Cooking tiles never turned green while fishing or cooking.** Cause: highlights only reacted to the target (`PLAYER_TARGET_CHANGED`); nothing listened to the player's own casts or to open profession windows.

### Added
- **Profession in progress** (`Activity.lua`): strong green on the profession tile while you cast or channel a profession action (`UNIT_SPELLCAST_START` / `CHANNEL_START`, player only) — fishing, any recipe (Cooking, First Aid, Tailoring…), herbing, mining, skinning. Mapping is locale-independent (spell IDs, then names read from the client via `GetSpellInfo` / `GetTradeSkillLine` / recipes read in game). Soft green when a fishing pole is equipped (`GetItemInfoInstant` class 2 / subclass 20) or the profession window is open. Option “Surligner le métier en cours”, `/drop activite on|off`.
- **Profession links**: while a profession window is open, supplier professions get a very light link highlight (First Aid ← Tailoring, Cooking ← Fishing, Leatherworking ← Skinning, Blacksmithing / Engineering ← Mining, Alchemy ← Herbalism, …) plus professions whose recipes read in game share a reagent (existing Links data). Details on tile hover only. Computed once per window, cached; no OnUpdate.

### Changed
- **Léger theme**: no outer frame or background at all (also re-hidden on fade, hover, reopen and re-skin). Flare and Classic unchanged.
- **Settings overhaul**: five groups — *Affichage & thème*, *Métiers & surlignage*, *JcJ*, *Notifications*, *Avancé* — with short labels and one help line per setting; rarely used options moved to *Avancé*; Edit Mode quick settings use the same groups. Saved-variable keys and slash commands are unchanged, so no setting is lost.
- **`/drop help`** is now short and grouped; `/drop help tout` prints every command. The dead `/drop drops sens|chat` entries are no longer advertised (the commands are still accepted).
- **Performance**: the launcher's 0.5 s visibility check is removed entirely when the launcher is free-floating.
- Edit Mode overlay / dialog title: “Dropamine”.

## [3.3.18] — 2026-11-17

### Changed
- Commands are now only `/drop` and `/dropamine`; the legacy aliases were removed.
- `Media/Flare/` renamed to `Media/Skin/` (the addon's own settings-window textures); paths updated.
- `.toc`: `## X-License: MIT`, `## IconTexture` pointing at `Media/Dropamine-Icon`, and a commented placeholder for `## X-Curse-Project-ID` (fill in once the CurseForge project exists).

## [3.3.17] — 2026-11-17

### Added
- Renamed the addon to **Dropamine**: folder `Dropamine/`, `Dropamine.toc`, saved variables `DropamineDB`. Settings are copied **once** from `OSRS_TotalLevelDB`; the old table is never modified. Chat prefix is now “Dropamine”. Commands: `/drop` and `/dropamine`.
- Third theme, **Classic** (`/drop theme classic`, also in options and Edit Mode): in-game Blizzard textures only, referenced by path — tooltip border, action-button frames (`UI-Quickslot2` / `UI-Quickslot-Depress`), outlined numbers, and a `UI-StatusBar` total. Default theme remains Flare.
- Original border art: `Media/Dropamine-Frame.tga` (and `Dropamine-Thin`, `Dropamine-Bar`) generated by `tools/make_frame_border.py`, matching the previous FlareUI-style edge (measured mean difference 0.04/255 on the rendered panel). No FlareUI image file remains in `Media/`.

### Changed
- “N ready” badge: small Flare-style plate (dark fill, 1 px bronze rule, 1 px shadow) placed fully in the 12 px gap above the tile — it no longer overlaps the tile, the tile above, or the panel edge. Panel margins 12 px.
- Tile numbers: large white rank, smaller dimmed “/max” (~78 %), shared crisp shadow, 4 px inset into the bevel; maxima ≥ 10 000 are abbreviated (`/25k`). A light dark gradient sits under the digits.
- Total-level bar: 8 px gauge (was 3 px) with a dark track, bronze fill, 1 px highlight and a thin bronze rule; icon and text vertically centred.

## [3.3.16] — 2026-11-17

### Changed
- Session recap now appears at the **start** of the logout / quit countdown (`PLAYER_CAMPING` / `PLAYER_QUITING`, plus safe hooks on Logout / Quit for an instant disconnect): a 20-second toast and a chat line. It is cleared on `LOGOUT_CANCEL`. Nothing is printed on `PLAYER_LOGOUT` (hidden by the loading screen). `/drop recap` and `/drop recap on|off` remain.
- Launcher and minimap button use the same cropped, masked SkillsTab art as the total bar, with a bevelled bronze edge that stays inside the button frame.
- The launcher is draggable again (the panel lock no longer freezes it). A click still toggles; the click at the end of a drag is ignored. Position is saved per account.
- Edit Mode no longer resets the panel to the default position. The saved position is reapplied on enter / leave and after each layout pass. Only “Reset to default position” moves it back.

## [3.3.15] — 2026-11-17

### Fixed
- Panel (and toast) borders no longer flash white: the bronze tint is reapplied after every `SetBackdrop` (including the 8-texture fallback), fade, theme change and resize. Default tooltip colours no longer touch the skin.
- On a new character, the first open no longer shows a scrollbar. Layout is rebuilt on login, entering the world, skill load, and the next frame.

### Changed
- Icon edge: 1 px bronze hairline, bevelled corners, outer black shadow, inner dark line, cropped icon. Target highlight (green) and selection (gold) recolour that same edge — no separate square stroke.
- Only skills of **equipped** weapons (main hand, off hand, ranged) light up, from the item subclass. Strong green while you are actually swinging / shooting; a quieter green when the target only qualifies. Same rules for Feral Combat (in form) and Defence (strong when the target hits you).
- Cat / bear form is detected from every available probe (shapeshift id, shapeshift bar, auras, resource type). In form, only Feral Combat and Defence light up.
- The “+1” sits in the top-left of the tile; the “N ready” badge sits above it — they no longer cover each other.

## [3.3.14] — 2026-11-16

### Changed
- One bronze token `#A67D45` for the panel, toasts, every tile (skills, total, PvP), badges and the total bar, in both themes of the time. Older 115/91/56 edges had looked grey.
- Target highlight: a 2 px green edge on top of the veil (visible on dark icons such as Cat Form). A selected tile gets a gold halo instead of blue.
- Defence lights up on any non-grey target, up to the character cap. The estimated 5 × target-level cap applies only to weapons and Feral Combat.
- The “/2460” label is no longer drawn on the total tile in bar mode.
- Nameplates: one icon per profession, including those linked by a recipe (e.g. Leatherworking on a skinnable beast). Green if a recipe would give a point, grey otherwise.
- Creature tooltip: one line per profession; a grey “grey recipes” line is omitted when a gain line already exists for that profession.

## [3.3.13] — 2026-11-16

### Added
- Two panel themes: **Flare** (default, Blizzard dark dialog fill + rounded `#A67D45` border, same opacity for panel and toasts) and **Léger** (no frame, floating tiles). `/drop theme flare|leger` (aliases `cadre` / `sans` still work). Classic arrives in 3.3.17.
- 3-column layout (`/drop colonnes 3`, also in the menu and with Alt-drag).
- Total-level tile hidden by default (`/drop total on` to show it). Alone on the last row, it becomes a full-width thin bar.
- Edit Mode: clicking the panel (or `/drop edit`) opens a quick-settings window (layout, size, look, notifications, fade, targets & gathering, PvP).
- Clickable recipe toasts: a click opens the profession and selects the recipe (queued if you are in combat).
- PvP module (`/drop pvp on|off`): a rank tile with the rank-point gauge, tooltip (honour, honourable kills today and this week, K/D, streak), a “+1 honourable victory” toast, green/grey markers on enemy player nameplates, and a daily-kills goal (right-click the tile).

### Changed
- Dynamic size: the handle, `/drop taille 50-200` and the slider resize tiles, gaps and text. The border keeps its native thickness (no `SetScale`).

### Fixed
- Feral Combat correctly turns green in cat or bear form (lookup key mismatch).
- `/drop alertes` with no argument, and the “Target alerts” checkbox, actually turn alerts off.

## [3.3.12] — 2026-11-16

### Changed
- The bottom-right handle now changes size only, continuously (1 % steps, 50–200 %), top-left corner fixed. It no longer changes the column count.
- Columns are set with `/drop colonnes 1|2|5|10`, the options list, or **Alt-drag** on the handle. `/drop taille` accepts any integer 50–200.

## [3.3.11] — 2026-11-16

### Changed
- Panel and toasts used the default game tooltip border (later replaced by the Flare / Dropamine border). At rest, only the fill and whole-panel opacity dim; the edge is no longer faded on its own.
- Top margin grows when a “N ready” badge sits on the first row, so the badge no longer covers the frame.

## [3.3.10] — 2026-11-16

### Added
- `/drop theme cadre|sans` (later renamed flare / leger): frameless mode with floating tiles and handles only on hover.

### Changed
- Unified tiles in both themes: 1 px bronze edge, rounded icon, light shadow. “N ready” badge sits above the top edge (8 px row gap) so it no longer covers the numbers.
- The handle resized and changed columns; the panel can be dragged from anywhere, including tiles, without eating a click.
- Toasts share the panel fill, border and fade. Border tint is no longer read back from the game tooltip (which turned red after hovering an enemy).
- Grey targets (observed on Forever): weapons and Feral Combat still go up (only the 5 × level cap remains); Defence and character XP do not.

### Fixed
- Confirming an objective (right-click) no longer errors `View.lua:467 … field 'h'`.

## [3.3.9] — 2026-11-16

### Changed
- Panel and toast borders used the game tooltip NineSlice (later replaced). Cleaner digits and badges (thin 1 px shadow, bronze hairline, no heavy outline).
- Stronger druid-form detection; a combat tile that stays dark explains why on hover.

## [3.3.8] — 2026-11-16

### Added
- Profession links (`/drop liens`), unlearned-recipe display (`/drop nonapprises`), and `/drop animation`.
- Creature tooltip: up to three profession lines; hold Shift for detail (`/drop infobulle compacte|detail`).
- A single nameplate marker, centred above the name: one icon per profession, green if a +1 is possible, grey otherwise.
- `/drop fond <0-100>` (default 45 %) and `/drop options defaut`.

### Changed
- Equal margins on all four sides; ranks drawn inside the tiles; “N ready” badge centred.
- In cat / bear form only Feral Combat and Defence light up, never the weapon skill; in caster form, the weapon does.
- Options reordered: Display, Notifications, Targets & gathering, Professions, Tile tooltip & reminders.

## [3.3.4] — 2026-11-16

### Changed
- Mid-3.3.x compact-panel iteration (3.3.5–3.3.7 test headers cover GUID matching, tooltip frame, 1/2/5/10-column layouts, toasts anchored to the panel, target highlight, damage-meter-style fade, split rank font strings, and gather alerts).

## [3.3.3] — 2026-11-16

### Added
- Escape collapses the detail view.
- Opacity of the background and frame (`/drop opacite 0-100`); optional icon opacity.
- Panel lock (`/drop verrou`).
- Launcher docks in Forever’s vertical micro-menu column (under “?”); drag to move, `/drop lanceur reset` to snap back.
- Rank on two lines inside the tile; character portrait on the Level tile.

## [3.3.2] — 2026-11-16

### Added
- Micro-menu button (three RGB pillars) and a matching minimap button. No native button is moved.
- Single compact OSRS-style grid (Level, melee, class combat, Defence, professions, Cooking, Fishing, First Aid) with Total Level at the bottom. Hidden `/drop categories on` restores section headers.
- Rank shown as current/max on each tile.

## [3.3.1] — 2026-11-16

### Changed
- Three-pillar icon drawn by the addon itself (no third-party art).

## [3.3.0] — 2026-11-16

### Added
- Icon-only skill grid in a window drawn entirely by the addon. Hover for the tooltip; click a tile for the full detail. The native Skills tab is left untouched.

### Notes
Versions 3.2.0 and earlier shipped under the name OSRS Total Level (standalone window, then an earlier attempt to restyle the native Skills tab). See older zips and the historical in-tree README if you need that era.
