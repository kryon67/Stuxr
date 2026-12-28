--[[
   ███████╗████████╗██╗   ██╗██╗  ██╗
   ██╔════╝╚══██╔══╝██║   ██║╚██╗██╔╝
   ███████╗   ██║   ██║   ██║ ╚███╔╝
   ╚════██║   ██║   ██║   ██║ ██╔██╗
   ███████║   ██║   ╚██████╔╝██╔╝ ██╗
   ╚══════╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝
   Stux UI  ·  v2.1.1  ·  Roblox UI Library
]]

local Stux = {
	Version = "2.2.0",
	Options = {},
	Themes = {},
	Window = nil,
}

----------------------------------------------------------------------
-- Services
----------------------------------------------------------------------
do -- evita ventanas duplicadas si el script se ejecuta dos veces
	local ok, env = pcall(function() return getgenv() end)
	if ok and type(env) == "table" and type(env.__StuxPrev) == "table" then
		pcall(function() if env.__StuxPrev.Window then env.__StuxPrev.Window:Destroy() end end)
		pcall(function() env.__StuxPrev.Gui:Destroy() end)
	end
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local IsMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
-- Factor para tus propios billboards/ESP/textos: Stux.MobileFactor (0.7 en celular, 1 en PC)
Stux.IsMobile = IsMobile
Stux.MobileFactor = IsMobile and 0.7 or 1
function Stux.Scaled(n) return n * Stux.MobileFactor end
local MB1 = Enum.UserInputType.MouseButton1
local TOUCH = Enum.UserInputType.Touch
local MOVE = Enum.UserInputType.MouseMovement

local function isPress(i) return i.UserInputType == MB1 or i.UserInputType == TOUCH end
local function isMove(i) return i.UserInputType == MOVE or i.UserInputType == TOUCH end

----------------------------------------------------------------------
-- Fonts (BuilderSans con respaldo a Gotham)
----------------------------------------------------------------------
local function pickFont(a, b)
	local ok, f = pcall(function() return Enum.Font[a] end)
	if ok and f then return f end
	return Enum.Font[b]
end
local F_REG = pickFont("BuilderSans", "Gotham")
local F_MED = pickFont("BuilderSansMedium", "GothamMedium")
local F_BOLD = pickFont("BuilderSansBold", "GothamBold")
local F_BLACK = pickFont("BuilderSansExtraBold", "GothamBlack")

----------------------------------------------------------------------
-- Themes
----------------------------------------------------------------------
local function hex(h) return Color3.fromHex(h) end
local function toC(x) return typeof(x) == "Color3" and x or hex(x) end

-- Transparencia (T) de cada capa. Solo la ventana principal usa el cristal (Main);
-- los paneles, notificaciones y la steal bar son casi opacos.
local DarkT  = { Main = 0.06, Side = 0.70, Surface = 0.92, Hover = 0.88, Field = 0.55, Stroke = 0.64, StrokeLine = 0.70, Overlay = 0.45 }
local LightT = { Main = 0.06, Side = 0.45, Surface = 0.30, Hover = 0.05, Field = 0.25, Stroke = 0.30, StrokeLine = 0.60, Overlay = 0.55 }

local GREEN, RED, WARN = Color3.fromRGB(64, 220, 120), Color3.fromRGB(230, 80, 90), Color3.fromRGB(240, 190, 70)
local DARK_ON = Color3.fromRGB(6, 16, 20)

local function onAccentFor(c)
	local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
	return lum > 0.55 and DARK_ON or Color3.new(1, 1, 1)
end

local function buildDark(name, bg, a1, a2)
	local white = Color3.new(1, 1, 1)
	local b, c1, c2 = toC(bg), toC(a1), toC(a2)
	local sub = b:Lerp(white, 0.60)
	return {
		Name = name, T = DarkT, Dark = true,
		Background = b, Sidebar = Color3.new(0, 0, 0), Surface = white, Hover = white, Field = Color3.new(0, 0, 0),
		Stroke = b:Lerp(white, 0.2):Lerp(c1, 0.12), Inset = b:Lerp(white, 0.07),
		Text = b:Lerp(white, 0.93), SubText = sub, TextDim = sub,
		Green = GREEN, Red = RED, Warn = WARN,
		Accent = c1, Accent2 = c2, OnAccent = onAccentFor(c1),
	}
end

local function buildLight(name, a1, a2)
	local white = Color3.new(1, 1, 1)
	local c1, c2 = toC(a1), toC(a2)
	return {
		Name = name, T = LightT, Dark = false,
		Background = hex("#F2F5F8"), Sidebar = white, Surface = white, Hover = white, Field = white,
		Stroke = hex("#C3CBD6"), Inset = hex("#E6EBF1"),
		Text = hex("#14181F"), SubText = hex("#5A6472"), TextDim = hex("#5A6472"),
		Green = Color3.fromRGB(30, 170, 90), Red = Color3.fromRGB(210, 60, 70), Warn = Color3.fromRGB(210, 150, 30),
		Accent = c1, Accent2 = c2, OnAccent = onAccentFor(c1),
	}
end

Stux.ThemeOrder = {}
local function addPreset(t)
	Stux.Themes[t.Name] = t
	table.insert(Stux.ThemeOrder, t.Name)
end

-- Principales (los de Stux Hub)
addPreset(buildDark("Stux",    "#070D10", "#40E0D0", "#8C64DC"))
addPreset(buildDark("Zelqyn",  "#090B14", "#38C4FF", "#E240E6"))
addPreset(buildDark("Soul",    "#0D0A15", "#8C64DC", "#FF70C8"))
addPreset(buildDark("Jupiter", "#130E09", "#E2AA68", "#B0683C"))
addPreset(buildDark("Serty",   "#07110C", "#34E880", "#28C8FF"))
-- Extras
addPreset(buildDark("Midnight", "#0C0D14", "#8B7CFF", "#C084FC"))
addPreset(buildDark("Ocean",    "#07111A", "#38BDF8", "#22D3EE"))
addPreset(buildDark("Rose",     "#150B10", "#FB7185", "#F472B6"))
addPreset(buildDark("Emerald",  "#08110D", "#34D399", "#A3E635"))
addPreset(buildLight("Light", "#6366F1", "#8B5CF6"))
-- Personalizable (se edita en Settings o con Stux:SetCustom)
Stux.Custom = { Background = hex("#070D10"), Accent = hex("#40E0D0"), Accent2 = hex("#8C64DC") }
addPreset(buildDark("Custom", Stux.Custom.Background, Stux.Custom.Accent, Stux.Custom.Accent2))
-- Holiday: rojo y verde navidenos. No aparece en el desplegable, lo activa el toggle "Holiday" de Settings
do
	local t = buildDark("Holiday", "#100808", "#E63946", "#2EC46A")
	t.Stroke = hex("#3A1D1F")
	Stux.Themes.Holiday = t
end

-- Stux.Theme es una tabla fija (los scripts la guardan) que siempre refleja el tema activo
Stux.Theme = {}
local function applyTheme(t)
	for k in pairs(Stux.Theme) do Stux.Theme[k] = nil end
	for k, v in pairs(t) do Stux.Theme[k] = v end
end
applyTheme(Stux.Themes.Stux)

-- Capa de vidrio que recibe cada color de fondo con tema
local ROLE_T = { Surface = "Surface", Field = "Field", Hover = "Hover", Stroke = "StrokeLine", Background = "Main", Sidebar = "Side" }

-- Themed objects are kept in STRONG tables. Weak tables lose objects that have no other Lua
-- reference (anonymous frames, strokes, gradients), and those never changed color again.
-- Entries are removed when the instance is destroyed.
local Registry = {}    -- obj -> {prop = colorKey}
local TRegistry = {}   -- obj -> {prop = transparencyKey}
local Gradients = {}   -- gradient -> true (animados)
local Spins = {}       -- gradient -> true (borde de luz que gira despacio)
local Statics = {}     -- gradient -> function(accent, accent2, theme) -> ColorSequence (fijos)
local Refreshers = {}
local tracked = {}

local function track(o)
	if tracked[o] then return end
	tracked[o] = true
	pcall(function()
		local c
		c = o.Destroying:Connect(function()
			Registry[o], TRegistry[o], Gradients[o], Statics[o], Spins[o], tracked[o] = nil, nil, nil, nil, nil, nil
			if c then c:Disconnect() end
		end)
	end)
end

-- Drops entries of instances that no longer have a parent (destroyed)
local function pruneThemed()
	for _, tbl in ipairs({ Registry, TRegistry, Gradients, Statics, Spins }) do
		for o in pairs(tbl) do
			if o.Parent == nil then tbl[o] = nil; tracked[o] = nil end
		end
	end
end

local function Bind(o, prop, key)
	Registry[o] = Registry[o] or {}
	Registry[o][prop] = key
	track(o)
	o[prop] = Stux.Theme[key]
end

local function BindT(o, prop, key)
	TRegistry[o] = TRegistry[o] or {}
	TRegistry[o][prop] = key
	track(o)
	o[prop] = Stux.Theme.T[key]
end

local function AccentSeq(a, b)
	a, b = a or Stux.Theme.Accent, b or Stux.Theme.Accent2
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.5, b), ColorSequenceKeypoint.new(1, a) })
end

local function BindGradient(g)
	Gradients[g] = true
	track(g)
	g.Color = AccentSeq()
	return g
end

-- Degradado fijo Accent -> Accent2 (toggles, sliders, insignias). No gasta nada por frame.
local function SeqAB(a, b) return ColorSequence.new(a, b) end
-- Borde de luz: Accent en una esquina, Accent2 en la opuesta y neutro en medio
local function SeqEdge(a, b)
	local mid = Stux.Theme.Stroke
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.38, mid),
		ColorSequenceKeypoint.new(0.62, mid), ColorSequenceKeypoint.new(1, b),
	})
end
local function BindStatic(g, seq)
	Statics[g] = seq or SeqAB
	track(g)
	g.Color = Statics[g](Stux.Theme.Accent, Stux.Theme.Accent2)
	return g
end

function Stux.Bind(o, prop, key)
	if Stux.Theme[key] ~= nil then Bind(o, prop, key) end
	return o
end

-- degradado animado A-B-A que sigue al theme (para scripts externos)
function Stux.BindGradient(g) return BindGradient(g) end

-- Degradados animados: el patron A-B-A se desplaza en bucle sin saltos
do
	local acc, frame = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + (dt or 0.016)
		local off = Vector2.new(((acc * 0.35) % 2) - 1, 0)
		for g in pairs(Gradients) do
			if g.Parent and g.Enabled ~= false then g.Offset = off end
		end
		local rot = (acc * 24) % 360
		for g in pairs(Spins) do g.Rotation = rot end
	end)
end

local themeToken = 0
function Stux:SetTheme(name, noSave)
	if type(name) == "table" then name = name[1] end
	local t = self.Themes[name]
	if not t then return false end
	local oldA, oldB = Stux.Theme.Accent, Stux.Theme.Accent2
	applyTheme(t)
	pruneThemed()
	-- the first apply (restoring the saved theme) is instant; picks made later glide
	local instant = noSave == true
	local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for o, props in pairs(Registry) do
		for p, key in pairs(props) do
			local v = t[key]
			if v ~= nil then
				if instant or typeof(v) ~= "Color3" then
					pcall(function() o[p] = v end)
				else
					pcall(function() TweenService:Create(o, info, { [p] = v }):Play() end)
				end
			end
		end
	end
	for o, props in pairs(TRegistry) do
		for p, key in pairs(props) do
			pcall(function() o[p] = t.T[key] end)
		end
	end
	-- animated gradients: blend from the old accent pair to the new one
	themeToken = themeToken + 1
	local my = themeToken
	local newA, newB = t.Accent, t.Accent2
	if instant then
		local seq = AccentSeq(newA, newB)
		for g in pairs(Gradients) do pcall(function() g.Color = seq end) end
		for g, fn in pairs(Statics) do pcall(function() g.Color = fn(newA, newB) end) end
	else
		task.spawn(function()
			local t0 = os.clock()
			while themeToken == my do
				local k = math.min((os.clock() - t0) / 0.3, 1)
				local e = 1 - (1 - k) ^ 3
				local ca, cb = oldA:Lerp(newA, e), oldB:Lerp(newB, e)
				local seq = AccentSeq(ca, cb)
				for g in pairs(Gradients) do pcall(function() g.Color = seq end) end
				for g, fn in pairs(Statics) do pcall(function() g.Color = fn(ca, cb) end) end
				if k >= 1 then break end
				RunService.Heartbeat:Wait()
			end
		end)
	end
	for _, fn in ipairs(Refreshers) do pcall(fn) end
	local w = self.Window
	if w then
		for _, fn in ipairs(w._hooks or {}) do pcall(fn, name) end
		if not noSave then
			pcall(w._set, w, "theme", name)
			pcall(w._save, w)
		end
	end
	if self.OnThemeChangeFunction then pcall(self.OnThemeChangeFunction, name) end
	return true
end

function Stux:AddTheme(t)
	t.T = t.T or DarkT
	t.TextDim = t.TextDim or t.SubText
	t.Inset = t.Inset or t.Field
	t.Green, t.Red, t.Warn = t.Green or GREEN, t.Red or RED, t.Warn or WARN
	if not self.Themes[t.Name] then table.insert(self.ThemeOrder, t.Name) end
	self.Themes[t.Name] = t
	return t
end

-- Edita el tema Custom: Stux:SetCustom({ Accent = Color3 o "#hex", Accent2 = ..., Background = ... })
function Stux:SetCustom(o)
	for k, v in pairs(o or {}) do
		if k == "Accent" or k == "Accent2" or k == "Background" then self.Custom[k] = toC(v) end
	end
	self.Themes.Custom = buildDark("Custom", self.Custom.Background, self.Custom.Accent, self.Custom.Accent2)
	if self.Theme.Name == "Custom" then self:SetTheme("Custom") end
end

function Stux:GetThemes() return self.Themes end
function Stux:GetCurrentTheme() return self.Theme.Name end
function Stux:OnThemeChange(fn) self.OnThemeChangeFunction = fn end

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
local function New(class, props, children)
	local o = Instance.new(class)
	local parent
	local themed = props and props.Theme
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		elseif k == "Theme" then
			for p, key in pairs(v) do Bind(o, p, key) end
		else
			o[k] = v
		end
	end
	if themed then
		if class == "UIStroke" and themed.Color == "Stroke" and props.Transparency == nil then
			BindT(o, "Transparency", "Stroke")
		elseif ROLE_T[themed.BackgroundColor3 or ""] and props.BackgroundTransparency == nil then
			BindT(o, "BackgroundTransparency", ROLE_T[themed.BackgroundColor3])
		end
	end
	for _, c in ipairs(children or {}) do c.Parent = o end
	if parent then o.Parent = parent end
	return o
end

local function Tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r or 10) }) end

local function Stroke(key, thick, trans)
	local themed = (key == nil or key == "Stroke")
	return New("UIStroke", {
		Theme = { Color = key or "Stroke" },
		Thickness = thick or 1,
		Transparency = (not themed) and (trans or 0) or nil,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function Pad(t, b, l, r)
	return New("UIPadding", {
		PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or t or 0),
		PaddingLeft = UDim.new(0, l or t or 0), PaddingRight = UDim.new(0, r or l or t or 0),
	})
end

local function List(pad, dir, halign, valign)
	return New("UIListLayout", {
		Padding = UDim.new(0, pad or 0),
		FillDirection = dir or Enum.FillDirection.Vertical,
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = valign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

local function Label(props)
	local p = {
		BackgroundTransparency = 1,
		Font = F_MED,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Theme = { TextColor3 = "Text" },
		RichText = true,
	}
	for k, v in pairs(props) do p[k] = v end
	return New("TextLabel", p)
end

-- Iconos Lucide: nombre -> rbxassetid. Los de la interfaz van incluidos;
-- el resto (1700+) se descargan de Icons.lua del repositorio.
local BuiltinIcons = {
	["x"] = "rbxassetid://110786993356448", ["minus"] = "rbxassetid://118026365011536",
	["search"] = "rbxassetid://121018724060431", ["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-right"] = "rbxassetid://92473583511724", ["check"] = "rbxassetid://93898873302694",
	["lock"] = "rbxassetid://134724289526879", ["settings"] = "rbxassetid://80758916183665",
	["house"] = "rbxassetid://98755624629571", ["user"] = "rbxassetid://81589895647169",
	["zap"] = "rbxassetid://130551565616516", ["move-diagonal-2"] = "rbxassetid://117298577948096",
	["circle-dot"] = "rbxassetid://82947033619201", ["sparkles"] = "rbxassetid://138635884129147",
	["layout-grid"] = "rbxassetid://81344910161871", ["info"] = "rbxassetid://124560466474914",
	["circle-check"] = "rbxassetid://85262178816537", ["circle-x"] = "rbxassetid://76821953846248",
	["triangle-alert"] = "rbxassetid://125920361880643", ["bell"] = "rbxassetid://97392696311902",
}
local IconSet = BuiltinIcons
Stux.IconsUrl = "https://raw.githubusercontent.com/kryon67/Stuxr/main/Icons.lua"

function Stux:SetIcons(t)
	if type(t) == "table" then
		IconSet = setmetatable(t, { __index = BuiltinIcons })
		return true
	end
	return false
end

do
	local ok, set = pcall(function()
		if type(getgenv) == "function" and type(getgenv().StuxIcons) == "table" then return getgenv().StuxIcons end
		return loadstring(game:HttpGet(Stux.IconsUrl))()
	end)
	if ok then Stux:SetIcons(set) else warn("[Stux] No se pudo cargar Icons.lua; se usan solo los iconos incluidos.") end
end

function Stux:GetIcon(name)
	if typeof(name) == "number" then return "rbxassetid://" .. name end
	if typeof(name) ~= "string" then return nil end
	if name:find("rbxasset") then return name end
	return IconSet[name] or IconSet[name:lower()]
end

-- Crea un icono tintado con el tema. Nombre de Lucide, rbxassetid o número.
local function Icon(parent, icon, default, size, colorKey)
	size = size or 16
	local img = New("ImageLabel", {
		BackgroundTransparency = 1, Image = Stux:GetIcon(icon) or Stux:GetIcon(default) or "",
		Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), ScaleType = Enum.ScaleType.Fit,
		Theme = { ImageColor3 = colorKey or "Text" }, Parent = parent,
	})
	return img
end

local WHITE = Color3.new(1, 1, 1)

-- Degradado fijo con los dos acentos del tema
local function AccentGrad(rot, trans)
	local g = New("UIGradient", { Rotation = rot or 0 })
	if trans then g.Transparency = trans end
	return BindStatic(g)
end

-- Borde de luz con los colores del tema
local function EdgeStroke(parent, trans, rot, thick, spin)
	local st = New("UIStroke", {
		Color = WHITE, Thickness = thick or 1.2, Transparency = trans or 0.25,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent,
	})
	local g = BindStatic(New("UIGradient", { Rotation = rot or 40, Parent = st }), SeqEdge)
	if spin then Spins[g] = true end
	return st
end

-- Reflejo de luz de 1 px en el borde superior
local function Sheen(parent, inset, z)
	return New("Frame", {
		Name = "Sheen", Theme = { BackgroundColor3 = "Text" }, BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = z or 3,
		Position = UDim2.fromOffset(inset, 0), Size = UDim2.new(1, -inset * 2, 0, 1), Parent = parent,
	}, { New("UIGradient", { Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.45), NumberSequenceKeypoint.new(1, 1),
	}) }) })
end

-- Capa con el degradado del tema que se enciende o se apaga con BackgroundTransparency
local function LitLayer(parent, radius, rot, trans)
	return New("Frame", {
		Name = "Lit", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = parent,
	}, { Corner(radius), AccentGrad(rot or 45, trans) })
end

-- Aurora: dos velos de color en esquinas opuestas que dan profundidad al cristal
local function Aura(parent, radius, k)
	k = k or 1
	for _, d in ipairs({ { "Accent", 55, 1 - 0.17 * k, 1 }, { "Accent2", 55, 1, 1 - 0.20 * k } }) do
		New("Frame", {
			Name = "Aura", Theme = { BackgroundColor3 = d[1] }, BackgroundTransparency = 0, BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = parent,
		}, { Corner(radius), New("UIGradient", {
			Rotation = d[2],
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, d[3]), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, d[4]),
			}),
		}) })
	end
end

-- Insignia cuadrada con icono. solid = rellena con el degradado del tema
local function Tile(parent, icon, default, size, solid)
	local f = New("Frame", {
		Size = UDim2.fromOffset(size, size), BackgroundTransparency = solid and 0 or 0.86, Parent = parent,
		BackgroundColor3 = solid and WHITE or nil, Theme = (not solid) and { BackgroundColor3 = "Accent" } or nil,
	}, { Corner(math.floor(size * 0.32)) })
	if solid then AccentGrad(45).Parent = f end
	local ic = Icon(f, icon, default, math.floor(size * 0.55), solid and "OnAccent" or "Accent")
	return f, ic
end

local function Ripple(btn, pos)
	local r = New("Frame", {
		BackgroundTransparency = 0.75, Theme = { BackgroundColor3 = "Accent" },
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
		Position = UDim2.fromOffset(pos.X - btn.AbsolutePosition.X, pos.Y - btn.AbsolutePosition.Y),
		ZIndex = btn.ZIndex + 5, Parent = btn,
	}, { Corner(999) })
	local s = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.2
	Tween(r, 0.55, { Size = UDim2.fromOffset(s, s), BackgroundTransparency = 1 })
	task.delay(0.6, function() r:Destroy() end)
end

local function GetGuiParent()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and h then return h end
	local ok2, cg = pcall(function()
		local c = game:GetService("CoreGui")
		local _ = c.Name
		return c
	end)
	if ok2 and cg and RunService:IsStudio() == false then return cg end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function fmtNum(n, step)
	local dec = 0
	local s = tostring(step or 1)
	local dot = s:find("%.")
	if dot then dec = #s - dot end
	return string.format("%." .. dec .. "f", n)
end

----------------------------------------------------------------------
-- Root GUI + notificaciones
----------------------------------------------------------------------
Stux.Gui = New("ScreenGui", {
	Name = "Stux_" .. HttpService:GenerateGUID(false):sub(1, 8),
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Stux.Gui) end end)
if not pcall(function() Stux.Gui.Parent = GetGuiParent() end) then
	Stux.Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local NotifyHolder = New("Frame", {
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
	Size = UDim2.new(0, 300, 1, -32), ZIndex = 200, Parent = Stux.Gui,
})
local NotifyList = List(8, nil, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
NotifyList.Parent = NotifyHolder
local NotifyScale = 1
if IsMobile then
	local ns = 0.7
	NotifyScale = ns
	New("UIScale", { Scale = ns, Parent = NotifyHolder })
	NotifyHolder.Size = UDim2.new(0, 300, 1 / ns, -32 / ns)
end

local NOTIFY_POS = {
	BottomRight  = { Vector2.new(1, 1),   UDim2.new(1, -16, 1, -16),   Enum.HorizontalAlignment.Right,  Enum.VerticalAlignment.Bottom, 1, 0 },
	BottomLeft   = { Vector2.new(0, 1),   UDim2.new(0, 16, 1, -16),    Enum.HorizontalAlignment.Left,   Enum.VerticalAlignment.Bottom, -1, 0 },
	TopRight     = { Vector2.new(1, 0),   UDim2.new(1, -16, 0, 16),    Enum.HorizontalAlignment.Right,  Enum.VerticalAlignment.Top, 1, 0 },
	TopLeft      = { Vector2.new(0, 0),   UDim2.new(0, 16, 0, 16),     Enum.HorizontalAlignment.Left,   Enum.VerticalAlignment.Top, -1, 0 },
	TopCenter    = { Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 16),    Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top, 0, -70 },
	BottomCenter = { Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -16),   Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom, 0, 70 },
}
Stux.NotifyPositions = { "BottomRight", "BottomLeft", "TopRight", "TopLeft", "TopCenter", "BottomCenter" }
Stux.NotifyPos = "BottomRight"

function Stux:SetNotifyPosition(name)
	local d = NOTIFY_POS[name]
	if not d then return false end
	self.NotifyPos = name
	NotifyHolder.AnchorPoint, NotifyHolder.Position = d[1], d[2]
	NotifyList.HorizontalAlignment, NotifyList.VerticalAlignment = d[3], d[4]
	return true
end

local NOTIFY_KINDS = {
	info = { "info", "Accent" }, success = { "circle-check", "Green" }, ok = { "circle-check", "Green" },
	warning = { "triangle-alert", "Warn" }, warn = { "triangle-alert", "Warn" },
	error = { "circle-x", "Red" }, err = { "circle-x", "Red" },
}

local notifyOrder = 0
local function mixc(a, b, t) return a:Lerp(b, t) end

