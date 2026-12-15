# MAHARLIKAHUB v1.2.0

Independent native Roblox UI for a garden experience you own. No third-party protected code, credentials or verification bypass is included. This release uses a sidebar, nested tabs, two-column cards and a dark emerald palette based on the requested design reference. It is not a replacement client for Grow a Garden.

## Setup

Upload these files to the root of `growagarden-script-lua/maharlikahub`, branch `main`. The optional `loader.lua` keeps the existing GitHub base URL. For Roblox Studio, use the Rojo project or install the four ModuleScripts and studio LocalScript under StarterPlayerScripts, and `garden.server.lua` under ServerScriptService. Test using Play in your own place.

## Functionality

The included server supports session-only planting, watering, harvesting, selling, seeds, eggs, hatching, single pet equipment, training, feeding, mutations and a harvest reward. Optional UI automation toggles use only the included server's own validated actions, at a limited rate. The other reference sections are labeled as not implemented, with no pretend controls or calls to a third-party game's remotes.

The UI has six primary tabs: Pets, Gifting/Trading, Garden, Event, Shop and Settings, with subtabs and scrollable groupboxes. The M button reopens the window. The original v1.1 server protocol is retained.

No runtime testing in Roblox Studio was performed here. Do not include tokens, keys or session headers from unrelated scripts in the repository.
