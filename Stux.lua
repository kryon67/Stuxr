--[[
   ███████╗████████╗██╗   ██╗██╗  ██╗
   ██╔════╝╚══██╔══╝██║   ██║╚██╗██╔╝
   ███████╗   ██║   ██║   ██║ ╚███╔╝
   ╚════██║   ██║   ██║   ██║ ██╔██╗
   ███████║   ██║   ╚██████╔╝██╔╝ ██╗
   ╚══════╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝
   Stux UI  ·  v1.0.0  ·  Roblox UI Library
]]

local Stux = {
	Version = "1.0.0",
	Options = {},
	Themes = {},
	Window = nil,
}

----------------------------------------------------------------------
-- Services
----------------------------------------------------------------------
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local IsMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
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

Stux.Themes.Midnight = {
	Name = "Midnight",
	Background = hex("#0D0E13"), Sidebar = hex("#111219"), Surface = hex("#171922"),
	Hover = hex("#1E2130"), Field = hex("#0F1017"), Stroke = hex("#262A3B"),
	Text = hex("#F1F2F8"), SubText = hex("#8A8EA8"),
	Accent = hex("#8B5CF6"), Accent2 = hex("#22D3EE"), OnAccent = hex("#FFFFFF"),
}
Stux.Themes.Ocean = {
	Name = "Ocean",
	Background = hex("#08111A"), Sidebar = hex("#0B1620"), Surface = hex("#101E2A"),
	Hover = hex("#162937"), Field = hex("#0A141D"), Stroke = hex("#1F3547"),
	Text = hex("#EAF6FF"), SubText = hex("#7C9EB5"),
	Accent = hex("#0EA5E9"), Accent2 = hex("#34D399"), OnAccent = hex("#FFFFFF"),
}
Stux.Themes.Rose = {
	Name = "Rose",
	Background = hex("#130C0F"), Sidebar = hex("#180F13"), Surface = hex("#21141A"),
	Hover = hex("#2B1A22"), Field = hex("#150D11"), Stroke = hex("#3A2430"),
	Text = hex("#FFF0F4"), SubText = hex("#B28797"),
	Accent = hex("#F43F5E"), Accent2 = hex("#F59E0B"), OnAccent = hex("#FFFFFF"),
}
Stux.Themes.Emerald = {
	Name = "Emerald",
	Background = hex("#0A100D"), Sidebar = hex("#0D1511"), Surface = hex("#121D17"),
	Hover = hex("#18271F"), Field = hex("#0B120E"), Stroke = hex("#22362B"),
	Text = hex("#ECFDF3"), SubText = hex("#80A390"),
	Accent = hex("#10B981"), Accent2 = hex("#A3E635"), OnAccent = hex("#04140C"),
}
Stux.Themes.Light = {
	Name = "Light",
	Background = hex("#F4F5FA"), Sidebar = hex("#ECEEF5"), Surface = hex("#FFFFFF"),
	Hover = hex("#F0F1F8"), Field = hex("#F4F5FA"), Stroke = hex("#DCDEEA"),
	Text = hex("#15161D"), SubText = hex("#6B6F86"),
	Accent = hex("#7C3AED"), Accent2 = hex("#06B6D4"), OnAccent = hex("#FFFFFF"),
}

Stux.Theme = Stux.Themes.Midnight

local Registry = setmetatable({}, { __mode = "k" })   -- obj -> {prop = key}
local Gradients = setmetatable({}, { __mode = "k" })  -- UIGradient -> true
local Refreshers = {}                                 -- funciones que dependen del tema

local function Bind(o, prop, key)
	Registry[o] = Registry[o] or {}
	Registry[o][prop] = key
	o[prop] = Stux.Theme[key]
end

local function AccentSeq()
	return ColorSequence.new(Stux.Theme.Accent, Stux.Theme.Accent2)
end

local function BindGradient(g)
	Gradients[g] = true
	g.Color = AccentSeq()
	return g
end

function Stux:SetTheme(name)
	local t = self.Themes[name]
	if not t then return false end
	self.Theme = t
	for o, props in pairs(Registry) do
		if o.Parent then
			for p, key in pairs(props) do
				pcall(function() o[p] = t[key] end)
			end
		end
	end
	for g in pairs(Gradients) do
		if g.Parent then g.Color = AccentSeq() end
	end
	for _, fn in ipairs(Refreshers) do pcall(fn) end
	if self.OnThemeChangeFunction then pcall(self.OnThemeChangeFunction, name) end
	return true
end

function Stux:AddTheme(t)
	self.Themes[t.Name] = t
	return t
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
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		elseif k == "Theme" then
			for p, key in pairs(v) do Bind(o, p, key) end
		else
			o[k] = v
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
	return New("UIStroke", {
		Theme = { Color = key or "Stroke" },
		Thickness = thick or 1,
		Transparency = trans or 0,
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
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -18, 1, -18), Size = UDim2.new(0, 310, 1, -36),
	ZIndex = 200, Parent = Stux.Gui,
}, { List(10, nil, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom) })