function Stux:Notify(cfg)
	cfg = cfg or {}
	local duration = tonumber(cfg.Duration) or 5
	local d = NOTIFY_POS[self.NotifyPos] or NOTIFY_POS.BottomRight
	local atBottom = d[4] == Enum.VerticalAlignment.Bottom
	notifyOrder = notifyOrder + (atBottom and 1 or -1)

	local kind = NOTIFY_KINDS[tostring(cfg.Type or cfg.Kind or "info"):lower()] or NOTIFY_KINDS.info
	local kindKey = kind[2]
	local col = Stux.Theme[kindKey]
	local fromX, fromY = d[5] * 330, d[6]

	local wrap = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = notifyOrder, Parent = NotifyHolder,
	})
	local CARD_T, EDGE_T = 0.04, 0.1
	local card = New("Frame", {
		BackgroundColor3 = WHITE, BackgroundTransparency = CARD_T, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(fromX, fromY),
		ClipsDescendants = true, ZIndex = 201, Parent = wrap,
	}, { Corner(14) })

	-- fondo: el color del aviso entra por la izquierda y se funde con el tema
	local bgGrad = New("UIGradient", { Rotation = 12, Parent = card })
	local st = New("UIStroke", {
		Color = col, Thickness = 1.2, Transparency = EDGE_T,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card,
	}, { New("UIGradient", { Rotation = 25, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.45, 0.8), NumberSequenceKeypoint.new(1, 0.6),
	}) }) })
	local function paintBg()
		local c, bg = Stux.Theme[kindKey], Stux.Theme.Background
		bgGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, mixc(bg, c, 0.22)), ColorSequenceKeypoint.new(0.55, mixc(bg, WHITE, 0.03)),
			ColorSequenceKeypoint.new(1, mixc(bg, WHITE, 0.03)),
		})
		st.Color = c
	end
	paintBg()
	table.insert(Refreshers, function() if card.Parent then paintBg() end end)

	local body = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 202, Parent = card,
	}, { Pad(13, 17, 13, 40) })

	local badge = New("Frame", {
		Size = UDim2.fromOffset(36, 36), BackgroundColor3 = col, BackgroundTransparency = 0.8, ZIndex = 203, Parent = body,
	}, { Corner(11) })
	local ic = Icon(badge, cfg.Icon, kind[1], 19, "Text")
	Registry[ic] = nil
	ic.ImageColor3 = col
	ic.ZIndex = 204
	local hasImage = cfg.Image ~= nil and cfg.Image ~= ""
	if hasImage then
		-- foto (avatar) en lugar del icono: sin tinte, con las mismas esquinas que la insignia
		ic.Image = tostring(cfg.Image)
		ic.ImageColor3 = WHITE
		ic.Size = UDim2.fromScale(1, 1)
		ic.ScaleType = Enum.ScaleType.Crop
		badge.BackgroundTransparency = 1
		Corner(11).Parent = ic
	end
	local badgeScale = New("UIScale", { Scale = 0.5, Parent = badge })
	Tween(badgeScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)

	local texts = New("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -48, 0, 36),
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 203, Parent = body,
	}, { List(1, nil, nil, Enum.VerticalAlignment.Center) })
	local noTitle = cfg.Title == false
	if not noTitle then
		Label({
			Text = cfg.Title or "Notification", Font = F_BOLD, TextSize = 14, TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 17), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 203, Parent = texts,
		})
	end
	if cfg.Content and cfg.Content ~= "" then
		Label({
			Text = tostring(cfg.Content), Font = noTitle and F_MED or F_REG, TextSize = 13, TextWrapped = true,
			Theme = { TextColor3 = noTitle and "Text" or "SubText" },
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 203, LayoutOrder = 2, Parent = texts,
		})
	end

	local close = New("TextButton", {
		Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Text" }, BackgroundTransparency = 1,
		Position = UDim2.new(1, -32, 0, 10), Size = UDim2.fromOffset(22, 22), ZIndex = 205, Parent = card,
	}, { Corner(7) })
	Icon(close, "x", "x", 13, "SubText").ZIndex = 206
	close.MouseEnter:Connect(function() Tween(close, 0.15, { BackgroundTransparency = 0.88 }) end)
	close.MouseLeave:Connect(function() Tween(close, 0.15, { BackgroundTransparency = 1 }) end)

	-- tiempo restante
	local timer = New("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 13, 1, -6), Size = UDim2.new(1, -26, 0, 2),
		BackgroundTransparency = 1, ZIndex = 205, Parent = card,
	})
	local bar = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = col, BackgroundTransparency = 0.25, BorderSizePixel = 0,
		ZIndex = 206, Visible = duration > 0, Parent = timer,
	}, { Corner(1) })

	local closed = false
	local hb
	local function dismiss()
		if closed then return end
		closed = true
		if hb then hb:Disconnect() end
		local h = wrap.AbsoluteSize.Y / math.max(NotifyScale, 0.01)
		wrap.AutomaticSize = Enum.AutomaticSize.None
		wrap.Size = UDim2.new(1, 0, 0, h)
		wrap.ClipsDescendants = false
		Tween(card, 0.3, { Position = UDim2.fromOffset(fromX, fromY), BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		Tween(st, 0.25, { Transparency = 1 })
		task.delay(0.22, function()
			Tween(wrap, 0.25, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quint)
		end)
		task.delay(0.5, function() wrap:Destroy() end)
	end
	close.MouseButton1Click:Connect(dismiss)

	-- el tiempo se detiene mientras el cursor esta encima
	local hover, elapsed = false, 0
	card.MouseEnter:Connect(function() hover = true end)
	card.MouseLeave:Connect(function() hover = false end)
	if duration > 0 then
		hb = RunService.Heartbeat:Connect(function(dt)
			if closed or hover or not card.Parent then return end
			elapsed = elapsed + (dt or 0.016)
			bar.Size = UDim2.fromScale(math.clamp(1 - elapsed / duration, 0, 1), 1)
			if elapsed >= duration then dismiss() end
		end)
	end

	card.BackgroundTransparency = 1
	st.Transparency = 1
	Tween(card, 0.45, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
	Tween(card, 0.3, { BackgroundTransparency = CARD_T })
	Tween(st, 0.3, { Transparency = EDGE_T })
	return { Close = dismiss }
end

----------------------------------------------------------------------
-- Input utils
----------------------------------------------------------------------
local function Draggable(handle, target, conns)
	local state = { Moved = false, Dragging = false }
	local startPos, startIn
	table.insert(conns, handle.InputBegan:Connect(function(i)
		if isPress(i) and not state.Locked then
			state.Dragging, state.Moved = true, false
			startIn, startPos = i.Position, target.Position
			local c
			c = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					state.Dragging = false
					c:Disconnect()
				end
			end)
		end
	end))
	table.insert(conns, UIS.InputChanged:Connect(function(i)
		if state.Dragging and isMove(i) then
			local d = i.Position - startIn
			if d.Magnitude > 5 then state.Moved = true end
			Tween(target, 0.09, {
				Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y),
			}, Enum.EasingStyle.Sine)
		end
	end))
	return state
end

local function Slide(frame, window, onMove)
	local active = false
	table.insert(window.Conns, frame.InputBegan:Connect(function(i)
		if isPress(i) then
			active = true
			if window.CurrentPage then window.CurrentPage.ScrollingEnabled = false end
			onMove(i.Position)
		end
	end))
	table.insert(window.Conns, UIS.InputChanged:Connect(function(i)
		if active and isMove(i) then onMove(i.Position) end
	end))
	table.insert(window.Conns, UIS.InputEnded:Connect(function(i)
		if active and isPress(i) then
			active = false
			if window.CurrentPage then window.CurrentPage.ScrollingEnabled = true end
		end
	end))
end

local function LockButton(parent, size, iconSize, xOff, initial, onChange)
	local locked = initial == true
	local hover = false
	local b = New("TextButton", {
		Name = "LockButton", Text = "", AutoButtonColor = false,
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, xOff, 0.5, 0), Parent = parent,
	}, { Corner(8) })
	local ring = New("UIStroke", {
		Thickness = 1, Color = Stux.Theme.Accent, Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b,
	})
	local ic = Icon(b, "lock-open", "lock", iconSize, "SubText")
	local sc = New("UIScale", { Parent = b })
	local api = { Button = b }
	local function paint(instant)
		local t = instant and 0 or 0.2
		ic.Image = Stux:GetIcon(locked and "lock" or "lock-open") or Stux:GetIcon("lock") or ""
		Registry[ic] = { ImageColor3 = locked and "Accent" or "SubText" }
		b.BackgroundColor3 = locked and Stux.Theme.Accent or Stux.Theme.Text
		Tween(ic, t, { ImageColor3 = locked and Stux.Theme.Accent or (hover and Stux.Theme.Text or Stux.Theme.SubText) })
		Tween(b, t, { BackgroundTransparency = locked and 0.82 or (hover and 0.88 or 1) })
		Tween(ring, t, { Color = Stux.Theme.Accent, Transparency = locked and 0.45 or 1 })
	end
	function api.Get() return locked end
	function api.Set(v, silent)
		v = v == true
		if v == locked then return end
		locked = v
		paint()
		ic.Rotation = v and -18 or 18
		Tween(ic, 0.35, { Rotation = 0 }, Enum.EasingStyle.Back)
		if not silent and onChange then onChange(v) end
	end
	b.MouseEnter:Connect(function() hover = true; paint() end)
	b.MouseLeave:Connect(function() hover = false; paint(); Tween(sc, 0.2, { Scale = 1 }) end)
	b.MouseButton1Down:Connect(function() Tween(sc, 0.08, { Scale = 0.86 }) end)
	b.MouseButton1Up:Connect(function() Tween(sc, 0.3, { Scale = 1 }, Enum.EasingStyle.Back) end)
	b.MouseButton1Click:Connect(function() api.Set(not locked) end)
	table.insert(Refreshers, function() if b.Parent then paint(true) end end)
	paint(true)
	return api
end

local function safeCall(fn, ...)
	if typeof(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then warn("[Stux] Callback error: " .. tostring(err)) end
end

----------------------------------------------------------------------
-- Elements
----------------------------------------------------------------------
local Elements = {}
Elements.__index = Elements

local function nextOrder(window)
	window.Order = window.Order + 1
	return window.Order
end

-- Pliegue animado: el contenido se recorta y su alto se interpola
local Collapsers = setmetatable({}, { __mode = "k" })
local EditViews = setmetatable({}, { __mode = "k" }) -- pagina de Edit de un panel -> funcion que la abre
local function Collapser(clip, inner, startOpen)
	local c = { open = startOpen ~= false, token = 0 }
	clip.ClipsDescendants = true
	clip.Size = UDim2.new(1, 0, 0, 0)
	clip.AutomaticSize = c.open and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
	Collapsers[clip] = c
	function c.set(open, instant)
		open = open == true
		if open == c.open and not instant then return end
		c.open = open
		c.token = c.token + 1
		local my = c.token
		if instant then
			clip.AutomaticSize = open and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
			clip.Size = UDim2.new(1, 0, 0, 0)
			return
		end
		if open then
			local h = inner.AbsoluteSize.Y
			clip.AutomaticSize = Enum.AutomaticSize.None
			Tween(clip, 0.32, { Size = UDim2.new(1, 0, 0, h) }, Enum.EasingStyle.Quint)
			task.delay(0.34, function()
				if c.token == my then clip.AutomaticSize = Enum.AutomaticSize.Y; clip.Size = UDim2.new(1, 0, 0, 0) end
			end)
		else
			local h = clip.AbsoluteSize.Y
			clip.AutomaticSize = Enum.AutomaticSize.None
			clip.Size = UDim2.new(1, 0, 0, h)
			Tween(clip, 0.26, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
	end
	return c
end

-- Crea la tarjeta base de un elemento
local function Card(self, cfg, rightWidth, clickable)
	local window = self.Window
	local compact = self.Compact == true
	local hH = compact and (IsMobile and 30 or 26) or 32
	local card = New(clickable and "TextButton" or "Frame", {
		Theme = { BackgroundColor3 = compact and "Hover" or "Surface" }, BackgroundTransparency = compact and 1 or nil,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(window),
		ClipsDescendants = true, Parent = self.Container,
	}, compact and { Corner(9), Pad(5, 5, 8, 8), List(6) } or { Corner(13), Pad(10, 10, 12, 12), List(9) })
	local edge
	if not compact then
		-- casi sin borde en reposo: la profundidad la da la luz que cae desde arriba
		edge = New("UIStroke", { Theme = { Color = "Stroke" }, Thickness = 1, Transparency = 0.82, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
	end
	local light = (not compact) and New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.5), Parent = card }) or nil
	if clickable then
		card.Text = ""
		card.AutoButtonColor = false
	end

	local header = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, hH),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = card,
	})
	local leftPad = 0
	local tile, tileIcon
	if cfg.Icon then
		if compact then
			leftPad = 24
			local ci = Icon(header, cfg.Icon, "circle-dot", 15, "Accent")
			ci.AnchorPoint = Vector2.new(0, 0.5)
			ci.Position = UDim2.new(0, 0, 0, hH / 2)
		else
			leftPad = 43
			tile, tileIcon = Tile(header, cfg.Icon, "circle-dot", 32)
			tile.AnchorPoint = Vector2.new(0, 0.5)
			tile.Position = UDim2.new(0, 0, 0.5, 0)
		end
	end
	local textBox = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -(rightWidth or 0) - 10 - leftPad, 0, hH),
		Position = UDim2.fromOffset(leftPad, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = header,
	}, { List(1, nil, nil, Enum.VerticalAlignment.Center) })
	local title = Label({
		Text = cfg.Title or "Element", Font = compact and F_MED or F_BOLD, TextSize = compact and 13 or 14, TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = textBox,
	})
	local desc = Label({
		Text = cfg.Desc or "", Font = F_REG, TextSize = compact and 11 or 12, TextWrapped = true,
		Theme = { TextColor3 = "SubText" }, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Visible = (cfg.Desc ~= nil and cfg.Desc ~= ""),
		Parent = textBox,
	})
	local right
	if rightWidth and rightWidth > 0 then
		right = New("Frame", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, rightWidth, 0, hH), Parent = header,
		})
	end

	-- hover para todos los elementos, pulsacion para los clicables
	local lit = false
	local base = function() return compact and 1 or (lit and 0.84 or Stux.Theme.T.Surface) end
	card.MouseEnter:Connect(function()
		Tween(card, 0.18, { BackgroundTransparency = compact and Stux.Theme.T.Hover + 0.04 or (lit and 0.78 or Stux.Theme.T.Hover) })
		if edge then Tween(edge, 0.18, { Color = Stux.Theme.Accent, Transparency = 0.45 }) end
	end)
	card.MouseLeave:Connect(function()
		Tween(card, 0.22, { BackgroundTransparency = base() })
		if edge then Tween(edge, 0.25, { Color = lit and Stux.Theme.Accent or Stux.Theme.Stroke, Transparency = lit and 0.7 or 0.82 }) end
	end)
	if clickable then
		local press = New("UIScale", { Parent = card })
		card.MouseButton1Down:Connect(function() Tween(press, 0.08, { Scale = 0.985 }) end)
		local function up() Tween(press, 0.3, { Scale = 1 }, Enum.EasingStyle.Back) end
		card.MouseButton1Up:Connect(up)
		card.MouseLeave:Connect(up)
	end

	local obj = { Frame = card, Row = card, Title = cfg.Title, Desc = cfg.Desc, Locked = false, Tile = tile, TileIcon = tileIcon }
	-- tarjeta encendida: el color del tema entra por la izquierda
	function obj._setLit(v, t)
		if compact then return end
		lit = v
		TRegistry[card] = nil
		Registry[card] = { BackgroundColor3 = v and "Accent" or "Surface" }
		Registry[edge] = { Color = v and "Accent" or "Stroke" }
		light.Rotation = v and 0 or 90
		light.Transparency = NumberSequence.new(0, v and 0.75 or 0.5)
		Tween(card, t, { BackgroundColor3 = v and Stux.Theme.Accent or Stux.Theme.Surface, BackgroundTransparency = base() })
		Tween(edge, t, { Color = v and Stux.Theme.Accent or Stux.Theme.Stroke, Transparency = v and 0.7 or 0.82 })
	end
	function obj:SetTitle(t) obj.Title = t; title.Text = t end
	function obj:SetDesc(d)
		obj.Desc = d
		desc.Text = d or ""
		desc.Visible = d ~= nil and d ~= ""
	end
	function obj:Destroy() card:Destroy() end
	function obj:SetVisible(v) card.Visible = v end
	local lockFrame
	function obj:Lock(reason)
		obj.Locked = true
		if lockFrame then return end
		-- dentro de un Folder para que el UIListLayout no lo mueva
		local holder = New("Folder", { Parent = card })
		local px, py = compact and 8 or 12, compact and 5 or 10
		lockFrame = New("TextButton", {
			Text = "", AutoButtonColor = false,
			Theme = { BackgroundColor3 = "Background" }, BackgroundTransparency = 0.25,
			Position = UDim2.new(0, -px, 0, -py), Size = UDim2.new(1, px * 2, 1, py * 2), ZIndex = 50, Parent = holder,
		}, { Corner(compact and 9 or 13) })
		local center = New("Frame", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 51, Parent = lockFrame,
		}, { List(6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
		local li = Icon(center, "lock", "lock", 14, "SubText")
		li.AnchorPoint = Vector2.zero; li.Position = UDim2.new(); li.ZIndex = 52
		Label({
			Text = reason or "Locked", Font = F_MED, TextSize = 13, Theme = { TextColor3 = "SubText" },
			Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 52, LayoutOrder = 2, Parent = center,
		})
	end
	function obj:Unlock()
		obj.Locked = false
		if lockFrame then lockFrame.Parent:Destroy(); lockFrame = nil end
	end

	table.insert(self.Tab.Elements, { Frame = card, Obj = obj, Section = self.SectionRef or (self.IsSection and self or nil) })
	if cfg.Locked then task.defer(function() obj:Lock(cfg.LockedTitle) end) end
	return obj, card, header, right, title, desc
end

-- Clave automatica y estable (pestana / grupo / titulo) para elementos sin Flag:
-- asi todo se guarda solo sin que el script tenga que poner un Flag a cada uno
local function autoFlag(cfg, obj, kind, ctx)
	local win = Stux.Window
	if not (win and ctx and obj.Set and obj.Get) then return nil end
	if kind == "Button" or (ctx.Tab and ctx.Tab.IsSettings) then return nil end
	local title = cfg.Title or cfg.Name or obj.Title
	if title == nil or tostring(title) == "" then return nil end
	local where = ctx.Tab and ctx.Tab.Title
	if not where then where = "panel:" .. tostring(ctx.Title or ctx.Name or "?") end
	local sec = ctx.SectionRef or (ctx.IsSection and ctx) or nil
	local key = "auto/" .. tostring(where) .. "/" .. tostring(sec and sec.Title or "") .. "/" .. kind .. "/" .. tostring(title)
	win._autoN = win._autoN or {}
	win._autoN[key] = (win._autoN[key] or 0) + 1
	if win._autoN[key] > 1 then key = key .. "#" .. win._autoN[key] end
	return key
end

local function register(cfg, obj, kind, ctx)
	obj.Type = kind
	if cfg.Flag == nil then
		local k = autoFlag(cfg, obj, kind, ctx)
		if k then cfg.Flag = k end
	elseif cfg.Flag == false then
		cfg.Flag = nil
	end
	if cfg.Flag then
		Stux.Options[cfg.Flag] = obj
		local win = Stux.Window
		if win and obj.Set then
			local saved = win:_get(cfg.Flag, nil)
			if saved ~= nil then
				if kind == "Colorpicker" and type(saved) == "string" then
					local ok, c = pcall(Color3.fromHex, saved)
					saved = ok and c or nil
				end
				if saved ~= nil then
					obj._pending = true   -- el autoguardado espera a que se aplique el valor guardado
					task.defer(function()
						pcall(obj.Set, obj, saved)
						obj._pending = nil
					end)
				end
			end
		end
	end
end

---------------------------------- Section
function Elements:Section(cfg)
	cfg = cfg or {}
	local window = self.Window
	local holder = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(window), Parent = self.Container,
	}, { List(8) })

	local head = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1, Parent = holder,
	})
	New("Frame", {
		Size = UDim2.fromOffset(3, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 1, 0.5, 0),
		BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = head,
	}, { Corner(2), AccentGrad(90) })
	local txt = Label({
		Text = cfg.Title or "Section", Font = F_BOLD, TextSize = 13,
		Theme = { TextColor3 = "SubText" }, Position = UDim2.fromOffset(13, 0),
		Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = head,
	})
	local line = New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BackgroundTransparency = 0.2, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.new(1, -40, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), Parent = head,
	}, { New("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	local arrow = Icon(head, "chevron-down", "chevron-down", 15, "SubText")
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -4, 0.5, 0)
	local headScale = window.Root and window.Root:FindFirstChildOfClass("UIScale")
	local function placeLine()
		-- AbsoluteSize ya incluye la escala de la ventana: se divide para que no se solape en movil
		local k = headScale and math.max(headScale.Scale, 0.01) or 1
		local x = txt.AbsoluteSize.X / k + 25
		line.Position = UDim2.new(0, x, 0.5, 0)
		line.Size = UDim2.new(1, -x - 28, 0, 1)
	end
	txt:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeLine)
	task.defer(placeLine)

	local clip = New("Frame", { BackgroundTransparency = 1, LayoutOrder = 2, Parent = holder })
	local inner = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = clip,
	}, { List(8) })
	local col = Collapser(clip, inner, cfg.Opened ~= false)
	head.MouseEnter:Connect(function() Tween(txt, 0.15, { TextColor3 = Stux.Theme.Text }); Tween(arrow, 0.15, { ImageColor3 = Stux.Theme.Text }) end)
	head.MouseLeave:Connect(function() Tween(txt, 0.2, { TextColor3 = Stux.Theme.SubText }); Tween(arrow, 0.2, { ImageColor3 = Stux.Theme.SubText }) end)

	local section = setmetatable({
		Container = inner, Window = window, Tab = self.Tab, IsSection = true, Frame = holder, Opened = true,
		Title = cfg.Title,
	}, Elements)

	function section:Open(instant) section.Opened = true; col.set(true, instant); Tween(arrow, instant and 0 or 0.25, { Rotation = 0 }, Enum.EasingStyle.Back) end
	function section:Close(instant) section.Opened = false; col.set(false, instant); Tween(arrow, instant and 0 or 0.25, { Rotation = -90 }, Enum.EasingStyle.Back) end
	function section:SetTitle(t) section.Title = t; txt.Text = t end
	function section:Destroy() holder:Destroy() end
	head.MouseButton1Click:Connect(function()
		if section.Opened then section:Close() else section:Open() end
	end)
	if cfg.Opened == false then section:Close(true) end
	table.insert(self.Tab.Sections, section)
	return section
end

---------------------------------- Paragraph
function Elements:Paragraph(cfg)
	cfg = cfg or {}
	local obj, card = Card(self, cfg, 0)
	if cfg.Buttons and #cfg.Buttons > 0 then
		local row = New("Frame", {
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 2, Parent = card,
		}, { List(8, Enum.FillDirection.Horizontal) })
		for _, b in ipairs(cfg.Buttons) do
			local btn = New("TextButton", {
				Text = b.Title or "Button", Font = F_BOLD, TextSize = 13, AutoButtonColor = false,
				Theme = { BackgroundColor3 = "Hover", TextColor3 = "Text" },
				Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = row,
			}, { Corner(9), Stroke(), Pad(0, 0, 14, 14) })
			btn.MouseEnter:Connect(function() Tween(btn, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover - 0.05 }) end)
			btn.MouseLeave:Connect(function() Tween(btn, 0.2, { BackgroundTransparency = Stux.Theme.T.Hover }) end)
			btn.MouseButton1Click:Connect(function() safeCall(b.Callback) end)
		end
	end
	return obj
end

---------------------------------- Button
function Elements:Button(cfg)
	cfg = cfg or {}
	local obj, card, _, right = Card(self, cfg, 30, true)
	local circle = New("Frame", {
		Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Hover" }, Parent = right,
	}, { Corner(9) })
	-- al pasar por encima, la flecha se llena con el degradado
	local lit = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = circle,
	}, { Corner(9), AccentGrad(45) })
	local arrow = Icon(circle, "chevron-right", "chevron-right", 15, "Text")
	arrow.ZIndex = 2
	card.MouseEnter:Connect(function()
		Tween(lit, 0.2, { BackgroundTransparency = 0 })
		Tween(arrow, 0.2, { ImageColor3 = Stux.Theme.OnAccent })
	end)
	card.MouseLeave:Connect(function()
		Tween(lit, 0.25, { BackgroundTransparency = 1 })
		Tween(arrow, 0.25, { ImageColor3 = Stux.Theme.Text })
	end)
	card.MouseButton1Down:Connect(function(x, y)
		if obj.Locked then return end
		Ripple(card, Vector2.new(x, y))
	end)
	card.MouseButton1Click:Connect(function()
		if obj.Locked then return end
		Tween(arrow, 0.12, { Position = UDim2.new(0.5, 4, 0.5, 0) })
		task.delay(0.12, function() Tween(arrow, 0.25, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back) end)
		safeCall(cfg.Callback)
	end)
	obj.Type = "Button"
	return obj
end

