# RONAHUB Signature — UI preview 2.8

A distinct graphite-and-champagne-gold UI for the existing visual review project. Uses the same supplied Obsidian Library.lua and retained ui_schema.lua; no protected program or authentication code is included.

## Install

1. Back up the existing repository, then replace `ui_loader.lua`, `ui_preview.lua`, `ui_schema.lua` and `Library.lua` at the root of `growagarden-script-lua/maharlikahub` (test branch recommended). Do not change the production loader or main script. The library now includes an opt-in FlatRows sidebar style; the schema is unchanged. Replace both Library.lua and ui_preview.lua together.
2. In an authorized compatible Luau test environment, use the same **UI preview** entry as before:
   `loadstring(game:HttpGet("https://raw.githubusercontent.com/growagarden-script-lua/maharlikahub/refs/heads/main/ui_loader.lua"))()`
   For a test branch, change both this URL and the BASE URL in ui_loader.lua to that branch. This entry is not a Roblox Studio-native LocalScript.

## What's different

- Flat full-width sidebar rows with no surrounding rounded panel. Restored the original Signature v2.0 selected-tab rendering: rounded highlight, original background color, gold vertical left indicator (theme-dependent), active font and icon colors, and transitions. Removed the v2.1 horizontal active lines. Subtabs and content groupboxes are unchanged.

- Graphite background, champagne gold accent, neutral text, tighter radius, wider responsive desktop window (up to 880 × 560), resizable sidebar and subtle transitions.
- Overview dashboard, quick access shortcuts, read-only profile and a preview switch counter.
- Eight main sections: Overview, Garden, Hatchery, Pets, Trade, Events, Shop, Settings. Twelve subtabs.
- Hatchery is separate from Pets, progression and utilities are separate, webhook controls are inside Settings > Notifications. Performance and startup preferences are in Settings > Session.
- Signature, Midnight, Jade and Lavender palettes; UI scaling and centering; compact sidebar; reset preview switches; restore default appearance; close preview; draggable RH launcher.
- All 311 existing schema declarations across 43 groups retained, with new navigation and clearer group names. Empty dynamic lists stay empty, because no live data is connected. Account key-entry controls intentionally replaced with local workspace/profile. No real key or webhook should be entered.

## Verification and boundaries

The UI is a local review only. Game-related controls change preview state but do not trigger game actions or send network requests. Data is not persisted. The existing Obsidian library retains its upstream icon/image dependencies and executor-specific APIs. Review licenses and preserve attribution before redistribution. Roblox runtime and library compatibility have not been verified; a Luau compiler is not available in this environment. The loader, UI builder, and schema use standard Lua syntax and can be syntax-checked independently; the Obsidian library uses Luau-specific syntax. A diagnostic summary is printed if initialization completes. Do not treat this package as production automation.

## v2.3 separator-only patch
Two 1px soft-purple sidebar separators (RGB 83, 69, 107, 38% transparency): under the logo/header and between the sidebar and content. The horizontal separator follows sidebar resizing. Replace Library.lua only if already using v2.2. Selected-tab visuals, palettes, layout, and controls are unchanged; ui_preview.lua, ui_loader.lua, and ui_schema.lua are byte-identical to v2.2. The in-app About label remains 2.2. Static diff and ZIP integrity checked; not runtime-tested.

## v2.4 title-fitted separators
The expanded sidebar defaults to the measured RONAHUB title width plus 14px left padding and 8px total right clearance. The vertical divider, horizontal line and content geometry share this width. The header line is placed about 5px beneath the measured title bounds. Removed the 190px forced width; manual resizing and compact mode remain available. Selected-tab styling, colors and all controls are unchanged. Replace Library.lua and ui_preview.lua together. Static patch checks only; not run in Roblox.

## v2.5 original divider color
Both sidebar separators now follow the original theme OutlineColor (Signature: RGB 56, 57, 64 / #383940), rather than hardcoded purple. Existing opacity, 1px width, title-fit geometry, selected-tab styling and controls are unchanged. Replace Library.lua only if already on v2.4. Static patch and ZIP integrity checked; not runtime-tested.

## v2.6 RONAHUB branding
Renamed the visible title, notifications, log prefix and floating launcher (RH). The existing GitHub repository URL is intentionally retained. The library and schema are byte-identical to v2.5, so the existing title-fit geometry and divider colors remain intact. No new runtime testing.

## v2.7 Default background
The supplied seaside couple image is included unchanged in appearance as a 1536x1024 PNG at `assets/background.png`. Upload this file at that exact repository path together with `ui_preview.lua`. The existing loader and library do not need replacement. The image is cropped to fill the UI window and sits below its controls; group cards become partially translucent while an image is active. Default dim is 42 on the existing 10–85 slider. Settings > Appearance > Custom Background now supports the default saved entry, Apply (HTTPS PNG/JPEG or numeric Roblox asset ID), live dim adjustment and Clear Background. Restore default appearance restores the supplied picture. Additional saved backgrounds are session-only. Image URLs require compatible `writefile` and `getcustomasset` support; Roblox asset IDs do not. A failed download leaves the current background unchanged and reports an error. Default background is restored on each new preview execution. No changes to game automation, authentication, selected tabs or divider colors. Not tested in Roblox runtime.

## v2.8 Sidebar readability
The expanded sidebar now has a 130px minimum, with extra width only when the measured title requires it. A theme-aware dark surface (13% transparency) spans the header and tab area without adding a surrounding stroke or individual inactive-tab boxes. The surface follows compact mode and sidebar resizing. RONA is white, HUB is champagne gold; compact fallback uses R instead of a RichText tag. Existing 40px tab heights, selected-tab styling, separator colors, background asset and dim controls remain unchanged. Replace Library.lua and ui_preview.lua together. Preview modules syntax-checked; Luau library patch statically inspected only, not executed in Roblox.
