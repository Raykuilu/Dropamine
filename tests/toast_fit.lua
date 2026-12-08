-- Toast au texte très long (défilement) : toutes les lignes restent placées, rien ne disparaît.
-- Régression 3.20.0 : « Viande de crabe tendre : Ragoût de fruits de mer saumâtre (+1) » ne laissait que l'icône
-- (le cadre de défilement s'ancrait à son propre contenu). La maquette refuse les ancres circulaires comme le jeu.
local fails = 0
local function check(ok, msg) if not ok then fails = fails + 1 print("ECHEC " .. msg) end end

local Region = {}
Region.__index = Region
local function new(parent) return setmetatable({ parent = parent, points = {}, shown = true, text = "" }, Region) end
-- a-t-on besoin de « target » pour placer « r » ?
local function depends(r, target, seen)
  if r == target then return true end
  seen = seen or {}
  if not r or seen[r] then return false end
  seen[r] = true
  if r.scrollOwner and depends(r.scrollOwner, target, seen) then return true end
  for _, p in ipairs(r.points) do if depends(p[2], target, seen) then return true end end
  return false
end
function Region:SetPoint(p, rel, rp, x, y)
  if type(rel) ~= "table" then rel, rp, x, y = self.parent, p, rel, rp end
  if depends(rel, self) then error("Cannot anchor to a region dependent on it") end
  for i, q in ipairs(self.points) do if q[1] == p then table.remove(self.points, i) break end end
  self.points[#self.points + 1] = { p, rel, rp or p, x or 0, y or 0 }
end
function Region:ClearAllPoints() self.points = {} end
function Region:GetNumPoints() return #self.points end
function Region:GetPoint(i) local q = self.points[i or 1] if q then return q[1], q[2], q[3], q[4], q[5] end end
function Region:SetParent(p) self.parent = p end
function Region:SetScrollChild(c) c.scrollOwner = self end
function Region:Show() self.shown = true end
function Region:Hide() self.shown = false end
function Region:IsShown() return self.shown end
function Region:SetText(t) self.text = t end
function Region:GetText() return self.text end
function Region:GetStringWidth() return #self.text * 6.5 end
function Region:GetLineHeight() return 13 end
function Region:SetWidth(w) self.w = w end
function Region:GetWidth() return self.w or 0 end
function Region:SetHeight(h) self.h = h end
function Region:GetHeight() return self.h or 0 end
function Region:SetHorizontalScroll(v) self.scroll = v end

_G.CreateFrame = function(_, _, parent) return new(parent) end
_G.C_Timer = nil
local ns = { UI = { DropWidth = function() return 260 end } }
assert(loadfile("ToastFit.lua"))("Dropamine", ns)
local TF = ns.ToastFit

local function toast()
  local f = new(nil)
  f.iconSlot = new(f) f.iconSlot.w, f.iconSlot.h = 32, 32
  f.iconSlot:SetPoint("TOPLEFT", f, "TOPLEFT", 7, -7)
  f.titleFS, f.subFS, f.hintFS = new(f), new(f), new(f)
  return f
end
-- les ancres que SpawnDrop repose à chaque toast
local function spawn(f, title, sub, hint)
  local t, s, h = f.titleFS, f.subFS, f.hintFS
  t:ClearAllPoints() t:SetPoint("TOPLEFT", f.iconSlot, "TOPRIGHT", 7, 1) t:SetPoint("RIGHT", f, "RIGHT", -8, 0) t:SetText(title)
  s:ClearAllPoints() s:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -2) s:SetPoint("RIGHT", f, "RIGHT", -8, 0) s:SetText(sub or "")
  h:ClearAllPoints() h:SetPoint("TOPLEFT", s, "BOTTOMLEFT", 0, -1) h:SetPoint("RIGHT", f, "RIGHT", -8, 0) h:SetText(hint or "")
end
-- la ligne est-elle réellement affichée : parents montrés et chaque ancre résolue jusqu'au toast ?
local function placed(r, f, seen)
  if r == f then return true end
  seen = seen or {}
  if not r or seen[r] then return false end
  seen[r] = true
  if r.scrollOwner then return placed(r.scrollOwner, f, seen) end
  if #r.points == 0 then return false end
  for _, p in ipairs(r.points) do if not placed(p[2], f, seen) then return false end end
  seen[r] = nil
  return true
end
local function visible(fs, f)
  local p = fs.parent
  while p and p ~= f do if not p.shown then return false end p = p.parent end
  return p == f and fs.shown and placed(fs, f)
end
local function all(f, label)
  for _, k in ipairs({ "titleFS", "subFS", "hintFS" }) do
    if f[k].text ~= "" then check(visible(f[k], f), label .. " : " .. k .. " visible") end
  end
end

local LONG = "Viande de crabe tendre : Ragoût de fruits de mer saumâtre (+1)  — Oeil de murloc"
local f = toast()
spawn(f, LONG, "Délice de sagerelle (+1)", "Ragoût (+1)")
local ok, err = pcall(TF.Fit, f)
check(ok, "premier ajustement sans erreur " .. tostring(err))
all(f, "titre très long")
check(f.titleFS.parent ~= f, "titre très long : il défile (dans son cadre)")
ok, err = pcall(TF.Fit, f)   -- deuxième passage (C_Timer.After(0) en jeu)
check(ok, "second ajustement sans erreur " .. tostring(err))
all(f, "second passage")
-- texte raccourci sur le même toast (cumul, nom d'objet reçu)
f.titleFS:SetText("Cuisine (+1)")
check(pcall(TF.Fit, f), "texte raccourci sans erreur")
check(f.titleFS.parent == f, "texte raccourci : hors du cadre de défilement")
all(f, "texte raccourci")
-- toast recyclé, ligne du milieu très longue
TF.Reset(f)
spawn(f, "Cuisine", LONG, "")
check(pcall(TF.Fit, f), "toast recyclé sans erreur")
all(f, "sous-titre très long")
TF.Reset(f)
spawn(f, LONG, LONG, LONG)
check(pcall(TF.Fit, f), "trois lignes longues sans erreur")
check(pcall(TF.Fit, f), "trois lignes longues, second passage")
all(f, "trois lignes longues")

if fails > 0 then print(fails .. " échec(s)") os.exit(1) end
print("toast_fit : OK")
