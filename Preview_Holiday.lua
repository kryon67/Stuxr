-- Stux UI - preview del modo Holiday (tema rojo/verde + gorro de Santa)
-- Ejecuta este script: abre la ventana con Holiday ya activado y la pestana Settings lista.
local Stux = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stuxr/main/Stux.lua"))()

local Window = Stux:CreateWindow({
	Title = "Stux Hub",
	Author = "Holiday preview",
	Icon = "gift",
	Theme = "Stux",
	Folder = "StuxHolidayPreview",
	ToggleKey = Enum.KeyCode.RightControl,
})

local Main = Window:Tab({ Title = "Principal", Icon = "house", Desc = "Vista previa" })
local S = Main:Section({ Title = "Holiday" })

S:Toggle({
	Title = "Holiday",
	Desc = "Tambien esta en Settings > Interface",
	Icon = "gift",
	Value = true,
	Callback = function(on) Window:SetHoliday(on) end,
})
S:Button({
	Title = "Probar notificacion",
	Icon = "bell",
	Callback = function() Stux:Notify({ Title = "Feliz Navidad", Content = "Modo Holiday activo", Type = "success", Duration = 3 }) end,
})

Window:SettingsTab()

-- arranca con Holiday activado
Window:SetHoliday(true)