---------------------------------- Toggle
function Elements:Toggle(cfg)
	cfg = cfg or {}
	local isCheck = cfg.Type == "Checkbox"
	local w = isCheck and 24 or 44
	local obj, card, _, right, titleLbl = Card(self, cfg, w, true)
	obj.Right = right
	local tileLit
	if obj.Tile then
		tileLit = LitLayer(obj.Tile, 10, 45)
		obj.TileIcon.ZIndex = 2
	end
	local value = cfg.Value
	if value == nil then value = cfg.Default end
	value = value == true

	local rad = isCheck and 8 or 12
	local track = New("Frame", {
		Size = UDim2.fromOffset(w, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Field" }, Parent = right,
	}, { Corner(rad) })
	local edge = Stroke()
	edge.Parent = track
	-- relleno encendido + halo suave
	local fill = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = track,
	}, { Corner(rad), AccentGrad(20) })
	local halo = New("UIStroke", { Thickness = 3, Theme = { Color = "Accent" }, Transparency = 1, Parent = fill })
	local knob, tick
	if isCheck then
		knob = Icon(track, "check", "check", 16, "OnAccent")
		knob.ImageTransparency = 1
		knob.ZIndex = 2
	else
		knob = New("Frame", {
			Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = Stux.Theme.SubText, ZIndex = 2, Parent = track,
		}, { Corner(9) })
		tick = Icon(knob, "check", "check", 12, "Accent")
		Registry[tick] = nil
		tick.ImageColor3 = Color3.fromRGB(16, 22, 28)
		tick.ImageTransparency = 1
	end

	local pressed = false
	local function render(instant)
		local t = instant and 0 or 0.28
		local T = Stux.Theme
		Tween(fill, t, { BackgroundTransparency = value and 0 or 1 })
		Tween(halo, t, { Transparency = value and 0.84 or 1 })
		Tween(edge, t, { Transparency = value and 1 or T.T.Stroke })
		if isCheck then
			knob.Size = UDim2.fromOffset(value and 16 or 8, value and 16 or 8)
			Tween(knob, t, { ImageTransparency = value and 0 or 1 })
		else
			-- el boton se estira mientras se mantiene pulsado
			local kw = pressed and 22 or 18
			Tween(knob, t, {
				Position = value and UDim2.new(1, -3 - kw, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = value and WHITE or T.SubText,
				Size = UDim2.fromOffset(kw, 18),
			}, pressed and Enum.EasingStyle.Quint or Enum.EasingStyle.Back)
			Tween(tick, t, { ImageTransparency = value and 0 or 1 })
		end
		-- la insignia del elemento tambien indica el estado
		if obj.Tile then
			Registry[obj.Tile] = { BackgroundColor3 = "Text" }
			Registry[obj.TileIcon] = { ImageColor3 = value and "OnAccent" or "SubText" }
			obj.Tile.BackgroundColor3 = T.Text
			Tween(obj.Tile, t, { BackgroundTransparency = value and 1 or 0.92 })
			Tween(tileLit, t, { BackgroundTransparency = value and 0 or 1 })
			Tween(obj.TileIcon, t, { ImageColor3 = value and T.OnAccent or T.SubText })
		end
		obj._setLit(value, t)
		if self.Compact then
			-- en los paneles el propio texto dice si esta activo
			Registry[titleLbl] = { TextColor3 = value and "Text" or "SubText" }
			Tween(titleLbl, t, { TextColor3 = value and T.Text or T.SubText })
		end
	end
	render(true)
	table.insert(Refreshers, function() if track.Parent then render(true) end end)
	card.MouseButton1Down:Connect(function() if not obj.Locked then pressed = true; render() end end)
	local function release() if pressed then pressed = false; render() end end
	card.MouseButton1Up:Connect(release)
	card.MouseLeave:Connect(release)

	function obj:Set(v, silent)
		value = v == true
		obj.Value = value
		render()
		if not silent then safeCall(cfg.Callback, value) end
	end
	function obj:Get() return value end
	obj.Value = value

	card.MouseButton1Click:Connect(function()
		if obj.Locked then return end
		obj:Set(not value)
	end)
	register(cfg, obj, "Toggle", self)
	if value and cfg.CallOnStart ~= false then task.defer(safeCall, cfg.Callback, value) end
	return obj
end

---------------------------------- Slider
function Elements:Slider(cfg)
	cfg = cfg or {}
	local v = cfg.Value or {}
	local min = v.Min or cfg.Min or 0
	local max = v.Max or cfg.Max or 100
	local step = cfg.Step or cfg.Rounding and (1 / 10 ^ cfg.Rounding) or 1
	local value = v.Default or cfg.Default or min

	local obj, card, _, right = Card(self, cfg, 56)
	local box = New("TextBox", {
		Text = "", Font = F_BOLD, TextSize = 13, ClearTextOnFocus = false,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" }, Size = UDim2.fromOffset(56, 26),
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Parent = right,
	}, { Corner(8) })
	local boxEdge = Stroke()
	boxEdge.Parent = box
	local suffix = tostring(cfg.Suffix or "")

	local row = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 2, Parent = card,
	})
	local trackBg = New("Frame", {
		Size = UDim2.new(1, 0, 0, 8), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Field" }, Parent = row,
	}, { Corner(4), Stroke() })
	local fill = New("Frame", {
		Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, Parent = trackBg,
	}, { Corner(4), AccentGrad(0), New("UIStroke", { Thickness = 3, Theme = { Color = "Accent" }, Transparency = 0.86 }) })
	local knob = New("Frame", {
		Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = WHITE, ZIndex = 3, Parent = trackBg,
	}, { Corner(9) })
	local core = New("Frame", {
		Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = WHITE, Parent = knob,
	}, { Corner(5), AccentGrad(45) })
	local ring = New("UIStroke", { Thickness = 4, Theme = { Color = "Accent" }, Transparency = 0.78, Parent = knob })

	local function render(instant)
		local pct = (max > min) and (value - min) / (max - min) or 0
		local t = instant and 0 or 0.12
		Tween(fill, t, { Size = UDim2.fromScale(pct, 1) })
		Tween(knob, t, { Position = UDim2.new(pct, 0, 0.5, 0) })
		box.Text = fmtNum(value, step) .. suffix
	end

	function obj:Set(n, silent)
		n = tonumber(n)
		if not n then render(true) return end
		n = math.clamp(math.floor((n - min) / step + 0.5) * step + min, min, max)
		local changed = n ~= value
		value = n
		obj.Value = n
		render()
		if changed and not silent then safeCall(cfg.Callback, n) end
	end
	function obj:Get() return value end
	function obj:SetMax(m) max = m; obj:Set(math.min(value, m)) end
	function obj:SetMin(m) min = m; obj:Set(math.max(value, m)) end

	Slide(row, self.Window, function(pos)
		if obj.Locked then return end
		local pct = math.clamp((pos.X - trackBg.AbsolutePosition.X) / trackBg.AbsoluteSize.X, 0, 1)
		obj:Set(min + (max - min) * pct)
	end)
	local grabbed = false
	row.InputBegan:Connect(function(i)
		if not isPress(i) or obj.Locked then return end
		grabbed = true
		Tween(ring, 0.18, { Thickness = 7, Transparency = 0.72 })
		Tween(core, 0.18, { Size = UDim2.fromOffset(11, 11) })
		Tween(boxEdge, 0.18, { Color = Stux.Theme.Accent, Transparency = 0.2 })
	end)
	table.insert(self.Window.Conns, UIS.InputEnded:Connect(function(i)
		if not (grabbed and isPress(i)) then return end
		grabbed = false
		Tween(ring, 0.25, { Thickness = 4, Transparency = 0.78 })
		Tween(core, 0.25, { Size = UDim2.fromOffset(8, 8) }, Enum.EasingStyle.Back)
		Tween(boxEdge, 0.25, { Color = Stux.Theme.Stroke, Transparency = Stux.Theme.T.Stroke })
	end))
	box.FocusLost:Connect(function()
		obj:Set(box.Text:match("%-?%d+%.?%d*") or value)
		render(true)
	end)

	value = math.clamp(value, min, max)
	obj.Value = value
	render(true)
	register(cfg, obj, "Slider", self)
	return obj
end

---------------------------------- Input
function Elements:Input(cfg)
	cfg = cfg or {}
	local area = cfg.Type == "Textarea"
	local obj, card, _, right = Card(self, cfg, area and 0 or 170)
	local box = New("TextBox", {
		Text = cfg.Value or cfg.Default or "", PlaceholderText = cfg.Placeholder or "Type here...",
		Font = F_MED, TextSize = 13, ClearTextOnFocus = cfg.ClearText == true,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = area, MultiLine = area,
		TextYAlignment = area and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
		Size = area and UDim2.new(1, 0, 0, 80) or UDim2.fromOffset(170, 30),
		AnchorPoint = area and Vector2.zero or Vector2.new(1, 0.5),
		Position = area and UDim2.new() or UDim2.new(1, 0, 0.5, 0),
		LayoutOrder = 2, Parent = area and card or right, ClipsDescendants = true,
	}, { Corner(9), Pad(area and 8 or 0, area and 8 or 0, 10, 10) })
	local st = Stroke()
	st.Parent = box
	box.Focused:Connect(function() Tween(st, 0.2, { Color = Stux.Theme.Accent, Transparency = 0.15 }) end)
	box.FocusLost:Connect(function(enter)
		Tween(st, 0.2, { Color = Stux.Theme.Stroke, Transparency = Stux.Theme.T.Stroke })
		if cfg.Numeric then box.Text = tostring(tonumber(box.Text) or "") end
		obj.Value = box.Text
		if not cfg.Finished or enter then safeCall(cfg.Callback, box.Text) end
	end)
	function obj:Set(t, silent)
		box.Text = tostring(t or "")
		obj.Value = box.Text
		if not silent then safeCall(cfg.Callback, box.Text) end
	end
	function obj:Get() return box.Text end
	function obj:SetPlaceholder(p) box.PlaceholderText = p end
	obj.Value = box.Text
	register(cfg, obj, "Input", self)
	return obj
end

---------------------------------- Dropdown
function Elements:Dropdown(cfg)
	cfg = cfg or {}
	local multi = cfg.Multi == true
	local values = cfg.Values or {}
	local selected = multi and {} or nil
	if multi then
		for _, v in ipairs(type(cfg.Value) == "table" and cfg.Value or {}) do selected[v] = true end
	else
		selected = cfg.Value or cfg.Default
	end

	-- en los paneles flotantes no caben titulo y barra en una linea: la barra va debajo, a todo el ancho
	local stacked = self.Compact == true and rawget(self.Tab, "Page") == nil
	local FW = IsMobile and 150 or 176
	local obj, card, _, right = Card(self, cfg, stacked and 0 or FW, false)
	local field = New("TextButton", {
		Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Field" }, LayoutOrder = 2,
		Size = stacked and UDim2.new(1, 0, 0, 34) or UDim2.fromOffset(FW, 32),
		AnchorPoint = stacked and Vector2.zero or Vector2.new(1, 0.5),
		Position = stacked and UDim2.new() or UDim2.new(1, 0, 0.5, 0),
		Parent = stacked and card or right,
	}, { Corner(10) })
	local fieldEdge = Stroke()
	fieldEdge.Parent = field
	-- velo de color que aparece al abrir
	local fieldLit = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = field,
	}, { Corner(10), AccentGrad(0, NumberSequence.new(0.78, 0.92)) })
	-- contador (solo Multi)
	local badge = New("Frame", {
		Size = UDim2.fromOffset(20, 18), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0),
		BackgroundColor3 = WHITE, Visible = false, ZIndex = 2, Parent = field,
	}, { Corner(6), AccentGrad(45) })
	local badgeLbl = Label({
		Text = "0", Font = F_BOLD, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
		Theme = { TextColor3 = "OnAccent" }, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = badge,
	})
	local shown = Label({
		Text = "", Font = F_BOLD, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, RichText = false,
		Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -45, 1, 0), ZIndex = 2, Parent = field,
	})
	-- flecha en su propia pieza, se llena con el degradado al abrir
	local chevTile = New("Frame", {
		Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0),
		Theme = { BackgroundColor3 = "Accent" }, BackgroundTransparency = 0.86, ZIndex = 2, Parent = field,
	}, { Corner(7) })
	local chevLit = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = chevTile,
	}, { Corner(7), AccentGrad(45) })
	local chev = Icon(chevTile, "chevron-down", "chevron-down", 14, "Accent")
	chev.ZIndex = 2

	local ROW, SEARCH_H = IsMobile and 34 or 32, 32
	local drawer = New("Frame", {
		Theme = { BackgroundColor3 = "Field" }, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true,
		LayoutOrder = 3, Visible = false, Parent = card,
	}, { Corner(12), Pad(6, 6, 6, 6) })
	local drawerEdge = Stroke()
	drawerEdge.Parent = drawer
	local searchRow = New("Frame", {
		Theme = { BackgroundColor3 = "Hover" }, Size = UDim2.new(1, 0, 0, SEARCH_H), Parent = drawer,
	}, { Corner(9) })
	Icon(searchRow, "search", "search", 13, "SubText").Position = UDim2.new(0, 16, 0.5, 0)
	local search = New("TextBox", {
		Text = "", PlaceholderText = "Search...", Font = F_MED, TextSize = 13, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ClipsDescendants = true,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
		Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -38, 1, 0), Parent = searchRow,
	})
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageTransparency = 0.25,
		ScrollingDirection = Enum.ScrollingDirection.Y, Theme = { ScrollBarImageColor3 = "Accent" }, Parent = drawer,
	}, { List(3) })
	local empty = Label({
		Text = "No results", Font = F_MED, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
		Theme = { TextColor3 = "SubText" }, Size = UDim2.new(1, 0, 0, ROW), LayoutOrder = 1e6, Visible = false, Parent = scroll,
	})

	local open = false
	local optionBtns = {}

	local function display()
		if multi then
			local t = {}
			for _, v in ipairs(values) do if selected[v] then table.insert(t, tostring(v)) end end
			local n = #t
			shown.Text = n > 0 and table.concat(t, ", ") or "None"
			badge.Visible = n > 0
			badgeLbl.Text = tostring(n)
			shown.Position = UDim2.fromOffset(n > 0 and 34 or 11, 0)
			shown.Size = UDim2.new(1, n > 0 and -68 or -45, 1, 0)
			Registry[shown] = { TextColor3 = n > 0 and "Text" or "SubText" }
		else
			shown.Text = selected ~= nil and tostring(selected) or "None"
			Registry[shown] = { TextColor3 = selected ~= nil and "Text" or "SubText" }
		end
		shown.TextColor3 = Stux.Theme[Registry[shown].TextColor3]
	end

	local function result()
		if multi then
			local t = {}
			for _, v in ipairs(values) do if selected[v] then table.insert(t, v) end end
			return t
		end
		return selected
	end

	local function paint(btn, on)
		on = on == true or (on ~= nil and on ~= false)
		Tween(btn.Lit, 0.2, { BackgroundTransparency = on and 0 or 1 })
		Tween(btn.Frame, 0.18, { BackgroundTransparency = 1 })
		Tween(btn.Mark, 0.2, { BackgroundTransparency = on and 0 or 1 })
		Tween(btn.Ring, 0.2, { Transparency = on and 1 or 0.45 })
		Tween(btn.Check, 0.2, { ImageTransparency = on and 0 or 1 })
		btn.Text.Font = on and F_BOLD or F_MED
		Registry[btn.Text] = { TextColor3 = on and "Text" or "SubText" }
		btn.Text.TextColor3 = on and Stux.Theme.Text or Stux.Theme.SubText
	end

	local function drawerHeight()
		local count = 0
		for _, b in ipairs(optionBtns) do if b.Frame.Visible then count = count + 1 end end
		local useSearch = #values > 6
		local top = useSearch and SEARCH_H + 6 or 0
		empty.Visible = count == 0
		empty.Text = #values == 0 and "Nothing here yet" or "No results"
		searchRow.Visible = useSearch
		scroll.Position = UDim2.fromOffset(0, top)
		scroll.Size = UDim2.new(1, 0, 1, -top)
		-- con mas de 5 opciones se ve media fila de la siguiente: invita a deslizar
		local full = math.max(count, 1) * (ROW + 3) - 3
		local cap = math.floor(5.5 * (ROW + 3))
		-- solo se deja sitio a la barra de scroll cuando hace falta
		for _, b in ipairs(optionBtns) do b.Frame.Size = UDim2.new(1, full > cap and -7 or 0, 0, ROW) end
		return math.min(full, cap) + top + 12
	end

	local function build()
		for _, b in ipairs(optionBtns) do b.Frame:Destroy() end
		optionBtns = {}
		for i, v in ipairs(values) do
			local f = New("TextButton", {
				Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Hover" }, BackgroundTransparency = 1,
				Size = UDim2.new(1, -7, 0, ROW), LayoutOrder = i, Parent = scroll,
			}, { Corner(9) })
			local lit = New("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = f,
			}, { Corner(9), AccentGrad(0, NumberSequence.new(0.68, 0.92)) })
			-- marca: redonda si se elige una, cuadrada si se eligen varias
			local mr = multi and 5 or 8
			local mark = New("Frame", {
				Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0),
				BackgroundColor3 = WHITE, BackgroundTransparency = 1, ZIndex = 2, Parent = f,
			}, { Corner(mr), AccentGrad(45) })
			local mring = New("UIStroke", { Thickness = 1.2, Theme = { Color = "SubText" }, Transparency = 0.45, Parent = mark })
			local c = Icon(mark, "check", "check", 11, "OnAccent")
			c.ImageTransparency = 1
			local t = Label({
				Text = tostring(v), Font = F_MED, TextSize = 13, RichText = false, Theme = { TextColor3 = "SubText" },
				Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -42, 1, 0), ZIndex = 2,
				TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
			})
			local entry = { Frame = f, Lit = lit, Mark = mark, Ring = mring, Text = t, Check = c, Value = v }
			table.insert(optionBtns, entry)
			f.MouseEnter:Connect(function() if not (multi and selected[v] or selected == v) then Tween(f, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover }); t.TextColor3 = Stux.Theme.Text end end)
			f.MouseLeave:Connect(function() paint(entry, multi and selected[v] or selected == v) end)
			f.MouseButton1Click:Connect(function()
				if multi then
					selected[v] = not selected[v] or nil
				else
					if selected == v and cfg.AllowNone then selected = nil else selected = v end
				end
				for _, b in ipairs(optionBtns) do paint(b, multi and selected[b.Value] or selected == b.Value) end
				display()
				obj.Value = result()
				safeCall(cfg.Callback, obj.Value)
				if not multi then obj:Close() end
			end)
			paint(entry, multi and selected[v] or selected == v)
		end
	end

	function obj:Open()
		if open then return end
		open = true
		drawer.Visible = true
		Tween(chev, 0.3, { Rotation = 180 }, Enum.EasingStyle.Back)
		Tween(chev, 0.2, { ImageColor3 = Stux.Theme.OnAccent })
		Tween(chevLit, 0.2, { BackgroundTransparency = 0 })
		Tween(fieldLit, 0.2, { BackgroundTransparency = 0 })
		Tween(fieldEdge, 0.2, { Color = Stux.Theme.Accent, Transparency = 0.35 })
		drawer.Size = UDim2.new(1, 0, 0, 0)
		Tween(drawer, 0.34, { Size = UDim2.new(1, 0, 0, drawerHeight()) }, Enum.EasingStyle.Quint)
	end
	function obj:Close()
		if not open then return end
		open = false
		Tween(chev, 0.25, { Rotation = 0, ImageColor3 = Stux.Theme.Accent })
		Tween(chevLit, 0.2, { BackgroundTransparency = 1 })
		Tween(fieldLit, 0.2, { BackgroundTransparency = 1 })
		Tween(fieldEdge, 0.2, { Color = Stux.Theme.Stroke, Transparency = Stux.Theme.T.Stroke })
		Tween(drawer, 0.22, { Size = UDim2.new(1, 0, 0, 0) })
		task.delay(0.23, function() if not open then drawer.Visible = false; search.Text = "" end end)
	end
	function obj:Refresh(newValues, keep)
		values = newValues or {}
		if not keep then
			if multi then selected = {} else selected = nil end
		end
		build()
		display()
		obj.Value = result()
		if open then drawer.Size = UDim2.new(1, 0, 0, drawerHeight()) end
	end
	function obj:Select(v, silent)
		if multi then
			selected = {}
			for _, x in ipairs(type(v) == "table" and v or { v }) do selected[x] = true end
		else
			selected = v
		end
		for _, b in ipairs(optionBtns) do paint(b, multi and selected[b.Value] or selected == b.Value) end
		display()
		obj.Value = result()
		if not silent then safeCall(cfg.Callback, obj.Value) end
	end
	obj.Set = obj.Select
	function obj:Get() return result() end

	field.MouseEnter:Connect(function() if not open then Tween(fieldEdge, 0.15, { Color = Stux.Theme.Accent, Transparency = 0.5 }) end end)
	field.MouseLeave:Connect(function() if not open then Tween(fieldEdge, 0.2, { Color = Stux.Theme.Stroke, Transparency = Stux.Theme.T.Stroke }) end end)
	-- al cambiar de tema con la lista abierta, la flecha conserva el color de "abierto"
	table.insert(Refreshers, function()
		if field.Parent and open then
			task.delay(0.32, function() if open and field.Parent then chev.ImageColor3 = Stux.Theme.OnAccent; fieldEdge.Color = Stux.Theme.Accent end end)
		end
	end)
	field.MouseButton1Click:Connect(function()
		if obj.Locked then return end
		if open then obj:Close() else obj:Open() end
	end)
	search:GetPropertyChangedSignal("Text"):Connect(function()
		local q = search.Text:lower()
		for _, b in ipairs(optionBtns) do
			b.Frame.Visible = q == "" or tostring(b.Value):lower():find(q, 1, true) ~= nil
		end
		if open then Tween(drawer, 0.15, { Size = UDim2.new(1, 0, 0, drawerHeight()) }) end
	end)

	build()
	display()
	obj.Value = result()
	register(cfg, obj, "Dropdown", self)
	return obj
end

---------------------------------- Control (gamepad)
-- Un atajo es "ButtonY" (un boton) o "ButtonL1+ButtonY" (LB / L1 apretado + otro boton)
local Gamepad = { Busy = 0 }
do
	local NAMES = {
		ButtonA = "A", ButtonB = "B", ButtonX = "X", ButtonY = "Y", ButtonL1 = "LB", ButtonR1 = "RB", ButtonL2 = "LT",
		ButtonR2 = "RT", ButtonL3 = "LS", ButtonR3 = "RS", ButtonSelect = "Select",
		DPadUp = "Up", DPadDown = "Down", DPadLeft = "Left", DPadRight = "Right",
	}
	local PLAYSTATION = {
		ButtonA = "Cross", ButtonB = "Circle", ButtonX = "Square", ButtonY = "Triangle", ButtonL1 = "L1", ButtonR1 = "R1",
		ButtonL2 = "L2", ButtonR2 = "R2", ButtonL3 = "L3", ButtonR3 = "R3", ButtonSelect = "Share",
	}

	function Gamepad.Valid(bind)
		bind = tostring(bind or "None")
		local main = bind:match("^ButtonL1%+(%w+)$") or bind
		return NAMES[main] ~= nil and main ~= "ButtonL1" and bind or "None"
	end

	function Gamepad.Label(bind)
		if bind == "None" then return "None" end
		local ok, a = pcall(function() return UIS:GetStringForKeyCode(Enum.KeyCode.ButtonA) end)
		local ps = ok and a == "ButtonCross"
		return (bind:gsub("%w+", function(n) return ps and PLAYSTATION[n] or NAMES[n] or n end):gsub("%+", " + "))
	end

	-- atajo que se acaba de apretar; nil si no es un boton del control (LB solo espera al segundo boton)
	function Gamepad.Read(i)
		if not i.UserInputType.Name:find("^Gamepad") then return nil end
		local n = i.KeyCode.Name
		if not NAMES[n] or n == "ButtonL1" then return nil end
		if UIS:IsGamepadButtonDown(i.UserInputType, Enum.KeyCode.ButtonL1) then return "ButtonL1+" .. n end
		return n
	end

	-- el juego marca casi todos los botones como "procesados", por eso aqui no se usa gpe
	function Gamepad.Free()
		return Gamepad.Busy == 0 and not UIS:GetFocusedTextBox()
	end

	-- mientras se asigna un boton, ningun atajo se activa
	function Gamepad.Hold() Gamepad.Busy = Gamepad.Busy + 1 end
	function Gamepad.Release() task.delay(0.15, function() Gamepad.Busy = math.max(Gamepad.Busy - 1, 0) end) end
end

local function PadKeybind(self, cfg)
	local bind = Gamepad.Valid(cfg.Value or cfg.Default)
	local obj, card, _, right = Card(self, cfg, 90)
	local btn = New("TextButton", {
		Text = Gamepad.Label(bind), Font = F_BOLD, TextSize = 13, AutoButtonColor = false,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" },
		Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Parent = right,
	}, { Corner(8), Pad(0, 0, 12, 12) })
	local listening, listenId, quiet = false, 0, 0
	local function stop()
		if not listening then return end
		listening = false
		quiet = os.clock() + 0.4
		btn.Text = Gamepad.Label(bind)
		Gamepad.Release()
	end
	function obj:Set(b, silent)
		bind = Gamepad.Valid(b)
		obj.Value = bind
		btn.Text = Gamepad.Label(bind)
		if not silent and cfg.ChangedCallback then safeCall(cfg.ChangedCallback, bind) end
	end
	function obj:Get() return bind end
	btn.MouseButton1Click:Connect(function()
		if obj.Locked or os.clock() < quiet then return end
		if listening then stop() obj:Set("None") return end
		listening = true
		listenId = listenId + 1
		local id = listenId
		Gamepad.Hold()
		btn.Text = "Press a button..."
		task.delay(8, function() if listenId == id then stop() end end)
	end)
	table.insert(self.Window.Conns, UIS.InputBegan:Connect(function(i)
		local pressed = Gamepad.Read(i)
		if not pressed then return end
		if listening then
			stop()
			obj:Set(pressed)
		elseif cfg.Callback and pressed == bind and Gamepad.Free() then
			safeCall(cfg.Callback, bind)
		end
	end))
	obj.Value = bind
	register(cfg, obj, "Keybind", self)
	return obj
