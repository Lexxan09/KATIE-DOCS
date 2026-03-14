# Katie HAX — Windows Documentation

## Installation

1. Inject `KatieHAX_final.dll` into Growtopia using your preferred injector.
2. Press **Insert** to show/hide the menu.
3. The DLL will automatically fetch the remote `extender.lua` script from GitHub.

## Requirements

- Windows 10/11 x64
- Growtopia (latest supported version)
- Visual C++ Redistributable 2022 (x64)

## Tabs

- **Cheats** — patches and game modifications
- **Auto** — automation tools (auto collect, etc.)
- **ESP** — visual overlays
- **Exec** — Lua script executor
- **Config** — settings

## Commands

Type these in the Growtopia chat:

- `/warp WORLDNAME` — instant warp
- `/bscan` — scan all blocks in the current world
- `/fscan` — scan all floating objects in the current world

## Notes

- The extender script is fetched from GitHub on each launch.
- To update the script, just push changes to the `example/ImGui/extender.lua` file in your GitHub repo — no DLL update needed.
