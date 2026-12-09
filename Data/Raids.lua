-- Dropamine 3.16.0 : les raids, que le Journal des donjons ne contient pas. Même format que lui :
-- { id, nom anglais, emplacement, qualité }. Les noms affichés viennent du jeu.
-- Si le Journal décrit un jour un de ces raids avec ses boss, c'est le sien qui sert.
--
-- LISTE PROVISOIRE : butin de Classic Era, celui de Forever n'est pas encore connu (Onyxia ouvre le 9 décembre 2026 à 23:00 UTC ; Barrow Deeps et Hyjal Summit le 10 décembre 2026 à 17:00 UTC).
-- Onyxia : seulement les objets donnés à la fois par AtlasLoot Classic 1.5.5 et par wowforevercodex.com
-- (la tête de l'Alliance, 18423 : AtlasLoot et la liste de noms d'objets de SpokenQuests). Casques de palier 2
-- laissés de côté (douteux sur Forever). Aucun taux de butin.
-- log = true : objet hors équipement montré quand même dans le Collection log. faction : réservé à ce camp.
--
-- 3.21.0 : structure prête pour l'ouverture (9 et 10 décembre 2026). Par raid : instanceID (numéro d'instance du jeu),
-- bosses dans l'ordre de la rencontre, chacun avec son encounterID (celui des événements ENCOUNTER_END / BOSS_KILL,
-- pas l'ID de créature), names = { frFR = "…" } pour les autres langues, loot ; « provisional » reste tant que le
-- raid n'est pas confirmé. Aucun ID n'est connu avant les premiers kills : ne rien deviner, le remplir avec
--   lua docs/dev/raids_fill.lua   (voir docs/dev/RAIDS-OUVERTURE.md ; il réécrit le bloc entre les deux marqueurs).
-- Onyxia : encounterID 1084 (transmis par le CHEF, à confirmer au premier kill) ; npcID 10184 vient de Classic Era.
local ADDON, ns = ...

-- BEGIN RAID-DATA
ns.RaidData = {
  ["Onyxia's Lair"] = { level = "60", raid = true, provisional = true, instanceID = 249,
    bosses = {
      { name = "Onyxia", npcID = 10184, encounterID = 1084, loot = {
        { 18422, "Head of Onyxia", "Quest", 4, log = true, faction = "Horde" },
        { 18423, "Head of Onyxia", "Quest", 4, log = true, faction = "Alliance" },
        { 18705, "Mature Black Dragon Sinew", "Quest", 4, log = true },
        { 17068, "Deathbringer", "One-Hand, Axe", 4 },
        { 17075, "Vis'kag the Bloodletter", "One-Hand, Sword", 4 },
        { 17067, "Ancient Cornerstone Grimoire", "Held In Off-hand", 4 },
        { 18205, "Eskhandar's Collar", "Neck", 4 },
        { 17078, "Sapphiron Drape", "Back", 4 },
        { 18813, "Ring of Binding", "Finger", 4 },
        { 17064, "Shard of the Scale", "Trinket", 4 },
      } },
    } },
  ["Barrow Deeps"] = { level = "60", raid = true, provisional = true, bosses = {} },
  ["Hyjal Summit"] = { level = "60", raid = true, provisional = true, bosses = {} },
}
-- END RAID-DATA

-- 3.16.2 : noms des raids dans les langues du client (le Journal des donjons ne les connaît pas). Barrow Deeps : nom propre
-- à Forever, sans traduction connue : il reste en anglais.
ns.RaidNames = {
  ["Onyxia's Lair"] = { frFR = "Repaire d'Onyxia", deDE = "Onyxias Hort", esES = "Guarida de Onyxia", esMX = "Guarida de Onyxia",
    itIT = "Tana di Onyxia", ptBR = "Covil da Onyxia", ruRU = "Логово Ониксии" },
  ["Hyjal Summit"] = { frFR = "Sommet d'Hyjal", deDE = "Hyjalgipfel", esES = "La cima Hyjal", esMX = "La cima Hyjal",
    itIT = "Cima di Hyjal", ptBR = "Pico Hyjal", ruRU = "Вершина Хиджала" },
}