end

---------------------------------- Keybind
function Elements:Keybind(cfg)
	cfg = cfg or {}
	if cfg.Pad then return PadKeybind(self, cfg) end
	local key = cfg.Value or cfg.Default or "None"
	if typeof(key) == "EnumItem" then key = key.Name end
	local obj, card, _, right = Card(self, cfg, 90)
	local btn = New("TextButton", {
		Text = key, Font = F_BOLD, TextSize = 13, AutoButtonColor = false,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" },
		Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Parent = right,
	}, { Corner(8), Pad(0, 0, 12, 12) })
	local st = Stroke()
	st.Parent = btn
	local listening = false

	function obj:Set(k, silent)
		key = typeof(k) == "EnumItem" and k.Name or tostring(k)
		obj.Value = key
		btn.Text = key
		if not silent and cfg.ChangedCallback then safeCall(cfg.ChangedCallback, key) end
	end
	function obj:Get() return key end

	btn.MouseButton1Click:Connect(function()
		if obj.Locked then return end
		listening = true
		btn.Text = "..."
		Tween(st, 0.2, { Color = Stux.Theme.Accent, Transparency = 0.15 })
	end)
	table.insert(self.Window.Conns, UIS.InputBegan:Connect(function(i, gpe)
		if listening then
			if i.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				Tween(st, 0.2, { Color = Stux.Theme.Stroke, Transparency = Stux.Theme.T.Stroke })
				if i.KeyCode == Enum.KeyCode.Backspace or i.KeyCode == Enum.KeyCode.Escape then
					obj:Set("None")
				else
					obj:Set(i.KeyCode)
				end
			end
			return
		end
		if gpe or key == "None" then return end
		if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode.Name == key then
			safeCall(cfg.Callback, key)
		end
	end))
	obj.Value = key
	register(cfg, obj, "Keybind", self)
	return obj
end

---------------------------------- Colorpicker
function Elements:Colorpicker(cfg)
	cfg = cfg or {}
	local color = cfg.Default or cfg.Value or Color3.fromRGB(139, 92, 246)
	local h, s, v = color:ToHSV()
	local obj, card, _, right = Card(self, cfg, 46)
	local swatch = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundColor3 = color, Size = UDim2.fromOffset(46, 28),
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Parent = right,
	}, { Corner(9), New("UIStroke", { Thickness = 2, Color = WHITE, Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })

	local drawer = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true,
		LayoutOrder = 2, Visible = false, Parent = card,
	})
	local sv = New("Frame", {
		Size = UDim2.new(1, 0, 0, 110), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = drawer,
	}, { Corner(8) })
	New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv,
	}, { Corner(8), New("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv,
	}, { Corner(8), New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local svDot = New("Frame", {
		Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
		ZIndex = 5, Parent = sv,
	}, { Corner(7), New("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1) }) })

	local keys = {}
	for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1))) end
	keys[#keys] = ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1))
	local hue = New("Frame", {
		Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 120), BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = drawer,
	}, { Corner(6), New("UIGradient", { Color = ColorSequence.new(keys) }) })
	local hueDot = New("Frame", {
		Size = UDim2.fromOffset(6, 18), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 5, Parent = hue,
	}, { Corner(3), New("UIStroke", { Thickness = 1, Color = Color3.new(0, 0, 0), Transparency = 0.5 }) })

	local hexBox = New("TextBox", {
		Text = "", Font = F_BOLD, TextSize = 13, ClearTextOnFocus = false,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" },
		Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 142), Parent = drawer,
	}, { Corner(8), Stroke("Stroke", 1, 0) })

	local open = false
	local function render(fire)
		color = Color3.fromHSV(h, s, v)
		obj.Value = color
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svDot.Position = UDim2.fromScale(s, 1 - v)
		hueDot.Position = UDim2.new(h, 0, 0.5, 0)
		swatch.BackgroundColor3 = color
		hexBox.Text = "#" .. color:ToHex():upper()
		if fire then safeCall(cfg.Callback, color) end
	end

	Slide(sv, self.Window, function(p)
		s = math.clamp((p.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
		v = 1 - math.clamp((p.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
		render(true)
	end)
	Slide(hue, self.Window, function(p)
		h = math.clamp((p.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999)
		render(true)
	end)
	hexBox.FocusLost:Connect(function()
		local ok, c = pcall(Color3.fromHex, (hexBox.Text:gsub("#", "")))
		if ok and c then h, s, v = c:ToHSV() end
		render(ok)
	end)
	swatch.MouseButton1Click:Connect(function()
		if obj.Locked then return end
		open = not open
		if open then drawer.Visible = true end
		Tween(drawer, 0.28, { Size = UDim2.new(1, 0, 0, open and 172 or 0) })
		if not open then task.delay(0.29, function() if not open then drawer.Visible = false end end) end
	end)

	function obj:Set(c, silent)
		if typeof(c) == "string" then c = Color3.fromHex(c:gsub("#", "")) end
		h, s, v = c:ToHSV()
		render(not silent)
	end
	function obj:Get() return color end
	render(false)
	register(cfg, obj, "Colorpicker", self)
	return obj
end

---------------------------------- Extras
function Elements:Divider()
	New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1),
		LayoutOrder = nextOrder(self.Window), Parent = self.Container,
	})
end

function Elements:Space(cfg)
	New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, (cfg and cfg.Size) or 8),
		LayoutOrder = nextOrder(self.Window), Parent = self.Container,
	})
end

function Elements:Code(cfg)
	cfg = cfg or {}
	local obj, card = Card(self, cfg, 0)
	local box = New("TextLabel", {
		Text = cfg.Code or "", Font = Enum.Font.Code, TextSize = 13, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" }, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = card,
	}, { Corner(8), Pad(10) })
	function obj:SetCode(c) box.Text = c end
	return obj
end

-- Alias de compatibilidad
Elements.ColorPicker = Elements.Colorpicker
Elements.Textbox = Elements.Input
Elements.Label = Elements.Paragraph

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
local TAB_H = IsMobile and 34 or 38
local Window = {}
Window.__index = Window

function Stux:CreateWindow(cfg)
	cfg = cfg or {}
	if self.Window then
		warn("[Stux] Solo se puede crear una ventana")
		return self.Window
	end
	if cfg.Theme and self.Themes[cfg.Theme] then self:SetTheme(cfg.Theme) end

	local size = cfg.Size or (IsMobile and UDim2.fromOffset(500, 320) or UDim2.fromOffset(680, 450))
	local sideW = cfg.SideBarWidth or (IsMobile and 142 or 184)
	local TOP, GAP = 56, 10 -- alto de la cabecera y margen de las piezas flotantes

	local win = setmetatable({
		Tabs = {}, Conns = {}, Order = 0, TabOrder = 0, Visible = true, Minimized = false,
		ToggleKey = cfg.ToggleKey or Enum.KeyCode.RightControl, Folder = cfg.Folder or cfg.Title or "Stux",
		Title = cfg.Title or "Stux", OnDestroyFns = {},
		PanelScale = 1, _hooks = {}, _destroyHooks = {}, Cfg = {}, ConfigFile = cfg.ConfigFile or (("Stux_" .. tostring(cfg.Title or "Stux"):gsub("[^%w_%-]", "") .. ".json")), Alive = true,
		ShowButton = cfg.ShowButton ~= false, GlassExtra = tonumber(cfg.Transparency) or 0, Extras = {},
	}, Window)
	self.Window = win

	-- Contenedor principal ------------------------------------------------
	local root = New("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = size, Parent = self.Gui,
	})
	local scale = New("UIScale", { Scale = 0.92, Parent = root })
	if IsMobile then scale.Scale = 0.55 end
	win.BaseScale = IsMobile and 0.62 or 1
	win.MainMul = 1 -- multiplicador propio de la ventana principal (lo cambia el grip)

	-- Resplandor del tema + sombra
	New("ImageLabel", {
		BackgroundTransparency = 1, Image = "rbxassetid://6014261993", Theme = { ImageColor3 = "Accent" },
		ImageTransparency = 0.88, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 110, 1, 110), ZIndex = -1, Parent = root,
	})
	New("ImageLabel", {
		BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.5, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 60, 1, 60), ZIndex = 0, Parent = root,
	})

	local main = New("Frame", {
		Theme = { BackgroundColor3 = "Background" }, Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true, Parent = root,
	}, { Corner(18) })
	EdgeStroke(main, 0.05, 35, 1.5, true)
	Sheen(main, 24, 2)
	win.Main = main
	Stux.Window = win
	Stux.Options = {}
	-- Solo la ventana principal es de cristal; GlassExtra ajusta cuanto
	TRegistry[main] = nil
	local function glass() main.BackgroundTransparency = math.clamp(Stux.Theme.T.Main + win.GlassExtra, 0, 1) end
	glass()
	win.ApplyGlass = glass
	table.insert(Refreshers, glass)

	Aura(main, 18)

	-- Barra superior -----------------------------------------------------
	local top = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOP), Parent = main })
	local hasSearch = not IsMobile or size.X.Offset >= 500
	local capW, searchW = 96, IsMobile and 120 or 176
	local logo = Tile(top, cfg.Icon, "zap", 34, true)
	logo.AnchorPoint = Vector2.new(0, 0.5)
	logo.Position = UDim2.new(0, 14, 0.5, 1)

	local titleW = -(58 + capW + 12 + 10 + (hasSearch and searchW + 10 or 0))
	local titleLbl = Label({
		Text = win.Title, Font = F_BOLD, TextSize = 16, Position = UDim2.fromOffset(58, 10),
		Size = UDim2.new(1, titleW, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = top,
	})
	win._titleLbl = titleLbl
	Label({
		Text = cfg.Subtitle or cfg.SubTitle or cfg.Author or cfg.Version or ("v" .. Stux.Version), Font = F_MED, TextSize = 12,
		Theme = { TextColor3 = "SubText" }, Position = UDim2.fromOffset(58, 29), Size = UDim2.new(1, titleW, 0, 15),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = top,
	})

	-- capsula con los controles de la ventana
	local capsule = New("Frame", {
		Theme = { BackgroundColor3 = "Field" }, Size = UDim2.fromOffset(capW, 32), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 1), Parent = top,
	}, { Corner(11), Stroke() })
	local function topBtn(iconName, xOff, hoverKey)
		local b = New("TextButton", {
			Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = hoverKey or "Text" }, BackgroundTransparency = 1,
			Size = UDim2.fromOffset(28, 26), AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, xOff, 0.5, 0), Parent = capsule,
		}, { Corner(8) })
		local ic = Icon(b, iconName, iconName, 15, "SubText")
		b.MouseEnter:Connect(function()
			Tween(b, 0.15, { BackgroundTransparency = hoverKey and 0.15 or 0.88 })
			Tween(ic, 0.15, { ImageColor3 = hoverKey and WHITE or Stux.Theme.Text })
		end)
		b.MouseLeave:Connect(function() Tween(b, 0.15, { BackgroundTransparency = 1 }); Tween(ic, 0.15, { ImageColor3 = Stux.Theme.SubText }) end)
		return b
	end
	local closeBtn = topBtn("x", -4, "Red")
	local minBtn = topBtn("minus", -34)
	local mainDrag
	local mainGrip -- asa de tamano: solo existe para el usuario con el candado abierto
	local mainLock = LockButton(capsule, 26, 14, -65, false, function(v)
		if mainDrag then mainDrag.Locked = v end
		if mainGrip then mainGrip.Visible = not v end
		win:_set("lock/main", v)
		Stux:Notify({ Title = v and "Window locked" or "Window unlocked", Content = v and "The window can't be moved or resized." or "The window can be moved and resized again.", Duration = 2 })
	end)
	win.LockButton = mainLock

	local searchBox
	if hasSearch then
		local sFrame = New("Frame", {
			Theme = { BackgroundColor3 = "Field" }, Size = UDim2.fromOffset(searchW, 32),
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12 - capW - 8, 0.5, 1), Parent = top,
		}, { Corner(11) })
		local sEdge = Stroke()
		sEdge.Parent = sFrame
		local sIcon = Icon(sFrame, "search", "search", 14, "SubText")
		sIcon.Position = UDim2.new(0, 17, 0.5, 0)
		searchBox = New("TextBox", {
			Text = "", PlaceholderText = "Search...", Font = F_MED, TextSize = 13, BackgroundTransparency = 1,
			ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
			Theme = { TextColor3 = "Text", PlaceholderColor3 = "SubText" }, ClipsDescendants = true,
			Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0), Parent = sFrame,
		})
		searchBox.Focused:Connect(function()
			Tween(sEdge, 0.2, { Color = Stux.Theme.Accent, Transparency = 0.15 })
			Tween(sIcon, 0.2, { ImageColor3 = Stux.Theme.Accent })
		end)
		searchBox.FocusLost:Connect(function()
			Tween(sEdge, 0.25, { Color = Stux.Theme.Stroke, Transparency = Stux.Theme.T.Stroke })
			Tween(sIcon, 0.25, { ImageColor3 = Stux.Theme.SubText })
		end)
	end

	-- Barra lateral ------------------------------------------------------
	-- pieza flotante con esquinas propias (Roblox no recorta hijos en esquinas redondeadas)
	local PH = IsMobile and 40 or 48 -- alto del perfil
	local side = New("Frame", {
		Theme = { BackgroundColor3 = "Sidebar" }, BorderSizePixel = 0,
		Position = UDim2.fromOffset(GAP, TOP), Size = UDim2.new(0, sideW - GAP, 1, -TOP - GAP), Parent = main,
	}, { Corner(14), Stroke() })
	local tabScroll = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(7, 7), Size = UDim2.new(1, -14, 1, -PH - 22),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, Parent = side,
	})
	-- indicador que se desliza hasta la pestana activa
	local pill = New("Frame", {
		Name = "Active", Size = UDim2.new(1, 0, 0, TAB_H), BackgroundColor3 = WHITE, BackgroundTransparency = 0, Visible = false, Parent = tabScroll,
	}, { Corner(11), AccentGrad(15, NumberSequence.new(0.70, 0.90)), New("UIStroke", { Theme = { Color = "Accent" }, Thickness = 1, Transparency = 0.75 }) })
	New("Frame", {
		Size = UDim2.fromOffset(4, 4), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -11, 0.5, 0),
		BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = pill,
	}, { Corner(2), AccentGrad(90), New("UIStroke", { Thickness = 3, Theme = { Color = "Accent2" }, Transparency = 0.75 }) })
	win._tabPill = pill
	local tabList = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 2, Parent = tabScroll,
	}, { List(3) })

	-- Perfil
	local profile = New("Frame", {
		Theme = { BackgroundColor3 = "Surface" }, Size = UDim2.new(1, -14, 0, PH),
		Position = UDim2.new(0, 7, 1, -PH - 7), Parent = side,
	}, { Corner(11), Stroke() })
	local avatar = New("ImageLabel", {
		Size = UDim2.fromOffset(PH - 18, PH - 18), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		Theme = { BackgroundColor3 = "Accent" }, BackgroundTransparency = 0.8, Parent = profile,
	}, { Corner(15) })
	EdgeStroke(avatar, 0, 45, 1.5, true)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok then avatar.Image = img end
	end)
	Label({
		Text = LocalPlayer.DisplayName, Font = F_BOLD, TextSize = 13, Position = UDim2.new(0, PH + 2, 0.5, -16),
		Size = UDim2.new(1, -PH - 8, 0, 17), TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile,
	})
	Label({
		Text = "@" .. LocalPlayer.Name, Font = F_REG, TextSize = 11, Theme = { TextColor3 = "SubText" },
		Position = UDim2.new(0, PH + 2, 0.5, 1), Size = UDim2.new(1, -PH - 8, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile,
	})
	if cfg.HideUser then profile.Visible = false; tabScroll.Size = UDim2.new(1, -14, 1, -14) end

	-- Contenido ----------------------------------------------------------
	local content = New("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(sideW, TOP),
		Size = UDim2.new(1, -sideW, 1, -TOP - GAP), ClipsDescendants = true, Parent = main,
	})
	win.Content, win.TabList = content, tabList

	-- Resize -------------------------------------------------------------
	local grip = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(20, 20), ZIndex = 20, Parent = main,
	})
	mainGrip = grip
	Icon(grip, "move-diagonal-2", "move-diagonal-2", 12, "SubText").ZIndex = 21
	do
		-- Arrastrar hacia dentro = toda la ventana mas pequena; hacia fuera = mas grande.
		-- La esquina superior izquierda se queda fija y el grip sigue al dedo/cursor.
		local resizing, startIn, s0, p0, sz0 = false
		grip.InputBegan:Connect(function(i)
			if isPress(i) and not mainLock.Get() then
				resizing, startIn, s0, p0 = true, i.Position, scale.Scale, root.Position
				sz0 = Vector2.new(root.Size.X.Offset, root.Size.Y.Offset)
			end
		end)
		table.insert(win.Conns, UIS.InputEnded:Connect(function(i)
			if isPress(i) and resizing then
				resizing = false
				win:_set("mainmul", win.MainMul)
				local p = root.Position
				win:_set("main/pos", { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset })
			end
		end))
		table.insert(win.Conns, UIS.InputChanged:Connect(function(i)
			if resizing and isMove(i) then
				local d = i.Position - startIn
				local r = 1 + (d.X / math.max(sz0.X * s0, 1) + d.Y / math.max(sz0.Y * s0, 1)) / 2
				local abs = math.clamp(s0 * r, 0.3, 2)
				win.MainMul = abs / win.BaseScale
				scale.Scale = abs
				root.Position = UDim2.new(p0.X.Scale, p0.X.Offset + sz0.X * (abs - s0) / 2,
					p0.Y.Scale, p0.Y.Offset + sz0.Y * (abs - s0) / 2)
			end
		end))
	end

	win.Root = root
	mainDrag = Draggable(top, root, win.Conns)
	table.insert(win.Conns, UIS.InputEnded:Connect(function(i)
		if isPress(i) and mainDrag.Moved then
			task.delay(0.1, function()
				local p = root.Position
				win:_set("main/pos", { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset })
			end)
		end
	end))

	-- Burbuja minimizada -------------------------------------------------
	local bubble = New("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(50, 50), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 60, 0.5, 0), BackgroundColor3 = WHITE, Visible = false, Parent = self.Gui,
	}, { Corner(17), AccentGrad(45), New("UIStroke", {
		Thickness = 4, Theme = { Color = "Accent" }, Transparency = 0.75, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}) })
	Icon(bubble, cfg.Icon, "zap", 24, "OnAccent")
	local bScale = New("UIScale", { Parent = bubble })
	local bDrag = Draggable(bubble, bubble, win.Conns)
	table.insert(win.Conns, UIS.InputEnded:Connect(function(i)
		if isPress(i) and bDrag.Moved then
			task.delay(0.1, function()
				local p = bubble.Position
				win:_set("bubble/pos", { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset })
			end)
		end
	end))
	win.Bubble = bubble

	-- Animaciones de mostrar/ocultar ------------------------------------
	function win:Open()
		win.Visible, win.Minimized = true, false
		Tween(bScale, 0.2, { Scale = 0 })
		task.delay(0.2, function() if win.Visible then bubble.Visible = false end end)
		root.Visible = true
		Tween(scale, 0.4, { Scale = win.BaseScale * win.MainMul }, Enum.EasingStyle.Back)
	end
	function win:Close()
		win.Visible = false
		Tween(scale, 0.25, { Scale = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.25, function() if not win.Visible then root.Visible = false end end)
	end
	function win:Minimize()
		win:Close()
		win.Minimized = true
		bubble.Visible = win.ShowButton
		bScale.Scale = 0
		Tween(bScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	function win:Toggle()
		if win.Visible then win:Minimize() else win:Open() end
	end

	minBtn.MouseButton1Click:Connect(function() win:Minimize() end)
	bubble.MouseButton1Click:Connect(function()
		if not bDrag.Moved then win:Open() end
	end)
	closeBtn.MouseButton1Click:Connect(function()
		win:Dialog({
			Title = "Close " .. win.Title .. "?",
			Content = "The interface will be removed. Run the script again to reopen it.",
			Buttons = {
				{ Title = "Cancel" },
				{ Title = "Close", Variant = "Primary", Callback = function() win:Destroy() end },
			},
		})
	end)

	table.insert(win.Conns, UIS.InputBegan:Connect(function(i, gpe)
		if gpe then return end
		local k = win.ToggleKey
		if typeof(k) == "string" then k = Enum.KeyCode[k] end
		if i.KeyCode == k then win:Toggle() end
	end))
	win.TogglePad = Gamepad.Valid(cfg.TogglePad or "ButtonL1+ButtonSelect")
	win._padBinds = {}
	table.insert(win.Conns, UIS.InputBegan:Connect(function(i)
		local pressed = Gamepad.Read(i)
		if pressed and pressed == win.TogglePad and Gamepad.Free() then win:Toggle() end
	end))
	-- la pastilla del control solo sale si hay uno; al conectarlo los nombres pueden cambiar (Xbox / PlayStation)
	local function padSeen(on)
		win._padSeen = on
		for o in pairs(win._padBinds) do o:RefreshKeys() end
	end
	win._padSeen = UIS.GamepadEnabled == true
	table.insert(win.Conns, UIS.GamepadConnected:Connect(function() padSeen(true) end))
	table.insert(win.Conns, UIS.GamepadDisconnected:Connect(function() padSeen(UIS.GamepadEnabled == true) end))
	table.insert(win.Conns, UIS.InputBegan:Connect(function(i)
		if not win._padSeen and i.UserInputType.Name:find("^Gamepad") then padSeen(true) end
	end))

	-- Búsqueda -----------------------------------------------------------
	if searchBox then
		-- Pagina de resultados global: busca en todas las pestanas y paneles
		local resPage = New("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
			Theme = { ScrollBarImageColor3 = "Accent" }, ScrollingDirection = Enum.ScrollingDirection.Y,
			Parent = win.Content,
		}, { List(4), Pad(6, 12, 12, 14) })
		local resHead = Label({
			Text = "Results", Font = F_BOLD, TextSize = 20, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = -1, Parent = resPage,
		})
		local resRows = {}
		local TYPE_ICON = {
			Toggle = "toggle-right", Slider = "sliders-horizontal", Button = "mouse-pointer-click", Dropdown = "chevron-down",
			Selector = "chevron-down", Chip = "check", Input = "text-cursor-input", Stepper = "plus", Keybind = "keyboard",
			Colorpicker = "palette",
		}

		local function flash(frame)
			if not frame or not frame.Parent then return end
			local oc, ot = frame.BackgroundColor3, frame.BackgroundTransparency
			frame.BackgroundColor3 = Stux.Theme.Accent
			frame.BackgroundTransparency = 0.65
			Tween(frame, 0.9, { BackgroundTransparency = ot }, Enum.EasingStyle.Quad)
			task.delay(0.95, function()
				if frame.Parent then frame.BackgroundColor3 = oc end
			end)
		end

		local function reveal(e, tab, panel)
			if panel then
				panel:SetVisible(true)
				if panel.SetFolded and panel.Folded then panel:SetFolded(false) end
				if panel._closeEdit then panel._closeEdit(true) end
			end
			if e.Section and e.Section.Open and e.Section.Opened == false then e.Section:Open() end
			-- abre desplegables ocultos que contengan el elemento
			local p = e.Frame.Parent
			local stop = tab and tab.Page
			while p and p ~= stop and p ~= Stux.Gui do
				if Collapsers[p] then Collapsers[p].set(true) end
				if EditViews[p] then EditViews[p]() end
				if p:IsA("GuiObject") and p.Visible == false then p.Visible = true end
				p = p.Parent
			end
			if tab then
				win:SelectTab(tab)
				task.delay(0.15, function()
					local page = tab.Page
					if page and e.Frame.Parent then
						local y = e.Frame.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 20
						page.CanvasPosition = Vector2.new(0, math.max(0, y))
					end
				end)
			end
			task.delay(0.2, function() flash(e.Frame) end)
		end

		local function clearRows()
			for _, r in ipairs(resRows) do r:Destroy() end
			table.clear(resRows)
		end

		local function showResults(on)
			resPage.Visible = on
			if on then
				win.CurrentPage = resPage
				for _, t in ipairs(win.Tabs) do t.Page.Visible = false end
			else
				local tab = win.CurrentTab
				if tab then
					win.CurrentPage = tab.Page
					tab.Page.Visible = true
				end
			end
		end

		local function addRow(e, label, tab, panel, order)
			local row = New("TextButton", {
				Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Surface" },
				Size = UDim2.new(1, 0, 0, 46), LayoutOrder = order, Parent = resPage,
			}, { Corner(12), Stroke() })
			local ic = Tile(row, TYPE_ICON[e.Obj.Type or ""] or "search", "search", 28)
			ic.AnchorPoint, ic.Position = Vector2.new(0, 0.5), UDim2.new(0, 9, 0.5, 0)
			Label({
				Text = tostring(e.Obj.Title), Font = F_BOLD, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(47, 7), Size = UDim2.new(1, -59, 0, 17), Parent = row,
			})
			Label({
				Text = label, Font = F_REG, TextSize = 11, Theme = { TextColor3 = "SubText" },
				TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(47, 24), Size = UDim2.new(1, -59, 0, 14),
				Parent = row,
			})
			row.MouseEnter:Connect(function() Tween(row, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover }) end)
			row.MouseLeave:Connect(function() Tween(row, 0.15, { BackgroundTransparency = Stux.Theme.T.Surface }) end)
			row.MouseButton1Click:Connect(function()
				searchBox.Text = ""
				reveal(e, tab, panel)
			end)
			table.insert(resRows, row)
		end

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
			clearRows()
			if q == "" then showResults(false) return end
			showResults(true)
			local n = 0
			local function scan(list, tab, panel, where)
				for _, e in ipairs(list) do
					local title = tostring(e.Obj.Title or "")
					if title ~= "" and n < 40 then
						local hay = (title .. " " .. tostring(e.Obj.Desc or "")):lower()
						if hay:find(q, 1, true) then
							n = n + 1
							local label = where
							if e.Section and e.Section.Title then label = where .. "  /  " .. tostring(e.Section.Title) end
							addRow(e, label, tab, panel, n)
						end
					end
				end
			end
			for _, tab in ipairs(win.Tabs) do scan(tab.Elements, tab, nil, tab.Title) end
			for _, pn in ipairs(win.FloatPanels or {}) do scan(pn.Tab.Elements, nil, pn, "Panel: " .. tostring(pn.Title)) end
			resHead.Text = n == 0 and "No results" or ("Results  (" .. n .. ")")
		end)
		win.SearchBox = searchBox
	end

	-- Configuracion guardada, posicion de notificaciones y bucle de guardado
	win:_loadCfg()
	win:_restore()
	-- el candado se lee aqui: antes se consultaba sin haber cargado la config y nunca se recordaba
	mainLock.Set(win:_get("lock/main", false) == true, true)
	mainDrag.Locked = mainLock.Get()
	mainGrip.Visible = not mainLock.Get()
	Stux:SetNotifyPosition(win:_get("notifypos", cfg.NotifyPosition or Stux.NotifyPos))
	task.spawn(function()
		while win.Alive do
			task.wait(0.3)
			if win.Alive then win:_flushCfg() end
		end
	end)

	-- Entrada
	Tween(scale, 0.5, { Scale = win.BaseScale * win.MainMul }, Enum.EasingStyle.Back)
	return win
