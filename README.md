# LoganHub

Official loader repository for **LoganHub** game scripts.  
Copy and execute the loadstring for your game in a Roblox executor.

## Supported Games

| Game | Status | Key System | Loadstring |
|---|---|---|---|
| **Build an Army!** | Online | Daily Key / Staff Key | `games/build-an-army/loader.lua` |

## Loadstrings

### Build an Army!
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/build-an-army/loader.lua"))()
```

## Key System
- Free **Daily Keys** rotate automatically every day at **00:00 GMT+7**.
- Click **Copy Get-Key Link** inside the in-game key prompt to obtain today's key.
- **Staff Keys** bypass the link checkpoint automatically.
- Saved valid keys auto-login on launch until daily rotation.
