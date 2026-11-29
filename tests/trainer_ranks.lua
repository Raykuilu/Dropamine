-- Maîtres Expert / Artisan de Core.lua (ns.PROF_TIERS) comparés aux données de SkillUp Forever.
-- Usage, depuis la racine de l'addon : lua tests/trainer_ranks.lua   (code de retour 1 en cas d'échec)
-- 1) Partout : les maîtres nommés dans nos textes sont exactement ceux listés ci-dessous.
-- 2) Si SkillUp Forever est installé (ou SKILLUP_DIR) : chacun enseigne bien ce rang chez eux, et leur liste de
--    maîtres par rang n'a pas changé depuis la 1.15.6. Leurs données ne sont pas recopiées dans l'addon.
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end
local function read(p) local f = io.open(p, "rb") if not f then return nil end local s = f:read("*a") f:close() return s end

-- nos textes : le bloc ns.PROF_TIERS de Core.lua, évalué seul
local core = assert(read("Core.lua")):gsub("\r", "")
local from = assert(core:find("\nlocal PRIMARY_TIERS = ", 1, true), "PRIMARY_TIERS introuvable")
local to = assert(core:find("\nfunction ns.WhereFor", 1, true), "fin du bloc introuvable")
local ns = {}
assert((loadstring or load)("local ns = ...\n" .. core:sub(from, to)))(ns)