end

function Window:Tab(cfg)
	cfg = cfg or {}
	local win = self
	local tab = setmetatable({ Elements = {}, Sections = {}, Window = win, Title = cfg.Title or "Tab" }, Elements)
	tab.Tab = tab

	local btn = New("TextButton", {
		Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Hover" }, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TAB_H), LayoutOrder = (function() win.TabOrder = win.TabOrder + 1 return win.TabOrder end)(), Parent = win.TabList,
	}, { Corner(10) })
	local tileS = TAB_H - 12
	local tile = New("Frame", {
		Size = UDim2.fromOffset(tileS, tileS), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0),
		Theme = { BackgroundColor3 = "Text" }, BackgroundTransparency = 0.93, Parent = btn,
	}, { Corner(8) })
	local tileLit = LitLayer(tile, 8, 45)
	local ic = Icon(tile, cfg.Icon, "circle-dot", 15, "SubText")
	ic.ZIndex = 2
	local txt = Label({
		Text = tab.Title, Font = F_MED, TextSize = 13, Theme = { TextColor3 = "SubText" },
		Position = UDim2.fromOffset(tileS + 15, 0), Size = UDim2.new(1, -tileS - 34, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
	})
	win._tabItems = win._tabItems or {}
	table.insert(win._tabItems, { Frame = btn, H = TAB_H, Tab = tab })

	local page = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
		Theme = { ScrollBarImageColor3 = "Accent" }, ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = win.Content,
	}, { List(6), Pad(6, 12, 12, 14) })
	local headerFrame = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = -1, Parent = page,
	}, { Pad(1, 5, 1, 1) })
	local heroH = IsMobile and 54 or 64
	local hero = New("Frame", {
		BackgroundColor3 = WHITE, Size = UDim2.new(1, 0, 0, heroH), AutomaticSize = Enum.AutomaticSize.Y, Parent = headerFrame,
	}, { Corner(15), AccentGrad(12, NumberSequence.new(0.70, 0.90)), New("UIStroke", {
		Theme = { Color = "Accent" }, Thickness = 1, Transparency = 0.72,
	}) })
	Sheen(hero, 16, 2)
	local ghost = Icon(hero, cfg.Icon, "circle-dot", heroH - 12, "Text")
	ghost.ImageTransparency = 0.88
	ghost.Position = UDim2.new(1, -heroH * 0.7, 0.5, 0)
	local heroTile = Tile(hero, cfg.Icon, "circle-dot", heroH - 24, true)
	heroTile.AnchorPoint = Vector2.new(0, 0.5)
	heroTile.Position = UDim2.new(0, 13, 0.5, 0)
	local heroTexts = New("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(heroH + 2, 0), Size = UDim2.new(1, -heroH * 2 - 16, 0, heroH),
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 2, Parent = hero,
	}, { List(0, nil, nil, Enum.VerticalAlignment.Center), Pad(8, 8, 0, 0) })
	local heroTitle = Label({
		Text = tab.Title, Font = F_BLACK, TextSize = IsMobile and 18 or 20, Size = UDim2.new(1, 0, 0, 24),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = heroTexts,
	})
	if cfg.Desc then
		Label({
			Text = cfg.Desc, Font = F_MED, TextSize = 12, Theme = { TextColor3 = "SubText" }, TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = heroTexts,
		})
	end
	-- al entrar en la pestana, el icono de fondo se desliza a su sitio
	function tab._enter()
		ghost.Position = UDim2.new(1, -heroH * 0.7 + 26, 0.5, 0)
		ghost.ImageTransparency = 1
		Tween(ghost, 0.6, { Position = UDim2.new(1, -heroH * 0.7, 0.5, 0), ImageTransparency = 0.88 })
	end
	tab.Container, tab.Page, tab.Button = page, page, btn

	function tab:_render(on)
		if on then Tween(btn, 0.2, { BackgroundTransparency = 1 }) end
		Tween(txt, 0.25, { TextColor3 = on and Stux.Theme.Text or Stux.Theme.SubText })
		txt.Font = on and F_BOLD or F_MED
		Tween(ic, 0.25, { ImageColor3 = on and Stux.Theme.OnAccent or Stux.Theme.SubText })
		Tween(tileLit, 0.25, { BackgroundTransparency = on and 0 or 1 })
		Registry[ic] = { ImageColor3 = on and "OnAccent" or "SubText" }
		Registry[txt] = { TextColor3 = on and "Text" or "SubText" }
	end
	table.insert(Refreshers, function() if btn.Parent then tab:_render(win.CurrentTab == tab) end end)

	btn.MouseEnter:Connect(function() if win.CurrentTab ~= tab then Tween(btn, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover + 0.02 }) end end)
	btn.MouseLeave:Connect(function() if win.CurrentTab ~= tab then Tween(btn, 0.15, { BackgroundTransparency = 1 }) end end)
	btn.MouseButton1Click:Connect(function() win:SelectTab(tab) end)

	function tab:Select() win:SelectTab(tab) end
	function tab:SetTitle(t) tab.Title = t; txt.Text = t; heroTitle.Text = t end
	function tab:Destroy() btn:Destroy(); page:Destroy(); win:_movePill() end

	table.insert(win.Tabs, tab)
	tab:_render(false)
	if #win.Tabs == 1 then win:SelectTab(tab) end
	return tab
end

-- Lleva el indicador hasta la pestana activa
function Window:_movePill(instant)
	local pill, y = self._tabPill, 0
	if not pill then return end
	for _, it in ipairs(self._tabItems or {}) do
		if it.Frame.Parent and it.Frame.Visible then
			if it.Tab and it.Tab == self.CurrentTab then
				local goal = UDim2.fromOffset(0, y)
				if instant or not pill.Visible then pill.Position = goal else Tween(pill, 0.38, { Position = goal }, Enum.EasingStyle.Quint) end
				pill.Visible = true
				return
			end
			y = y + it.H + 3
		end
	end
	pill.Visible = false
end

function Window:SelectTab(tab)
	if typeof(tab) == "number" then tab = self.Tabs[tab] end
	if not tab or self.CurrentTab == tab then return end
	local old = self.CurrentTab
	local dir = 1
	if old then
		for i, t in ipairs(self.Tabs) do
			if t == old then dir = -1 elseif t == tab then dir = (dir == -1) and 1 or -1 end
		end
		local io, it
		for i, t in ipairs(self.Tabs) do if t == old then io = i end if t == tab then it = i end end
		dir = (it and io and it > io) and 1 or -1
	end
	self.CurrentTab = tab
	self.CurrentPage = tab.Page
	self:_movePill()
	if self.SearchBox then self.SearchBox.Text = "" end
	for _, t in ipairs(self.Tabs) do
		t:_render(t == tab)
		if t ~= tab then t.Page.Visible = false end
	end
	tab.Page.Visible = true
	tab.Page.Position = UDim2.fromOffset(0, old and 22 * dir or 0)
	if tab._enter then tab._enter() end
	Tween(tab.Page, 0.4, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
end

function Window:Divider()
	self.TabOrder = self.TabOrder + 1
	local hold = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 9), LayoutOrder = self.TabOrder, Parent = self.TabList,
	})
	New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BackgroundTransparency = 0.3, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, 1), Parent = hold,
	})
	self._tabItems = self._tabItems or {}
	table.insert(self._tabItems, { Frame = hold, H = 9 })
end

function Window:Dialog(cfg)
	cfg = cfg or {}
	local overlay = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1), ZIndex = 100, Parent = self.Main,
	}, { Corner(18) })
	local box = New("Frame", {
		Theme = { BackgroundColor3 = "Background" }, BackgroundTransparency = 0.05, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(330, 0), AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 101, Parent = overlay,
	}, { Corner(18), Pad(18), List(8) })
	EdgeStroke(box, 0.15, 35, 1.3)
	local sc = New("UIScale", { Scale = 0.85, Parent = box })
	Label({
		Text = cfg.Title or "Dialog", Font = F_BOLD, TextSize = 16, Size = UDim2.new(1, 0, 0, 22),
		ZIndex = 102, LayoutOrder = 1, Parent = box,
	})
	if cfg.Content then
		Label({
			Text = cfg.Content, Font = F_REG, TextSize = 13, TextWrapped = true, Theme = { TextColor3 = "SubText" },
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 102, LayoutOrder = 2, Parent = box,
		})
	end
	local row = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), ZIndex = 102, LayoutOrder = 3, Parent = box,
	}, { List(8, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Bottom) })

	local function close()
		Tween(overlay, 0.2, { BackgroundTransparency = 1 })
		Tween(sc, 0.2, { Scale = 0.85 })
		task.delay(0.2, function() overlay:Destroy() end)
	end
	local buttons = cfg.Buttons or { { Title = "OK" } }
	for i, b in ipairs(buttons) do
		local primary = b.Variant == "Primary"
		-- el texto va en su propia etiqueta: un UIGradient en el boton tambien tenia el texto
		local bt = New("TextButton", {
			Text = "", AutoButtonColor = false, Size = UDim2.new(1 / #buttons, -8 * (#buttons - 1) / #buttons, 0, 36), LayoutOrder = i,
			BackgroundColor3 = primary and WHITE or Stux.Theme.Hover, BackgroundTransparency = primary and 0 or Stux.Theme.T.Hover,
			ZIndex = 103, Parent = row,
		}, { Corner(11) })
		Label({
			Text = b.Title or "OK", Font = F_BOLD, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
			Theme = { TextColor3 = primary and "OnAccent" or "Text" }, Size = UDim2.fromScale(1, 1), ZIndex = 104, Parent = bt,
		})
		if primary then AccentGrad(20).Parent = bt else Stroke().Parent = bt end
		bt.MouseEnter:Connect(function() Tween(bt, 0.15, { BackgroundTransparency = primary and 0.12 or Stux.Theme.T.Hover - 0.06 }) end)
		bt.MouseLeave:Connect(function() Tween(bt, 0.2, { BackgroundTransparency = primary and 0 or Stux.Theme.T.Hover }) end)
		bt.MouseButton1Click:Connect(function()
			close()
			safeCall(b.Callback)
		end)
	end
	Tween(overlay, 0.25, { BackgroundTransparency = 0.45 })
	Tween(sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	return { Close = close }
end

function Window:Notify(cfg) return Stux:Notify(cfg) end
function Window:SetToggleKey(k) self.ToggleKey = k end
function Window:OnDestroy(fn) table.insert(self.OnDestroyFns, fn) end
function Window:SetTitle(t) self.Title = t; if self._titleLbl then self._titleLbl.Text = tostring(t) end end
function Window:EditOpenButton() end -- compat WindUI

function Window:Destroy()
	for _, fn in ipairs(self.OnDestroyFns) do safeCall(fn) end
	for _, c in ipairs(self.Conns) do pcall(function() c:Disconnect() end) end
	self.Main.Parent:Destroy()
	if self.Bubble then self.Bubble:Destroy() end
	Stux.Window = nil
end

----------------------------------------------------------------------
-- Configs
----------------------------------------------------------------------
local hasFS = typeof(writefile) == "function" and typeof(readfile) == "function"

local function cfgPath(win, name)
	return win.Folder .. "/configs/" .. name .. ".json"
end

local function ensureFolders(win)
	if not hasFS then return false end
	pcall(function()
		if not isfolder(win.Folder) then makefolder(win.Folder) end
		if not isfolder(win.Folder .. "/configs") then makefolder(win.Folder .. "/configs") end
	end)
	return true
end

function Window:SaveConfig(name)
	if not ensureFolders(self) then return false, "Tu executor no soporta archivos" end
	local data = {}
	for flag, o in pairs(Stux.Options) do
		local v = o.Value
		if o.Type == "Colorpicker" then v = o.Value:ToHex() end
		data[flag] = { Type = o.Type, Value = v }
	end
	local ok, err = pcall(writefile, cfgPath(self, name or "default"), HttpService:JSONEncode(data))
	return ok, err
end

function Window:LoadConfig(name)
	if not hasFS then return false, "Tu executor no soporta archivos" end
	local path = cfgPath(self, name or "default")
	if not (isfile and isfile(path)) then return false, "No existe la config" end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if not ok then return false, "Config corrupta" end
	for flag, d in pairs(data) do
		local o = Stux.Options[flag]
		if o and o.Set then
			pcall(function()
				if o.Type == "Colorpicker" then o:Set(Color3.fromHex(d.Value)) else o:Set(d.Value) end
			end)
		end
	end
	return true
end

function Window:ListConfigs()
	local out = {}
	if not (hasFS and listfiles) then return out end
	ensureFolders(self)
	local ok, files = pcall(listfiles, self.Folder .. "/configs")
	if not ok then return out end
	for _, f in ipairs(files) do
		local n = f:match("([^/\\]+)%.json$")
		if n then table.insert(out, n) end
	end
	return out
end

function Window:DeleteConfig(name)
	if hasFS and delfile then return pcall(delfile, cfgPath(self, name)) end
	return false
end

-- Pestaña de ajustes lista para usar
function Window:SettingsTab(cfg)
	cfg = cfg or {}
	local win = self
	local tab = win:Tab({ Title = cfg.Title or "Ajustes", Icon = cfg.Icon or "settings", Desc = "Tema, atajos y configuraciones" })

	local ui = tab:Section({ Title = "Interfaz" })
	local names = {}
	for n in pairs(Stux.Themes) do table.insert(names, n) end
	table.sort(names)
	ui:Dropdown({
		Title = "Tema", Desc = "Cambia los colores de la interfaz", Values = names, Value = Stux.Theme.Name,
		Callback = function(v) if v then Stux:SetTheme(v) end end,
	})
	ui:Keybind({
		Title = "Tecla para mostrar/ocultar", Value = typeof(win.ToggleKey) == "EnumItem" and win.ToggleKey.Name or win.ToggleKey,
		ChangedCallback = function(k) if k ~= "None" then win.ToggleKey = Enum.KeyCode[k] end end,
	})
	ui:Keybind({
		Title = "Boton del control para mostrar/ocultar", Pad = true, Value = win.TogglePad,
		ChangedCallback = function(b) win.TogglePad = b end,
	})
	ui:Slider({
		Title = "Escala", Value = { Min = 30, Max = 130, Default = math.floor(win.BaseScale * 100) }, Step = 5,
		Callback = function(v)
			win:SetScale(v / 100)
		end,
	})

	local cs = tab:Section({ Title = "Configuraciones" })
	local cname = "default"
	cs:Input({ Title = "Nombre", Value = "default", Callback = function(t) if t ~= "" then cname = t end end })
	local list = cs:Dropdown({
		Title = "Guardadas", Values = win:ListConfigs(), Callback = function(v) if v then cname = v end end,
	})
	cs:Button({
		Title = "Guardar", Desc = "Guarda todos los valores con Flag", Callback = function()
			local ok, err = win:SaveConfig(cname)
			Stux:Notify({ Title = ok and "Guardado" or "Error", Content = ok and ("Config '" .. cname .. "' guardada") or tostring(err), Duration = 3 })
			list:Refresh(win:ListConfigs(), true)
		end,
	})
	cs:Button({
		Title = "Cargar", Callback = function()
			local ok, err = win:LoadConfig(cname)
			Stux:Notify({ Title = ok and "Cargado" or "Error", Content = ok and ("Config '" .. cname .. "' aplicada") or tostring(err), Duration = 3 })
		end,
	})
	cs:Button({
		Title = "Eliminar", Callback = function()
			win:DeleteConfig(cname)
			list:Refresh(win:ListConfigs())
		end,
	})
	return tab
end

----------------------------------------------------------------------
-- Compatibilidad StuxLib: grupos, paneles flotantes, steal bar, ajustes
----------------------------------------------------------------------
local TOUCH_UI = IsMobile

local function sectionRef(self)
	return self.SectionRef or (self.IsSection and self or nil)
end

local function subContainer(self, container, extra)
	local c = setmetatable({
		Container = container, Window = self.Window, Tab = self.Tab, Compact = true, SectionRef = sectionRef(self),
	}, Elements)
	for k, v in pairs(extra or {}) do c[k] = v end
	return c
end

local function textBtn(parent, w, h)
	return New("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Parent = parent,
	})
end

---------------------------------- Boton (modo compacto = pill)
local oldButton = Elements.Button
function Elements:Button(cfg)
	if not self.Compact then return oldButton(self, cfg) end
	cfg = cfg or {}
	local primary = cfg.Style == "Primary"
	local btn = New("TextButton", {
		Text = "", AutoButtonColor = false, ClipsDescendants = true,
		BackgroundColor3 = WHITE, Theme = (not primary) and { BackgroundColor3 = "Hover" } or nil,
		BackgroundTransparency = primary and 0 or Stux.Theme.T.Hover,
		Size = UDim2.new(1, 0, 0, TOUCH_UI and 36 or 32), LayoutOrder = nextOrder(self.Window), Parent = self.Container,
	}, { Corner(10) })
	local st
	if primary then
		AccentGrad(20).Parent = btn
		local flare = New("UIGradient", { Rotation = 20, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 1), NumberSequenceKeypoint.new(0.5, 0.55),
			NumberSequenceKeypoint.new(0.65, 1), NumberSequenceKeypoint.new(1, 1),
		}) })
		New("Frame", { Name = "Flare", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Parent = btn }, { Corner(10), flare })
		Sheen(btn, 12, 2)
		btn.MouseEnter:Connect(function()
			flare.Offset = Vector2.new(-1, 0)
			Tween(flare, 0.75, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Quad)
		end)
	else
		st = Stroke()
		st.Parent = btn
	end
	local scale = New("UIScale", { Parent = btn })

	local center = New("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 3, Parent = btn,
	}, { List(6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
	local ic
	if cfg.Icon then
		ic = Icon(center, cfg.Icon, "circle-dot", 14, primary and "OnAccent" or "Accent")
		ic.AnchorPoint = Vector2.zero; ic.Position = UDim2.new()
	end
	local lbl = Label({
		Text = cfg.Title or "Button", Font = F_BOLD, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
		Theme = { TextColor3 = primary and "OnAccent" or "Text" }, Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = center,
	})

	btn.MouseEnter:Connect(function()
		Tween(btn, 0.15, { BackgroundTransparency = primary and 0.12 or Stux.Theme.T.Hover - 0.06 })
		if st then Tween(st, 0.15, { Color = Stux.Theme.Accent, Transparency = 0.35 }) end
	end)
	btn.MouseLeave:Connect(function()
		Tween(btn, 0.2, { BackgroundTransparency = primary and 0 or Stux.Theme.T.Hover })
		if st then Tween(st, 0.2, { Color = Stux.Theme.Stroke, Transparency = Stux.Theme.T.Stroke }) end
	end)
	btn.MouseButton1Down:Connect(function(x, y)
		Tween(scale, 0.08, { Scale = 0.96 })
		Ripple(btn, Vector2.new(x, y))
	end)
	local function release() Tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back) end
	btn.MouseButton1Up:Connect(release)
	btn.MouseLeave:Connect(release)

	local obj = { Frame = btn, Row = btn, Title = cfg.Title, Locked = false, Type = "Button" }
	function obj:SetTitle(t) obj.Title = t; lbl.Text = t end
	function obj:SetDesc() end
	function obj:SetVisible(v) btn.Visible = v end
	function obj:Destroy() btn:Destroy() end
	function obj:Lock() obj.Locked = true end
	function obj:Unlock() obj.Locked = false end
	local skipClick -- true si ese toque era para asignar un boton del control
	btn.MouseButton1Click:Connect(function()
		if obj.Locked or (skipClick and skipClick()) then return end
		safeCall(cfg.Callback)
	end)

	-- Atajo editable (solo botones de los paneles flotantes): click derecho = tecla (no en telefono),
	-- iconito del control a la derecha = boton del control
	local win, panel = self.Window, nil
	for _, pn in ipairs(win.FloatPanels or {}) do
		if pn.Tab == self.Tab then panel = pn break end
	end
	if panel then
		local bindKey = "bind/" .. tostring(panel.Name) .. "/" .. tostring(cfg.Title)
		local bound = tostring(win:_get(bindKey, "None"))
		if bound ~= "None" and not Enum.KeyCode[bound] then bound = "None" end
		if TOUCH_UI then bound = "None" end
		local listening, listenId = false, 0
		local padKey = "pad/" .. tostring(panel.Name) .. "/" .. tostring(cfg.Title)
		local padBound = Gamepad.Valid(win:_get(padKey, "None"))
		local padListening, padId, quiet, showPad = false, 0, 0, nil
		local keyLbl = Label({
			Text = "", Font = F_BOLD, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center,
			Theme = { TextColor3 = primary and "OnAccent" or "SubText" }, Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3, Visible = false, Parent = center,
		})
		local function show()
			lbl.Visible = not padListening
			if ic then ic.Visible = not padListening end
			if padListening then
				keyLbl.Text = "Press a button..."
			elseif listening then
				keyLbl.Text = "[ press a key ]"
			else
				local t = {}
				if bound ~= "None" then t[1] = "[" .. bound .. "]" end
				keyLbl.Text = t[1] or ""
			end
			keyLbl.Visible = keyLbl.Text ~= ""
			if showPad then showPad() end
		end

		-- control: pastilla a la derecha (solo si hay un control conectado)
		local pill = New("TextButton", {
			Name = "PadBind", Text = "", Font = F_BOLD, TextSize = 10, AutoButtonColor = false, Visible = false, ZIndex = 6,
			Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" },
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.new(0, 30, 1, -8), Parent = btn,
		}, { Corner(7) })
		local padIcon = Icon(pill, "gamepad-2", "gamepad", 15, "SubText")
		padIcon.ZIndex = 7
		function showPad()
			local on = win._padSeen == true
			local t = ""
			if padListening then
				t = padBound ~= "None" and "Clear" or "Cancel"
			elseif padBound ~= "None" then
				t = Gamepad.Label(padBound):gsub(" ", "")
			end
			local w = t == "" and 30 or #t * 6 + 12
			pill.Visible = on
			pill.Text = t
			padIcon.Visible = t == ""
			pill.Size = UDim2.new(0, w, 1, -8)
			center.Position = UDim2.new(0.5, on and -math.floor(w / 2) or 0, 0.5, 0)
			-- el nombre se achica si el panel es angosto, para no pegarse con la pastilla
			local wide = btn.AbsoluteSize.X / math.max(btn.AbsoluteSize.Y / (TOUCH_UI and 36 or 32), 0.01)
			local room = wide - w - 20 - (ic and 20 or 0) - (keyLbl.Visible and #keyLbl.Text * 6 + 6 or 0)
			lbl.TextSize = (not on or wide < 1) and 13 or math.clamp(math.floor(13 * room / (math.max(#lbl.Text, 1) * 8.2)), 8, 13)
		end
		show()
		local function stopPad()
			if not padListening then return end
			padListening = false
			quiet = os.clock() + 0.4
			Gamepad.Release()
			show()
		end
		function obj:SetPad(b, silent)
			b = Gamepad.Valid(b)
			stopPad()
			if b ~= "None" then
				if win.TogglePad == b and not silent then
					Stux:Notify({ Title = "Controller", Content = Gamepad.Label(b) .. " already opens the hub, use another one" })
					return
				end
				-- un boton del control sirve para una sola funcion
				for o in pairs(win._padBinds) do
					if o ~= obj and o:GetPad() == b then o:SetPad("None", silent) end
				end
			end
			padBound = b
			show()
			if not silent then win:_set(padKey, b) end
		end
		function obj:GetPad() return padBound end
		function obj:RefreshKeys() show() end
		win._padBinds[obj] = true
		btn.Destroying:Connect(function() stopPad() win._padBinds[obj] = nil end)

		btn:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() showPad() end)
		pill.MouseButton1Click:Connect(function()
			if obj.Locked or os.clock() < quiet then return end
			if padListening then obj:SetPad("None") return end -- "Clear" / "Cancel"
			padListening = true
			padId = padId + 1
			local id = padId
			Gamepad.Hold()
			show()
			task.delay(8, function() if padId == id then stopPad() end end)
		end)
		function skipClick()
			if padListening then stopPad() return true end
			return os.clock() < quiet
		end
		table.insert(win.Conns, UIS.InputBegan:Connect(function(i)
			local pressed = Gamepad.Read(i)
			if not pressed or not btn.Parent then return end
			if padListening then
				obj:SetPad(pressed == padBound and "None" or pressed) -- el mismo otra vez = quitarlo
			elseif pressed == padBound and not obj.Locked and Gamepad.Free() then
				-- se ve en el boton que el control lo activo
				Tween(scale, 0.06, { Scale = 0.93 })
				task.delay(0.08, release)
				safeCall(cfg.Callback)
			end
		end))

		-- teclado
		function obj:SetKey(k, silent)
			bound = typeof(k) == "EnumItem" and k.Name or tostring(k or "None")
			if bound ~= "None" and not Enum.KeyCode[bound] then bound = "None" end
			listening = false
			show()
			if not silent then win:_set(bindKey, bound) end
		end
		function obj:GetKey() return bound end
		local function startListening()
			if obj.Locked then return end
			listening = true
			listenId = listenId + 1
			local id = listenId
			show()
			task.delay(8, function() if listening and listenId == id then listening = false show() end end)
		end
		if not TOUCH_UI then btn.MouseButton2Click:Connect(startListening) end
		table.insert(win.Conns, UIS.InputBegan:Connect(function(i, gpe)
			if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if listening then
				if i.KeyCode == Enum.KeyCode.Backspace or i.KeyCode == Enum.KeyCode.Escape then
					obj:SetKey("None")
				elseif i.KeyCode ~= Enum.KeyCode.Unknown then
					obj:SetKey(i.KeyCode)
				end
				return
			end
			if gpe or bound == "None" or obj.Locked then return end
			if i.KeyCode.Name == bound and btn.Parent then safeCall(cfg.Callback) end
		end))
	end
	table.insert(self.Tab.Elements, { Frame = btn, Obj = obj, Section = sectionRef(self) })
	return obj
end

---------------------------------- Wrappers estilo StuxLib
function Elements:CreateToggle(o)
	o = o or {}
	return self:Toggle({
		Title = o.Name, Desc = o.Desc, Icon = o.Icon, Default = o.Default, Value = o.Value, Flag = o.Flag,
		Callback = o.Callback, CallOnStart = false, Type = o.Type,
	})
end

function Elements:CreateSlider(o)
	o = o or {}
	return self:Slider({
		Title = o.Name, Desc = o.Desc, Icon = o.Icon,
		Value = { Min = o.Min or 0, Max = o.Max or 100, Default = o.Default },
		Step = o.Increment or o.Step or 1, Flag = o.Flag, Callback = o.Callback, Suffix = o.Suffix,
	})
end

function Elements:CreateButton(o)
	o = o or {}
	return self:Button({ Title = o.Name, Desc = o.Desc, Icon = o.Icon, Callback = o.Callback, Style = o.Style })
end

function Elements:CreateTextbox(o)
	o = o or {}
	return self:Input({
		Title = o.Name, Desc = o.Desc, Icon = o.Icon, Placeholder = o.Placeholder, Default = o.Default,
		Flag = o.Flag, Callback = o.Callback,
	})
end

function Elements:CreateKeybind(o)
	o = o or {}
	return self:Keybind({
		Title = o.Name, Desc = o.Desc, Icon = o.Icon, Value = o.Default, Flag = o.Flag,
		Callback = o.Callback, ChangedCallback = o.ChangedCallback,
	})
end

function Elements:CreateColorpicker(o)
	o = o or {}
	return self:Colorpicker({ Title = o.Name, Desc = o.Desc, Icon = o.Icon, Default = o.Default, Flag = o.Flag, Callback = o.Callback })
end

function Elements:CreateLabel(text)
	local holder = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(self.Window), Parent = self.Container,
	}, { Pad(2, 2, 8, 8) })
	local lbl = Label({
		Text = tostring(text or ""), Font = F_REG, TextSize = 12, TextWrapped = true, Theme = { TextColor3 = "SubText" },
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = holder,
	})
	local obj = { Frame = holder, Row = holder, Title = tostring(text or "") }
	function obj:Set(t) obj.Title = tostring(t); lbl.Text = obj.Title end
	function obj:Get() return lbl.Text end
	function obj:SetVisible(v) holder.Visible = v end
	function obj:Destroy() holder:Destroy() end
	table.insert(self.Tab.Elements, { Frame = holder, Obj = obj, Section = sectionRef(self) })
	return obj
end

---------------------------------- Stepper
function Elements:CreateStepper(o)
	o = o or {}
	local min, max = o.Min or 0, o.Max or 100
	local value = math.clamp(math.floor((tonumber(o.Default) or min) + 0.5), min, max)
	local obj, card, _, right = Card(self, { Title = o.Name, Desc = o.Desc, Icon = o.Icon }, 98, false)
	local hold = New("Frame", {
		Theme = { BackgroundColor3 = "Field" }, Size = UDim2.new(1, 0, 0, 28), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0), Parent = right,
	}, { Corner(9), Stroke() })
	local minus, plus = textBtn(hold, 24, 22), textBtn(hold, 24, 22)
	minus.Position = UDim2.fromOffset(3, 3)
	plus.AnchorPoint, plus.Position = Vector2.new(1, 0), UDim2.new(1, -3, 0, 3)
	for _, b in ipairs({ minus, plus }) do
		Bind(b, "BackgroundColor3", "Accent")
		b.BackgroundTransparency = 0.86
		Corner(7).Parent = b
	end
	Icon(minus, "minus", "minus", 13, "Accent")
	Icon(plus, "plus", "plus", 13, "Accent")
	local val = Label({
		Text = "", Font = F_BOLD, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -56, 1, 0), Parent = hold,
	})
	local function render() val.Text = tostring(value) end
	function obj:Set(v, silent)
		v = tonumber(v)
		if not v then return end
		v = math.clamp(math.floor(v + 0.5), min, max)
		local changed = v ~= value
		value = v
		obj.Value = v
		render()
		if changed and not silent then safeCall(o.Callback, v) end
	end
	function obj:Get() return value end
	for _, b in ipairs({ { minus, -1 }, { plus, 1 } }) do
		b[1].MouseButton1Click:Connect(function() if not obj.Locked then obj:Set(value + b[2]) end end)
		b[1].MouseEnter:Connect(function() Tween(b[1], 0.15, { BackgroundTransparency = 0.7 }) end)
		b[1].MouseLeave:Connect(function() Tween(b[1], 0.15, { BackgroundTransparency = 0.86 }) end)
	end
	obj.Value = value
	render()
	register(o, obj, "Stepper", self)
	return obj
end

---------------------------------- Selector (segmentado o dropdown)
function Elements:CreateSelector(o)
	o = o or {}
	local options = o.Options or {}
	if #options > 3 then
		return self:Dropdown({
			Title = o.Name, Desc = o.Desc, Icon = o.Icon, Values = options, Value = o.Default or options[1],
			Flag = o.Flag, Callback = o.Callback,
		})
	end
	local n = math.max(#options, 1)
	local segW = 62
	-- 3 opciones no caben junto al titulo en un panel flotante
	local stacked = n > 2 and self.Compact == true and rawget(self.Tab, "Page") == nil
	local obj, card, _, right = Card(self, { Title = o.Name, Desc = o.Desc, Icon = o.Icon }, stacked and 0 or n * segW + 8, false)
	local track = New("Frame", {
		Theme = { BackgroundColor3 = "Field" }, Size = UDim2.new(1, 0, 0, stacked and 32 or 28), AnchorPoint = stacked and Vector2.zero or Vector2.new(1, 0.5),
		Position = stacked and UDim2.new() or UDim2.new(1, 0, 0.5, 0), LayoutOrder = 2, Parent = stacked and card or right,
	}, { Corner(9), Stroke() })
	local pill = New("Frame", {
		Size = UDim2.new(1 / n, -4, 1, -4), Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = WHITE,
		ZIndex = 2, Parent = track,
	}, { Corner(7), AccentGrad(20) })
	local current = o.Default or options[1]
	local labels = {}
	local function index(v)
		for i, x in ipairs(options) do if x == v then return i end end
		return 1
	end
	local function render(instant)
		local i = index(current)
		Tween(pill, instant and 0 or 0.25, { Position = UDim2.new((i - 1) / n, 2, 0, 2) }, Enum.EasingStyle.Quint)
		for k, l in ipairs(labels) do
			local key = k == i and "OnAccent" or "SubText"
			Registry[l] = { TextColor3 = key }
			Tween(l, instant and 0 or 0.2, { TextColor3 = Stux.Theme[key] })
		end
	end
	for i, name in ipairs(options) do
		local b = New("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 3,
			Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0), Parent = track,
		})
		labels[i] = Label({
			Text = tostring(name), Font = F_BOLD, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = b,
		})
		b.MouseButton1Click:Connect(function()
			if not obj.Locked then obj:Set(name) end
		end)
	end
	function obj:Set(v, silent)
		local found = false
		for _, x in ipairs(options) do if x == v then found = true end end
		if not found then return end
		local changed = v ~= current
		current = v
		obj.Value = v
		render()
		if changed and not silent then safeCall(o.Callback, v) end
	end
	function obj:Get() return current end
	obj.Value = current
	table.insert(Refreshers, function() if track.Parent then render(true) end end)
	render(true)
	register(o, obj, "Selector", self)
	return obj
