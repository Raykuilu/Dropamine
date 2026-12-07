-- Dropamine 3.3.13 : intégration au MODE ÉDITION du jeu (façon FlareUI).
-- Mode édition ouvert → le panneau montre un calque de sélection ; un clic
-- ouvre une fenêtre de réglages à côté du panneau, à l'aspect de la boîte du
-- mode édition du jeu (3.19.0) : cadre de dialogue natif, titre centré, croix,
-- sections jaunes centrées ▲/▼ (une seule ouverte), curseurs natifs ◀ ▶ + case
-- de valeur, boutons rouges « Paramètres complets », « Réinitialiser », « Revenir à la position
-- par défaut ». Aperçu en direct : tout passe par Options.Set (mêmes effets que
-- les commandes /drop et le panneau d'options, synchronisés).
-- Sans souillure : HookScript / hooksecurefunc seulement, sur
-- EditModeManagerFrame ; jamais ClearSelectedSystem ni écriture dans ses
-- tables. Nos cadres sont enfants d'UIParent / du panneau.
-- Repli : /drop edit bascule le calque si l'API du mode édition est absente.
local _, ns = ...
local Tr = ns.L   -- 3.5.19 : textes traduits (Locales/)
local UI, W = ns.UI, ns.Window
local EM = {}
ns.EditMode = EM
local function N(v) return ns.N and ns.N(v) or tonumber(v) end
local function O() return ns.Options end
local function Say(m) print(Tr["|cffffd100Dropamine|r : "] .. m) end
local function After(dt, fn) if type(_G.C_Timer) == "table" and type(_G.C_Timer.After) == "function" then _G.C_Timer.After(dt, fn) else fn() end end

-- mesures de la maquette D validée
EM.W, EM.ROW_H, EM.HEAD_H, EM.PAD = 320, 28, 34, 14
EM.LABEL_W, EM.DROP_W = 105, 150
-- le calque passe au-dessus des cases et des boutons d'ouverture de métier (DIALOG 80), sous la fenêtre (200)
EM.OVERLAY_STRATA, EM.OVERLAY_LEVEL = "DIALOG", 150
-- libellés courts de la fenêtre (l'infobulle garde le libellé complet)
EM.SHORT = { opacity = "Transparence", showTotal = "Niveau total" }
EM.YELLOW = { 1, 0.82, 0 }
EM.ARROW_UP, EM.ARROW_DOWN = " |A:editmode-up-arrow:16:11:0:3|a", " |A:editmode-down-arrow:16:11:0:-4|a"
-- 3.6.0 : réglages rapides alignés sur les réglages 2.0 (Options.lua) : mêmes
-- familles (id), dans le même ordre, mêmes titres, mêmes libellés et aides
-- (Options.SectionItems), aucune clé qui n'existe pas dans le panneau complet.
EM.SECTIONS = {
  { id = "display", keys = { "theme", "cols", "scale", "opacity", "showTotal" } },
  { id = "notif", keys = { "dropsEnabled", "notifMode", "dropDir", "quietMode" } },
  { id = "prof", keys = { "gatherAlerts", "activity", "tipCompact", "scannerIcons" } },
  { id = "advanced", keys = { "pvp", "pvpMarks" } },
}
-- Titre de la famille = celui du panneau complet.
function EM.SectionTitle(sec)
  local o = ns.Options
  for _, s in ipairs(o and o.SECTIONS or {}) do if s.id == sec.id then return s.tab or s.title end end
  return sec.title or sec.id
end
-- Familles résolues : titre, réglages existants (les clés périmées sont écartées
-- et notées dans EM.stale pour /drop debug et les tests), ordre du panneau complet.
function EM.Sections()
  local o = ns.Options
  local out, stale = {}, {}
  local rank = {}
  for i, s in ipairs(o and o.SECTIONS or {}) do rank[s.id] = i end
  for _, sec in ipairs(EM.SECTIONS) do
    local items = {}
    for _, key in ipairs(sec.keys) do
      local it = o and o.Find and o.Find(key)
      if it then items[#items + 1] = it else stale[#stale + 1] = key end
    end
    if #items > 0 then out[#out + 1] = { id = sec.id, title = EM.SectionTitle(sec), items = items, rank = rank[sec.id] or 99 } end
  end
  table.sort(out, function(a, b) return a.rank < b.rank end)
  EM.stale = stale
  return out
end
EM.open = EM.SECTIONS[1].id   -- une seule section ouverte à la fois (nil : toutes repliées)
EM.stats = { enter = 0, exit = 0, sets = 0 }

local function Panel() return W and W.frame end
local function InCombat() return ns.InCombat and ns.InCombat() or false end

------------------------------------------------------------------------------
-- Calque de sélection sur le panneau
------------------------------------------------------------------------------
local NAME_LABELS = { "Label", "HorizontalLabel", "VerticalLabel" }
-- les étiquettes du modèle restent invisibles : la nôtre est à la même place
function EM.HideSystemLabels(s)
  for _, k in ipairs(NAME_LABELS) do
    local l = rawget(s, k)
    if l and l.SetAlpha then pcall(l.SetAlpha, l, 0) end
  end
end
-- calque de sélection comme ceux du jeu : bleu, jaune une fois choisi, grand nom blanc ombré au centre
function EM.NewSelection(parent, name)
  local ok, s = pcall(CreateFrame, "Frame", nil, parent, "EditModeSystemSelectionTemplate")
  local kind = "EditModeSystemSelectionTemplate"
  if not (ok and s) then s, kind = CreateFrame("Frame", nil, parent), "repli" end
  s._osrsOwn = true
  -- 3.19.0 : nom vide pour le modèle du jeu (il l'écrivait par-dessus le nôtre une fois sélectionné) ;
  -- il lui faut tout de même un « system »
  s.system = { GetSystemName = function() return "" end }
  if kind == "repli" or not s.ShowHighlighted then
    s.fill = s:CreateTexture(nil, "OVERLAY")
    s.fill:SetAllPoints(s)
    pcall(s.fill.SetTexture, s.fill, "Interface\\Buttons\\WHITE8X8")
    function s:ShowHighlighted() self.fill:SetVertexColor(0.25, 0.55, 1, 0.25) self.isSelected = false self:Show() end
    function s:ShowSelected() self.fill:SetVertexColor(1, 0.82, 0, 0.25) self.isSelected = true self:Show() end
  end
  -- 3.19.0 : comme les noms de systèmes du mode édition (grand, blanc, ombré, au centre), dans les deux états
  s.label = s:CreateFontString(nil, "OVERLAY", "GameFontHighlightHuge")
  if s.label.SetShadowOffset then s.label:SetShadowOffset(1, -1) s.label:SetShadowColor(0, 0, 0, 1) end
  s.label:SetPoint("CENTER", s, "CENTER", 0, 0)
  s.label:SetText(name)
  return s, kind
end
function EM.Overlay()
  local f = Panel()
  if not f then return nil end
  if EM.overlay then return EM.overlay end
  local s, kind = EM.NewSelection(f, "Dropamine")
  EM.overlayKind = kind
  s:SetAllPoints(f)
  if s.EnableMouse then s:EnableMouse(true) end
  if s.RegisterForDrag then pcall(s.RegisterForDrag, s, "LeftButton") end
  s:SetScript("OnMouseDown", function() EM.Select() end)
  s:SetScript("OnDragStart", function()
    local p = Panel()
    if p and p.StartMoving and not InCombat() then
      if p.SetMovable then pcall(p.SetMovable, p, true) end
      pcall(p.StartMoving, p) EM._moving = true
    end
  end)
  s:SetScript("OnDragStop", function()
    local p = Panel()
    if p and EM._moving then
      EM._moving = nil
      pcall(p.StopMovingOrSizing, p)
      if ns.Panel and ns.Panel.SavePos then pcall(ns.Panel.SavePos, p) end
    end
  end)
  s:Hide()
  EM.overlay = s
  EM.RaiseOverlay()
  return s
end
-- 3.19.0 : au-dessus des icônes des cases. Reposé à chaque fois : le panneau réapplique sa strate, et
-- celle d'un parent écrase celle de ses enfants (d'où les icônes par-dessus le calque).
function EM.Raise(s)
  if not s then return end
  EM.HideSystemLabels(s)
  if s.SetFixedFrameStrata then pcall(s.SetFixedFrameStrata, s, false) end
  if s.SetFixedFrameLevel then pcall(s.SetFixedFrameLevel, s, false) end
  pcall(s.SetFrameStrata, s, EM.OVERLAY_STRATA)
  pcall(s.SetFrameLevel, s, EM.OVERLAY_LEVEL)
  if s.SetFixedFrameStrata then pcall(s.SetFixedFrameStrata, s, true) end
  if s.SetFixedFrameLevel then pcall(s.SetFixedFrameLevel, s, true) end
end
function EM.RaiseOverlay()
  EM.Raise(EM.overlay)
  EM.Raise(EM.toast)
end

-- 3.19.0 : le même calque sur le toast d'exemple ; le glisser déplace le cadre des notifications
function EM.ToastOverlay(holder, toast)
  if not (holder and toast) then return nil end
  local s = EM.toast
  if not s then
    s = EM.NewSelection(holder, Tr["Toasts Dropamine"])
    local function pass(script)
      local fn = holder.GetScript and holder:GetScript(script)
      if fn then fn(holder) end
    end
    if s.EnableMouse then s:EnableMouse(true) end
    if s.RegisterForDrag then pcall(s.RegisterForDrag, s, "LeftButton") end
    s:SetScript("OnMouseDown", function() EM.SelectToast() end)
    s:SetScript("OnDragStart", function() pass("OnDragStart") end)
    s:SetScript("OnDragStop", function() pass("OnDragStop") end)
    EM.toast = s
  end
  s:ClearAllPoints()
  s:SetAllPoints(toast)
  -- nom long (traductions) sur un toast étroit : une taille en dessous
  local w, tw = s.label.GetStringWidth and N(s.label:GetStringWidth()), toast.GetWidth and N(toast:GetWidth())
  if w and tw and tw > 0 and w > tw - 8 then s.label:SetFontObject("GameFontHighlightLarge") end
  pcall(s.ShowHighlighted, s)
  EM.Raise(s)
  return s
end
function EM.HideToastOverlay()
  if EM.toast then EM.toast:Hide() end
end
function EM.SelectToast()
  local s = EM.toast
  if not s then return end
  pcall(s.ShowSelected, s, true)
  EM.Raise(s)
  if EM.active and EM.overlay then pcall(EM.overlay.ShowHighlighted, EM.overlay) EM.Raise(EM.overlay) end
end
local function ToastBlue()
  local s = EM.toast
  if s and s.IsShown and s:IsShown() then pcall(s.ShowHighlighted, s) end
end

function EM.Select()
  local s = EM.Overlay()
  if not s then return end
  pcall(s.ShowSelected, s, true)
  ToastBlue()
  EM.RaiseOverlay()
  EM.selected = true
  EM.OpenDialog()
end
-- « Paramètres complets » : notre fenêtre d'options, par-dessus le mode édition ; une erreur est dite
function EM.OpenFull()
  local ok, err = pcall(O().OpenStandalone)
  if not ok and ns.Print then ns.Print(tostring(err)) end
  return ok
end
function EM.Deselect()
  EM.selected = nil
  local s = EM.overlay
  if s and EM.active then pcall(s.ShowHighlighted, s) end
  ToastBlue()
  if EM.dialog then EM.dialog:Hide() end
end

function EM.Enter(how)
  if EM.active then return false end
  EM.active, EM.how = true, how or "jeu"
  EM.stats.enter = EM.stats.enter + 1
  if W and W.IsShown and not W.IsShown() and W.Show then
    EM._shownByEdit = true
    local ui = ns.db and ns.db.ui
    local prev = ui and ui.panelOpen
    pcall(W.Show)
    if ui then ui.panelOpen = prev end   -- montré le temps de l'édition seulement : un /reload ne le rouvre pas
  end
  local s = EM.Overlay()
  if s then pcall(s.ShowHighlighted, s) end
  EM.RaiseOverlay()
  EM.HideClickers()
  return true
end
-- boutons sécurisés posés sur les cases (métier, JcJ) : retirés tant que le mode édition est ouvert
function EM.HideClickers()
  if InCombat() then return end
  for _, b in ipairs({ ns.CraftOpen and ns.CraftOpen.tileBtn or false, ns.PvPTab and ns.PvPTab.btn or false }) do
    if b and b.Hide then pcall(b.Hide, b) end
  end
end
function EM.Exit()
  if not EM.active then return false end
  EM.active, EM.selected = nil, nil
  EM.stats.exit = EM.stats.exit + 1
  if EM.overlay then EM.overlay:Hide() end
  if EM.dialog then EM.dialog:Hide() end
  if EM.menu then EM.menu:Hide() end
  if EM._shownByEdit and W and W.Hide then EM._shownByEdit = nil pcall(W.Hide) end
  return true
end

-- branché sur l'existant (UI:EnterEditMode / ExitEditMode appelés par les crochets du jeu)
if UI.EnterEditMode then
  local baseEnter, baseExit = UI.EnterEditMode, UI.ExitEditMode
  function UI:EnterEditMode(...)
    local r = { baseEnter(self, ...) }
    pcall(EM.Enter, "jeu")
    return unpack(r)
  end
  function UI:ExitEditMode(...)
    local r = { baseExit(self, ...) }
    pcall(EM.Exit)
    return unpack(r)
  end
end
-- un autre système sélectionné dans le mode édition → on désélectionne le nôtre
function EM.HookSelect()
  local em = _G.EditModeManagerFrame
  if EM._selHooked or type(em) ~= "table" or type(_G.hooksecurefunc) ~= "function" then return false end
  if type(em.SelectSystem) ~= "function" then return false end
  EM._selHooked = true
  pcall(_G.hooksecurefunc, em, "SelectSystem", function() if EM.selected then EM.Deselect() end end)
  return true
end
pcall(EM.HookSelect)
if ns.On then ns.On("PLAYER_LOGIN", function() pcall(EM.HookSelect) end) end

------------------------------------------------------------------------------
-- Fenêtre de réglages
------------------------------------------------------------------------------
local function Btn(parent, text, w, h)
  local ok, b = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")   -- bouton rouge Blizzard
  if not (ok and b) then b = CreateFrame("Button", nil, parent) end
  b._osrsOwn = true
  b:SetSize(w or 120, h or 22)
  if b.SetText then b:SetText(text) end
  if not b.GetFontString or not b:GetFontString() then
    b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.fs:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.fs:SetText(text)
  end
  return b
end
local function Arrow(parent, dir)
  local b = CreateFrame("Button", nil, parent)
  b._osrsOwn = true
  b:SetSize(18, 18)
  local base = dir < 0 and "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-" or "Interface\\Buttons\\UI-SpellbookIcon-NextPage-"
  if b.SetNormalTexture then pcall(b.SetNormalTexture, b, base .. "Up") pcall(b.SetPushedTexture, b, base .. "Down") pcall(b.SetDisabledTexture, b, base .. "Disabled") end
  if b.SetHighlightTexture then pcall(b.SetHighlightTexture, b, "Interface\\Buttons\\UI-Common-MouseHilight", "ADD") end
  return b
end

-- 3.6.0 : même infobulle que le panneau complet (libellé, aide, commande)
local function Tip(frame, it)
  if not (frame and frame.SetScript and it) then return end
  frame:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(Tr[it.label], 1, 0.82, 0)
    if it.help then GameTooltip:AddLine(Tr[it.help], 1, 1, 1, true) end
    if it.cmd then GameTooltip:AddLine(Tr[it.cmd], 0.7, 0.7, 0.7) end
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end
EM.Tip = Tip

function EM.Set(key, v)
  local o = O()
  if not o then return end
  EM.stats.sets = EM.stats.sets + 1
  pcall(o.Set, key, v)
  EM.Sync()
  EM.RaiseOverlay()
  if o.panel and o.Sync then pcall(o.Sync) end
  -- 3.19.0 : la fenêtre ne bouge pas quand un réglage change la taille du panneau (le curseur se dérobait)
end

-- libellé blanc à gauche, comme dans la boîte du jeu
local function RowLabel(r, it)
  r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.label:SetPoint("LEFT", r, "LEFT", 0, 0)
  r.label:SetWidth(EM.LABEL_W)
  if r.label.SetJustifyH then r.label:SetJustifyH("LEFT") end
  r.label:SetText(Tr[EM.SHORT[it.key] or it.label])
  r.label.font = "GameFontHighlight"
end
-- « Dropamine (bord bronze à losange) » → « Dropamine » : le détail reste dans les réglages complets
local function ChoiceText(c) return (Tr[c[2]]:gsub("%s*%b()", "")) end
local function NewRow(d)
  local r = CreateFrame("Frame", nil, d)
  r._osrsOwn = true
  r:SetSize(EM.W - 2 * EM.PAD, EM.ROW_H)
  return r
end
-- curseur partagé du jeu (pas le modèle du mode édition : lui parle à la boîte native) ; nil s'il manque
local function NativeSlider(r, it)
  r.it = it
  local ok, s = pcall(CreateFrame, "Frame", nil, r, "MinimalSliderWithSteppersTemplate")
  if not (ok and s and s.Init and s.RegisterCallback) then return nil end
  s._osrsOwn = true
  s:SetSize(EM.W - 2 * EM.PAD - EM.LABEL_W - 46, EM.ROW_H)
  s:SetPoint("LEFT", r, "LEFT", EM.LABEL_W + 4, 0)
  local st = it.step or 1
  local steps = math.floor((it.max - it.min) / st + 0.5)
  if not pcall(s.Init, s, N(O().Get(it.key)) or it.default, it.min, it.max, steps, {}) then s:Hide() return nil end
  local mixin = _G.MinimalSliderWithSteppersMixin
  local event = mixin and mixin.Event and mixin.Event.OnValueChanged or "OnValueChanged"
  s:RegisterCallback(event, function(_, v)
    if EM._syncing then return end
    EM.Want(r, math.floor((N(v) or 0) / st + 0.5) * st)
  end, r)
  return s
end
-- une application par image au maximum : seule la dernière valeur demandée est posée
function EM.Want(r, v)
  r._want = v
  if r._queued then return end
  r._queued = true
  After(0, function()
    r._queued = nil
    local w = r._want
    r._want = nil
    if w and w ~= N(O().Get(r.it.key)) then EM.Set(r.it.key, w) end
  end)
end
local function SliderRow(d, it)
  local r = NewRow(d)
  RowLabel(r, it)
  if r.EnableMouse then r:EnableMouse(true) end
  Tip(r, it)
  local function step(dir)
    local cur = N(O().Get(it.key)) or it.default
    EM.Set(it.key, cur + dir * (it.step or 1))
  end
  local s = NativeSlider(r, it)
  if s then
    r.native, r.left, r.right = true, s.Back, s.Forward
  else
    r.it = it
    r.left = Arrow(r, -1)
    r.left:SetPoint("LEFT", r, "LEFT", EM.LABEL_W + 4, 0)
    s = CreateFrame("Slider", nil, r)
    local okT, t = pcall(CreateFrame, "Slider", nil, r, "OptionsSliderTemplate")
    if okT and t then s = t end
    s._osrsOwn = true
    if s.SetOrientation then s:SetOrientation("HORIZONTAL") end
    s:SetSize(EM.W - 2 * EM.PAD - EM.LABEL_W - 92, 14)
    s:SetPoint("LEFT", r.left, "RIGHT", 2, 0)
    s:SetMinMaxValues(it.min, it.max)
    if s.SetValueStep then s:SetValueStep(it.step or 1) end
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
    for _, k in ipairs({ "Low", "High", "Text" }) do local fs = s.GetName and s:GetName() and _G[s:GetName() .. k] if fs and fs.Hide then fs:Hide() end end
    r.right = Arrow(r, 1)
    r.right:SetPoint("LEFT", s, "RIGHT", 2, 0)
    r.left:SetScript("OnClick", function() step(-1) end)
    r.right:SetScript("OnClick", function() step(1) end)
    s:SetScript("OnValueChanged", function(_, v)
      if EM._syncing then return end
      local st = it.step or 1
      EM.Want(r, math.floor((N(v) or 0) / st + 0.5) * st)
    end)
  end
  r.slider = s
  -- pendant le glisser : pas de relecture de la valeur ; au relâchement, relue
  local thumb = r.native and s.Slider or s
  if thumb and thumb.HookScript then
    thumb:HookScript("OnMouseDown", function() r._dragging = true end)
    thumb:HookScript("OnMouseUp", function()
      r._dragging = nil
      After(0, EM.Sync)
    end)
  end
  local okE, e = pcall(CreateFrame, "EditBox", nil, r, "InputBoxTemplate")
  if not (okE and e) then e = CreateFrame("EditBox", nil, r) end
  e._osrsOwn = true
  e:SetSize(40, 20)
  e:SetPoint("RIGHT", r, "RIGHT", 0, 0)
  if e.SetAutoFocus then e:SetAutoFocus(false) end
  if e.SetMaxLetters then e:SetMaxLetters(5) end
  if e.SetJustifyH then e:SetJustifyH("CENTER") end
  if e.SetFontObject then pcall(e.SetFontObject, e, "GameFontHighlightSmall") end
  r.box = e
  r.it = it
  local function commit(self)
    local v = N(self:GetText())
    if v then EM.Set(it.key, v) else EM.Sync() end
    if self.ClearFocus then self:ClearFocus() end
  end
  e:SetScript("OnEnterPressed", commit)
  e:SetScript("OnEscapePressed", function(self) EM.Sync() if self.ClearFocus then self:ClearFocus() end end)
  function r:Refresh()
    local v = N(O().Get(it.key)) or it.default
    if not self._dragging then   -- remettre la valeur sous la souris relançait un changement (clignotement)
      EM._syncing = true
      self.slider:SetValue(v)
      EM._syncing = false
    end
    local txt = (it.step and it.step < 1) and string.format("%.2f", v):gsub("%.?0+$", "") or tostring(math.floor(v + 0.5))
    self.box:SetText(txt)
    self.value = v
  end
  return r
end

local function Label(it, v)
  for _, c in ipairs(it.choices or {}) do if c[1] == v then return (Tr[c[2]]:gsub("%s*%b()", "")) end end
  return tostring(v)
end
function EM.Menu(row)
  local m = EM.menu
  if not m then
    m = CreateFrame("Frame", nil, UIParent)
    m._osrsOwn = true
    if m.SetFrameStrata then m:SetFrameStrata("DIALOG") end
    pcall(m.SetFrameLevel, m, 260)
    if ns.Skin and ns.Skin.Host then local h = ns.Skin.Host(m) ns.Skin.Paint(h, 0.95) end
    m.items = {}
    EM.menu = m
  end
  local it = row.it
  for i, c in ipairs(it.choices or {}) do
    local b = m.items[i]
    if not b then
      b = CreateFrame("Button", nil, m)
      b._osrsOwn = true
      b:SetSize(180, 18)
      b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      b.fs:SetPoint("LEFT", b, "LEFT", 8, 0)
      if b.SetHighlightTexture then pcall(b.SetHighlightTexture, b, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD") end
      m.items[i] = b
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", m, "TOPLEFT", 4, -4 - (i - 1) * 18)
    b.fs:SetText(Tr[c[2]])
    b:SetScript("OnClick", function() m:Hide() EM.Set(it.key, c[1]) end)
    b:Show()
  end
  for i = #(it.choices or {}) + 1, #m.items do m.items[i]:Hide() end
  m:SetSize(188, 8 + 18 * #(it.choices or {}))
  m:ClearAllPoints()
  m:SetPoint("TOPLEFT", row.button, "BOTTOMLEFT", 0, -2)
  m._row = row
  m:Show()
  return m
end
local function DropRow(d, it)
  local r = NewRow(d)
  RowLabel(r, it)
  if r.EnableMouse then r:EnableMouse(true) end
  Tip(r, it)
  r.it = it
  local width = EM.DROP_W
  local ok, b = pcall(CreateFrame, "DropdownButton", nil, r, "WowStyle1DropdownTemplate")
  if ok and b and b.SetupMenu then
    b._osrsOwn = true
    b:SetWidth(width)
    b:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    r.button, r.native = b, true
    b:SetupMenu(function(_, root)
      for _, c in ipairs(it.choices or {}) do
        root:CreateRadio(ChoiceText(c), function() return O().Get(it.key) == c[1] end, function() EM.Set(it.key, c[1]) end)
      end
    end)
    function r:Refresh() self.value = O().Get(it.key) if self.button.GenerateMenu then self.button:GenerateMenu() end end
    return r
  end
  b = CreateFrame("Button", nil, r)
  b._osrsOwn = true
  b:SetSize(width, 22)
  b:SetPoint("RIGHT", r, "RIGHT", 0, 0)
  if ns.Skin and ns.Skin.Host then local h = ns.Skin.Host(b) ns.Skin.Paint(h, 0.6) end
  b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.fs:SetPoint("LEFT", b, "LEFT", 8, 0)
  b.fs:SetPoint("RIGHT", b, "RIGHT", -18, 0)
  if b.fs.SetJustifyH then b.fs:SetJustifyH("LEFT") end
  b.arrow = b:CreateTexture(nil, "OVERLAY")
  b.arrow:SetSize(14, 14)
  b.arrow:SetPoint("RIGHT", b, "RIGHT", -4, 0)
  pcall(b.arrow.SetTexture, b.arrow, "Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
  r.button = b
  b:SetScript("OnClick", function() if EM.menu and EM.menu:IsShown() and EM.menu._row == r then EM.menu:Hide() else EM.Menu(r) end end)
  function r:Refresh() self.value = O().Get(it.key) self.button.fs:SetText(Label(it, self.value)) end
  return r
end
local function CheckRow(d, it)
  local r = NewRow(d)
  local ok, c = pcall(CreateFrame, "CheckButton", nil, r, "UICheckButtonTemplate")
  if not (ok and c) then c = CreateFrame("CheckButton", nil, r) end
  c._osrsOwn = true
  c:SetSize(28, 28)
  c:SetPoint("RIGHT", r, "RIGHT", 3, 0)
  RowLabel(r, it)
  r.label:SetWidth(EM.W - 2 * EM.PAD - 32)
  Tip(c, it)
  r.check, r.it = c, it
  c:SetScript("OnClick", function(self) EM.Set(it.key, self:GetChecked() and true or false) end)
  function r:Refresh() self.value = O().Get(it.key) and true or false self.check:SetChecked(self.value) end
  return r
end

-- cadre du dialogue du jeu ; repli : les mêmes textures de boîte de dialogue
local function DialogBorder(d)
  local ok, b = pcall(CreateFrame, "Frame", nil, d, "DialogBorderTranslucentTemplate")
  if ok and b then EM.borderKind = "DialogBorderTranslucentTemplate" return b end
  EM.borderKind = "repli"
  ok, b = pcall(CreateFrame, "Frame", nil, d, "BackdropTemplate")
  if not (ok and b) then return nil end
  b:SetAllPoints(d)
  if b.SetFrameLevel and d.GetFrameLevel then pcall(b.SetFrameLevel, b, d:GetFrameLevel()) end
  if b.SetBackdrop then
    pcall(b.SetBackdrop, b, { bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
  end
  return b
end

function EM.BuildDialog()
  if EM.dialog then return EM.dialog end
  local o = O()
  if not o then return nil end
  local d = CreateFrame("Frame", "DropamineEditDialog", UIParent)
  d._osrsOwn = true
  if d.SetFrameStrata then d:SetFrameStrata("DIALOG") end
  pcall(d.SetFrameLevel, d, 200)
  d:SetSize(EM.W, 200)
  if d.EnableMouse then d:EnableMouse(true) end
  if d.SetClampedToScreen then d:SetClampedToScreen(true) end
  -- glissable par son titre ou son cadre
  if d.SetMovable then d:SetMovable(true) end
  if d.SetDontSavePosition then pcall(d.SetDontSavePosition, d, true) end
  if d.RegisterForDrag then d:RegisterForDrag("LeftButton") end
  d:SetScript("OnDragStart", function(self) if self.StartMoving then self:StartMoving() end end)
  d:SetScript("OnDragStop", function() EM.Dropped() end)
  d.border = DialogBorder(d)
  d.title = d:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  d.title:SetPoint("TOP", d, "TOP", 0, -15)
  d.title:SetText("Dropamine")
  local okC, close = pcall(CreateFrame, "Button", nil, d, "UIPanelCloseButton")
  if okC and close then close:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, 0) close:SetScript("OnClick", function() EM.Deselect() end) d.close = close end
  d.sections, d.rows = {}, {}
  for si, sec in ipairs(EM.Sections()) do
    local h = CreateFrame("Button", nil, d)
    h._osrsOwn = true
    h:SetSize(EM.W - 2 * EM.PAD, EM.HEAD_H)
    h.fs = h:CreateFontString(nil, "OVERLAY", "GameFontNormal")      -- en-tête jaune, centré
    h.fs:SetPoint("CENTER", h, "CENTER", 0, -4)
    h.fs:SetTextColor(EM.YELLOW[1], EM.YELLOW[2], EM.YELLOW[3])
    h.div = h:CreateTexture(nil, "ARTWORK")
    h.div:SetPoint("TOP", h, "TOP", 0, 4)
    h.div:SetSize(EM.W - 2 * EM.PAD, 16)
    pcall(h.div.SetTexture, h.div, "Interface\\FriendsFrame\\UI-FriendsFrame-OnlineDivider")
    h.sec = sec
    h:SetScript("OnClick", function() EM.ToggleSection(sec.id) end)
    local rows = {}
    for _, it in ipairs(sec.items) do
      local r = (it.type == "slider" and SliderRow(d, it)) or (it.type == "radio" and DropRow(d, it)) or (it.type == "check" and CheckRow(d, it)) or nil
      if r then rows[#rows + 1] = r d.rows[it.key] = r end
    end
    d.sections[si] = { head = h, rows = rows, title = sec.title, id = sec.id }
  end
  -- ligne au-dessus des boutons
  d.footDiv = d:CreateTexture(nil, "ARTWORK")
  d.footDiv:SetSize(EM.W - 2 * EM.PAD, 16)
  pcall(d.footDiv.SetTexture, d.footDiv, "Interface\\FriendsFrame\\UI-FriendsFrame-OnlineDivider")
  d.full = Btn(d, Tr["Paramètres complets"], EM.W - 2 * EM.PAD, 22)
  d.full:SetScript("OnClick", function() EM.Deselect() EM.OpenFull() end)
  d.reset = Btn(d, Tr[o.SECTION_RESET or "Réinitialiser"], EM.W - 2 * EM.PAD, 22)
  Tip(d.reset, { label = o.SECTION_RESET or "Réinitialiser", help = "Remet les réglages rapides ci-dessus à leur valeur d'origine" })
  d.reset:SetScript("OnClick", function(self) EM.ResetClick(self) end)
  d.home = Btn(d, Tr["Position par défaut"], EM.W - 2 * EM.PAD, 22)
  d.home:SetScript("OnClick", function() if UI.ResetPositions then pcall(UI.ResetPositions, UI) end end)
  d:Hide()
  EM.dialog = d
  EM.Relayout()
  return d
end
local function BtnText(b, t) if b.SetText then b:SetText(t) end if b.fs then b.fs:SetText(t) end end
-- 3.6.0 : comme « Réinitialiser » d'une section des réglages 2.0 : deux clics,
-- et seulement les réglages montrés ici (avant : TOUT le panneau d'options).
function EM.ResetClick(b)
  local o = O()
  local txt, conf = Tr[o.SECTION_RESET or "Réinitialiser"], Tr[o.SECTION_RESET_CONFIRM or "Confirmer ?"]
  if not EM._resetArmed then
    EM._resetArmed = true
    BtnText(b, conf)
    After(4, function() if EM._resetArmed then EM._resetArmed = nil BtnText(b, txt) end end)
    return "armed"
  end
  EM._resetArmed = nil
  BtnText(b, txt)
  local n = 0
  o._syncing = true
  for _, sec in ipairs(EM.Sections()) do
    for _, it in ipairs(sec.items) do
      if it.default ~= nil and not it.noReset and pcall(o.Set, it.key, it.default) then n = n + 1 end
    end
  end
  o._syncing = false
  if o.panel and o.Sync then pcall(o.Sync) end
  if o.OnLiveChange then pcall(o.OnLiveChange, "theme") end
  EM.Sync()
  return n
end

-- un clic ouvre la section (les autres se replient) ; un clic sur la section ouverte la replie
function EM.ToggleSection(id)
  EM.open = (EM.open ~= id) and id or nil
  if EM.menu then EM.menu:Hide() end
  EM.Relayout()
end
function EM.Relayout()
  local d = EM.dialog
  if not d then return end
  local y = -44
  for _, s in ipairs(d.sections) do
    local c = EM.open ~= s.id
    s.head:ClearAllPoints()
    s.head:SetPoint("TOPLEFT", d, "TOPLEFT", EM.PAD, y)
    s.head.fs:SetText(Tr[s.title] .. (c and EM.ARROW_DOWN or EM.ARROW_UP))
    y = y - EM.HEAD_H
    for _, r in ipairs(s.rows) do
      if c then r:Hide() else
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", d, "TOPLEFT", EM.PAD, y)
        r:Show()
        y = y - EM.ROW_H
      end
    end
  end
  y = y - 4
  d.footDiv:ClearAllPoints()
  d.footDiv:SetPoint("TOPLEFT", d, "TOPLEFT", EM.PAD, y)
  y = y - 14
  for _, b in ipairs({ d.full, d.reset, d.home }) do
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", d, "TOPLEFT", EM.PAD, y)
    y = y - 27
  end
  d:SetHeight(-y + EM.PAD - 4)
  EM.height = -y + EM.PAD - 4
end

function EM.Sync()
  local d = EM.dialog
  if not d then return end
  for _, r in pairs(d.rows) do if r.Refresh then pcall(r.Refresh, r) end end
end

-- 3.19.0 : la fenêtre est libre. À la première ouverture elle se pose à côté du panneau, puis elle reste
-- là (ou là où on la glisse) : elle ne suit plus le panneau quand il bouge ou change de taille.
local function SetAt(d, x, top)
  d:ClearAllPoints()
  d:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, top)
end
local function Remember(x, top)
  if ns.db and ns.db.ui then ns.db.ui.editPos = { x = x, y = top } end
end
-- position mémorisée ramenée à l'écran actuel (la valeur gardée n'est pas modifiée)
function EM.SavedPlace()
  local p = ns.db and ns.db.ui and ns.db.ui.editPos
  local x, y = p and N(p.x), p and N(p.y)
  if not (x and y) then return nil end
  local sw = UIParent and UIParent.GetWidth and N(UIParent:GetWidth())
  local sh = UIParent and UIParent.GetHeight and N(UIParent:GetHeight())
  if sw then x = math.max(0, math.min(x, sw - EM.W)) end
  if sh then y = math.min(sh, math.max(y, math.min(sh, EM.height or 0))) end
  return x, y
end
function EM.Place()
  local d, f = EM.dialog, Panel()
  if not d then return end
  local sx, sy = EM.SavedPlace()
  if sx then EM.side = "libre" SetAt(d, sx, sy) return end
  if not f then return end
  local k = 1
  local es = f.GetEffectiveScale and N(f:GetEffectiveScale())
  local us = UIParent and UIParent.GetEffectiveScale and N(UIParent:GetEffectiveScale())
  if es and us and us > 0 then k = es / us end
  local l, r, t = f.GetLeft and N(f:GetLeft()), f.GetRight and N(f:GetRight()), f.GetTop and N(f:GetTop())
  local sw = UIParent and UIParent.GetWidth and N(UIParent:GetWidth()) or 1920
  EM.side = (r and r * k + 8 + EM.W > sw) and "gauche" or "droite"
  if l and r and t then
    local x = math.max(0, (EM.side == "gauche") and (l * k - 8 - EM.W) or (r * k + 8))
    SetAt(d, x, t * k)
    Remember(x, t * k)
  else   -- panneau pas encore placé : au centre, sans rien mémoriser
    d:ClearAllPoints()
    d:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
  end
end
-- fin d'un glisser de la fenêtre : la place choisie est mémorisée
function EM.Dropped()
  local d = EM.dialog
  if not d then return end
  if d.StopMovingOrSizing then pcall(d.StopMovingOrSizing, d) end
  local x, top = d.GetLeft and N(d:GetLeft()), d.GetTop and N(d:GetTop())
  if not (x and top) then return end
  Remember(x, top)
  SetAt(d, x, top)
end

function EM.OpenDialog()
  local d = EM.BuildDialog()
  if not d then return nil end
  EM.Sync()
  EM.Place()
  d:Show()
  return d
end

------------------------------------------------------------------------------
-- /drop edit (repli sans API du mode édition, ou à la demande)
------------------------------------------------------------------------------
ns.SlashExt = ns.SlashExt or {}
ns.SlashExt.edit = function()
  if InCombat() then Say(Tr["en combat : réessaie après le combat."]) return end
  if EM.active then EM.Exit() Say(Tr["mode édition du panneau : fermé"])
  else EM.Enter("/drop edit") EM.Select() Say(Tr["mode édition du panneau : clic sur le panneau = réglages, glisser = déplacer (/drop edit pour fermer)"]) end
end
ns.SlashExt["edition"] = ns.SlashExt.edit
ns.SlashExt["édition"] = ns.SlashExt.edit
ns.HelpExt = ns.HelpExt or {}
ns.HelpExt[#ns.HelpExt + 1] = "/drop edit : calque d'édition + fenêtre de réglages rapides (s'ouvre aussi avec le mode édition du jeu)"

ns.DebugExt = ns.DebugExt or {}
ns.DebugExt[#ns.DebugExt + 1] = function()
  EM.Sections()
  return { string.format("— Mode édition (3.3.13) — %s ; calque %s ; SelectSystem %s ; entrées %d, réglages %d ; clés périmées : %s",
    EM.active and ("actif (" .. tostring(EM.how) .. ")") or "inactif", tostring(EM.overlayKind or "pas encore créé"),
    EM._selHooked and "suivi" or "absent", EM.stats.enter, EM.stats.sets, (#(EM.stale or {}) > 0) and table.concat(EM.stale, ", ") or "aucune") }
end
