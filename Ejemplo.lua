-- Stux UI - ejemplo completo
local Stux = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stuxr/main/Stux.lua"))()

local Window = Stux:CreateWindow({
	Title = "Stux Hub",
	Author = "by kryon67",              -- subtítulo
	Icon = "rocket",                    -- cualquier nombre de Icons.lua
	Theme = "Midnight",                 -- Midnight | Ocean | Rose | Emerald | Light
	Folder = "StuxHub",                 -- carpeta para configs
	ToggleKey = Enum.KeyCode.RightControl,
	Transparency = 0,                   -- 0 a 0.6: mas transparencia en la ventana
})

Stux:Notify({ Title = "Stux cargado", Content = "Pulsa RightControl para ocultar o mostrar.", Icon = "bell", Duration = 5 })

-------------------------------------------------- Principal
local Main = Window:Tab({ Title = "Principal", Icon = "house", Desc = "Funciones básicas" })

local Player = Main:Section({ Title = "Jugador" })

Player:Toggle({
	Title = "Velocidad",
	Desc = "Activa la velocidad personalizada",
	Icon = "zap",
	Value = false,
	Flag = "SpeedOn",
	Callback = function(on) print("Velocidad:", on) end,
})

Player:Slider({
	Title = "WalkSpeed",
	Icon = "gauge",
	Value = { Min = 16, Max = 200, Default = 16 },
	Step = 1,
	Flag = "WalkSpeed",
	Callback = function(v)
		local char = game.Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = v end
	end,
})

Player:Toggle({ Title = "Salto infinito", Icon = "arrow-up", Type = "Checkbox", Flag = "InfJump", Callback = function(on) end })

local Misc = Main:Section({ Title = "Varios" })

Misc:Button({
	Title = "Reiniciar personaje",
	Desc = "Te respawnea al instante",
	Icon = "refresh-cw",
	Callback = function()
		local c = game.Players.LocalPlayer.Character
		if c then c:BreakJoints() end
	end,
})

Misc:Dropdown({
	Title = "Modo",
	Icon = "sliders-horizontal",
	Values = { "Normal", "Rápido", "Seguro" },
	Value = "Normal",
	Flag = "Mode",
	Callback = function(v) print("Modo:", v) end,
})

Misc:Dropdown({
	Title = "Objetivos",
	Icon = "target",
	Values = { "Monedas", "Cofres", "Jefes", "NPCs" },
	Multi = true,
	Value = { "Monedas" },
	Flag = "Targets",
	Callback = function(list) print(table.concat(list, ", ")) end,
})

-------------------------------------------------- Visual
local Visual = Window:Tab({ Title = "Visual", Icon = "eye" })

Visual:Colorpicker({
	Title = "Color de resaltado",
	Icon = "palette",
	Default = Color3.fromRGB(139, 92, 246),
	Flag = "HighlightColor",
	Callback = function(c) print(c) end,
})

Visual:Input({
	Title = "Nombre",
	Icon = "type",
	Placeholder = "Escribe algo...",
	Flag = "Name",
	Callback = function(t) print("Texto:", t) end,
})

Visual:Keybind({
	Title = "Acción rápida",
	Icon = "keyboard",
	Value = "F",
	Flag = "QuickKey",
	Callback = function() Stux:Notify({ Title = "Atajo", Content = "Pulsaste la tecla", Icon = "circle-check", Duration = 2 }) end,
})

Visual:Paragraph({
	Title = "Información",
	Desc = "Los elementos con Flag se guardan en la pestaña Ajustes.",
	Icon = "info",
	Buttons = {
		{ Title = "Copiar Discord", Callback = function() if setclipboard then setclipboard("discord.gg/tuserver") end end },
	},
})

Window:Divider()

-------------------------------------------------- Ajustes (tema, tecla, escala, configs)
Window:SettingsTab({ Icon = "settings" })
