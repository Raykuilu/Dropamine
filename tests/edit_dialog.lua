-- Fenêtre du mode édition (3.19.0), aspect de la boîte du jeu : cadre natif, une seule section ouverte,
-- curseurs et menus natifs (ou repli aux mêmes textures), boutons rouges empilés.
-- Usage, depuis la racine de l'addon : lua tests/edit_dialog.lua   (code de retour 1 en cas d'échec)
_G.unpack = _G.unpack or table.unpack
local fail = 0
local function check(ok, what) if not ok then fail = fail + 1 print("ÉCHEC :", what) end end

local function run(native)
  local made = {}
  local function widget(kind, parent, template)
    local f = { kind = kind, parent = parent, template = template, shown = true, scripts = {}, w = 0, h = 0 }
    local methods = {
      Show = function(s) s.shown = true end, Hide = function(s) s.shown = false end, IsShown = function(s) return s.shown end,
      SetScript = function(s, n, fn) s.scripts[n] = fn end, HookScript = function(s, n, fn) s.hooks = rawget(s, "hooks") or {} s.hooks[n] = fn end, GetScript = function(s, n) return s.scripts[n] end,
      SetSize = function(s, w, h) s.w, s.h = w, h end, SetWidth = function(s, w) s.w = w end, SetHeight = function(s, h) s.h = h end,
      SetPoint = function(s, ...) s.point = { ... } end, ClearAllPoints = function(s) s.point = nil end,
      SetText = function(s, t) s.text = t end, GetText = function(s) return s.text end,
      SetValue = function(s, v) s.value = v if s.cb then s.cb(s.owner, v) end end, SetChecked = function(s, v) s.checked = v end,
      CreateFontString = function(s, _, _, font) local fs = widget("FontString", s, font) return fs end,
      CreateTexture = function(s) return widget("Texture", s) end,
      SetTexture = function(s, t) s.texture = t end, GetFrameLevel = function() return 1 end,
      SetFrameStrata = function(s, v) s.strata = v end, SetFrameLevel = function(s, v) s.level = v end,
      SetAllPoints = function(s, o) s.allPoints = o end, EnableMouse = function(s, v) s.mouse = v end,
      SetMovable = function(s, v) s.movable = v end, RegisterForDrag = function(s, v) s.drag = v end,
      ShowHighlighted = function(s) s.shown = true end,
    }
    if template == "MinimalSliderWithSteppersTemplate" then
      methods.Init = function(s, v, min, max, steps) s.value, s.min, s.max, s.steps = v, min, max, steps end
      methods.RegisterCallback = function(s, _, fn, owner) s.cb, s.owner = fn, owner end
      f.Slider = widget("Slider", f)
    end
    if template == "WowStyle1DropdownTemplate" then
      methods.SetupMenu = function(s, fn) s.menu = fn end
      methods.GenerateMenu = function() end
    end
    return setmetatable(f, { __index = function(_, k) return methods[k] or (k:match("^[SERC]%a+$") and function() end) or nil end })
  end
  local modern = { MinimalSliderWithSteppersTemplate = true, WowStyle1DropdownTemplate = true, DialogBorderTranslucentTemplate = true }
  _G.CreateFrame = function(kind, _, parent, template)
    if not native and modern[template] then error("modèle absent : " .. template) end
    local f = widget(kind, parent, template)
    made[#made + 1] = f
    return f
  end
  _G.UIParent = widget("Frame")
  _G.GameTooltip, _G.C_Timer = nil, nil
  local values = { scale = 100, opacity = 90, cols = 3, theme = "a", dropDir = "haut", notifMode = "dessus", quietMode = "off" }
  local items = {
    theme = { type = "radio", choices = { { "a", "A (bord)" }, { "b", "B" } } }, cols = { type = "radio", choices = { { 3, "3 colonnes" }, { 5, "5 colonnes" } } },
    scale = { type = "slider", min = 60, max = 160, step = 5, default = 100 }, opacity = { type = "slider", min = 20, max = 100, step = 5, default = 90 },
    showTotal = { type = "check" }, dropsEnabled = { type = "check" }, notifMode = { type = "radio", choices = { { "dessus", "Dessus" } } },
    dropDir = { type = "radio", choices = { { "haut", "Haut" } } }, quietMode = { type = "radio", choices = { { "off", "Non" } } },
    gatherAlerts = { type = "check" }, activity = { type = "check" }, tipCompact = { type = "check" }, scannerIcons = { type = "check" },
    pvp = { type = "check" }, pvpMarks = { type = "check" },
  }
  for k, it in pairs(items) do it.key, it.label = k, k end
  local sets = {}
  local ns = { L = setmetatable({}, { __index = function(_, k) return k end }), UI = {}, Window = {},
    Options = { SECTIONS = { { id = "display", title = "Affichage" }, { id = "notif", title = "Toasts" }, { id = "prof", title = "Métiers" }, { id = "advanced", title = "Avancé" } },
      Find = function(k) return items[k] end, Get = function(k) return values[k] end,
      Set = function(k, v) values[k] = v sets[#sets + 1] = k end } }
  assert(loadfile("EditMode.lua"))("Dropamine", ns)
  local EM = ns.EditMode
  EM._win, EM._ns = ns.Window, ns
  local d = assert(EM.BuildDialog())
  EM.Sync()
  return EM, d, values, sets
end

for _, native in ipairs({ true, false }) do
  local what = native and "natif" or "repli"
  local EM, d, values = run(native)
  check(#d.sections == 4, what .. " : 4 sections")
  local function openCount()
    local n, id = 0, nil
    for _, s in ipairs(d.sections) do if s.rows[1].shown then n, id = n + 1, s.id end end
    return n, id
  end
  local n, id = openCount()
  check(n == 1 and id == "display", what .. " : seule la première section ouverte par défaut")
  check(d.sections[1].head.fs.text:find("editmode-up-arrow", 1, true) and d.sections[2].head.fs.text:find("editmode-down-arrow", 1, true), what .. " : flèches ▲ / ▼")
  check(d.sections[1].head.fs.point[1] == "CENTER", what .. " : titre de section centré")
  local short = d.h
  d.sections[2].head.scripts.OnClick()
  n, id = openCount()
  check(n == 1 and id == "notif", what .. " : ouvrir une section replie l'autre")
  d.sections[2].head.scripts.OnClick()
  check(openCount() == 0 and d.h < short, what .. " : la section ouverte se replie")
  check(short <= 440, what .. " : fenêtre courte (" .. tostring(short) .. ")")
  check(d.full.template == "UIPanelButtonTemplate" and d.reset.template == "UIPanelButtonTemplate" and d.home.template == "UIPanelButtonTemplate", what .. " : boutons rouges du jeu")
  check(d.full.point[5] > d.reset.point[5] and d.reset.point[5] > d.home.point[5], what .. " : boutons empilés en bas")
  check(d.close and d.close.template == "UIPanelCloseButton", what .. " : croix de fermeture")
  check(d.title.text == "Dropamine" and d.title.point[1] == "TOP", what .. " : titre centré")
  local row = d.rows.scale
  check(row.box.text == "100" and row.box.template == "InputBoxTemplate", what .. " : case de valeur")
  if native then
    check(d.border.template == "DialogBorderTranslucentTemplate", "cadre du dialogue natif")
    check(row.native and row.slider.steps == 20, "curseur natif, 20 crans")
    row.slider:SetValue(120)
    check(values.scale == 120 and row.box.text == "120", "curseur natif : réglage appliqué")
    local radios = {}
    d.rows.theme.button.menu(nil, { CreateRadio = function(_, text, _, pick) radios[#radios + 1] = { text, pick } end })
    check(#radios == 2 and radios[1][1] == "A", "menu natif : les deux choix, libellés courts")
    radios[2][2]()
    check(values.theme == "b", "menu natif : choix appliqué")
  else
    check(EM.borderKind == "repli" and d.border.template == "BackdropTemplate", "repli : cadre aux textures de dialogue")
    row.right.scripts.OnClick()
    check(values.scale == 105, "repli : ▶ avance d'un cran")
    check(d.rows.theme.button.scripts.OnClick ~= nil, "repli : menu à nous")
  end
end

-- fenêtre libre : à côté du panneau la première fois, puis elle reste là ; glissable, position mémorisée
for _, native in ipairs({ true, false }) do
  local what = native and "natif" or "repli"
  local EM, d = run(native)
  local db = { ui = {} }
  EM._ns.db = db
  _G.UIParent.GetWidth, _G.UIParent.GetHeight = function() return 1920 end, function() return 1080 end
  local box = { l = 400, r = 600, t = 700 }
  EM._win.frame = { GetLeft = function() return box.l end, GetRight = function() return box.r end, GetTop = function() return box.t end }
  EM.OpenDialog()
  local function pos() return d.point and table.concat({ d.point[4], d.point[5] }, " ") end
  check(pos() == "608 700", what .. " : première ouverture à droite du panneau")
  check(d.movable == true and d.drag == "LeftButton" and d.scripts.OnDragStart and d.scripts.OnDragStop, what .. " : fenêtre glissable")
  box.r, box.t = 900, 900   -- le panneau grandit ou bouge
  for _, key in ipairs({ "scale", "opacity" }) do
    local row = d.rows[key]
    local thumb = native and row.slider.Slider or row.slider
    thumb.hooks.OnMouseDown()
    EM.Set(key, row.value + row.it.step)
    thumb.hooks.OnMouseUp()
    check(pos() == "608 700", what .. " : " .. key .. " changé, la fenêtre ne suit pas")
  end
  rawset(d, "GetLeft", function() return 1200 end)
  rawset(d, "GetTop", function() return 800 end)
  d.scripts.OnDragStop(d)
  check(db.ui.editPos.x == 1200 and db.ui.editPos.y == 800 and pos() == "1200 800", what .. " : place choisie mémorisée")
  d:Hide()
  EM.OpenDialog()
  check(pos() == "1200 800", what .. " : rouverte au même endroit")
  _G.UIParent.GetWidth = function() return 1000 end
  EM.OpenDialog()
  check(pos() == "680 800" and db.ui.editPos.x == 1200, what .. " : écran réduit, ramenée à l'écran sans perdre la valeur")
end

-- calque d'édition : au-dessus des cases et des boutons de métier, sous la fenêtre ; clics des cases coupés
do
  local EM, d = run(true)
  local panel = _G.CreateFrame("Frame")
  EM._win.frame = panel
  local hidden = 0
  EM._ns.CraftOpen = { tileBtn = { Hide = function() hidden = hidden + 1 end } }
  EM._ns.PvPTab = { btn = { Hide = function() hidden = hidden + 1 end } }
  EM.Enter("test")
  local s = EM.overlay
  check(s.strata == "DIALOG" and s.level == 150 and s.level > 80 and s.level < 200, "calque au-dessus des cases et des boutons de métier, sous la fenêtre")
  check(s.allPoints == panel and s.mouse == true and s.shown, "calque sur tout le panneau, souris activée")
  check(hidden == 2, "boutons sécurisés des cases retirés")
  check(EM.active, "mode édition actif")

  local function read(p) local f = assert(io.open(p, "rb")) local x = f:read("*a"):gsub("\r", "") f:close() return x end
  local done = {}
  local function rec(name) return function() done[#done + 1] = name end end
  local onClick = assert(read("View.lua"):match("\n(local function OnClick%(self, button%).-\nend)\n"))
  local ns = { EditMode = { active = true }, SkillUp = { OnAltClick = rec("alt") }, Needle = { target = true, Clear = rec("fleche") },
    QoL = { ShareTile = rec("partage") }, Opt = function() return true end }
  local env = setmetatable({ ns = ns, UI = { PromptGoal = rec("objectif"), CycleGoal = rec("cycle"), SelectTile = rec("ouvrir") },
    IsAltKeyDown = function() return env_alt end, IsShiftKeyDown = function() return env_shift end }, { __index = _G })
  local click = assert(load(onClick .. "\nreturn OnClick", "view", "t", env))()
  local tile = { data = { id = "cooking" } }
  for _, mods in ipairs({ { false, false }, { true, false }, { false, true } }) do
    env_alt, env_shift = mods[1], mods[2]
    click(tile, "LeftButton") click(tile, "RightButton")
  end
  check(#done == 0, "mode édition : clic, clic droit, Alt+clic, Maj+clic sans effet (" .. table.concat(done, ",") .. ")")
  ns.EditMode.active = nil
  env_alt, env_shift = false, false
  click(tile, "RightButton")
  check(done[1] == "objectif", "hors mode édition : le clic droit ouvre l'objectif")
  local bar = assert(read("Wide.lua"):match("\nfunction Wd%.OnBarClick%(self, button%)\n(.-)\n"))
  check(bar:find("EditMode.active", 1, true), "barre du total coupée en mode édition")
end

-- glisser Taille : une application par image, la valeur du curseur n'est pas réécrite sous la souris
for _, native in ipairs({ true, false }) do
  local what = native and "natif" or "repli"
  local EM, d, values, sets = run(native)
  local frameQueue = {}
  local row = d.rows.scale
  local thumb = native and row.slider.Slider or row.slider
  local written = 0
  local slider = row.slider
  local realSet = slider.SetValue
  _G.C_Timer = { After = function(_, fn) frameQueue[#frameQueue + 1] = fn end }
  assert(loadfile("EditMode.lua"))   -- (le fichier se recharge sans erreur avec C_Timer)
  rawset(slider, "SetValue", function(...) written = written + 1 return realSet(...) end)
  local function drag(v)
    if native then slider.cb(slider.owner, v) else slider.scripts.OnValueChanged(slider, v) end
  end
  thumb.hooks.OnMouseDown()
  local n = #sets
  drag(110) drag(115) drag(120)
  check(#sets == n, what .. " : rien d'appliqué avant l'image suivante")
  local q = frameQueue frameQueue = {} for _, fn in ipairs(q) do fn() end
  check(#sets == n + 1 and values.scale == 120, what .. " : une seule application, la dernière valeur")
  check(written == 0, what .. " : valeur du curseur non réécrite pendant le glisser")
  thumb.hooks.OnMouseUp()
  q = frameQueue frameQueue = {} for _, fn in ipairs(q) do fn() end
  check(written == 1, what .. " : valeur relue au relâchement")
  _G.C_Timer = nil
end

-- le calque reste au-dessus même quand le panneau réapplique sa strate (qui écrase celle des enfants)
do
  local EM = run(true)
  EM._win.frame = _G.CreateFrame("Frame")
  EM.Enter("test")
  EM.overlay.strata, EM.overlay.level = "HIGH", 21
  EM.Set("opacity", 80)
  check(EM.overlay.strata == "DIALOG" and EM.overlay.level == 150, "calque remonté après un réglage")
  EM.overlay.strata = "HIGH"
  EM.Select()
  check(EM.overlay.strata == "DIALOG", "calque remonté à la sélection")
end

-- toast d'aperçu : sans texte, sans poignée, sous le calque du mode édition
do
  local f = assert(io.open("UI.lua", "rb")) local src = f:read("*a"):gsub("\r", "") f:close()
  local from = assert(src:find("\nlocal function CoverPreview(ui, toast)", 1, true))
  local to = assert(src:find("\nfunction UI:EnterEditMode()", from, true))
  local handle = { shown = true } handle.Hide = function() handle.shown = false end
  local covered, spawned, hidden
  local toast = { Show = function() end, Hide = function() end }
  local U = { dropsFrame = { handle = handle }, SpawnDrop = function(_, _, title, sub, _, _, _, opts) spawned = { title, sub, opts } return toast end }
  local EMstub = { ToastOverlay = function(d, t) covered = { d, t } end, HideToastOverlay = function() hidden = true end }
  local env = setmetatable({ UI = U, ns = { EditMode = EMstub } }, { __index = _G })
  assert(load(src:sub(from, to), "ui", "t", env))()
  U:ShowEditPreview()
  check(spawned[1] == "" and spawned[2] == "" and not spawned[3].hint and spawned[3].force, "aperçu sans texte")
  check(covered[1] == U.dropsFrame and covered[2] == toast and not handle.shown, "calque posé sur le toast, poignée cachée")
  U:HideEditPreview()
  check(hidden, "calque retiré avec l'aperçu")
end

-- calque du toast : même modèle, couvre tout le toast, bleu puis jaune, glissable
do
  local EM = run(true)
  EM._win.frame = _G.CreateFrame("Frame")
  EM.Enter("test")
  local moved = {}
  local holder = _G.CreateFrame("Frame")
  holder:SetScript("OnDragStart", function() moved[#moved + 1] = "start" end)
  holder:SetScript("OnDragStop", function() moved[#moved + 1] = "stop" end)
  rawset(holder, "GetScript", function(h, n) return h.scripts[n] end)
  local toast = _G.CreateFrame("Frame")
  local s = EM.ToastOverlay(holder, toast)
  check(s.template == EM.overlay.template and s.allPoints == toast, "même calque que le panneau, sur tout le toast")
  check(s.label.template == "GameFontHighlightHuge" and s.label.text == "Toasts Dropamine" and s.label.point[1] == "CENTER", "nom centré")
  check(s.strata == "DIALOG" and s.level == 150, "au-dessus des textes du toast")
  check(s.mouse == true and s.drag == "LeftButton", "glissable")
  s.scripts.OnDragStart(s) s.scripts.OnDragStop(s)
  check(table.concat(moved, " ") == "start stop", "le glisser déplace le cadre des notifications")
  local state
  rawset(s, "ShowHighlighted", function() state = "bleu" end)
  rawset(s, "ShowSelected", function() state = "jaune" end)
  rawset(s, "IsShown", function() return true end)
  s.scripts.OnMouseDown(s)
  check(state == "jaune", "sélectionné : jaune")
  EM.Select()
  check(state == "bleu", "panneau sélectionné : le toast repasse en bleu")
end

-- un seul « Dropamine », grand et centré, calque survolé ou sélectionné : le modèle du jeu n'a rien à écrire
do
  local EM = run(true)
  EM._win.frame = _G.CreateFrame("Frame")
  EM.Enter("test")
  local s = EM.overlay
  check(s.label.template == "GameFontHighlightHuge" and s.label.text == "Dropamine" and s.label.point[1] == "CENTER" and s.label.shown, "grand texte centré sans clic")
  check(s.system.GetSystemName() == "", "le modèle du jeu n'écrit aucun nom")
  local alpha = 1
  rawset(s, "Label", { SetAlpha = function(_, v) alpha = v end })
  EM.Select()
  check(alpha == 0 and s.label.shown, "sélectionné : toujours un seul texte, le nôtre")
end

if fail > 0 then os.exit(1) end
print("edit_dialog : OK")
