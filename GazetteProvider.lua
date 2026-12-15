-- Dropamine : notes de version pour Addon Gazette (https://github.com/simonjacknine/addongazette, API 1.1).
-- Fichier GÉNÉRÉ depuis CHANGELOG.md par tests/gazette_provider_gen.js : ne pas l'éditer à la main.
-- Des données seulement : aucun appel réseau, aucune globale écrasée. Dropamine marche pareil sans Gazette.
local profile = nil
local releases = {
    {
        id = 3014000, version = "3.14.0",
        headline = "The sleeping bag",
        changes = {
            { type = "added", text = "Sleeping bag (\"Cozy sleeping bag\", XP bonus shared with the group): `/drop bag`, or the \"Bag\" button in the Progression window (shown only if you own the bag), creates a macro to drag onto your bar, with the bag's icon and cooldown. One click puts the bag down at your feet and announces it in /say, in English for everyone: \"Sleeping bag down, group XP bonus! /w First Last inv to join · auto-invite by Dropamine\"." },
            { type = "added", text = "For 5 minutes, whoever whispers you \"inv\" (or \"invite\", \"123\"), Battle.net messages included, is invited automatically: only if you are alone or the leader, the group is not full, never in a raid, once per player. If the game required a click to invite, the addon notices and one click on the macro invites everyone waiting." },
            { type = "added", text = "If the placement circle opens anyway, put the bag down then click the macro again during the unroll: the announcement goes out. A reminder shows when the unroll ends with nothing announced. `/drop bag open` opens invites without announcing." },
            { type = "added", text = "One-time hint the first time the bag is in your bags. Messages in all 7 languages." },
        },
    },
    {
        id = 3014001, version = "3.14.1",
        headline = "Sleeping bag: invites while you rest",
        changes = {
            { type = "changed", text = "Sleeping bag: auto-invites now stay open as long as you are resting in the bag (the bag's rest aura, up to 2 hours) instead of 5 minutes. When you get up: \"Invites closed.\" Lie down in the bag again and invites reopen by themselves (\"Invites reopened.\"), with no new /say announcement and without inviting anyone twice, even after a /reload." },
            { type = "changed", text = "`/drop bag test`: try the auto-invite without putting the bag down (for example while it is on cooldown): 2 minutes as if you were resting, nothing is said in /say. `/drop bag test stop` ends it." },
            { type = "changed", text = "`/drop bag aura`: tells you whether the addon sees the bag's rest aura on you (green: seen, yellow: not on you, red: unreadable on this client)." },
            { type = "fixed", text = "Sleeping bag: a player who was already invited is no longer invited again on your next click on the macro." },
        },
    },
    {
        id = 3015000, version = "3.15.0",
        headline = "Sync with dropamine.app, no more copy and paste",
        changes = {
            { type = "fixed", text = "A tile in the compact grid no longer stays stuck on an old value. With \"Animation to the tile\" on, several gains in a row in the same notification could leave a skill and the total frozen until you closed the panel. They now always catch up." },
            { type = "fixed", text = "Two wrong Expert trainers are gone for the Alliance. Sylvanna Forestmoon was listed for alchemy and Lawrence Schneider for tailoring, but neither teaches the Expert rank. Only the other trainers are shown now." },
            { type = "added", text = "Send your character to dropamine.app without copy and paste. The addon now saves your export line each time you log out or type `/reload`. On dropamine.app, click \"Choose Dropamine.lua\" and pick that file in `World of Warcraft/_forever_/WTF/Account/<your account>/SavedVariables`. It holds what `/drop hiscores` shows, with the boxes you ticked. Pasting the line still works." },
        },
    },
    {
        id = 3016000, version = "3.16.0",
        headline = "Ready for raids",
        changes = {
            { type = "fixed", text = "Boss names in the Collection log now sit with their own items. A boss name touched the items of the boss above it. It now stands right above its own." },
            { type = "added", text = "Onyxia's Lair is in your Collection log, as a provisional list. Raids were missing from the log. Onyxia now shows her loot, with or without Dungeon Journal. The list comes from Classic Era and may differ in Forever: tier 2 helms are left out, and it will be corrected after the raid opens. Barrow Deeps and Hyjal Summit will follow once their loot is known." },
            { type = "added", text = "Raid boss kills are counted and celebrated. A notification marks your first kill of each raid boss, then the 10th, 25th, 50th, 100th and every 50th after that, also in quiet mode (reduced notifications). Kills are counted per character, starting with this version." },
            { type = "added", text = "Your hunt shows how long you have been waiting. For a raid item you are hunting and have not seen yet, the list shows the boss kills since you added it, for example \"Onyxia: 14 kills, still not found\". Items you were already hunting start counting with this version." },
            { type = "added", text = "Boss kills are counted more reliably. The addon used to guess a kill from the loot shown in chat. It now uses the end of the fight announced by the game, and keeps the loot only as a backup. `/drop boss` lists the last fights it received." },
        },
    },
    {
        id = 3016001, version = "3.16.1",
        headline = "Your raid kills and loot on dropamine.app",
        changes = {
            { type = "added", text = "Your raid kills and loot can now be sent to dropamine.app. Each raid boss kill is saved with its date and time, the number of players and your guild, and so is the rare or better loot you receive in a raid. They go into your export line with the rest, so the site can show your guild's first kills. A new \"Raids (kills and loot)\" box in `/drop hiscores` lets you leave them out. Only kills from this version on are saved." },
        },
    },
    {
        id = 3016002, version = "3.16.2",
        headline = "Every rare raid drop in your collection log",
        changes = {
            { type = "fixed", text = "The raid name now follows your game language, and raid item icons fill in on their own. Onyxia's Lair showed in English on a French client, and some items showed a question mark until you had seen them in the game. The name is now translated, and the missing icons are asked for and appear a moment later." },
            { type = "added", text = "Rare or better loot received in a raid now goes into your collection log by itself, even when it is not in our lists yet. It appears under \"Other\" in that raid, and counts in the totals sent to dropamine.app. Useful from day one of the new raids, before their loot tables are filled in." },
        },
    },
    {
        id = 3016003, version = "3.16.3",
        headline = "Raid names follow your addon language",
        changes = {
            { type = "fixed", text = "The raid name now follows the language you chose with `/drop lang`. On a French game client with Dropamine set to English, Onyxia's Lair still showed in French in the kill notification and in the collection log. It now uses the addon language everywhere." },
        },
    },
    {
        id = 3016004, version = "3.16.4",
        headline = "No more \"z\" over the hourglass",
        changes = {
            { type = "fixed", text = "The hourglass no longer shows a \"z\" on top when you take off from an inn or a capital. The rest icon stayed visible over the flight hourglass. It is now hidden as soon as the flight pause starts." },
        },
    },
    {
        id = 3016005, version = "3.16.5",
        headline = "Fishing pole: the last melee weapon still counts",
        changes = {
            { type = "fixed", text = "Fishing with a pole no longer swaps your melee tile for your best weapon. With a fishing pole in hand, the Melee tile and your total now count the last melee weapon you wore before the pole, kept for each character even after you log out. Before, the best melee skill was counted, so the total jumped around when you took out the pole. With no weapon remembered yet, nothing changes. Your export line carries the same weapon, so dropamine.app shows the same value." },
        },
    },
    {
        id = 3017000, version = "3.17.0",
        headline = "The drop becomes a guidance arrow",
        changes = {
            { type = "added", text = "The drop now points the way. With EZpex, Zygor, Polestar, RestedXP or Lodestar loaded, it follows their guidance (next quest step, or the point you set on the map); without them, it points at the waypoint set from SkillUp (Alt+click). The arrow is as big as a tile, with the distance written on it, and turns green ahead, yellow beside and red behind. It follows your turns smoothly." },
            { type = "added", text = "Three looks to choose from. Chevrons (the default), gold tile or bevelled arrow, in Options > Display > Guidance arrow." },
            { type = "added", text = "The setup tour now covers the arrow. New players get a \"Guidance arrow\" step with the three looks; players who already finished the tour see just that one step, once (Skip or Confirm). `/drop setup news` shows it again." },
            { type = "added", text = "EZpex's own arrow steps aside, then comes back. While the drop guides you, the arrow of that addon is made transparent so you only see one. Untick the option, or untick the arrow in that addon, and everything goes back to normal at once. If both guide at the same time, the one already shown in the drop stays, otherwise the order is EZpex, Zygor, Polestar, RestedXP, Lodestar. Without them, or with TomTom or Shortest Path, nothing changes." },
            { type = "changed", text = "The GPS arrow setting moved to Display. \"Guidance arrow in the drop\" is no longer in the SkillUp Forever group, and the old small needle is now the tile-sized arrow." },
        },
    },
    {
        id = 3017001, version = "3.17.1",
        headline = "An EZpex look for the arrow",
        changes = {
            { type = "added", text = "A fourth look for the guidance arrow: EZpex. With EZpex installed, you can pick its own arrow in Options > Display > Guidance arrow, in its colours (turquoise ahead, orange behind). It uses the arrow image from EZpex, so it only appears when that addon is loaded." },
            { type = "changed", text = "The drop respects EZpex's arrow setting. If you untick \"Show the direction arrow\" in EZpex, the drop no longer shows its guidance either, instead of following it anyway. Note that this box is unticked by default in EZpex: tick it to see its guidance in the drop." },
        },
    },
    {
        id = 3017002, version = "3.17.2",
        headline = "The EZpex arrow look now shows up",
        changes = {
            { type = "fixed", text = "The EZpex look now appears in \"Arrow look\" when EZpex is installed. In 3.17.1 the list was built before EZpex had loaded, so only Chevrons, Tile and Bevelled were offered. The list now updates once EZpex is loaded." },
        },
    },
    {
        id = 3018000, version = "3.18.0",
        headline = "Crafter's Journal as a profession guide",
        changes = {
            { type = "added", text = "Crafter's Journal can now tell you what to do next. Its current step shows in the profession tile tooltip instead of \"Next +1\", Alt+click puts the map waypoint, and the toast warns you when the next step is a trip. It needs a route started in Crafter's Journal." },
            { type = "added", text = "A new \"Profession guide\" setting picks who guides you. Automatic (SkillUp if present, otherwise Crafter's Journal), SkillUp, Crafter's Journal or None. A choice whose addon is missing is greyed out." },
            { type = "added", text = "A short setup step shows the new guide choice once. Players who already saw the arrow step only get this new step; replay it with /drop setup news." },
            { type = "changed", text = "The \"Link with SkillUp\" checkbox is replaced by the \"Profession guide\" setting. If you had unticked it, the guide is set to None." },
        },
    },
    {
        id = 3019000, version = "3.19.0",
        headline = "An edit mode like the game’s own",
        changes = {
            { type = "changed", text = "The edit mode window now looks like the game's own. It was tall and had its own style. It now uses the game's dialog, sliders and buttons, with one section open at a time." },
            { type = "changed", text = "The edit mode window can be moved anywhere. It was stuck to the panel and followed it. Drag it by its title; it stays where you leave it." },
            { type = "changed", text = "The sample notification now has the same box as the game’s edit mode. It only had a thin border. A blue box named Dropamine Toasts covers it, turns yellow when selected, and drags the notifications." },
            { type = "fixed", text = "Notifications now stay where you drag them. Moving them in the game's Edit Mode, or sideways in free position, could send them back next to the panel, sometimes over the minimap. They now keep their place after a reload and stay on screen if your window or UI scale changes. Thanks to XalaMental for the report." },
            { type = "fixed", text = "Moving notifications now shows a sample to drag. /drop drops move only showed a label you could not grab. A sample notification now stays on screen until you type the command again." },
            { type = "fixed", text = "A hidden panel stays hidden. Closing it with /drop or the minimap button was forgotten, so it came back after a reload. It now stays as you left it." },
            { type = "fixed", text = "\"Full settings\" now works in edit mode. The button of the panel's edit window did nothing. It now opens the full settings window on top." },
            { type = "fixed", text = "In edit mode, clicking the panel no longer opens a skill. Clicks went through to the tiles and could open the goal box. The whole panel is now covered, and the settings window stays still while you drag a slider." },
        },
    },
    {
        id = 3020000, version = "3.20.0",
        headline = "Share your hunt",
        changes = {
            { type = "added", text = "Shift-click a hunted item to look for a group. The Hunt tab prepares “LFG dungeon, need item” (dungeon names always in English) in your chat box, with the items you hunt there. You pick the channel and press Enter: the addon never sends anything by itself." },
            { type = "added", text = "Brag when the item finally drops. The “wanted item found” notification now says Shift-click to share, and prepares a line with the item and the number of runs." },
            { type = "added", text = "A dropamine.app link, only if you want it. A setting in the Hunt section adds it to your hunt line. It is off by default." },
            { type = "added", text = "Creature icons, one box per profession. Cooking, First Aid and each other crafting profession can be ticked on its own (Options > Professions > Icons on creatures). What you had ticked stays ticked." },
            { type = "fixed", text = "A notification with a very long text (long recipe names, for instance) showed only its icon: the text now scrolls" },
            { type = "fixed", text = "Attempts no longer climb outside instances. An item with no known source counted every loot window anywhere (hundreds of “attempts” after a few runs): it now counts once per dungeon run, Brawler’s Leather Helm and Harbinger Boots count only in their dungeons, and the wrong numbers start again from zero" },
        },
    },
    {
        id = 3021000, version = "3.21.0",
        headline = "The first raids",
        changes = {
            { type = "added", text = "Onyxia’s Lair, Barrow Deeps and Hyjal Summit are known to the addon. Their bosses are listed in the order of the encounter and each kill is recognised by the game itself, whatever language your client uses. Before, a raid boss kill was never counted by its own number." },
            { type = "added", text = "Raid kills count in your hunt. Every boss kill is counted for its raid and a first kill is celebrated, even for a boss the addon does not describe yet (it is counted under its number until it is)." },
            { type = "added", text = "A 3D arrow, like Polestar’s. Options > Display > Guidance arrow offers a new look, “Polestar 3D”, when Polestar is installed. It is Polestar’s own pre-rendered arrow, read from its folder: nothing is copied." },
            { type = "changed", text = "Raid loot lists for Barrow Deeps and Hyjal Summit are still empty: they will be filled as the drops are confirmed. Onyxia’s list is still the Classic one and may be corrected" },
        },
    },
    {
        id = 3022002, version = "3.22.2",
        headline = "A little festive cheer",
        changes = {
            { type = "added", text = "Secret Stranger: a Christmas event, from December 15 to January 2. Give a useful resource to a player of your faction: Dropamine suggests someone and an idea based on their professions, starting with players who are still leveling, you put the item in the mail yourself and click Send. A new Christmas tab keeps your notebook, and showing yourself to other Dropamine players is a choice, never ticked by default." },
            { type = "added", text = "Your number of gifts can also appear on dropamine.app. Only if you tick “Show myself to other Dropamine users”: your name and number of gifts are then added to the website export line. Never to whom, from whom, or what." },
            { type = "fixed", text = "Clicking a recipe alert no longer shows the game’s “custom script” warning. The click went through a “/run” command, which the game can flag. That macro is now off by default; type /drop toast on to turn it back on." },
            { type = "fixed", text = "The arrow choice in the tour no longer overflows. With EZpex and Polestar loaded, five previews sat on one line and stuck out of the window. They now sit three to a row, the Polestar 3D preview is drawn, and EZpex or Polestar only appear when the addon is really loaded." },
            { type = "changed", text = "The drop stays on screen, and clickable, even when the Total level bar is hidden. Hiding the bar used to remove the drop too. Now only the number and the bar go away: the drop (or the arrow) stays alone in its place, with no grey background or frame, with its tooltip, its click and its states. If you had the bar unticked (the default), you will see the drop appear." },
        },
    },
    {
        id = 3022003, version = "3.22.3",
        headline = "Patch notes in the game",
        changes = {
            { type = "added", text = "Optional Addon Gazette support. Patch notes readable in-game with Addon Gazette. No dependency: Dropamine works the same without it." },
        },
    },
}

-- Addon Gazette API v1.1 (modèle MIT d'Addon Gazette v1.2.0).
local addonName = ...
local api = _G.AddonGazette
if api == nil and C_AddOns and C_AddOns.DoesAddOnExist then
    if not C_AddOns.DoesAddOnExist("AddonGazette") then return end
    if C_AddOns.GetAddOnEnableState and C_AddOns.GetAddOnEnableState("AddonGazette") == 0 then return end
end

local installed
local yankedIds = {}
local count, last = 0, 0
for index, release in pairs(releases) do
    count = count + 1
    if type(index) ~= "number" or index < 1 or index % 1 ~= 0 then
        last = math.huge
    elseif index > last then
        last = index
    end
    if type(release) ~= "table" or type(release.id) ~= "number" then
        installed = nil
        break
    end
    if release.yanked then yankedIds[#yankedIds + 1] = release.id end
    if not installed or release.id > installed.id then installed = release end
end

local provider = {
    profile = profile,
    yankedIds = yankedIds,
    schemaVersion = 1.1,
    currentReleaseId = installed and installed.id,
    currentVersion = installed and installed.version,
    getReleases = function(after)
        if count ~= last then return releases end
        local result = {}
        for _, release in ipairs(releases) do
            if after == nil or release.id > after then result[#result + 1] = release end
        end
        return result
    end,
}

if type(api) == "table" and api.apiVersion == 1 and (api.apiMinorVersion or 0) >= 1
    and type(api.Register) == "function" then
    return api.Register(addonName, provider)
elseif api == nil then
    local queue = _G.AddonGazettePendingV1
    if queue == nil then
        queue = {}
        _G.AddonGazettePendingV1 = queue
    end
    if type(queue) == "table" then queue[#queue + 1] = {addonName, provider} end
end

--[[
MIT License

Copyright (c) 2026 SimonJackNine

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]