local notifyOrder = 0
function Stux:Notify(cfg)
	cfg = cfg or {}
	local duration = cfg.Duration or 5
	notifyOrder = notifyOrder - 1

	local wrap = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = notifyOrder, Parent = NotifyHolder,
	})
	local card = New("Frame", {
		Theme = { BackgroundColor3 = "Surface" }, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(340, 0),
		ClipsDescendants = true, ZIndex = 201, Parent = wrap,
	}, { Corner(14), Stroke("Stroke", 1, 0) })
	New("Frame", {
		Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		ZIndex = 202, Parent = card,
	}, { BindGradient(New("UIGradient", { Rotation = 90 })) })
	local body = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 202, Parent = card,
	}, { Pad(14, 16, 18, 14), List(4) })

	local head = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), ZIndex = 202, Parent = body })
	local badge = New("Frame", {
		Size = UDim2.fromOffset(20, 20), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 203, Parent = head,
	}, { Corner(6), BindGradient(New("UIGradient", { Rotation = 45 })) })
	local ic = Icon(badge, cfg.Icon, "info", 14, "OnAccent")
	ic.ZIndex = 204

	Label({
		Text = cfg.Title or "Notification", Font = F_BOLD, TextSize = 15,
		Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -52, 1, 0), ZIndex = 203, Parent = head,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local close = New("TextButton", {
		Text = "", BackgroundTransparency = 1, AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(20, 20),
		ZIndex = 203, Parent = head,
	})
	Icon(close, "x", "x", 14, "SubText").ZIndex = 204
	if cfg.Content and cfg.Content ~= "" then
		Label({
			Text = cfg.Content, Font = F_REG, TextSize = 13, TextWrapped = true,
			Theme = { TextColor3 = "SubText" }, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 202, LayoutOrder = 2, Parent = body,
		})
	end
	local bar = New("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 205, Parent = card,
	}, { BindGradient(New("UIGradient")) })

	local closed = false
	local function dismiss()
		if closed then return end
		closed = true
		Tween(card, 0.35, { Position = UDim2.fromOffset(340, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		Tween(bar, 0.2, { BackgroundTransparency = 1 })
		task.delay(0.4, function() wrap:Destroy() end)
	end
	close.MouseButton1Click:Connect(dismiss)

	Tween(card, 0.45, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
	if duration and duration > 0 then
		Tween(bar, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
		task.delay(duration, dismiss)
	end
	return { Close = dismiss }
end

----------------------------------------------------------------------
-- Input utils
----------------------------------------------------------------------
local function Draggable(handle, target, conns)
	local state = { Moved = false, Dragging = false }
	local startPos, startIn
	table.insert(conns, handle.InputBegan:Connect(function(i)
		if isPress(i) then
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

-- Crea la tarjeta base de un elemento
local function Card(self, cfg, rightWidth, clickable)
	local window = self.Window
	local card = New(clickable and "TextButton" or "Frame", {
		Theme = { BackgroundColor3 = "Surface" }, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(window),
		ClipsDescendants = true, Parent = self.Container,
	}, { Corner(12), Stroke("Stroke", 1, 0.15), Pad(11, 11, 14, 12), List(10) })
	if clickable then
		card.Text = ""
		card.AutoButtonColor = false
	end

	local header = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = card,
	})
	local leftPad = 0
	if cfg.Icon then
		leftPad = 28
		local ci = Icon(header, cfg.Icon, "circle-dot", 18, "Accent")
		ci.AnchorPoint = Vector2.new(0, 0.5)
		ci.Position = UDim2.new(0, 0, 0, 15)
	end
	local textBox = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -(rightWidth or 0) - 10 - leftPad, 0, 30),
		Position = UDim2.fromOffset(leftPad, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = header,
	}, { List(2, nil, nil, Enum.VerticalAlignment.Center) })
	local title = Label({
		Text = cfg.Title or "Element", Font = F_BOLD, TextSize = 15, TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = textBox,
	})
	local desc = Label({
		Text = cfg.Desc or "", Font = F_REG, TextSize = 13, TextWrapped = true,
		Theme = { TextColor3 = "SubText" }, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Visible = (cfg.Desc ~= nil and cfg.Desc ~= ""),
		Parent = textBox,
	})
	local right
	if rightWidth and rightWidth > 0 then
		right = New("Frame", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, rightWidth, 0, 30), Parent = header,
		})
	end

	if clickable then
		card.MouseEnter:Connect(function() Tween(card, 0.18, { BackgroundColor3 = Stux.Theme.Hover }) end)
		card.MouseLeave:Connect(function() Tween(card, 0.18, { BackgroundColor3 = Stux.Theme.Surface }) end)
	end

	local obj = { Frame = card, Title = cfg.Title, Desc = cfg.Desc, Locked = false }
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
		lockFrame = New("TextButton", {
			Text = "", AutoButtonColor = false,
			Theme = { BackgroundColor3 = "Background" }, BackgroundTransparency = 0.25,
			Position = UDim2.new(0, -14, 0, -11), Size = UDim2.new(1, 26, 1, 22), ZIndex = 50, Parent = holder,
		}, { Corner(12) })
		local center = New("Frame", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 51, Parent = lockFrame,
		}, { List(6, Enum.FillDirection.Horizontal, nil, Enum.VerticalAlignment.Center) })
		local li = Icon(center, "lock", "lock", 14, "SubText")
		li.AnchorPoint = Vector2.zero; li.Position = UDim2.new(); li.ZIndex = 52
		Label({
			Text = reason or "Bloqueado", Font = F_MED, TextSize = 13, Theme = { TextColor3 = "SubText" },
			Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 52, LayoutOrder = 2, Parent = center,
		})
	end
	function obj:Unlock()
		obj.Locked = false
		if lockFrame then lockFrame.Parent:Destroy(); lockFrame = nil end
	end

	table.insert(self.Tab.Elements, { Frame = card, Obj = obj, Section = self.IsSection and self or nil })
	if cfg.Locked then task.defer(function() obj:Lock(cfg.LockedTitle) end) end
	return obj, card, header, right, title, desc
