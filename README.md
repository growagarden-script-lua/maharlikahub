# MAHARLIKAHUB Signature — UI preview 2.0

A distinct graphite-and-champagne-gold UI for the existing visual review project. Uses the same supplied Obsidian Library.lua and retained ui_schema.lua; no protected program or authentication code is included.

## Install

1. Back up the existing repository, then replace `ui_loader.lua`, `ui_preview.lua`, `ui_schema.lua` and `Library.lua` at the root of `growagarden-script-lua/maharlikahub` (test branch recommended). Do not change the production loader or main script. The library and schema are unchanged copies of the previous preview.
2. In an authorized compatible Luau test environment, use the same **UI preview** entry as before:
   `loadstring(game:HttpGet("https://raw.githubusercontent.com/growagarden-script-lua/maharlikahub/refs/heads/main/ui_loader.lua"))()`
   For a test branch, change both this URL and the BASE URL in ui_loader.lua to that branch. This entry is not a Roblox Studio-native LocalScript.

## What's different

- Graphite background, champagne gold accent, neutral text, tighter radius, wider responsive desktop window (up to 880 × 560), resizable sidebar and subtle transitions.
- Overview dashboard, quick access shortcuts, read-only profile and a preview switch counter.
- Eight main sections: Overview, Garden, Hatchery, Pets, Trade, Events, Shop, Settings. Twelve subtabs.
- Hatchery is separate from Pets, progression and utilities are separate, webhook controls are inside Settings > Notifications. Performance and startup preferences are in Settings > Session.
- Signature, Midnight, Jade and Lavender palettes; UI scaling and centering; compact sidebar; reset preview switches; restore default appearance; close preview; draggable MH launcher.
- All 311 existing schema declarations across 43 groups retained, with new navigation and clearer group names. Empty dynamic lists stay empty, because no live data is connected. Account key-entry controls intentionally replaced with local workspace/profile. No real key or webhook should be entered.

## Verification and boundaries

The UI is a local review only. Game-related controls change preview state but do not trigger game actions or send network requests. Data is not persisted. The existing Obsidian library retains its upstream icon/image dependencies and executor-specific APIs. Review licenses and preserve attribution before redistribution. Roblox runtime and library compatibility have not been verified; a Luau compiler is not available in this environment. The loader, UI builder, and schema use standard Lua syntax and can be syntax-checked independently; the Obsidian library uses Luau-specific syntax. A diagnostic summary is printed if initialization completes. Do not treat this package as production automation.
