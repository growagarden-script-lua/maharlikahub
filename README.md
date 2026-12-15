# RONAHUB — Dark Glass 2.9 (UI preview)

Install: back up your current UI preview files. Replace Library.lua, ui_preview.lua, ui_loader.lua, ui_schema.lua and assets/background.png together. Preserve the assets folder path. The existing repository URL is intentionally unchanged. No production loader or main script is included or changed.

Preview entry (after upload):
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/growagarden-script-lua/maharlikahub/refs/heads/main/ui_loader.lua"))()
```

## Appearance
- Seamless transparent sidebar with 120px minimum title-fitted width, 36px rows and original rounded selected-tab highlight/left indicator.
- White RONA and theme-colored HUB, including the floating RH launcher. Theme switches update branding without resetting sidebar width or compact state.
- Signature (champagne gold), Midnight (blue), Jade (mint), Lavender (violet), Ocean (teal). Theme palette drives tab icons, outlines/dividers, UI controls and dropdown modal. Signature divider remains #383940. Status/error colors remain semantic.
- Supplied seaside background remains the default with dim 55/85; groupboxes use smoked-glass transparency (18% while image active). Apply, saved backgrounds, dim, clear and restore appearance remain available. Background URLs require compatible local image asset support.
- Retains all existing schema definitions, tab organization and responsive scaling. Theme and custom background preferences remain session-only.

## Verification and limitations
Static patch inspection, standard Lua syntax checks for preview modules and ZIP integrity checks. Library.lua contains Luau syntax; no Luau compiler or Roblox runtime is available here. No claim of live runtime validation. This is a UI-only preview, with no game automation, live inventory, webhook sending or key verification. Existing upstream library icon/image dependencies remain. Preserve upstream licenses and attribution before redistribution.