end

local function register(cfg, obj, kind)
	obj.Type = kind
	if cfg.Flag then Stux.Options[cfg.Flag] = obj end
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
	local dot = New("Frame", {
		Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = head,
	}, { Corner(3), BindGradient(New("UIGradient")) })
	local txt = Label({
		Text = string.upper(cfg.Title or "Section"), Font = F_BLACK, TextSize = 12,
		Theme = { TextColor3 = "SubText" }, Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = head,
	})
	local line = New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.new(1, -40, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), Parent = head,
	})
	local arrow = Icon(head, "chevron-down", "chevron-down", 16, "SubText")
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -2, 0.5, 0)
	local function placeLine()
		local x = txt.AbsoluteSize.X + 26
		line.Position = UDim2.new(0, x, 0.5, 0)
		line.Size = UDim2.new(1, -x - 24, 0, 1)
	end
	txt:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeLine)
	task.defer(placeLine)

	local inner = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2, Parent = holder,
	}, { List(8) })

	local section = setmetatable({
		Container = inner, Window = window, Tab = self.Tab, IsSection = true, Frame = holder, Opened = true,
		Title = cfg.Title,
	}, Elements)

	function section:Open() section.Opened = true; inner.Visible = true; Tween(arrow, 0.2, { Rotation = 0 }) end
	function section:Close() section.Opened = false; inner.Visible = false; Tween(arrow, 0.2, { Rotation = -90 }) end
	function section:SetTitle(t) txt.Text = string.upper(t) end
	function section:Destroy() holder:Destroy() end
	head.MouseButton1Click:Connect(function()
		if section.Opened then section:Close() else section:Open() end
	end)
	if cfg.Opened == false then section:Close() end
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
			}, { Corner(8), Stroke("Stroke", 1, 0.2), Pad(0, 0, 14, 14) })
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
		Size = UDim2.fromOffset(30, 30), Theme = { BackgroundColor3 = "Hover" }, Parent = right,
	}, { Corner(10), Stroke("Stroke", 1, 0.2) })
	local arrow = Icon(circle, "chevron-right", "chevron-right", 16, "Text")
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
	local obj, card, _, right = Card(self, cfg, w, true)
	local value = cfg.Value
	if value == nil then value = cfg.Default end
	value = value == true

	local track = New("Frame", {
		Size = UDim2.fromOffset(w, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Field" }, Parent = right,
	}, { Corner(isCheck and 7 or 12), Stroke("Stroke", 1, 0) })
	local fill = New("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Parent = track,
	}, { Corner(isCheck and 7 or 12), BindGradient(New("UIGradient")) })
	local knob
	if isCheck then
		knob = Icon(track, "check", "check", 16, "OnAccent")
		knob.ImageTransparency = 1
	else
		knob = New("Frame", {
			Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
			Theme = { BackgroundColor3 = "SubText" }, Parent = track,
		}, { Corner(9) })
	end

	local function render(instant)
		local t = instant and 0 or 0.25
		Tween(fill, t, { BackgroundTransparency = value and 0 or 1 })
		if isCheck then
			Tween(knob, t, { ImageTransparency = value and 0 or 1 })
		else
			Tween(knob, t, {
				Position = value and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = value and Color3.new(1, 1, 1) or Stux.Theme.SubText,
				Size = UDim2.fromOffset(18, 18),
			}, Enum.EasingStyle.Back)
		end
	end
	render(true)
	table.insert(Refreshers, function() if track.Parent then render(true) end end)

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
	register(cfg, obj, "Toggle")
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

	local obj, card, _, right = Card(self, cfg, 64)
	local box = New("TextBox", {
		Text = "", Font = F_BOLD, TextSize = 13, ClearTextOnFocus = false,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" }, Size = UDim2.fromOffset(64, 28),
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Parent = right,
	}, { Corner(8), Stroke("Stroke", 1, 0) })

	local row = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 2, Parent = card,
	})
	local trackBg = New("Frame", {
		Size = UDim2.new(1, 0, 0, 6), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Field" }, Parent = row,
	}, { Corner(3), Stroke("Stroke", 1, 0.3) })
	local fill = New("Frame", {
		Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = trackBg,
	}, { Corner(3), BindGradient(New("UIGradient")) })
	local knob = New("Frame", {
		Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = trackBg,
	}, { Corner(8) })
	local ring = New("UIStroke", { Thickness = 3, Theme = { Color = "Accent" }, Parent = knob })

	local function render(instant)
		local pct = (max > min) and (value - min) / (max - min) or 0
		local t = instant and 0 or 0.12
		Tween(fill, t, { Size = UDim2.fromScale(pct, 1) })
		Tween(knob, t, { Position = UDim2.new(pct, 0, 0.5, 0) })
		box.Text = fmtNum(value, step)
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
	row.InputBegan:Connect(function(i) if isPress(i) then Tween(knob, 0.15, { Size = UDim2.fromOffset(20, 20) }) end end)
	table.insert(self.Window.Conns, UIS.InputEnded:Connect(function(i) if isPress(i) then Tween(knob, 0.2, { Size = UDim2.fromOffset(16, 16) }) end end))
	box.FocusLost:Connect(function() obj:Set(box.Text) end)

	value = math.clamp(value, min, max)
	obj.Value = value
	render(true)
	register(cfg, obj, "Slider")
	return obj
