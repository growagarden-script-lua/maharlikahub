# MAHARLIKAHUB Standalone 1.0.0

An original, keyless Roblox UI starter for your own experience. No DaveStudio code, keys, authentication, webhook, external assets, or third-party game automation is included.

## GitHub

1. Create a repository named `maharlikahub` on your account, branch `main`.
2. Extract the ZIP and upload the **files inside** the folder to the repository root. Do not upload the ZIP itself.
3. If using the optional raw-source bootstrap, `BASE` in `loader.lua` is already set to `https://raw.githubusercontent.com/growagarden-script-lua/maharlikahub/refs/heads/main/`. Change it only if the repository moves. A public repository is needed for unauthenticated raw access. Never put credentials or paid source in a public repository.
4. Prefer a commit SHA instead of the mutable `main` branch when using remote source in a trusted, compatible environment. Review source before execution.

## Roblox Studio (recommended)

In your own place, create a Folder called `MAHARLIKAHUB` under `StarterPlayer > StarterPlayerScripts`. Create four ModuleScripts named `main`, `global_ui`, `Library`, and `source` and paste the matching Lua contents into each. Create a LocalScript named `studio` alongside them and paste `studio.client.lua`. Click Play. Use Test UI, Settings, Close, and the M reopen button to verify behavior. No HTTP access, LoadStringEnabled, or executor is required for this path.

Alternatively, use the included Rojo project file to synchronize the same structure in Studio if you already use Rojo.

## Optional raw-source bootstrap

`loader.lua` demonstrates a single base URL, allowlisted module names, compile/download error handling, and an in-memory module cache scoped to one launch and version. It requires a trusted Lua host that explicitly supports `game:HttpGet` and `loadstring`; these are not the ordinary Roblox Studio client interfaces. It is not required for Studio, does not bypass any access control, and should be used only in an environment where you are authorized to run the code. It downloads executable source, so prefer local reviewed modules in Studio. No persistent disk cache is used. Update the version in both entry points when publishing changes.

## Structure

- `loader.lua`: optional remote-source entry point
- `studio.client.lua`: recommended local entry point
- `main.lua`: home and settings example features
- `global_ui.lua`: native window and tab wrapper
- `Library.lua`: original UI construction helpers
- `source.lua`: local text-based icon labels
- `default.project.json`: optional Rojo mapping

## Verification

Source syntax checked with a Lua 5.4 parser (code uses a common Lua/Luau syntax subset). Roblox UI runtime and GitHub deployment are not tested here. This is a starter, not a replacement for a full Grow a Garden automation product.
