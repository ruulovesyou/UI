# API reference — V18 0.1.0

## Library and hierarchy

`V18:CreateWindow(options)` returns a window. Options: `Name`, `GuiName`, `Theme` (preset name or token-to-Color3 map), `Size` (Vector2), `ProfileName`, `ToggleKey` (Enum.KeyCode), `Parent` (optional ScreenGui-compatible parent), `DisplayOrder`.

`Window:CreateCategory({Name, Icon})`, `Category:CreateTab({Name})`, `Tab:CreateSection({Name, Column})`. A name string also works in place of the options table. Icon is a short text glyph. Column is 1 or 2; omitted sections alternate. `Window:CreateTab` creates an implicit General category. Calling a Create method on a tab creates an implicit Configuration section.

## Controls

Every control accepts `Name`, optional unique `Flag`, `CurrentValue` or `Default` (except buttons), `Callback(value, previous)`, `Disabled`, and `DependsOn = {Flag = "other", Equals = true}`. Explicit flags are recommended for saved configs. No callback is fired on construction. Callbacks fire synchronously on a successful change and errors are logged. Button callbacks take no arguments.

| Method on section or tab | Additional options | Value |
|---|---|---|
| CreateToggle | — | boolean |
| CreateCheckbox | — | boolean |
| CreateButton | ButtonText | none |
| CreateSlider | Range, Increment, Suffix | number |
| CreateRangeSlider | Range, Increment, Suffix | {low, high} |
| CreateNumber | Range, Increment | number |
| CreateStepper | Range, Increment | number |
| CreateDropdown | Options, MultipleOptions | string or string array |
| CreateSegment | Options | string |
| CreateInput | PlaceholderText, MaxLength | string |
| CreateColorPicker | Color | Color3 (HEX accepted on Set) |
| CreateKeybind | CurrentKeybind, Mode, OnTriggered | KeyCode name |
| CreateParagraph | Content | string |
| CreateLabel | Content | string |
| CreateProgress | Range, Increment, Suffix | number |
| CreateStatus | Content | string |

Numeric range is `{minimum,maximum}` (default `{0,100}`); increment must be positive. Keybind Mode is Press, Toggle or Hold; `OnTriggered(active)` receives the activation state; the usual Callback handles binding changes. Single-key keyboard shortcuts only. Insert is reserved by default for interface visibility.

## Control handle

- `Get()` — current value (arrays copied).
- `Set(value, silent?)` — returns true on success, false and message for invalid values; silent suppresses callbacks.
- `OnChanged(fn)` — returns an unsubscribe function.
- `Reset(silent?)`, `SetVisible(bool)`, `SetDisabled(bool)`, `Pin(bool)`, `Destroy()`.
- `Refresh(options)` — replace dropdown or segment options, preserving valid selections.

## Window methods

`Get(flag)`, `Set(flag, value, silent?)`, `Flags` (read-only by convention; use Set to change values), `Controls` (handle registry), `SetTheme(nameOrTable)`, `SetCollapsed(bool)`, `SetVisible(bool)`, `Toggle()`, `Notify({Title,Content,Duration})` or `Notify(message)`, `Destroy()`.

`Tab:Select()` navigates to a page. `Section:SetCollapsed(bool)` folds its contents. Right-click a row to access favorite/reset actions; touch users can integrate their own Pin button using the API. Favorites are shortcuts to controls, not duplicate instances.

## Configuration

`Snapshot()` returns `{Version=1,Values={},Pins={},Theme=...}`. `Restore(snapshot,silent?)` validates known values before applying them; unknown flags are ignored. Non-state controls are omitted from snapshots. Colors serialize as HEX. Custom theme definitions are not serialized.

`ExportConfig()` returns JSON; `ImportConfig(json,silent?)` validates and imports it. `SaveProfile(name?)` / `LoadProfile(name?,silent?)` save/load an in-memory JSON profile (default name Default). To persist across sessions, integrate a server-owned data store with validation and authorization. The UI module does not access DataStore or client filesystem APIs.

## Theme tokens

`outer`, `main`, `panel`, `row`, `input`, `hover`, `selected`, `text`, `muted`, `accent`, `ink`, `pop`, `fill`, `rail`.

```lua
Window:SetTheme({accent = Color3.fromRGB(100, 160, 220), panel = Color3.fromRGB(30, 32, 36)})
```

Missing custom tokens fall back to Original. The original six palettes are available as `V18.Themes`.