end

---------------------------------- Input
function Elements:Input(cfg)
	cfg = cfg or {}
	local area = cfg.Type == "Textarea"
	local obj, card, _, right = Card(self, cfg, area and 0 or 170)
	local box = New("TextBox", {
		Text = cfg.Value or cfg.Default or "", PlaceholderText = cfg.Placeholder or "Escribe aquí...",
		Font = F_MED, TextSize = 13, ClearTextOnFocus = cfg.ClearText == true,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = area, MultiLine = area,
		TextYAlignment = area and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
		Size = area and UDim2.new(1, 0, 0, 80) or UDim2.fromOffset(170, 30),
		AnchorPoint = area and Vector2.zero or Vector2.new(1, 0.5),
		Position = area and UDim2.new() or UDim2.new(1, 0, 0.5, 0),
		LayoutOrder = 2, Parent = area and card or right, ClipsDescendants = true,
	}, { Corner(8), Pad(area and 8 or 0, area and 8 or 0, 10, 10) })
	local st = Stroke("Stroke", 1, 0)
	st.Parent = box
	box.Focused:Connect(function() Tween(st, 0.2, { Color = Stux.Theme.Accent }) end)
	box.FocusLost:Connect(function(enter)
		Tween(st, 0.2, { Color = Stux.Theme.Stroke })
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
	register(cfg, obj, "Input")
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

	local obj, card, _, right = Card(self, cfg, 160, false)
	local field = New("TextButton", {
		Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Field" },
		Size = UDim2.fromOffset(160, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
		Parent = right,
	}, { Corner(8), Stroke("Stroke", 1, 0) })
	local shown = Label({
		Text = "", Font = F_MED, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0), Parent = field,
	})
	local chev = Icon(field, "chevron-down", "chevron-down", 14, "SubText")
	chev.AnchorPoint = Vector2.new(1, 0.5)
	chev.Position = UDim2.new(1, -8, 0.5, 0)

	local drawer = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true,
		LayoutOrder = 2, Visible = false, Parent = card,
	})
	local search = New("TextBox", {
		Text = "", PlaceholderText = "Buscar...", Font = F_MED, TextSize = 13, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
		Size = UDim2.new(1, 0, 0, 28), Parent = drawer,
	}, { Corner(8), Stroke("Stroke", 1, 0), Pad(0, 0, 10, 10) })
	local scroll = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 1, -34), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3, Theme = { ScrollBarImageColor3 = "Accent" }, Parent = drawer,
	}, { List(4), Pad(0, 2, 0, 6) })

	local open = false
	local optionBtns = {}

	local function display()
		if multi then
			local t = {}
			for _, v in ipairs(values) do if selected[v] then table.insert(t, tostring(v)) end end
			shown.Text = #t > 0 and table.concat(t, ", ") or "Ninguno"
		else
			shown.Text = selected ~= nil and tostring(selected) or "Ninguno"
		end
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
		Tween(btn.Frame, 0.18, { BackgroundTransparency = on and 0.82 or 1 })
		Tween(btn.Check, 0.18, { ImageTransparency = on and 0 or 1 })
		btn.Text.TextColor3 = on and Stux.Theme.Text or Stux.Theme.SubText
	end

	local function drawerHeight()
		local count = 0
		for _, b in ipairs(optionBtns) do if b.Frame.Visible then count = count + 1 end end
		local useSearch = #values > 6
		search.Visible = useSearch
		scroll.Position = UDim2.fromOffset(0, useSearch and 34 or 0)
		scroll.Size = UDim2.new(1, 0, 1, useSearch and -34 or 0)
		return math.min(count * 34 + 4, 190) + (useSearch and 34 or 0)
	end

	local function build()
		for _, b in ipairs(optionBtns) do b.Frame:Destroy() end
		optionBtns = {}
		for i, v in ipairs(values) do
			local f = New("TextButton", {
				Text = "", AutoButtonColor = false, BackgroundColor3 = Stux.Theme.Accent, BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 30), LayoutOrder = i, Parent = scroll,
			}, { Corner(8) })
			Bind(f, "BackgroundColor3", "Accent")
			local t = Label({
				Text = tostring(v), Font = F_MED, TextSize = 13, Theme = { TextColor3 = "SubText" },
				Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -40, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
			})
			local c = Icon(f, "check", "check", 14, "Accent")
			c.AnchorPoint = Vector2.new(1, 0.5)
			c.Position = UDim2.new(1, -10, 0.5, 0)
			c.ImageTransparency = 1
			local entry = { Frame = f, Text = t, Check = c, Value = v }
			table.insert(optionBtns, entry)
			f.MouseEnter:Connect(function() if not (multi and selected[v] or selected == v) then Tween(f, 0.15, { BackgroundTransparency = 0.93 }) end end)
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
		Tween(chev, 0.2, { Rotation = 180 })
		Tween(drawer, 0.28, { Size = UDim2.new(1, 0, 0, drawerHeight()) })
	end
	function obj:Close()
		if not open then return end
		open = false
		Tween(chev, 0.2, { Rotation = 0 })
		Tween(drawer, 0.22, { Size = UDim2.new(1, 0, 0, 0) })
		task.delay(0.23, function() if not open then drawer.Visible = false end end)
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
	register(cfg, obj, "Dropdown")
	return obj