-- ligne SkillUp, rang (maximum atteint chez SkillUp : 225 Expert, 300 Artisan)
local LINES = { alchemy = 171, blacksmithing = 164, enchanting = 333, engineering = 202, leatherworking = 165, tailoring = 197 }
local RANKS = { [150] = 225, [225] = 300 }   -- notre clé (maximum actuel) -> rang appris
-- maîtres nommés dans nos textes, avec leur numéro de PNJ ; false : propre à Forever, absent des données de SkillUp
local NPC = {
  ["Ainethil"] = 4160, ["Doctor Herbert Halsey"] = 4611, ["Kylanna Windwhisper"] = 7948, ["Rogvar"] = 1386,
  ["Bengus Deepforge"] = 4258, ["Saru Steelfury"] = 3355, ["Brikk Keencraft"] = 2836,
  ["Kitta Firewind"] = 11072, ["Hgarth"] = 11074, ["Annora"] = 11073,
  ["Springspindle Fizzlegear"] = 5174, ["Roxxik"] = 11017, ["Buzzek Bracketswing"] = 8736,
  ["Telonis"] = 4212, ["Una"] = 3007, ["Drakk Stonehand"] = 11097, ["Hahrana Ironhide"] = 11098,
  ["Georgio Bolero"] = 1346, ["Josef Gregorian"] = 4576, ["Timothy Worthington"] = 11052, ["Daryl Stack"] = 2399,
  ["Alard Schmied"] = false, ["Vanessa Sellers"] = false, ["Charles Worth"] = false, ["Master Mycologist Shurome"] = false,
}
-- retirés : ils n'enseignent pas ce rang (Sylvanna Forestmoon et Lawrence Schneider : Compagnon au plus)
local REMOVED = { "Sylvanna", "Lawrence Schneider" }
local OURS = {
  alchemy = { [150] = { A = { "Ainethil" }, H = { "Doctor Herbert Halsey" } },
    [225] = { A = { "Kylanna Windwhisper", "Master Mycologist Shurome" }, H = { "Rogvar", "Master Mycologist Shurome" } } },
  blacksmithing = { [150] = { A = { "Bengus Deepforge", "Alard Schmied" }, H = { "Saru Steelfury" } },
    [225] = { A = { "Brikk Keencraft" }, H = { "Brikk Keencraft" } } },
  enchanting = { [150] = { A = { "Kitta Firewind", "Vanessa Sellers" }, H = { "Hgarth" } },
    [225] = { A = { "Annora" }, H = { "Annora" } } },
  engineering = { [150] = { A = { "Springspindle Fizzlegear" }, H = { "Roxxik" } },
    [225] = { A = { "Buzzek Bracketswing" }, H = { "Buzzek Bracketswing" } } },
  leatherworking = { [150] = { A = { "Telonis" }, H = { "Una" } },
    [225] = { A = { "Drakk Stonehand" }, H = { "Hahrana Ironhide" } } },
  tailoring = { [150] = { A = { "Georgio Bolero", "Charles Worth" }, H = { "Josef Gregorian" } },
    [225] = { A = { "Timothy Worthington" }, H = { "Daryl Stack" } } },
}
-- un nom entier (« Una » ne doit pas se trouver au milieu d'un autre mot)
local function named(text, n) return (" " .. text .. " "):find("[%s%(]" .. n .. "[%s,%)]") ~= nil end
for prof, tiers in pairs(OURS) do
  for key, sides in pairs(tiers) do
    for side, names in pairs(sides) do
      local at = prof .. " " .. key .. " " .. side
      local where = ns.PROF_TIERS[prof][key].where[side == "A" and "Alliance" or "Horde"]
      local listed = {}
      for _, n in ipairs(names) do listed[n] = true check(named(where, n), at .. " : « " .. n .. " » absent du texte") end
      for n in pairs(NPC) do check(listed[n] or not named(where, n), at .. " : « " .. n .. " » inattendu") end
      for _, n in ipairs(REMOVED) do check(not where:find(n, 1, true), at .. " : « " .. n .. " » n'enseigne pas ce rang") end
    end
  end
end

-- données de SkillUp installées
local dir = os.getenv("SKILLUP_DIR") or "C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/SkillUpForever"
local data = read(dir .. "/Data/Sources.lua")
if not data then
  print("(SkillUp Forever absent : comparaison avec ses données non faite)")
else
  local body = data:gsub("\r", ""):match("\nns%.ProfessionTrainers = (%b{})")
  check(body, "SkillUp : table ProfessionTrainers introuvable (format changé)")
  local theirs = {}
  for line, rows in (body or ""):gmatch("%[(%d+)%] = (%b{})") do
    local t = {}
    for npc, caps in rows:gmatch("{ (%d+), (%b{}) }") do
      local c = {}
      for cap in caps:gmatch("%d+") do c[tonumber(cap)] = true end
      t[tonumber(npc)] = c
    end
    theirs[tonumber(line)] = t
  end
  for prof, tiers in pairs(OURS) do
    local t = theirs[LINES[prof]] or {}
    for key, sides in pairs(tiers) do
      for side, names in pairs(sides) do
        for _, n in ipairs(names) do
          local id = NPC[n]
          if id then check(t[id] and t[id][RANKS[key]], prof .. " " .. side .. " : SkillUp ne donne pas le rang " .. RANKS[key] .. " à " .. n) end
        end
      end
    end
  end
  -- maîtres par rang dans la 1.15.6 : tout changement doit être revu
  local SEEN = {
    [164] = { [225] = "2836 3355 4258", [300] = "2836" }, [165] = { [225] = "3007 4212 7870", [300] = "7870 11097 11098" },
    [171] = { [225] = "1386 4160 4611 7948", [300] = "1386 7948" }, [197] = { [225] = "1346 2399 4576 11052 11557", [300] = "2399 11052 11557" },
    [202] = { [225] = "5174 8736 11017", [300] = "8736" }, [333] = { [225] = "11072 11073 11074", [300] = "11073" },
  }
  for line, ranks in pairs(SEEN) do
    for cap, ids in pairs(ranks) do
      local got = {}
      for npc, c in pairs(theirs[line] or {}) do if c[cap] then got[#got + 1] = npc end end
      table.sort(got)
      check(table.concat(got, " ") == ids, "SkillUp a changé : métier " .. line .. " rang " .. cap .. " : " .. table.concat(got, " ") .. " (avant : " .. ids .. ")")
    end
  end
  -- récolte : tous leurs maîtres enseignent Expert et Artisan ; cuisine, secourisme, pêche : pas d'Expert chez un maître
  for _, line in ipairs({ 182, 186, 393 }) do
    check(next(theirs[line] or {}) ~= nil, "récolte " .. line .. " : aucun maître")
    for npc, c in pairs(theirs[line] or {}) do check(c[225] and c[300], "récolte " .. line .. " : le maître " .. npc .. " n'enseigne pas tout") end
  end
  for _, line in ipairs({ 129, 185, 356 }) do
    for npc, c in pairs(theirs[line] or {}) do check(not c[225], "métier " .. line .. " : Expert chez un maître (nous disons livre), PNJ " .. npc) end
  end
end
print(fail == 0 and "OK : maîtres Expert / Artisan" or (fail .. " échec(s)"))
os.exit(fail == 0 and 0 or 1)