end

---------------------------------- Chips (cuadricula de toggles)
function Elements:CreateChips(o)
	o = o or {}
	local cols = math.max(1, o.Columns or 2)
	local gap = 4
	local wrap = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(self.Window), Parent = self.Container,
	})
	local grid = New("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = wrap,
	}, { New("UIGridLayout", {
		CellPadding = UDim2.fromOffset(gap, gap),
		CellSize = UDim2.new(1 / cols, -(gap * (cols - 1)) / cols, 0, TOUCH_UI and 36 or 31),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}) })
	local chips = {}
	for i, item in ipairs(o.Items or {}) do
		local on = (item.Default or item.Value) == true
		local btn = New("TextButton", {
			Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Field" }, LayoutOrder = i, Parent = grid,
		}, { Corner(9) })
		local st = Stroke()
		st.Parent = btn
		local dot = New("Frame", {
			Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
			BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = btn,
		}, { Corner(5), AccentGrad(45) })
		local dotStroke = New("UIStroke", { Thickness = 1, Theme = { Color = "SubText" }, Transparency = 0.4, Parent = dot })
		local dotTick = Icon(dot, "check", "check", 10, "OnAccent")
		dotTick.ImageTransparency = 1
		local lbl = Label({
			Text = tostring(item.Name), Font = F_MED, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(29, 0), Size = UDim2.new(1, -34, 1, 0), Parent = btn,
		})
		local chip = { Row = btn, Frame = btn, Title = item.Name, Value = on }
		local function render(instant)
			local t = instant and 0 or 0.2
			TRegistry[btn] = nil
			Registry[btn] = { BackgroundColor3 = on and "Accent" or "Field" }
			Tween(btn, t, { BackgroundColor3 = on and Stux.Theme.Accent or Stux.Theme.Field, BackgroundTransparency = on and 0.84 or Stux.Theme.T.Field })
			Tween(st, t, { Color = on and Stux.Theme.Accent or Stux.Theme.Stroke, Transparency = on and 0.35 or Stux.Theme.T.Stroke })
			Tween(dot, t, { BackgroundTransparency = on and 0 or 1 })
			Tween(dotStroke, t, { Transparency = on and 1 or 0.4 })
			Tween(dotTick, t, { ImageTransparency = on and 0 or 1 })
			Registry[lbl] = { TextColor3 = on and "Text" or "SubText" }
			Tween(lbl, t, { TextColor3 = on and Stux.Theme.Text or Stux.Theme.SubText })
		end
		function chip:Set(v, silent)
			v = v == true
			local changed = v ~= on
			on = v
			chip.Value = v
			render()
			if changed and not silent then safeCall(item.Callback, v) end
		end
		function chip:Get() return on end
		function chip:SetVisible(v) btn.Visible = v end
		local cscale = New("UIScale", { Parent = btn })
		btn.MouseEnter:Connect(function() if not on then Tween(btn, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover }) end; Tween(st, 0.15, { Color = Stux.Theme.Accent, Transparency = 0.3 }) end)
		btn.MouseLeave:Connect(function() render() end)
		btn.MouseButton1Down:Connect(function() Tween(cscale, 0.08, { Scale = 0.96 }) end)
		btn.MouseButton1Up:Connect(function() Tween(cscale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back) end)
		btn.MouseButton1Click:Connect(function() chip:Set(not on) end)
		table.insert(Refreshers, function() if btn.Parent then render(true) end end)
		render(true)
		register(item, chip, "Chip", self)
		table.insert(self.Tab.Elements, { Frame = btn, Obj = chip, Section = sectionRef(self) })
		chips[i] = chip
	end
	return chips
end

---------------------------------- Expand / ToggleExpand
local function buildExpand(self, title, parent, order, withHeader)
	local holder = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = order, Parent = parent,
	}, { List(2) })
	local eclip = New("Frame", { BackgroundTransparency = 1, LayoutOrder = 2, Parent = holder })
	local wrap = New("Frame", {
		Theme = { BackgroundColor3 = "Field" }, BackgroundTransparency = 0.7, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = eclip,
	}, { Corner(10), Stroke(), Pad(4, 4, 5, 5), List(3) })
	TRegistry[wrap] = nil
	local ecol = Collapser(eclip, wrap, false)
	local sub = subContainer(self, wrap, { Frame = holder })
	local arrow
	local function setOpen(v)
		sub.Opened = v
		ecol.set(v)
		if arrow then Tween(arrow, 0.25, { Rotation = v and 90 or 0 }, Enum.EasingStyle.Back) end
	end
	function sub:Open() setOpen(true) end
	function sub:Close() setOpen(false) end
	function sub:ToggleOpen() setOpen(not sub.Opened) end
	if withHeader then
		local head = New("TextButton", {
			Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Surface" }, BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, TOUCH_UI and 30 or 26), LayoutOrder = 1, Parent = holder,
		}, { Corner(8) })
		arrow = Icon(head, "chevron-right", "chevron-right", 14, "SubText")
		arrow.AnchorPoint, arrow.Position = Vector2.new(0, 0.5), UDim2.new(0, 8, 0.5, 0)
		Label({
			Text = title, Font = F_BOLD, TextSize = 12, Theme = { TextColor3 = "SubText" },
			Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -36, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = head,
		})
		head.MouseEnter:Connect(function() Tween(head, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover }) end)
		head.MouseLeave:Connect(function() Tween(head, 0.15, { BackgroundTransparency = 1 }) end)
		head.MouseButton1Click:Connect(function() sub:ToggleOpen() end)
		table.insert(self.Tab.Elements, { Frame = head, Obj = { Title = title }, Section = sectionRef(self) })
	end
	return sub, holder
end

-- Edit en paneles flotantes: en vez de desplegar hacia abajo (y agrandar el panel),
-- reemplaza el contenido del panel por una lista con scroll y un boton para volver.
local function buildEditPage(panel, title)
	local win = panel.Window
	local body, main = panel.Body, panel.Container
	local rowH = TOUCH_UI and 30 or 26
	local MIN_H = 150 -- alto minimo (sin escala) de la lista cuando el panel es muy corto

	-- fila "Edit >" dentro del contenido normal del panel
	local head = New("TextButton", {
		Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Surface" }, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, rowH), LayoutOrder = nextOrder(win), Parent = main,
	}, { Corner(8) })
	local arrow = Icon(head, "chevron-right", "chevron-right", 14, "SubText")
	arrow.AnchorPoint, arrow.Position = Vector2.new(0, 0.5), UDim2.new(0, 8, 0.5, 0)
	local headLbl = Label({
		Text = title, Font = F_BOLD, TextSize = 12, Theme = { TextColor3 = "SubText" },
		Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -36, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = head,
	})
	head.MouseEnter:Connect(function() Tween(head, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover }) end)
	head.MouseLeave:Connect(function() Tween(head, 0.15, { BackgroundTransparency = 1 }) end)
	table.insert(panel.Tab.Elements, { Frame = head, Obj = { Title = title }, Section = sectionRef(panel) })

	-- pagina de edicion (oculta): barra para volver + lista con scroll
	local view = New("Frame", {
		Name = "EditView", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2, Visible = false, Parent = body,
	}, { List(4) })
	local BACK_T = 0.9
	local back = New("TextButton", {
		Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Surface" }, BackgroundTransparency = BACK_T,
		Size = UDim2.new(1, 0, 0, rowH + 2), LayoutOrder = 1, Parent = view,
	}, { Corner(9), Stroke() })
	local backIc = Icon(back, "chevron-right", "chevron-right", 14, "Accent")
	backIc.AnchorPoint, backIc.Position, backIc.Rotation = Vector2.new(0, 0.5), UDim2.new(0, 8, 0.5, 0), 180
	Label({
		Text = title, Font = F_BOLD, TextSize = 12, Theme = { TextColor3 = "Text" },
		Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -36, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = back,
	})
	back.MouseEnter:Connect(function() Tween(back, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover }) end)
	back.MouseLeave:Connect(function() Tween(back, 0.15, { BackgroundTransparency = BACK_T }) end)

	local lay = List(3)
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 100), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, Theme = { ScrollBarImageColor3 = "Accent" },
		ScrollingDirection = Enum.ScrollingDirection.Y, LayoutOrder = 2, Parent = view,
	}, { lay, Pad(2, 2, 2, 6) })

	local sub = subContainer(panel, scroll, { Frame = view, Title = title, Opened = false, IsEditPage = true })

	local function uiScale()
		local sc = panel.UIScale and panel.UIScale.Scale or 1
		return sc > 0 and sc or 1
	end
	-- la lista nunca es mas alta que el contenido que reemplaza: si hay mas, hace scroll
	local function fit()
		local content = lay.AbsoluteContentSize.Y / uiScale() + 4
		local target = math.max(panel._mainH or 0, MIN_H)
		local avail = math.max(40, target - rowH - 4)
		scroll.Size = UDim2.new(1, 0, 0, math.min(content, avail))
	end
	lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	if panel.UIScale then panel.UIScale:GetPropertyChangedSignal("Scale"):Connect(fit) end

	local close
	local function open()
		if view.Visible then return end
		if panel._closeEdit and panel._closeEdit ~= close then panel._closeEdit(true) end
		if main.Visible and main.AbsoluteSize.Y > 0 then panel._mainH = main.AbsoluteSize.Y / uiScale() end
		main.Visible = false
		view.Visible = true
		sub.Opened = true
		panel._closeEdit = close
		scroll.CanvasPosition = Vector2.zero
		fit()
	end
	function close()
		if not view.Visible then return end
		view.Visible = false
		main.Visible = true
		sub.Opened = false
		if panel._closeEdit == close then panel._closeEdit = nil end
	end
	EditViews[view] = open
	head.MouseButton1Click:Connect(open)
	back.MouseButton1Click:Connect(function() close() end)

	function sub:Open() open() end
	function sub:Close() close() end
	function sub:ToggleOpen() if view.Visible then close() else open() end end
	function sub:SetTitle(t) title = t; headLbl.Text = t end
	return sub
end

function Elements:CreateExpand(o)
	o = type(o) == "table" and o or { Name = o }
	local sub
	if self.IsFloat and self.Body then
		sub = buildEditPage(self, o.Name or "Edit")
	else
		sub = buildExpand(self, o.Name or "Options", self.Container, nextOrder(self.Window), true)
	end
	sub.Title = o.Name
	if o.Opened then sub:Open() end
	return sub
end

function Elements:CreateToggleExpand(o)
	o = o or {}
	local holder = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(self.Window), Parent = self.Container,
	}, { List(2) })
	local inner = subContainer(self, holder)
	local t = inner:Toggle({
		Title = o.Name, Desc = o.Desc, Icon = o.Icon, Default = o.Default, Flag = o.Flag, Callback = o.Callback,
		CallOnStart = false,
	})
	local sub = buildExpand(self, o.Name, holder, nextOrder(self.Window), false)
	-- boton de flecha junto al interruptor
	local chev = textBtn(t.Right, 24, 24)
	chev.AnchorPoint, chev.Position = Vector2.new(1, 0.5), UDim2.new(0, -6, 0.5, 0)
	local arrow = Icon(chev, "chevron-right", "chevron-right", 14, "SubText")
	chev.MouseButton1Click:Connect(function()
		sub:ToggleOpen()
		Tween(arrow, 0.2, { Rotation = sub.Opened and 90 or 0 })
	end)
	t.Sub = sub
	t.Holder = holder
	return t
end

---------------------------------- Panel toggle
function Elements:CreatePanelToggle(o)
	o = o or {}
	local panel = o.Panel
	local t
	t = self:Toggle({
		Title = o.Name, Desc = o.Desc, Icon = o.Icon, Default = panel and panel:GetVisible() or false, Flag = o.Flag,
		CallOnStart = false,
		Callback = function(v)
			if panel then panel:SetVisible(v) end
			safeCall(o.Callback, v)
		end,
	})
	if panel then
		panel._toggles = panel._toggles or {}
		table.insert(panel._toggles, t)
	end
	return t
end

---------------------------------- Lista de jugadores
local CMD_ICONS = {
	tiny = "minimize-2", jail = "lock", rocket = "rocket", ragdoll = "person-standing", balloon = "cloud",
	inverse = "refresh-cw", control = "gamepad-2", morph = "user", jumpscare = "ghost", nightvision = "eye",
}

