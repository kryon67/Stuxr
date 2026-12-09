# Stux UI

Librería de interfaz para Roblox con diseño glass: ventana translúcida con desenfoque del fondo, sidebar con
pestañas, buscador, burbuja al minimizar, notificaciones, 5 temas y guardado de configuraciones.
Todos los iconos son [Lucide](https://lucide.dev) (sin emojis).

## Cargar

```lua
local Stux = loadstring(game:HttpGet("https://raw.githubusercontent.com/kryon67/Stuxr/main/Stux.lua"))()
```

Al cargarse, Stux descarga `Icons.lua` de este mismo repositorio. Si falla la descarga sigue funcionando
con los iconos que usa la propia interfaz.

## Archivos

| Archivo | Descripción |
|---|---|
| `Stux.lua` | La librería |
| `Icons.lua` | 1715 iconos Lucide (nombre a rbxassetid) |
| `Ejemplo.lua` | Ventana completa de ejemplo |

## Uso básico

```lua
local Window = Stux:CreateWindow({ Title = "Mi Hub", Icon = "rocket", Theme = "Midnight" })
local Tab = Window:Tab({ Title = "Principal", Icon = "house" })
local Sec = Tab:Section({ Title = "Jugador" })

Sec:Toggle({ Title = "Velocidad", Icon = "zap", Flag = "Speed", Callback = function(v) end })
Sec:Slider({ Title = "WalkSpeed", Value = { Min = 16, Max = 200, Default = 16 }, Callback = function(v) end })

Window:SettingsTab()
```

## Iconos

Cualquier parámetro `Icon` acepta:

- Un nombre de Lucide: `"house"`, `"settings"`, `"flame"`, `"shield-check"`...
- Un `rbxassetid://123` o un número.

Los nombres disponibles están en `Icons.lua`. Funciona en `CreateWindow`, `Tab`, `Notify` y en todos los
elementos (`Toggle`, `Button`, `Slider`, `Dropdown`, `Input`, `Keybind`, `Colorpicker`, `Paragraph`).

Para usar tu propia tabla de iconos: `Stux:SetIcons({ mi_icono = "rbxassetid://..." })`, o define
`getgenv().StuxIcons` antes de cargar la librería.

## Elementos

`Section` (plegable), `Button`, `Toggle` (o `Type = "Checkbox"`), `Slider`, `Input`, `Dropdown`
(búsqueda y `Multi = true`), `Keybind`, `Colorpicker`, `Paragraph`, `Code`, `Divider`, `Space`.

Todos devuelven un objeto con `Set`, `Get`, `SetTitle`, `SetDesc`, `Lock`, `Unlock`, `Destroy`.
Si pones `Flag = "nombre"` el valor queda en `Stux.Options.nombre` y se guarda en las configuraciones.

## Ventana

```lua
Window:Notify({ Title = "Hola", Content = "Texto", Icon = "bell", Duration = 4 })
Window:Dialog({ Title = "¿Seguro?", Content = "...", Buttons = { { Title = "Cancelar" }, { Title = "Sí", Variant = "Primary", Callback = function() end } } })
Window:SelectTab(2)
Window:Divider()
Window:SaveConfig("nombre") / Window:LoadConfig("nombre") / Window:ListConfigs()
Window:Minimize() / Window:Open() / Window:Toggle() / Window:Destroy()
```

## Cristal (glass)

La ventana es translúcida y desenfoca lo que hay detrás (un `BlurEffect` en `Lighting` que se quita al
cerrar o destruir la ventana).

```lua
Stux:CreateWindow({ Title = "Mi Hub", Blur = true, BlurSize = 16 })  -- Blur = false lo desactiva
```

## Temas

`Midnight`, `Ocean`, `Rose`, `Emerald`, `Light`.

```lua
Stux:SetTheme("Ocean")
Stux:AddTheme({ Name = "Mio", Background = Color3.fromHex("#000000"), --[[ Sidebar, Surface, Hover, Field, Stroke, Text, SubText, Accent, Accent2, OnAccent y T (transparencias por capa) ]] })
```

## Licencia

MIT
