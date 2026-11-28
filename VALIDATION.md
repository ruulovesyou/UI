# Validation checklist

Status: source assembled and reviewed; not compiled or executed in Roblox Studio in the generation environment. No claim of production readiness. Use Studio's Script Analysis and Output during Play.

1. Install and run the example in a blank experience. Verify the first tab, theme palette, sections and scrolling appear.
2. Test every component, callback and programmatic Set/Get. Test duplicate flags, invalid inputs, range limits and dropdown refresh.
3. Test resizing below the two-column breakpoint, moving the window, touch dragging, collapse, hide and reopen. Check phone and tablet emulators.
4. Test the search popup, right-click favorites, keyboard capture and notification dismissal.
5. Test built-in and custom theme switching and config export/import. Verify profiles reset after a new session.
6. Run `tests/Smoke.client.luau` in place of the demo in a separate Studio Play session. Confirm `V18 smoke test passed` in Output.
7. Destroy and recreate the window; verify no extra input listeners or old windows remain.

## Differences from HTML reference

The port uses native text glyphs instead of the original SVG icons and brand polygon. Theme settings are simplified; custom colors are API-driven. Favorites navigate to existing controls rather than rendering duplicates. Both minimize and close hide the window. The color editor accepts HEX/RGB; it has no visual color wheel. Sliders display numeric values but do not expose inline numeric text boxes. Keyboard capture is single-key; no chord editing. Session profiles replace browser localStorage. Features not yet ported include UI scaling/density preferences, nested tab containers, per-feature gear panels, tooltip hover display, update workflow, remembered geometry, animated transitions, recent search history, and file picker dialogs. The original demo game-feature labels are replaced with neutral UI examples. No external game-specific functionality is included.