function Elements:CreatePlayerList(o)
	o = o or {}
	local win = self.Window
	local box = New("Frame", {
		Theme = { BackgroundColor3 = "Field" }, Size = UDim2.new(1, 0, 0, o.Height or 150),
		LayoutOrder = nextOrder(win), ClipsDescendants = true, Parent = self.Container,
	}, { Corner(11), Stroke() })
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, Theme = { ScrollBarImageColor3 = "Accent" },
		ScrollingDirection = Enum.ScrollingDirection.Y, Parent = box,
	}, { List(3), Pad(4, 4, 4, 6) })
	local empty = Label({
		Text = "No players", Font = F_MED, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
		Theme = { TextColor3 = "SubText" }, Size = UDim2.new(1, 0, 0, 36), Parent = scroll,
	})
	local rows, cmdBtns = {}, {}

	local function build()
		for _, r in ipairs(rows) do r:Destroy() end
		table.clear(rows)
		table.clear(cmdBtns)
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then table.insert(list, plr) end
		end
		table.sort(list, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
		empty.Visible = #list == 0
		for i, plr in ipairs(list) do
			local row = New(o.Commands and "Frame" or "TextButton", {
				Theme = { BackgroundColor3 = "Hover" }, BackgroundTransparency = 0.94,
				Size = UDim2.new(1, 0, 0, TOUCH_UI and 40 or 36), LayoutOrder = i, Parent = scroll,
			}, { Corner(9) })
			if not o.Commands then
				row.Text = ""
				row.AutoButtonColor = false
			end
			local cmdW = o.Commands and (#o.Commands * 26 + 4) or 0
			New("ImageLabel", {
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(plr.UserId) .. "&w=48&h=48",
				Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0),
				Theme = { BackgroundColor3 = "Accent" }, BackgroundTransparency = 0.8, Parent = row,
			}, { Corner(12) })
			Label({
				Text = plr.DisplayName, Font = F_BOLD, TextSize = 12, RichText = false,
				TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 38, 0.5, 2),
				Size = UDim2.new(1, -44 - cmdW, 0, 15), Parent = row,
			})
			Label({
				Text = "@" .. plr.Name, Font = F_REG, TextSize = 10, RichText = false, Theme = { TextColor3 = "SubText" },
				TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.new(0, 38, 0.5, 2),
				Size = UDim2.new(1, -44 - cmdW, 0, 12), Parent = row,
			})
			if o.Commands then
				for k, c in ipairs(o.Commands) do
					local cmd = c[2]
					local b = textBtn(row, 24, 22)
					b.AnchorPoint = Vector2.new(1, 0.5)
					b.Position = UDim2.new(1, -4 - (#o.Commands - k) * 26, 0.5, 0)
					Bind(b, "BackgroundColor3", "Accent")
					b.BackgroundTransparency = 0.86
					Corner(7).Parent = b
					b.MouseEnter:Connect(function() Tween(b, 0.15, { BackgroundTransparency = 0.7 }) end)
					b.MouseLeave:Connect(function() Tween(b, 0.2, { BackgroundTransparency = 0.86 }) end)
					local ic = Icon(b, CMD_ICONS[cmd] or cmd, "zap", 13, "Accent")
					b.MouseButton1Click:Connect(function() safeCall(o.OnCommand, plr, cmd) end)
					table.insert(cmdBtns, { cmd = cmd, btn = b, icon = ic })
				end
			else
				row.MouseEnter:Connect(function() Tween(row, 0.15, { BackgroundTransparency = Stux.Theme.T.Hover }) end)
				row.MouseLeave:Connect(function() Tween(row, 0.15, { BackgroundTransparency = 0.94 }) end)
				row.MouseButton1Click:Connect(function()
					Tween(row, 0.08, { BackgroundTransparency = 0.7 })
					task.delay(0.1, function() if row.Parent then Tween(row, 0.25, { BackgroundTransparency = 0.94 }) end end)
					safeCall(o.OnPick, plr)
				end)
			end
			table.insert(rows, row)
		end
	end
	build()

	local pending = false
	local function rebuild()
		if pending then return end
		pending = true
		task.defer(function() pending = false; if box.Parent then build() end end)
	end
	table.insert(win.Conns, Players.PlayerAdded:Connect(rebuild))
	table.insert(win.Conns, Players.PlayerRemoving:Connect(rebuild))

	if o.GetCooldown then
		task.spawn(function()
			while win.Alive and box.Parent do
				for _, e in ipairs(cmdBtns) do
					local ok, cd = pcall(o.GetCooldown, e.cmd)
					local busy = ok and type(cd) == "number" and cd > 0
					e.icon.ImageTransparency = busy and 0.65 or 0
				end
				task.wait(0.25)
			end
		end)
	end

	local obj = { Frame = box, Row = box, Title = "Players", Refresh = build }
	function obj:SetVisible(v) box.Visible = v end
	table.insert(self.Tab.Elements, { Frame = box, Obj = obj, Section = sectionRef(self) })
	return obj
end

---------------------------------- Filas libres (para paneles personalizados)
function Elements:_row(h)
	return New("Frame", {
		Theme = { BackgroundColor3 = "Field" }, Size = UDim2.new(1, 0, 0, h or 30),
		LayoutOrder = nextOrder(self.Window), ClipsDescendants = true, Parent = self.Container,
	}, { Corner(8), Stroke() })
end

---------------------------------- Grupo (tarjeta con titulo)
function Elements:CreateGroup(title)
	title = type(title) == "table" and (title.Name or title.Title) or title
	local window = self.Window
	local holder = New("Frame", {
		Theme = { BackgroundColor3 = "Surface" }, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(window), ClipsDescendants = true, Parent = self.Container,
	}, { Corner(15), New("UIStroke", { Theme = { Color = "Stroke" }, Thickness = 1, Transparency = 0.82, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.4) }), List(0) })

	local head = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38),
		LayoutOrder = 1, Parent = holder,
	})
	New("Frame", {
		Size = UDim2.fromOffset(3, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0),
		BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = head,
	}, { Corner(2), AccentGrad(90) })
	New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BackgroundTransparency = 0.3, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, 0), Size = UDim2.new(1, -28, 0, 1), Parent = head,
	}, { New("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	local txt = Label({
		Text = tostring(title or "Group"), Font = F_BOLD, TextSize = 13, Theme = { TextColor3 = "SubText" },
		Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -56, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head,
	})
	local arrow = Icon(head, "chevron-down", "chevron-down", 14, "SubText")
	arrow.AnchorPoint, arrow.Position = Vector2.new(1, 0.5), UDim2.new(1, -12, 0.5, 0)

	local gclip = New("Frame", { BackgroundTransparency = 1, LayoutOrder = 2, Parent = holder })
	local body = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = gclip,
	}, { List(2), Pad(5, 7, 6, 6) })
	local gcol = Collapser(gclip, body, true)
	head.MouseEnter:Connect(function() Tween(txt, 0.15, { TextColor3 = Stux.Theme.Text }); Tween(arrow, 0.15, { ImageColor3 = Stux.Theme.Text }) end)
	head.MouseLeave:Connect(function() Tween(txt, 0.2, { TextColor3 = Stux.Theme.SubText }); Tween(arrow, 0.2, { ImageColor3 = Stux.Theme.SubText }) end)

	local group = setmetatable({
		Container = body, Window = window, Tab = self.Tab, Compact = true, IsSection = true, Frame = holder,
		Opened = true, Title = title,
	}, Elements)
	function group:Open(instant) group.Opened = true; gcol.set(true, instant); Tween(arrow, instant and 0 or 0.25, { Rotation = 0 }, Enum.EasingStyle.Back) end
	function group:Close(instant) group.Opened = false; gcol.set(false, instant); Tween(arrow, instant and 0 or 0.25, { Rotation = -90 }, Enum.EasingStyle.Back) end
	function group:SetTitle(t) group.Title = t; txt.Text = tostring(t) end
	function group:Destroy() holder:Destroy() end
	head.MouseButton1Click:Connect(function()
		if group.Opened then group:Close() else group:Open() end
	end)
	table.insert(self.Tab.Sections, group)
	return group
end

function Window:CreateTab(name, icon, desc)
	if type(name) == "table" then return self:Tab(name) end
	return self:Tab({ Title = name, Icon = icon, Desc = desc })
end

----------------------------------------------------------------------
-- Paneles flotantes
----------------------------------------------------------------------
local function viewport()
	local ok, v = pcall(function() return Stux.Gui.AbsoluteSize end)
	if ok and typeof(v) == "Vector2" and v.X > 0 then return v end
	return Vector2.new(1280, 720)
end

local function gStroke(parent, thick, rot)
	local st = New("UIStroke", {
		Color = Color3.new(1, 1, 1), Thickness = thick, Transparency = 0.1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent,
	})
	BindGradient(New("UIGradient", { Rotation = rot, Parent = st }))
	return st
end

function Window:CreateFloat(name, o)
	o = o or {}
	local win = self
	win.Floats = win.Floats or {}
	win.FloatPanels = win.FloatPanels or {}
	local width = o.Width or 200
	local posKey, minKey = "pos/float/" .. tostring(name), "min/float/" .. tostring(name)
	local touch = TOUCH_UI
	local vp = viewport()

	local pos = o.Position or UDim2.fromOffset(16 + #win.Floats * (width + 12), 80)
	local saved = win:_get(posKey, nil)
	if type(saved) == "table" and saved[1] then
		pos = UDim2.fromOffset(math.clamp(saved[1], -width + 70, vp.X - 70), math.clamp(saved[2], 0, vp.Y - 40))
	end

	-- cristal igual que la ventana principal
	local frame = New("Frame", {
		Name = "Float_" .. tostring(name), Theme = { BackgroundColor3 = "Background" },
		Size = UDim2.fromOffset(width, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = pos,
		ClipsDescendants = true, Visible = false, Parent = Stux.Gui,
	}, { Corner(16), List(0) })
	TRegistry[frame] = nil
	local function glass() frame.BackgroundTransparency = math.clamp(Stux.Theme.T.Main + win.GlassExtra, 0, 1) end
	glass()
	table.insert(Refreshers, function() if frame.Parent and frame.Visible then glass() end end)
	local OUT_T = 0.08
	local outline = EdgeStroke(frame, OUT_T, 40, 1.3, true)
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 214, 224)), Parent = frame })
	local visKey = "vis/float/" .. tostring(name)
	local wKey = "w/float/" .. tostring(name)
	local mulKey = "pm/float/" .. tostring(name)
	local panelMul = math.clamp(tonumber(win:_get(mulKey, nil)) or 1, 0.3, 3)
	local function S() return win.BaseScale * win.PanelScale * panelMul end
	local savedW = tonumber(win:_get(wKey, nil))
	if savedW then width = math.clamp(savedW, 150, 460); frame.Size = UDim2.fromOffset(width, 0) end
	local scale = New("UIScale", { Scale = S(), Parent = frame })
	table.insert(win.Extras, frame)
	table.insert(win.Floats, frame)

	-- cabecera
	local hasSub = type(o.Subtitle) == "string" and o.Subtitle ~= ""
	local hh = (touch and 44 or 42) + (hasSub and 6 or 0)
	-- cabecera: el fondo es mas alto que la cabecera y se recorta, asi solo las
	-- esquinas de arriba quedan redondeadas y encajan con el panel
	local header = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, hh), LayoutOrder = 1, ClipsDescendants = true, Parent = frame,
	})
	New("Frame", {
		BackgroundColor3 = WHITE, Size = UDim2.new(1, 0, 1, 20), BorderSizePixel = 0, Parent = header,
	}, { Corner(16), AccentGrad(0, NumberSequence.new(0.72, 0.92)) })
	Sheen(header, 18, 3)
	New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BackgroundTransparency = 0.3, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, ZIndex = 2, Parent = header,
	})
	-- en paneles angostos se quita la insignia y se encogen los botones para que quepa el titulo
	local tiny = width <= 150
	local bs = tiny and 20 or (touch and 26 or 22)
	local lead
	if tiny then
		lead = 12
	elseif o.Icon and width >= 185 then
		local badge = Tile(header, o.Icon, "layout-grid", 26, true)
		badge.AnchorPoint = Vector2.new(0, 0.5)
		badge.Position = UDim2.new(0, 9, 0.5, 0)
		lead = 43
	else
		New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(3, 16),
			BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = header,
		}, { Corner(2), AccentGrad(90) })
		lead = 23
	end
	local titleLbl = Label({
		Text = tostring(name), Font = F_BOLD, TextSize = width < 185 and 12 or 14, Position = UDim2.fromOffset(lead, hasSub and -8 or 0),
		Size = UDim2.new(1, -lead - bs * 3 - 9, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = not hasSub, Parent = header,
	})
	if hasSub then
		Label({
			Text = o.Subtitle, Font = F_MED, TextSize = 11, Theme = { TextColor3 = "SubText" },
			Position = UDim2.fromOffset(lead, 9), Size = UDim2.new(1, -lead - bs * 3 - 9, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
		})
	end

	local function headBtn(iconName, xOff, hoverKey)
		local b = New("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(bs, bs),
			Parent = header,
		}, { Corner(8) })
		local ic = Icon(b, iconName, iconName, 13, "SubText")
		local bscale = New("UIScale", { Parent = b })
		b.MouseEnter:Connect(function()
			Tween(b, 0.15, { BackgroundTransparency = hoverKey and 0.15 or 0.88, BackgroundColor3 = Stux.Theme[hoverKey or "Text"] })
			Tween(ic, 0.15, { ImageColor3 = hoverKey and WHITE or Stux.Theme.Text })
		end)
		b.MouseLeave:Connect(function()
			Tween(b, 0.2, { BackgroundTransparency = 1 })
			Tween(ic, 0.2, { ImageColor3 = Stux.Theme.SubText })
			Tween(bscale, 0.2, { Scale = 1 })
		end)
		b.MouseButton1Down:Connect(function() Tween(bscale, 0.08, { Scale = 0.86 }) end)
		b.MouseButton1Up:Connect(function() Tween(bscale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back) end)
		return b, ic
	end
	local closeBtn = headBtn("x", -7, "Red")
	local foldBtn, foldIc = headBtn("chevron-up", -7 - bs)
	local drag, floatGrip
	local lockKey = "lock/float/" .. tostring(name)
	local lockApi = LockButton(header, bs, 13, -7 - bs * 2, win:_get(lockKey, false) == true, function(v)
		if drag then drag.Locked = v end
		if floatGrip then floatGrip.Visible = not v end
		win:_set(lockKey, v)
	end)

	-- cuerpo plegable
	local bodyClip = New("Frame", { BackgroundTransparency = 1, LayoutOrder = 2, Parent = frame })
	local body = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = bodyClip,
	}, { List(4), Pad(8, 21, 8, 8) })
	local fold = Collapser(bodyClip, body, true)
	-- contenido normal del panel (se oculta entero cuando se abre un Edit)
	local main = New("Frame", {
		Name = "Main", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1, Parent = body,
	}, { List(4) })

	-- asa de redimensionar igual que la de la ventana principal (mismo icono)
	local grip = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(18, 18), ZIndex = 20, Parent = bodyClip,
	})
	floatGrip = grip
	grip.Visible = not lockApi.Get()
	local gIcon = Icon(grip, "move-diagonal-2", "move-diagonal-2", 12, "SubText")
	gIcon.ZIndex = 21
	grip.MouseEnter:Connect(function() Tween(gIcon, 0.15, { ImageColor3 = Stux.Theme.Accent }) end)
	grip.MouseLeave:Connect(function() Tween(gIcon, 0.2, { ImageColor3 = Stux.Theme.SubText }) end)

	local panel = setmetatable({
		Container = main, Body = body, IsFloat = true, Window = win, Tab = { Elements = {}, Sections = {} }, Compact = true,
		Frame = frame, UIScale = scale, Name = name, Title = name, _toggles = {}, visible = false, Folded = false,
		DefaultPos = pos,
	}, Elements)
	table.insert(win.FloatPanels, panel)
	-- alto actual del contenido normal (sin escala): la lista de Edit usa este alto como tope
	main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if main.Visible and main.AbsoluteSize.Y > 0 then
			panel._mainH = main.AbsoluteSize.Y / math.max(scale.Scale, 0.01)
		end
	end)

	local showToken = 0
	function panel:GetVisible() return panel.visible end
	function panel:SetVisible(v)
		v = v == true
		if panel.visible == v then return end
		panel.visible = v
		win:_set(visKey, v)
		showToken = showToken + 1
		local my = showToken
		if v then
			-- aparece: escala + desliza + funde el cristal
			local target = math.clamp(Stux.Theme.T.Main + win.GlassExtra, 0, 1)
			frame.Visible = true
			scale.Scale = 0.9 * S()
			frame.BackgroundTransparency = 1
			outline.Transparency = 1
			local base = frame.Position
			frame.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 14)
			Tween(scale, 0.38, { Scale = S() }, Enum.EasingStyle.Back)
			Tween(frame, 0.32, { Position = base, BackgroundTransparency = target }, Enum.EasingStyle.Quint)
			Tween(outline, 0.32, { Transparency = OUT_T })
		else
			local base = frame.Position
			Tween(scale, 0.2, { Scale = 0.92 * S() }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			Tween(frame, 0.2, { Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 10), BackgroundTransparency = 1 },
				Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			Tween(outline, 0.2, { Transparency = 1 })
			task.delay(0.22, function()
				if showToken == my and not panel.visible then
					frame.Visible = false
					frame.Position = base
				end
			end)
		end
		for _, t in ipairs(panel._toggles) do
			if t:Get() ~= v then t:Set(v, true) end
		end
	end
	function panel:ToggleVisible() panel:SetVisible(not panel.visible) end
	function panel:SetFolded(v, instant)
		v = v == true
		if v == panel.Folded and not instant then return end
		panel.Folded = v
		fold.set(not v, instant)
		Tween(foldIc, instant and 0 or 0.3, { Rotation = v and 180 or 0 }, Enum.EasingStyle.Back)
		win:_set(minKey, v)
	end
	function panel:ApplyScale(instant)
		Tween(scale, instant and 0 or 0.25, { Scale = S() }, Enum.EasingStyle.Quint)
	end
	function panel:SetSize(w)
		width = math.clamp(tonumber(w) or width, 150, 460)
		frame.Size = UDim2.fromOffset(width, 0)
		win:_set(wKey, width)
	end
	function panel:SetTitle(t) panel.Title = t; titleLbl.Text = t end
	function panel:Destroy() panel.visible = false; frame:Destroy() end

	closeBtn.MouseButton1Click:Connect(function()
		panel:SetVisible(false)
		if panel.OnClose then task.spawn(panel.OnClose) end
	end)
	foldBtn.MouseButton1Click:Connect(function() panel:SetFolded(not panel.Folded) end)
	if win:_get(minKey, false) == true then panel:SetFolded(true, true) end

	-- redimensionar = reescalar TODO el panel (adentro mas chico, afuera mas grande)
	do
		local resizing, startIn, s0, w0, h0 = false
		grip.InputBegan:Connect(function(i)
			if isPress(i) and not lockApi.Get() then
				resizing, startIn, s0 = true, i.Position, scale.Scale
				w0, h0 = math.max(frame.AbsoluteSize.X, 1), math.max(frame.AbsoluteSize.Y, 1)
			end
		end)
		table.insert(win.Conns, UIS.InputEnded:Connect(function(i)
			if resizing and isPress(i) then resizing = false; win:_set(mulKey, panelMul) end
		end))
		table.insert(win.Conns, UIS.InputChanged:Connect(function(i)
			if resizing and isMove(i) then
				local d = i.Position - startIn
				local r = 1 + (d.X / w0 + d.Y / h0) / 2
				local base = math.max(win.BaseScale * win.PanelScale, 0.01)
				panelMul = math.clamp(s0 * r / base, 0.3, 3)
				scale.Scale = S()
			end
		end))
	end

	-- arrastre: el panel se levanta un poco mientras se mueve
	drag = Draggable(header, frame, win.Conns)
	drag.Locked = lockApi.Get()
	function panel:SetLocked(v) lockApi.Set(v) end
	function panel:GetLocked() return lockApi.Get() end
	table.insert(win.Conns, header.InputBegan:Connect(function(i)
		if isPress(i) and not drag.Locked then Tween(outline, 0.15, { Thickness = 2, Transparency = 0 }) end
	end))
	table.insert(win.Conns, header.InputEnded:Connect(function(i)
		if not isPress(i) then return end
		Tween(outline, 0.25, { Thickness = 1.3, Transparency = OUT_T })
		if drag.Moved then
			task.delay(0.15, function()
				if not frame.Parent then return end
				local v = viewport()
				local x = math.clamp(frame.Position.X.Offset, -width + 70, v.X - 70)
				local y = math.clamp(frame.Position.Y.Offset, 0, v.Y - 40)
				Tween(frame, 0.2, { Position = UDim2.fromOffset(x, y) })
				win:_set(posKey, { x, y })
			end)
		end
	end))

	local sv = win:_get(visKey, nil)
	if sv == nil then sv = o.Visible ~= false end
	if sv then panel:SetVisible(true) end
	return panel
end

----------------------------------------------------------------------
-- Steal bar
----------------------------------------------------------------------
function Window:CreateStealBar(o)
	o = o or {}
	local win = self
	local touch = TOUCH_UI
	local H, RAD = 46, 15
	local vp = viewport()
	-- compact card: never wider than 280 px, never wider than the screen
	local W = math.clamp(tonumber(o.Width) or 250, math.min(200, vp.X - 16), math.max(math.min(280, vp.X - 16), 120))
	local posKey = "pos/StealBar"

	-- default spot: top center, below the Roblox top bar (clear of joystick and jump button)
	local defPos = UDim2.fromOffset(vp.X * 0.5 - W / 2, 52)
	local pos = defPos
	local saved = win:_get(posKey, nil)
	if type(saved) == "table" and saved[1] then
		pos = UDim2.fromOffset(math.clamp(saved[1], -W + 70, vp.X - 70), math.clamp(saved[2], 0, vp.Y - 40))
	end

	local holder = New("Frame", {
		Name = "StealBar", BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H), Position = pos,
		Visible = false, Parent = Stux.Gui,
	})
	local scale = New("UIScale", { Scale = win.BaseScale * win.PanelScale, Parent = holder })
	table.insert(win.Extras, holder)

	-- soft glow behind the pill (turns green when a steal completes)
	local glow = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 6, 1, 6),
		Theme = { BackgroundColor3 = "Accent" }, BackgroundTransparency = 0.9, Parent = holder,
	}, { Corner(RAD + 3) })

	local card = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 2, Parent = holder,
	}, { Corner(RAD) })
	local cardGrad = New("UIGradient", { Rotation = 90, Parent = card })
	local function paintCard()
		local base = Stux.Theme.Background
		cardGrad.Color = ColorSequence.new(mixc(base, Stux.Theme.Accent, 0.12), mixc(base, Color3.new(0, 0, 0), Stux.Theme.Dark == false and 0 or 0.35))
	end
	paintCard()
	EdgeStroke(card, 0.05, 20, 1.3, true)
	Sheen(card, 18, 4)

	-- progress track along the bottom edge: the text never sits on top of the color
	local rail = New("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 11, 1, -7), Size = UDim2.new(1, -22, 0, 4),
		Theme = { BackgroundColor3 = "Text" }, BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 3, Parent = card,
	}, { Corner(2) })
	local fill = New("Frame", {
		Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 3, Parent = rail,
	}, { Corner(2), AccentGrad(0) })
	local shimmer = New("Frame", {
		Size = UDim2.fromScale(0.35, 1), Position = UDim2.fromScale(-0.4, 0), BackgroundColor3 = WHITE,
		BorderSizePixel = 0, Visible = false, ZIndex = 4, Parent = fill,
	}, { New("UIGradient", {
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }),
	}) })
	-- glowing head of the progress
	local edge = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = WHITE, BorderSizePixel = 0, Visible = false, ZIndex = 5, Parent = rail,
	}, { Corner(4), New("UIStroke", { Thickness = 3, Theme = { Color = "Accent2" }, Transparency = 0.6 }) })

	-- status badge: icon and color follow the state, with a pulse ring while stealing
	local dotHolder = New("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(24, 24), ZIndex = 6, Parent = card,
	})
	local pulse = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1, Visible = false, ZIndex = 6, Parent = dotHolder,
	}, { Corner(9) })
	local pulseStroke = New("UIStroke", { Thickness = 1.2, Theme = { Color = "Accent" }, Transparency = 0.2, Parent = pulse })
	local dot = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Stux.Theme.TextDim, BackgroundTransparency = 0.8, ZIndex = 7, Parent = dotHolder,
	}, { Corner(8) })
	local dotIcon = Icon(dot, "zap", "zap", 14, "TextDim")
	Registry[dotIcon] = nil
	dotIcon.ZIndex = 8

	-- right side: percentage over time
	local pctLbl = Label({
		Text = "0%", Font = F_BLACK, TextSize = 15, Theme = { TextColor3 = "Text" }, TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 4), Size = UDim2.fromOffset(46, 16),
		ZIndex = 6, Parent = card,
	})
	local timeLbl = Label({
		Text = "0.0s", Font = F_MED, TextSize = 10, Theme = { TextColor3 = "SubText" }, TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 20), Size = UDim2.fromOffset(46, 12),
		ZIndex = 6, Parent = card,
	})

	-- title, with the target / stats under it
	local mainLbl = Label({
		Text = "", Font = F_BOLD, TextSize = 13, RichText = false, Position = UDim2.fromOffset(42, 4), Size = UDim2.new(1, -106, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6, Parent = card,
	})
	local subLbl = Label({
		Text = "", Font = F_MED, TextSize = 11, RichText = false, Theme = { TextColor3 = "SubText" },
		Position = UDim2.fromOffset(42, 19), Size = UDim2.new(1, -106, 0, 13),
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6, Parent = card,
	})
	local title = tostring(o.Title or "Steal Nearest")
	local target = o.Target and tostring(o.Target) or ""
	local function render()
		mainLbl.Text, subLbl.Text = title, target
		-- sin objetivo, el titulo queda centrado
		mainLbl.Position = UDim2.fromOffset(42, target ~= "" and 4 or 10)
	end
	render()

	-- "STOLEN!" overlay and green flash
	local flash = New("Frame", {
		Size = UDim2.fromScale(1, 1), Theme = { BackgroundColor3 = "Green" }, BackgroundTransparency = 1, ZIndex = 8, Parent = card,
	}, { Corner(RAD) })
	local doneLbl = Label({
		Text = o.DoneText or "STOLEN!", Font = F_BOLD, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center,
		Theme = { TextColor3 = "Green" }, TextTransparency = 1, TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 9, Parent = card,
	})
	local doneScale = New("UIScale", { Scale = 0.7, Parent = doneLbl })

	local bar = { visible = false, Frame = holder, UIScale = scale, DefaultPos = defPos }
	local state, progress, activeFx = "idle", 0, false
	local demoToken, doneToken = 0, 0
	local fillTween

	local function colorFor(s)
		local T = Stux.Theme
		if s == "active" then return T.Accent elseif s == "done" then return T.Green elseif s == "fail" then return T.Red end
		return T.TextDim
	end
	local function applyState()
		local c = colorFor(state)
		dot.BackgroundColor3, dotIcon.ImageColor3 = c, c
		dotIcon.Image = Stux:GetIcon(state == "done" and "check" or state == "fail" and "x" or "zap") or ""
		activeFx = state == "active"
		pulse.Visible, shimmer.Visible = activeFx, activeFx
		if not activeFx then dot.BackgroundTransparency = 0.8 end
	end
	applyState()
	table.insert(Refreshers, function()
		if not holder.Parent then return end
		paintCard(); render()
		activeFx = state == "active"
		pulse.Visible, shimmer.Visible = activeFx, activeFx
		-- the status dot glides to the new theme color; a tiny pop shows the change
		Tween(dot, 0.3, { BackgroundColor3 = colorFor(state) })
		Tween(dotIcon, 0.3, { ImageColor3 = colorFor(state) })
		if bar.visible then
			Tween(scale, 0.1, { Scale = win.BaseScale * win.PanelScale * 1.05 })
			task.delay(0.12, function()
				if holder.Parent and bar.visible then Tween(scale, 0.25, { Scale = win.BaseScale * win.PanelScale }, Enum.EasingStyle.Back) end
			end)
		end
	end)

	function bar:SetTitle(t) title = tostring(t); render() end
	function bar:SetTarget(t) target = tostring(t or ""); render() end
	function bar:SetState(s)
		if s == "success" then s = "done" end
		if s ~= "idle" and s ~= "active" and s ~= "done" and s ~= "fail" then return end
		if s == state then return end
		state = s
		applyState()
	end
	function bar:SetProgress(p, secs)
		local np = math.clamp(tonumber(p) or 0, 0, 1)
		-- going backwards (reset) snaps; going forward glides
		if fillTween then fillTween:Cancel() end
		if np < progress then
			fill.Size = UDim2.fromScale(np, 1)
		else
			fillTween = Tween(fill, 0.12, { Size = UDim2.fromScale(np, 1) }, Enum.EasingStyle.Quad)
		end
		progress = np
		edge.Position = UDim2.fromScale(np, 0.5)
		edge.Visible = np > 0.01 and np < 0.995
		pctLbl.Text = math.floor(np * 100 + 0.5) .. "%"
		if secs then timeLbl.Text = string.format("%.1fs", secs) end
	end
	function bar:Complete(text)
		if text then doneLbl.Text = text end
		bar:SetProgress(1)
		bar:SetState("done")
		doneToken = doneToken + 1
		local my = doneToken
		-- text swaps to the "STOLEN!" label for a moment
		Tween(mainLbl, 0.12, { TextTransparency = 1 })
		Tween(subLbl, 0.12, { TextTransparency = 1 })
		Tween(pctLbl, 0.12, { TextTransparency = 1 })
		Tween(timeLbl, 0.12, { TextTransparency = 1 })
		doneLbl.TextTransparency, doneLbl.TextStrokeTransparency = 0, 0.4
		doneScale.Scale = 0.7
		Tween(doneScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		flash.BackgroundTransparency = 0.65
		Tween(flash, 0.7, { BackgroundTransparency = 1 })
		glow.BackgroundColor3 = Stux.Theme.Green
		glow.BackgroundTransparency = 0.6
		Tween(glow, 0.8, { BackgroundColor3 = Stux.Theme.Accent, BackgroundTransparency = 0.9 })
		task.delay(0.8, function()
			if doneToken ~= my or not holder.Parent then return end
			Tween(doneLbl, 0.25, { TextTransparency = 1, TextStrokeTransparency = 1 })
			Tween(mainLbl, 0.25, { TextTransparency = 0 })
			Tween(subLbl, 0.25, { TextTransparency = 0 })
			Tween(pctLbl, 0.25, { TextTransparency = 0 })
			Tween(timeLbl, 0.25, { TextTransparency = 0 })
		end)
	end
	function bar:SetVisible(v)
		v = v == true
		if bar.visible == v then return end
		bar.visible = v
		if v then
			holder.Visible = true
			scale.Scale = 0.9 * win.BaseScale * win.PanelScale
			Tween(scale, 0.28, { Scale = win.BaseScale * win.PanelScale }, Enum.EasingStyle.Back)
		else
			Tween(scale, 0.12, { Scale = 0.9 * win.BaseScale * win.PanelScale })
			task.delay(0.13, function() if not bar.visible then holder.Visible = false end end)
		end
	end
	function bar:GetVisible() return bar.visible end
	function bar:StopDemo() demoToken = demoToken + 1 end
	function bar:PlayDemo(len)
		len = len or 1.3
		demoToken = demoToken + 1
		local my = demoToken
		task.spawn(function()
			local n = 0
			while demoToken == my and holder.Parent do
				n = n % 3 + 1
				bar:SetTitle(o.Title or "Steal Nearest")
				bar:SetTarget("Target " .. n)
				bar:SetState("active")
				local t0 = os.clock()
				while demoToken == my do
					local e = os.clock() - t0
					bar:SetProgress(math.min(e / len, 1), e)
					if e >= len then break end
					task.wait()
				end
				if demoToken ~= my then return end
				bar:Complete()
				task.wait(1.1)
				bar:SetProgress(0, 0)
				bar:SetState("idle")
				task.wait(0.3)
			end
		end)
	end
	function bar:ApplyScale() Tween(scale, 0.25, { Scale = win.BaseScale * win.PanelScale }, Enum.EasingStyle.Quint) end
	win.StealBars = win.StealBars or {}
	table.insert(win.StealBars, bar)
	function bar:Destroy() holder:Destroy() end

	-- animation while stealing (pulse, shimmer, blinking dot)
	win:_connect(RunService.RenderStepped, function()
		if not (holder.Visible and activeFx) then return end
		local t = os.clock()
		shimmer.Position = UDim2.fromScale(((t * 0.9) % 1.6) - 0.4, 0)
		local k = (t * 1.2) % 1
		pulse.Size = UDim2.fromOffset(24 + 10 * k, 24 + 10 * k)
		pulseStroke.Transparency = 0.2 + 0.8 * k
		dot.BackgroundTransparency = 0.74 + 0.08 * math.cos(t * 5)
	end)

	-- drag the whole pill (touch or mouse); the position is saved
	local dragging, dStart, dPos, moved = false, nil, nil, false
	table.insert(win.Conns, holder.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging, moved, dStart, dPos = true, false, i.Position, holder.Position
		end
	end))
	table.insert(win.Conns, UIS.InputChanged:Connect(function(i)
		if dragging and isMove(i) then
			local dl = i.Position - dStart
			if dl.Magnitude > 5 then moved = true end
			holder.Position = UDim2.fromOffset(dPos.X.Offset + dl.X, dPos.Y.Offset + dl.Y)
		end
	end))
	table.insert(win.Conns, UIS.InputEnded:Connect(function(i)
		if not (isPress(i) and dragging) then return end
		dragging = false
		if moved then
			local v = viewport()
			local x = math.clamp(holder.Position.X.Offset, -holder.Size.X.Offset + 70, v.X - 70)
			local y = math.clamp(holder.Position.Y.Offset, 0, v.Y - 40)
			holder.Position = UDim2.fromOffset(x, y)
			win:_set(posKey, { x, y })
		end
	end))

	if o.Visible then bar:SetVisible(true) end
	return bar
end

----------------------------------------------------------------------
-- Utilidades de ventana (config, hooks, visibilidad)
----------------------------------------------------------------------
function Window:_get(k, d)
	local v = self.Cfg[k]
	if v == nil then return d end
	return v
end
function Window:_set(k, v)
	self.Cfg[k] = v
	self._dirty = true
end
function Window:_connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self.Conns, c)
	return c