end

---------------------------------- Keybind
function Elements:Keybind(cfg)
	cfg = cfg or {}
	local key = cfg.Value or cfg.Default or "None"
	if typeof(key) == "EnumItem" then key = key.Name end
	local obj, card, _, right = Card(self, cfg, 90)
	local btn = New("TextButton", {
		Text = key, Font = F_BOLD, TextSize = 13, AutoButtonColor = false,
		Theme = { BackgroundColor3 = "Field", TextColor3 = "Text" },
		Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Parent = right,
	}, { Corner(8), Pad(0, 0, 12, 12) })
	local st = Stroke("Stroke", 1, 0)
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
		Tween(st, 0.2, { Color = Stux.Theme.Accent })
	end)
	table.insert(self.Window.Conns, UIS.InputBegan:Connect(function(i, gpe)
		if listening then
			if i.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				Tween(st, 0.2, { Color = Stux.Theme.Stroke })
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
	register(cfg, obj, "Keybind")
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
	}, { Corner(8), Stroke("Stroke", 1, 0) })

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
	register(cfg, obj, "Colorpicker")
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
local Window = {}
Window.__index = Window

function Stux:CreateWindow(cfg)
	cfg = cfg or {}
	if self.Window then
		warn("[Stux] Solo se puede crear una ventana")
		return self.Window
	end
	if cfg.Theme and self.Themes[cfg.Theme] then self:SetTheme(cfg.Theme) end

	local size = cfg.Size or (IsMobile and UDim2.fromOffset(540, 340) or UDim2.fromOffset(660, 450))
	local sideW = cfg.SideBarWidth or (IsMobile and 150 or 190)

	local win = setmetatable({
		Tabs = {}, Conns = {}, Order = 0, TabOrder = 0, Visible = true, Minimized = false,
		ToggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift, Folder = cfg.Folder or cfg.Title or "Stux",
		Title = cfg.Title or "Stux", OnDestroyFns = {},
	}, Window)
	self.Window = win

	-- Contenedor principal ------------------------------------------------
	local root = New("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = size, Parent = self.Gui,
	})
	local scale = New("UIScale", { Scale = 0.92, Parent = root })
	if IsMobile then scale.Scale = 0.8 end
	win.BaseScale = IsMobile and 0.85 or 1

	-- Sombra suave
	New("ImageLabel", {
		BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.45, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 70, 1, 70), ZIndex = 0, Parent = root,
	})

	local main = New("Frame", {
		Theme = { BackgroundColor3 = "Background" }, Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true, Parent = root,
	}, { Corner(18) })
	win.Main = main

	-- Borde con brillo animado
	local glow = New("UIStroke", { Thickness = 1.5, Color = Color3.new(1, 1, 1), Parent = main })
	local glowGrad = New("UIGradient", { Parent = glow })
	local function glowSeq()
		glowGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Stux.Theme.Accent),
			ColorSequenceKeypoint.new(0.5, Stux.Theme.Stroke),
			ColorSequenceKeypoint.new(1, Stux.Theme.Accent2),
		})
	end
	glowSeq()
	table.insert(Refreshers, glowSeq)
	table.insert(win.Conns, RunService.RenderStepped:Connect(function(dt)
		glowGrad.Rotation = (glowGrad.Rotation + dt * 35) % 360
	end))

	-- Aurora de fondo (toque decorativo)
	local aurora = New("Frame", {
		BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 170), Parent = main,
	}, { New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 1) }) })
	local function auroraColor()
		aurora.BackgroundColor3 = Stux.Theme.Accent
		aurora.BackgroundTransparency = Stux.Theme.Name == "Light" and 0.93 or 0.9
	end
	auroraColor()
	table.insert(Refreshers, auroraColor)

	-- Topbar ---------------------------------------------------------------
	local top = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58), Parent = main })
	local logo = New("Frame", {
		Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = top,
	}, { Corner(11), BindGradient(New("UIGradient", { Rotation = 45 })) })
	Icon(logo, cfg.Icon, "zap", 20, "OnAccent")

	Label({
		Text = win.Title, Font = F_BLACK, TextSize = 17, Position = UDim2.fromOffset(60, 11),
		Size = UDim2.new(0, 220, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = top,
	})
	Label({
		Text = cfg.Author or cfg.SubTitle or ("v" .. Stux.Version), Font = F_MED, TextSize = 12,
		Theme = { TextColor3 = "SubText" }, Position = UDim2.fromOffset(60, 31), Size = UDim2.new(0, 220, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = top,
	})

	local function topBtn(iconName, xOff)
		local b = New("TextButton", {
			Text = "", AutoButtonColor = false,
			Theme = { BackgroundColor3 = "Surface" },
			Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, xOff, 0.5, 0), Parent = top,
		}, { Corner(10), Stroke("Stroke", 1, 0.2) })
		local ic = Icon(b, iconName, iconName, 16, "SubText")
		b.MouseEnter:Connect(function() Tween(b, 0.15, { BackgroundColor3 = Stux.Theme.Hover }); Tween(ic, 0.15, { ImageColor3 = Stux.Theme.Text }) end)
		b.MouseLeave:Connect(function() Tween(b, 0.15, { BackgroundColor3 = Stux.Theme.Surface }); Tween(ic, 0.15, { ImageColor3 = Stux.Theme.SubText }) end)
		return b
	end
	local closeBtn = topBtn("x", -14)
	local minBtn = topBtn("minus", -50)

	local searchBox
	if not IsMobile or size.X.Offset > 500 then
		local sFrame = New("Frame", {
			Theme = { BackgroundColor3 = "Field" }, Size = UDim2.fromOffset(IsMobile and 130 or 190, 30),
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -90, 0.5, 0), Parent = top,
		}, { Corner(10), Stroke("Stroke", 1, 0) })
		Icon(sFrame, "search", "search", 14, "SubText").Position = UDim2.new(0, 17, 0.5, 0)
		searchBox = New("TextBox", {
			Text = "", PlaceholderText = "Buscar función...", Font = F_MED, TextSize = 13, BackgroundTransparency = 1,
			ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
			Theme = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
			Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -36, 1, 0), Parent = sFrame,
		})
	end

	New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.3, Parent = main,
	})

	-- Sidebar ------------------------------------------------------------
	local side = New("Frame", {
		Theme = { BackgroundColor3 = "Sidebar" }, BackgroundTransparency = 0.25, BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 59), Size = UDim2.new(0, sideW, 1, -59), Parent = main,
	})
	New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundTransparency = 0.3, Parent = side,
	})
	local tabList = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -72),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, Parent = side,
	}, { List(4), Pad(12, 12, 10, 10) })

	-- Perfil
	local profile = New("Frame", {
		Theme = { BackgroundColor3 = "Surface" }, Size = UDim2.new(1, -20, 0, 52),
		Position = UDim2.new(0, 10, 1, -62), Parent = side,
	}, { Corner(12), Stroke("Stroke", 1, 0.2) })
	local avatar = New("ImageLabel", {
		Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 9, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		Theme = { BackgroundColor3 = "Hover" }, Parent = profile,
	}, { Corner(17) })
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok then avatar.Image = img end
	end)
	New("Frame", {
		Size = UDim2.fromOffset(10, 10), Position = UDim2.new(0, 35, 0.5, 8), AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(34, 197, 94), Parent = profile,
	}, { Corner(5), Stroke("Surface", 2, 0) })
	Label({
		Text = LocalPlayer.DisplayName, Font = F_BOLD, TextSize = 13, Position = UDim2.fromOffset(50, 9),
		Size = UDim2.new(1, -58, 0, 17), TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile,
	})
	Label({
		Text = "@" .. LocalPlayer.Name, Font = F_REG, TextSize = 11, Theme = { TextColor3 = "SubText" },
		Position = UDim2.fromOffset(50, 26), Size = UDim2.new(1, -58, 0, 15),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = profile,
	})
	if cfg.HideUser then profile.Visible = false; tabList.Size = UDim2.new(1, 0, 1, 0) end

	-- Contenido ----------------------------------------------------------
	local content = New("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(sideW, 59),
		Size = UDim2.new(1, -sideW, 1, -59), ClipsDescendants = true, Parent = main,
	})
	win.Content, win.TabList = content, tabList

	-- Resize -------------------------------------------------------------
	local grip = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4),
		Size = UDim2.fromOffset(18, 18), ZIndex = 20, Parent = main,
	})
	Icon(grip, "move-diagonal-2", "move-diagonal-2", 12, "SubText").ZIndex = 21
	do
		local resizing, startIn, startSize = false
		grip.InputBegan:Connect(function(i)
			if isPress(i) then resizing, startIn, startSize = true, i.Position, root.Size end
		end)
		table.insert(win.Conns, UIS.InputEnded:Connect(function(i) if isPress(i) then resizing = false end end))
		table.insert(win.Conns, UIS.InputChanged:Connect(function(i)
			if resizing and isMove(i) then
				local d = (i.Position - startIn) / scale.Scale
				root.Size = UDim2.fromOffset(
					math.clamp(startSize.X.Offset + d.X, 460, 1100),
					math.clamp(startSize.Y.Offset + d.Y, 300, 800)
				)
			end
		end))
	end

	Draggable(top, root, win.Conns)

	-- Burbuja minimizada -------------------------------------------------
	local bubble = New("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(52, 52), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 60, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), Visible = false,
		Parent = self.Gui,
	}, { Corner(18), BindGradient(New("UIGradient", { Rotation = 45 })) })
	New("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1), Transparency = 0.7, Parent = bubble })
	Icon(bubble, cfg.Icon, "zap", 24, "OnAccent")
	local bScale = New("UIScale", { Parent = bubble })
	local bDrag = Draggable(bubble, bubble, win.Conns)
	win.Bubble = bubble

	-- Animaciones de mostrar/ocultar ------------------------------------
	function win:Open()
		win.Visible, win.Minimized = true, false
		Tween(bScale, 0.2, { Scale = 0 })
		task.delay(0.2, function() if win.Visible then bubble.Visible = false end end)
		root.Visible = true
		Tween(scale, 0.4, { Scale = win.BaseScale }, Enum.EasingStyle.Back)
	end
	function win:Close()
		win.Visible = false
		Tween(scale, 0.25, { Scale = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.25, function() if not win.Visible then root.Visible = false end end)
	end
	function win:Minimize()
		win:Close()
		win.Minimized = true
		bubble.Visible = true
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
			Title = "¿Cerrar " .. win.Title .. "?",
			Content = "La interfaz se eliminará. Tendrás que volver a ejecutar el script para abrirla.",
			Buttons = {
				{ Title = "Cancelar" },
				{ Title = "Cerrar", Variant = "Primary", Callback = function() win:Destroy() end },
			},
		})
	end)

	table.insert(win.Conns, UIS.InputBegan:Connect(function(i, gpe)
		if gpe then return end
		local k = win.ToggleKey
		if typeof(k) == "string" then k = Enum.KeyCode[k] end
		if i.KeyCode == k then win:Toggle() end
	end))

	-- Búsqueda -----------------------------------------------------------
	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local tab = win.CurrentTab
			if not tab then return end
			local q = searchBox.Text:lower()
			for _, e in ipairs(tab.Elements) do
				local t = tostring(e.Obj.Title or ""):lower() .. " " .. tostring(e.Obj.Desc or ""):lower()
				e.Frame.Visible = q == "" or t:find(q, 1, true) ~= nil
			end
			for _, sec in ipairs(tab.Sections) do
				local any = false
				for _, e in ipairs(tab.Elements) do
					if e.Section == sec and e.Frame.Visible then any = true break end
				end
				sec.Frame.Visible = q == "" or any
				if q ~= "" and any then sec:Open() end
			end
		end)
		win.SearchBox = searchBox
	end

	-- Entrada
	Tween(scale, 0.5, { Scale = win.BaseScale }, Enum.EasingStyle.Back)
	return win
