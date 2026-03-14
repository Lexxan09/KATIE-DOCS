# Katie HAX - Documentation & Scripts

Custom Growtopia mod menu — **Katie HAX**.

## 📁 Repo Structure

```
KATIE-HAX-DOCS/
├── example/
│   └── ImGui/
│       └── extender.lua      ← Remote extender script (fetched by DLL)
├── DOCS-WINDOWS.md
└── README.md
```

## 🔗 Remote Script URL

The DLL fetches the extender automatically from:

```
https://raw.githubusercontent.com/YOUR_USERNAME/KATIE-HAX-DOCS/main/example/ImGui/extender.lua
```

## ⚠️ IMPORTANT — Username must match

The DLL has the GitHub username hardcoded. Your GitHub username **must be**:

```
GENTA7740
```

If you create a new account with username `GENTA7740` and fork/recreate this repo as `GENTA-HAX-DOCS`, the DLL will fetch your new `extender.lua` automatically.

## 🛠️ Features in extender.lua

| Tab | Features |
|-----|----------|
| Cheats | Ghost Mode, Fast Dice, Anti Checkpoint, Anti Take Item, Skip Update, Block SDB/SB, Visual Name |
| Auto | Auto Collect (range + delay), PNB, Drop |
| ESP | NPC ESP (green), Player ESP (pink) with tracers |
| Executor | Full Lua code editor + console output |
| Settings | Window opacity, info panel |

## 📜 Commands (in chat)

| Command | Action |
|---------|--------|
| `/warp WORLDNAME` | Warp to world |
| `/bscan` | Scan all blocks in world |
| `/fscan` | Scan all floating objects |
