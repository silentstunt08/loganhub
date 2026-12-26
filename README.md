# LoganHub

Official loader repository for **LoganHub** game scripts.

## Universal Loader (Auto-Detect Game)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/loader.lua"))()
```

Automatically checks the current Roblox game (`PlaceId` / `GameId`):
- Loads the **Key System** first if the game requires a key.
- Loads directly if the game is **Key-Free**.
- Shows an English notification (`There is no script available for this game yet.`) if unsupported.

## Supported Games

| Game | Status | Key System | Loadstring |
|---|---|---|---|
| **Build an Army!** | Online | Daily Key | `games/build-an-army/loader.lua` |
| **Throw An Egg Into Space** | Online | Key-Free | `games/throw-an-egg-into-space/loader.lua` |
| **THE BLEAK** | Online | Key-Free | `games/the-bleak/loader.lua` |
| **Reverse Tower Defense** | Online | Key-Free | `games/reverse-tower-defense/loader.lua` |
| **Sneaky Thief** | Online | Key-Free | `games/sneaky-thief/loader.lua` |
| **Jazz Band Simulator** | Online | Key-Free | `games/jazz-band-simulator/loader.lua` |
| **Anime Chess** | Online | Key-Free | `games/anime-chess/loader.lua` |
| **The Survival Game** | Online | Key-Free | `games/survival-game/loader.lua` |
| **Heaven Incremental** | Online | Key-Free | `games/heaven-incremental/loader.lua` |

## Per-Game Loadstrings

### Build an Army!
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/build-an-army/loader.lua"))()
```

### Throw An Egg Into Space
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/throw-an-egg-into-space/loader.lua"))()
```

### THE BLEAK
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/the-bleak/loader.lua"))()
```

### Reverse Tower Defense
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/reverse-tower-defense/loader.lua"))()
```

### Sneaky Thief
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/sneaky-thief/loader.lua"))()
```

### Jazz Band Simulator
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/jazz-band-simulator/loader.lua"))()
```

### Anime Chess
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/anime-chess/loader.lua"))()
```

### The Survival Game
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/survival-game/loader.lua"))()
```

### Heaven Incremental
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/heaven-incremental/loader.lua"))()
```

## Key System
- Free **Daily Keys** rotate automatically every day at **00:00 GMT+7** (shared across all games).
- Click **Copy Get-Key Link** inside the in-game key prompt to obtain today's key.
- Saved valid keys auto-login across every LoganHub script until daily rotation.