end

function Window:Tab(cfg)
	cfg = cfg or {}
	local win = self
	local tab = setmetatable({ Elements = {}, Sections = {}, Window = win, Title = cfg.Title or "Tab" }, Elements)
	tab.Tab = tab

	local btn = New("TextButton", {
		Text = "", AutoButtonColor = false, Theme = { BackgroundColor3 = "Hover" }, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40), LayoutOrder = (function() win.TabOrder = win.TabOrder + 1 return win.TabOrder end)(), Parent = win.TabList,
	}, { Corner(11) })
	local bar = New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 0),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = btn,
	}, { Corner(2), BindGradient(New("UIGradient", { Rotation = 90 })) })
	local badge = New("Frame", {
		Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0),
		Theme = { BackgroundColor3 = "Surface" }, Parent = btn,
	}, { Corner(8) })
	local badgeGrad = BindGradient(New("UIGradient", { Rotation = 45, Enabled = false, Parent = badge }))
	local ic = Icon(badge, cfg.Icon, "circle-dot", 15, "Text")
	local txt = Label({
		Text = tab.Title, Font = F_BOLD, TextSize = 14, Theme = { TextColor3 = "SubText" },
		Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -50, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
	})

	local page = New("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
		Theme = { ScrollBarImageColor3 = "Accent" }, ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = win.Content,
	}, { List(8), Pad(16, 18, 18, 18) })
	local headerFrame = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = -1, Parent = page,
	}, { List(2), Pad(0, 6, 0, 0) })
	Label({
		Text = tab.Title, Font = F_BLACK, TextSize = 24, Size = UDim2.new(1, 0, 0, 30), Parent = headerFrame,
	})
	if cfg.Desc then
		Label({
			Text = cfg.Desc, Font = F_REG, TextSize = 13, Theme = { TextColor3 = "SubText" }, TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = headerFrame,
		})
	end
	tab.Container, tab.Page, tab.Button = page, page, btn

	function tab:_render(on)
		Tween(btn, 0.25, { BackgroundTransparency = on and 0 or 1 })
		Tween(bar, 0.3, { Size = UDim2.fromOffset(3, on and 18 or 0) }, Enum.EasingStyle.Back)
		Tween(txt, 0.25, { TextColor3 = on and Stux.Theme.Text or Stux.Theme.SubText })
		badgeGrad.Enabled = on
		badge.BackgroundColor3 = on and Color3.new(1, 1, 1) or Stux.Theme.Surface
		Registry[badge] = on and {} or { BackgroundColor3 = "Surface" }
		ic.ImageColor3 = on and Stux.Theme.OnAccent or Stux.Theme.Text
		Registry[ic] = { ImageColor3 = on and "OnAccent" or "Text" }
	end
	table.insert(Refreshers, function() if btn.Parent then tab:_render(win.CurrentTab == tab) end end)

	btn.MouseEnter:Connect(function() if win.CurrentTab ~= tab then Tween(btn, 0.15, { BackgroundTransparency = 0.5 }) end end)
	btn.MouseLeave:Connect(function() if win.CurrentTab ~= tab then Tween(btn, 0.15, { BackgroundTransparency = 1 }) end end)
	btn.MouseButton1Click:Connect(function() win:SelectTab(tab) end)

	function tab:Select() win:SelectTab(tab) end
	function tab:SetTitle(t) tab.Title = t; txt.Text = t end
	function tab:Destroy() btn:Destroy(); page:Destroy() end

	table.insert(win.Tabs, tab)
	tab:_render(false)
	if #win.Tabs == 1 then win:SelectTab(tab) end
	return tab
