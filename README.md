# V18 UI

A compact, monochromatic Roblox UI toolkit adapted from the original V18 HTML prototype. Native Luau; no third-party dependencies. Intended for UI in Roblox experiences and tools you develop. Version 0.1.0 is an initial port pending Studio validation.

## Install

1. In Roblox Studio, create a `ModuleScript` named `V18` in `ReplicatedStorage`.
2. Paste the contents of [`src/V18.luau`](src/V18.luau) into the module.
3. Create a `LocalScript` in `StarterPlayer > StarterPlayerScripts` and paste the example below (or use [`examples/Demo.client.luau`](examples/Demo.client.luau)).
4. Press Play in Studio. Insert toggles the window; the Show button restores it on touch devices.

For Rojo users, `default.project.json` maps the library and demo into a test experience. Run `rojo serve` from the repository and connect the Studio plugin, or `rojo build -o V18.rbxlx` to produce a place file. Rojo is optional.

## Quick start

```lua
local V18 = loadstring(game:HttpGet("https://raw.githubusercontent.com/ruulovesyou/UI/main/src/V18.luau"))()
local Window = V18:CreateWindow({Name = "My Hub", Theme = "Original"})
local Main = Window:CreateCategory({Name = "General", Icon = "▦"}):CreateTab("Main")
local Settings = Main:CreateSection({Name = "Configuration", Column = 1})

local Toggle = Settings:CreateToggle({
    Name = "Enable indicators",
    Flag = "indicators",
    CurrentValue = false,
    Callback = function(value)
        print("Indicators:", value)
    end,
})

Settings:CreateSlider({
    Name = "Volume", Flag = "volume", Range = {0, 100},
    Increment = 5, CurrentValue = 50, Suffix = "%",
    Callback = function(value) print(value) end,
})

Settings:CreateButton({
    Name = "Test notification",
    Callback = function() Window:Notify("Hello from V18") end,
})

Toggle:Set(true)
print(Window:Get("volume"))
```

## Features

- Native draggable, resizable window; adaptive single/two-column sections; category navigation; global control search; favorites shortcuts; session profile; notifications.
- 16 control types, callbacks, flag registry, validation, live option refresh, dependent visibility, custom themes and keybinds.
- Six palettes from the prototype: Original, Obsidian, Graphite, Midnight, Titanium and Porcelain.
- Config snapshots and JSON import/export. No automatic file access, remote code loading or executor dependencies. Persistent storage is the integrating game's responsibility.

See [API reference](docs/API.md) and [validation checklist](docs/VALIDATION.md).

## Distribution

Create a public repository, upload these files preserving paths, review the included proposed MIT license (replace the copyright holder with your chosen name), and create a tagged release `v0.1.0` after testing. Developers can copy or vendor the source, or publish a Roblox package you maintain. Avoid executing unreviewed remote source; the documented integration uses a normal ModuleScript.

The original HTML prototype is included under `docs/reference.html` for comparison. The code is not derived from Rayfield; the public API style is inspired by reusable UI libraries.
