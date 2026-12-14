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

## 3.22.2

> Elves on the website

### New
- **Your number of Christmas gifts can appear on dropamine.app.** If you tick “Show myself to other Dropamine users”, your name and number of gifts are added to the website export line, with a text that says so. If you had already ticked it with the old text, the box goes back to “no” once: tick it again to give your agreement anew. Never to whom, from whom, or what.
- **The Christmas tab tells you who you already gave to today.** A small “Already given today” line reminds you they are not lost: they will be back tomorrow.

## 3.22.1

> A little festive cheer

### New
- **Secret Stranger: a Christmas event, from December 15 to January 2.** Give a useful resource to a player of your faction: Dropamine suggests someone and an idea based on their professions, you put the item in the mail yourself and click Send. A new Christmas tab keeps your notebook, and showing yourself to other Dropamine players is a choice, never ticked by default.

### Fixed
- **Clicking a recipe alert no longer shows the game’s “custom script” warning.** The click went through a “/run” command, which the game can flag. That macro is now off by default; type /drop toast on to turn it back on.
- **The arrow choice in the tour no longer overflows.** With EZpex and Polestar loaded, five previews sat on one line and stuck out of the window. They now sit three to a row, the Polestar 3D preview is drawn, and EZpex or Polestar only appear when the addon is really loaded.

### Changed
- **The drop stays on screen, and clickable, even when the Total level bar is hidden.** Hiding the bar used to remove the drop too. Now only the number and the bar go away: the drop (or the arrow) stays alone in its place, with no grey background or frame, with its tooltip, its click and its states. If you had the bar unticked (the default), you will see the drop appear.

## 3.21.0

> The first raids

### New
- **Onyxia’s Lair, Barrow Deeps and Hyjal Summit are known to the addon.** Their bosses are listed in the order of the encounter and each kill is recognised by the game itself, whatever language your client uses. Before, a raid boss kill was never counted by its own number.
- **Raid kills count in your hunt.** Every boss kill is counted for its raid and a first kill is celebrated, even for a boss the addon does not describe yet (it is counted under its number until it is).
- **A 3D arrow, like Polestar’s.** Options > Display > Guidance arrow offers a new look, “Polestar 3D”, when Polestar is installed. It is Polestar’s own pre-rendered arrow, read from its folder: nothing is copied.

### Changed
- Raid loot lists for Barrow Deeps and Hyjal Summit are still empty: they will be filled as the drops are confirmed. Onyxia’s list is still the Classic one and may be corrected

## 3.20.0

> Share your hunt

### New
- **Shift-click a hunted item to look for a group.** The Hunt tab prepares “LFG dungeon, need item” (dungeon names always in English) in your chat box, with the items you hunt there. You pick the channel and press Enter: the addon never sends anything by itself.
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

---

Older versions: [changelog archive](https://github.com/Raykuilu/Dropamine/blob/main/docs/CHANGELOG-archive.md)
