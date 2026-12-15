// Génère GazetteProvider.lua (Addon Gazette, API 1.1) à partir de CHANGELOG.md. Usage : node tests/gazette_provider_gen.js
// Données seulement : aucun appel réseau, aucune globale écrasée ; la structure du fichier suit le modèle MIT de Gazette
// (examples/Basic/GazetteProvider.lua, v1.2.0). Ce script n'est pas livré (voir .pkgmeta : tests est ignoré).
const fs = require("fs");
const TYPE = { new: "added", added: "added", changed: "changed", changes: "changed", fixed: "fixed", fixes: "fixed",
  deprecated: "deprecated", removed: "removed", security: "security", important: "important" };
const src = fs.readFileSync("CHANGELOG.md", "utf8").replace(/\r/g, "").replace(/<!--[\s\S]*?-->/g, "");
const rels = []; let cur = null, type = null; const warn = [];
for (const raw of src.split("\n")) {
  const line = raw.trimEnd();
  let m = line.match(/^## (\d+)\.(\d+)\.(\d+)\s*$/);
  if (m) { cur = { id: (+m[1]) * 1000000 + (+m[2]) * 1000 + (+m[3]), version: `${m[1]}.${m[2]}.${m[3]}`, changes: [] }; rels.push(cur); type = null; continue; }
  if (/^## /.test(line)) { cur = null; continue; }
  if (!cur) continue;
  if ((m = line.match(/^> (.+)$/))) { cur.headline = m[1]; continue; }
  if ((m = line.match(/^### (.+)$/))) { type = TYPE[m[1].trim().toLowerCase()]; if (!type) warn.push(`${cur.version}: section inconnue « ${m[1]} »`); continue; }
  if ((m = line.match(/^- (.+)$/))) {
    if (!type) { warn.push(`${cur.version}: point sans section`); continue; }
    const text = m[1].replace(/\*\*([^*]+)\*\*/g, "$1").replace(/\[([^\]]+)\]\([^)]*\)/g, "$1").replace(/\|/g, "/").trim();
    if (Buffer.byteLength(text) > 2048) { warn.push(`${cur.version}: point trop long`); continue; }
    cur.changes.push({ type, text }); continue;
  }
  if (line.trim() !== "") warn.push(`${cur.version}: ligne ignorée « ${line.slice(0, 50)} »`);
}
const ok = rels.filter(r => r.changes.length > 0).sort((a, b) => a.id - b.id);
const ids = new Set(); for (const r of ok) { if (ids.has(r.id)) throw new Error("version en double " + r.version); ids.add(r.id); }
const q = s => '"' + s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
let L = "";
// 1..n pour le tableau : Gazette veut un tableau dense ; l'identifiant, lui, vient de la version (major*1000000 + minor*1000 + patch)
for (const r of ok) {
  L += `    {\n        id = ${r.id}, version = ${q(r.version)},\n`;
  if (r.headline) L += `        headline = ${q(r.headline)},\n`;
  L += "        changes = {\n";
  for (const c of r.changes) L += `            { type = ${q(c.type)}, text = ${q(c.text)} },\n`;
  L += "        },\n    },\n";
}
const out = `-- Dropamine : notes de version pour Addon Gazette (https://github.com/simonjacknine/addongazette, API 1.1).
-- Fichier GÉNÉRÉ depuis CHANGELOG.md par tests/gazette_provider_gen.js : ne pas l'éditer à la main.
-- Des données seulement : aucun appel réseau, aucune globale écrasée. Dropamine marche pareil sans Gazette.
local profile = nil
local releases = {
${L}}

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
`;
fs.writeFileSync("GazetteProvider.lua", out);
console.log(`${ok.length} versions (${ok[0].version} à ${ok[ok.length - 1].version}), ${ok.reduce((n, r) => n + r.changes.length, 0)} points, ${Buffer.byteLength(out)} octets`);
for (const w of warn) console.log("avertissement : " + w);
