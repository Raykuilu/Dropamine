-- Fenêtre du mode édition (3.18.1), aspect de la boîte du jeu : cadre natif, une seule section ouverte,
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
      SetScript = function(s, n, fn) s.scripts[n] = fn end, GetScript = function(s, n) return s.scripts[n] end,
      SetSize = function(s, w, h) s.w, s.h = w, h end, SetWidth = function(s, w) s.w = w end, SetHeight = function(s, h) s.h = h end,
      SetPoint = function(s, ...) s.point = { ... } end, ClearAllPoints = function(s) s.point = nil end,
      SetText = function(s, t) s.text = t end, GetText = function(s) return s.text end,
      SetValue = function(s, v) s.value = v if s.cb then s.cb(s.owner, v) end end, SetChecked = function(s, v) s.checked = v end,
      CreateFontString = function(s, _, _, font) local fs = widget("FontString", s, font) return fs end,
      CreateTexture = function(s) return widget("Texture", s) end,
      SetTexture = function(s, t) s.texture = t end, GetFrameLevel = function() return 1 end,
    }
    if template == "MinimalSliderWithSteppersTemplate" then
      methods.Init = function(s, v, min, max, steps) s.value, s.min, s.max, s.steps = v, min, max, steps end
      methods.RegisterCallback = function(s, _, fn, owner) s.cb, s.owner = fn, owner end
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
    theme = { type = "radio", choices = { { "a", "A" }, { "b", "B" } } }, cols = { type = "slider", min = 1, max = 6, step = 1, default = 3 },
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
  check(short < 460, what .. " : fenêtre courte (" .. tostring(short) .. ")")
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
    check(#radios == 2, "menu natif : les deux choix")
    radios[2][2]()
    check(values.theme == "b", "menu natif : choix appliqué")
  else
    check(EM.borderKind == "repli" and d.border.template == "BackdropTemplate", "repli : cadre aux textures de dialogue")
    row.right.scripts.OnClick()
    check(values.scale == 105, "repli : ▶ avance d'un cran")
    check(d.rows.theme.button.scripts.OnClick ~= nil, "repli : menu à nous")
  end
end

if fail > 0 then os.exit(1) end
print("edit_dialog : OK")