end

function Window:SelectTab(tab)
	if typeof(tab) == "number" then tab = self.Tabs[tab] end
	if not tab or self.CurrentTab == tab then return end
	local old = self.CurrentTab
	self.CurrentTab = tab
	self.CurrentPage = tab.Page
	if self.SearchBox then self.SearchBox.Text = "" end
	for _, t in ipairs(self.Tabs) do
		t:_render(t == tab)
		if t ~= tab then t.Page.Visible = false end
	end
	tab.Page.Visible = true
	tab.Page.Position = UDim2.fromOffset(0, old and 14 or 0)
	Tween(tab.Page, 0.35, { Position = UDim2.fromOffset(0, 0) })
end

function Window:Divider()
	self.TabOrder = self.TabOrder + 1
	New("Frame", {
		Theme = { BackgroundColor3 = "Stroke" }, BorderSizePixel = 0, Size = UDim2.new(1, -10, 0, 1),
		LayoutOrder = self.TabOrder, Parent = self.TabList,
	})
end

function Window:Dialog(cfg)
	cfg = cfg or {}
	local overlay = New("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1), ZIndex = 100, Parent = self.Main,
	})
	local box = New("Frame", {
		Theme = { BackgroundColor3 = "Surface" }, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 0), AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 101, Parent = overlay,
	}, { Corner(16), Stroke("Stroke", 1, 0), Pad(18), List(10) })
	local sc = New("UIScale", { Scale = 0.85, Parent = box })
	Label({
		Text = cfg.Title or "Dialog", Font = F_BLACK, TextSize = 18, Size = UDim2.new(1, 0, 0, 22),
		ZIndex = 102, LayoutOrder = 1, Parent = box,
	})
	if cfg.Content then
		Label({
			Text = cfg.Content, Font = F_REG, TextSize = 13, TextWrapped = true, Theme = { TextColor3 = "SubText" },
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 102, LayoutOrder = 2, Parent = box,
		})
	end
	local row = New("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), ZIndex = 102, LayoutOrder = 3, Parent = box,
	}, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right) })

	local function close()
		Tween(overlay, 0.2, { BackgroundTransparency = 1 })
		Tween(sc, 0.2, { Scale = 0.85 })
		task.delay(0.2, function() overlay:Destroy() end)
	end
	for i, b in ipairs(cfg.Buttons or { { Title = "OK" } }) do
		local primary = b.Variant == "Primary"
		local bt = New("TextButton", {
			Text = b.Title or "OK", Font = F_BOLD, TextSize = 13, AutoButtonColor = false,
			Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i,
			BackgroundColor3 = primary and Color3.new(1, 1, 1) or Stux.Theme.Hover,
			TextColor3 = primary and Stux.Theme.OnAccent or Stux.Theme.Text, ZIndex = 103, Parent = row,
		}, { Corner(10), Pad(0, 0, 16, 16) })
		if primary then BindGradient(New("UIGradient", { Parent = bt })) else Stroke("Stroke", 1, 0).Parent = bt end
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
function Window:SetTitle(t) self.Title = t end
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
	ui:Slider({
		Title = "Escala", Value = { Min = 60, Max = 130, Default = math.floor(win.BaseScale * 100) }, Step = 5,
		Callback = function(v)
			win.BaseScale = v / 100
			local sc = win.Main.Parent:FindFirstChildOfClass("UIScale")
			if sc then Tween(sc, 0.2, { Scale = win.BaseScale }) end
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

return Stux