end
function Window:_grad(inst, rot)
	return BindGradient(New("UIGradient", { Rotation = rot or 0, Parent = inst }))
end

function Window:_loadCfg()
	local path = self.ConfigFile
	if not (path and hasFS and isfile and isfile(path)) then return end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if ok and type(data) == "table" then
		self.Cfg = data
	else
		-- archivo corrupto: se usan los valores por defecto y se reescribe limpio
		self.Cfg = {}
		self._dirty = true
		pcall(writefile, path, "{}")
	end
end

-- guarda ahora mismo (cada cambio de theme pasa por aqui)
function Window:_save()
	if not (self.ConfigFile and hasFS) then return end
	local ok, enc = pcall(function() return HttpService:JSONEncode(self.Cfg) end)
	if ok then
		local w = pcall(writefile, self.ConfigFile, enc)
		if w then self._dirty = false end
	end
end

function Window:_flushCfg()
	self._last = self._last or {}
	for flag, o in pairs(Stux.Options) do
		if o.Get and not o._pending then
			local ok, v = pcall(o.Get, o)
			if ok and v ~= nil then
				if typeof(v) == "Color3" then v = "#" .. v:ToHex() end
				local changed
				if type(v) == "table" then
					local ok2, enc = pcall(function() return HttpService:JSONEncode({ v }) end)
					if ok2 and self._last[flag] ~= enc then self._last[flag] = enc; changed = true end
				elseif self._last[flag] ~= v then
					self._last[flag] = v
					changed = true
				end
				if changed then
					self.Cfg[flag] = v
					self._dirty = true
				end
			end
		end
	end
	if self._dirty then self:_save() end
end

function Window:_restore()
	local cs = self:_get("custom", nil)
	if type(cs) == "table" then
		pcall(function() Stux:SetCustom({ Background = cs.bg, Accent = cs.a1, Accent2 = cs.a2 }) end)
	end
	local th = self:_get("theme", nil)
	if type(th) == "string" and Stux.Themes[th] then
		Stux:SetTheme(th, true)      -- valor inicial: no sobrescribe el archivo
	else
		if th ~= nil then self.Cfg.theme = nil end
		Stux:SetTheme(Stux.ThemeOrder[1] or "Stux", true)
	end
	self.GlassExtra = tonumber(self:_get("glass", self.GlassExtra)) or self.GlassExtra
	if self.ApplyGlass then self.ApplyGlass() end
	local sc = tonumber(self:_get("scale", nil))
	if sc then
		self.BaseScale = sc
	end
	local mm = tonumber(self:_get("mainmul", nil))
	if mm then self.MainMul = math.clamp(mm, 0.2, 4) end
	local mp, ms, bp = self:_get("main/pos", nil), self:_get("main/size", nil), self:_get("bubble/pos", nil)
	if self.Root then
		if type(ms) == "table" and ms[1] then
			self.Root.Size = UDim2.fromOffset(math.clamp(ms[1], 460, 1100), math.clamp(ms[2], 300, 800))
		end
		if type(mp) == "table" and mp[4] then self.Root.Position = UDim2.new(mp[1], mp[2], mp[3], mp[4]) end
	end
	if type(bp) == "table" and bp[4] and self.Bubble then self.Bubble.Position = UDim2.new(bp[1], bp[2], bp[3], bp[4]) end
	if self:_get("holiday", false) == true then pcall(self.SetHoliday, self, true, true) end
	local ps = tonumber(self:_get("panelscale", nil))
	if ps then self.PanelScale = math.clamp(ps, 0.5, 1.5) end
	local tk = self:_get("togglekey", nil)
	if tk and Enum.KeyCode[tk] then self.ToggleKey = Enum.KeyCode[tk] end
	local tp = self:_get("togglepad", nil)
	if tp then self.TogglePad = Gamepad.Valid(tp) end
end

function Window:SetVisible(v)
	if v then self:Open()
	elseif self.ShowButton then self:Minimize()
	else self:Close() end
end
function Window:Hide() self:SetVisible(false) end
function Window:Show() self:SetVisible(true) end
function Window:SetTransparency(x)
	self.GlassExtra = math.clamp(tonumber(x) or 0, -0.2, 0.6)
	if self.ApplyGlass then self.ApplyGlass() end
end
function Window:SetScale(s)
	self.BaseScale = s
	local sc = self.Main.Parent:FindFirstChildOfClass("UIScale")
	if sc then Tween(sc, 0.2, { Scale = s * (self.MainMul or 1) }) end
	self:_applyPanelScales()
end

-- tamano general de todos los paneles flotantes y la steal bar (0.5 a 1.5)
function Window:_applyPanelScales()
	for _, pn in ipairs(self.FloatPanels or {}) do if pn.ApplyScale then pn:ApplyScale() end end
	for _, sb in ipairs(self.StealBars or {}) do if sb.ApplyScale then sb:ApplyScale() end end
end
function Window:SetPanelScale(v)
	self.PanelScale = math.clamp(tonumber(v) or 1, 0.5, 1.5)
	self:_set("panelscale", self.PanelScale)
	self:_applyPanelScales()
end

function Window:Destroy()
	if self.Destroyed then return end
	self.Destroyed = true
	for _, fn in ipairs(self._destroyHooks) do safeCall(fn) end
	for _, fn in ipairs(self.OnDestroyFns) do safeCall(fn) end
	pcall(function() self:_flushCfg() end)
	self.Alive = false
	for _, c in ipairs(self.Conns) do pcall(function() c:Disconnect() end) end
	for _, f in ipairs(self.Extras) do pcall(function() f:Destroy() end) end
	self.Main.Parent:Destroy()
	if self.Bubble then self.Bubble:Destroy() end
	Stux.Window = nil
end

function Window:Notify(cfg) return Stux:Notify(cfg) end

-- Compatibilidad: Library.GetIcon("check") y Library:GetIcon("check")
local rawGetIcon = Stux.GetIcon
function Stux.GetIcon(a, b)
	local name = (a == Stux) and b or a
	return rawGetIcon(Stux, name)
end

----------------------------------------------------------------------
-- Pestana de ajustes
----------------------------------------------------------------------
----------------------------------------------------------------------
-- Holiday: tema rojo/verde + gorro de Santa sobre la ventana
----------------------------------------------------------------------
Stux.HatUrl = "https://raw.githubusercontent.com/kryon67/Stuxr/main/assets/santa_hat.png"
local HAT_FILE = "Stux_santa_hat.png"

local function hatAsset()
	if Stux._hatAsset then return Stux._hatAsset end
	local getasset = getcustomasset or getsynasset
	if not (hasFS and getasset and isfile) then return nil end
	local ok, id = pcall(function()
		if not isfile(HAT_FILE) then writefile(HAT_FILE, game:HttpGet(Stux.HatUrl)) end
		return getasset(HAT_FILE)
	end)
	if ok and id then Stux._hatAsset = id; return id end
	return nil
end

function Window:_unmountHat()
	if self._hat then pcall(function() self._hat:Destroy() end); self._hat = nil end
end

function Window:_mountHat()
	self:_unmountHat()
	if not self.Root then return end
	local hat = New("Frame", {
		Name = "SantaHat", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(-8, 16), Size = UDim2.fromOffset(70, 62), Rotation = -14,
		ZIndex = 300, Active = false, Parent = self.Root,
	})
	self._hat = hat
	-- dibujo de respaldo (por si el ejecutor no puede descargar el PNG)
	local function fallback()
		if not hat.Parent or hat:FindFirstChild("Img") then return end
		local body = New("Frame", { BackgroundColor3 = Color3.fromRGB(214, 40, 40), BorderSizePixel = 0,
			Position = UDim2.fromScale(0.12, 0.08), Size = UDim2.fromScale(0.62, 0.66), ZIndex = 300, Parent = hat },
			{ New("UICorner", { CornerRadius = UDim.new(0.45, 0) }) })
		New("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
			Position = UDim2.fromScale(0.02, 0.66), Size = UDim2.fromScale(0.78, 0.26), ZIndex = 301, Parent = hat },
			{ New("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		New("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
			Position = UDim2.fromScale(0.68, 0.22), Size = UDim2.fromScale(0.22, 0.24), ZIndex = 301, Parent = hat },
			{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	end
	task.spawn(function()
		local id = hatAsset()
		if not hat.Parent then return end
		if id then
			New("ImageLabel", { Name = "Img", BackgroundTransparency = 1, Image = id, Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Fit, ZIndex = 300, Parent = hat })
		else
			fallback()
		end
	end)
end

-- Activa/desactiva el modo Holiday (tema rojo/verde + gorro). Se guarda en la config.
function Window:SetHoliday(on, noSave)
	on = on and true or false
	if on == (self.Holiday == true) then return end
	self.Holiday = on
	if on then
		local cur = Stux.Theme.Name
		if cur and cur ~= "Holiday" then self._holidayPrev = cur; self:_set("holiday_prev", cur) end
		Stux:SetTheme("Holiday", noSave)
		self:_mountHat()
	else
		local prev = self._holidayPrev or self:_get("holiday_prev", nil)
		if type(prev) ~= "string" or prev == "Holiday" or not Stux.Themes[prev] then prev = Stux.ThemeOrder[1] or "Stux" end
		self:_unmountHat()
		Stux:SetTheme(prev, noSave)
	end
	self:_set("holiday", on)
	if not noSave then pcall(self._save, self) end
end

-- Selector de temas: una muestra por tema, con sus colores reales
function Elements:_themeGrid(onPick)
	local COLS = IsMobile and 2 or 3
	local wrap = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(self.Window), Parent = self.Container,
	}, { Pad(3, 5, 5, 5) })
	local grid = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = wrap,
	}, { New("UIGridLayout", {
		CellPadding = UDim2.fromOffset(7, 7), CellSize = UDim2.new(1 / COLS, -math.ceil(7 * (COLS - 1) / COLS), 0, 40),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}) })
	local obj = { Frame = wrap, Row = wrap, Title = "Theme", Type = "Colorpicker", Value = Stux.Theme.Name }
	local cells = {}

	local function paint(instant)
		for name, c in pairs(cells) do
			local t, on = Stux.Themes[name], obj.Value == name
			if t then
				c.Btn.BackgroundColor3 = t.Background
				c.Label.TextColor3 = t.Text
				c.A.BackgroundColor3, c.B.BackgroundColor3 = t.Accent, t.Accent2
				c.Ring.Color, c.Check.ImageColor3 = t.Accent, t.Accent
				c.On = on
				Tween(c.Ring, instant and 0 or 0.2, { Transparency = on and 0 or 0.78, Thickness = on and 1.8 or 1 })
				Tween(c.Check, instant and 0 or 0.2, { ImageTransparency = on and 0 or 1 })
			end
		end
	end
	local function build()
		for i, name in ipairs(Stux.ThemeOrder) do
			if not cells[name] then
				local btn = New("TextButton", {
					Text = "", AutoButtonColor = false, BackgroundTransparency = 0.1, LayoutOrder = i, Parent = grid,
				}, { Corner(11) })
				local ring = New("UIStroke", { Thickness = 1, Transparency = 0.78, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = btn })
				local function dot(x, z)
					return New("Frame", {
						Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.5, 0), ZIndex = z, Parent = btn,
					}, { Corner(8) })
				end
				local b, a = dot(20, 1), dot(10, 2)
				local lbl = Label({
					Text = name, Font = F_BOLD, TextSize = 12, Theme = {}, TextTruncate = Enum.TextTruncate.AtEnd,
					Position = UDim2.fromOffset(43, 0), Size = UDim2.new(1, -62, 1, 0), Parent = btn,
				})
				local ck = Icon(btn, "check", "check", 13, "Accent")
				Registry[ck] = nil
				ck.AnchorPoint, ck.Position = Vector2.new(1, 0.5), UDim2.new(1, -7, 0.5, 0)
				local c = { Btn = btn, Ring = ring, A = a, B = b, Label = lbl, Check = ck }
				cells[name] = c
				btn.MouseEnter:Connect(function() if not c.On then Tween(ring, 0.15, { Transparency = 0.35 }) end end)
				btn.MouseLeave:Connect(function() if not c.On then Tween(ring, 0.2, { Transparency = 0.78 }) end end)
				btn.MouseButton1Click:Connect(function() obj:Set(name) end)
			end
		end
	end

	function obj:Set(v, silent)
		obj.Value = v
		paint()
		if not silent then safeCall(onPick, v) end
	end
	obj.Select = obj.Set
	function obj:Get() return obj.Value end
	function obj:Refresh() build(); paint(true) end
	function obj:SetVisible(v) wrap.Visible = v end
	-- temas agregados despues (Stux:AddTheme) o el tema Custom editado
	table.insert(Refreshers, function() if wrap.Parent then build(); paint() end end)
	build()
	paint(true)
	table.insert(self.Tab.Elements, { Frame = wrap, Obj = obj, Section = self })
	return obj
end

function Window:BuildSettings(cfg)
	cfg = cfg or {}
	local win = self
	if win._settingsTab then return win._settingsTab end
	local tab = win:Tab({ Title = cfg.Title or "Settings", Icon = cfg.Icon or "settings", Desc = "Theme, keys and configs" })
	tab.IsSettings = true
	win._settingsTab = tab

	win._building = true
	local ui = tab:CreateGroup("Interface")
	local function pickTheme(v)
		if win._building or type(v) ~= "string" then return end
		if win.Holiday then
			win.Holiday = false
			win:_unmountHat()
			win:_set("holiday", false)
			if win._holidayToggle and win._holidayToggle.Set then win._holidayToggle:Set(false, true) end
		end
		Stux:SetTheme(v)
	end
	local themeDD = ui:_themeGrid(pickTheme)
	table.insert(Refreshers, function()
		-- mantiene el desplegable al dia si el theme cambia desde otro sitio
		if themeDD.Frame and themeDD.Frame.Parent and themeDD.Get and themeDD:Get() ~= Stux.Theme.Name then
			pcall(themeDD.Select, themeDD, Stux.Theme.Name, true)
		end
	end)
	win._themeSel = themeDD
	win._holidayToggle = ui:CreateToggle({
		Name = "Holiday", Desc = "Christmas colors (red and green) and a Santa hat", Icon = "gift",
		Default = win.Holiday == true,
		Callback = function(v) if win._building then return end win:SetHoliday(v) end,
	})
	ui:CreateSlider({
		Name = "Window transparency", Suffix = "%", Min = 0, Max = 60, Default = math.floor(win.GlassExtra * 100 + 0.5), Increment = 5,
		Callback = function(v) if win._building then return end win:SetTransparency(v / 100); win:_set("glass", v / 100) end,
	})
	ui:CreateSlider({
		Name = "Scale", Suffix = "%", Min = 30, Max = 130, Default = math.floor(win.BaseScale * 100 + 0.5), Increment = 5,
		Callback = function(v) if win._building then return end win:SetScale(v / 100); win:_set("scale", v / 100) end,
	})
	ui:CreateSlider({
		Name = "Panel size", Suffix = "%", Min = 50, Max = 150, Default = math.floor(win.PanelScale * 100 + 0.5), Increment = 5,
		Callback = function(v) if win._building then return end win:SetPanelScale(v / 100) end,
	})
	ui:Keybind({
		Title = "Toggle key", Value = typeof(win.ToggleKey) == "EnumItem" and win.ToggleKey.Name or tostring(win.ToggleKey),
		ChangedCallback = function(k)
			if win._building then return end
			if k ~= "None" and Enum.KeyCode[k] then win.ToggleKey = Enum.KeyCode[k]; win:_set("togglekey", k) end
		end,
	})
	ui:Keybind({
		Title = "Controller toggle", Pad = true, Value = win.TogglePad,
		ChangedCallback = function(b)
			if win._building then return end
			win.TogglePad = b
			win:_set("togglepad", b)
			for o in pairs(win._padBinds) do
				if b ~= "None" and o:GetPad() == b then o:SetPad("None") end
			end
		end,
	})

	local nt = tab:CreateGroup("Notifications")
	nt:CreateSelector({
		Name = "Position", Options = table.clone(Stux.NotifyPositions), Default = Stux.NotifyPos,
		Callback = function(v) Stux:SetNotifyPosition(v); win:_set("notifypos", v) end,
	})
	nt:CreateButton({
		Name = "Test notification", Icon = "bell",
		Callback = function() Stux:Notify({ Title = "Stux", Content = "This is how notifications look.", Type = "success", Duration = 3 }) end,
	})

	local cu = tab:CreateGroup("Custom theme")
	local function saveCustom()
		local c = Stux.Custom
		win:_set("custom", { bg = "#" .. c.Background:ToHex(), a1 = "#" .. c.Accent:ToHex(), a2 = "#" .. c.Accent2:ToHex() })
	end
	for _, def in ipairs({ { "Accent", "Accent" }, { "Accent 2", "Accent2" }, { "Background", "Background" } }) do
		cu:CreateColorpicker({
			Name = def[1], Default = Stux.Custom[def[2]],
			Callback = function(c)
				if win._building then return end
				Stux:SetCustom({ [def[2]] = c })
				if Stux.Theme.Name ~= "Custom" then Stux:SetTheme("Custom") end
				saveCustom()
			end,
		})
	end

	local cs = tab:CreateGroup("Configs")
	local cname = "default"
	cs:CreateTextbox({ Name = "Name", Default = "default", Callback = function(t) if t ~= "" then cname = t end end })
	local list = cs:Dropdown({
		Title = "Saved", Values = win:ListConfigs(), Callback = function(v) if v then cname = v end end,
	})
	cs:CreateButton({
		Name = "Save", Icon = "save", Callback = function()
			local ok, err = win:SaveConfig(cname)
			Stux:Notify({ Title = ok and "Saved" or "Error", Content = ok and ("Config '" .. cname .. "' saved") or tostring(err), Type = ok and "success" or "error", Duration = 3 })
			list:Refresh(win:ListConfigs(), true)
		end,
	})
	cs:CreateButton({
		Name = "Load", Icon = "folder-open", Callback = function()
			local ok, err = win:LoadConfig(cname)
			Stux:Notify({ Title = ok and "Loaded" or "Error", Content = ok and ("Config '" .. cname .. "' applied") or tostring(err), Type = ok and "success" or "error", Duration = 3 })
		end,
	})
	cs:CreateButton({
		Name = "Delete", Icon = "trash-2", Callback = function()
			win:DeleteConfig(cname)
			list:Refresh(win:ListConfigs())
		end,
	})
	win._building = false
	return tab
end
Window.SettingsTab = Window.BuildSettings

pcall(function() getgenv().__StuxPrev = Stux end)

return Stux
