-- ============================================================================
-- LoganHub Public Loader — Anime Chess (Key-Free)
-- Executor Usage:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/anime-chess/loader.lua"))()
-- ============================================================================

local PAYLOAD_URL = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/anime-chess/payload.enc.lua"

local function fetch(url)
    local sep = url:find("?") and "&" or "?"
    return game:HttpGet(url .. sep .. "t=" .. tostring(os.time()), true)
end

local payloadSrc = fetch(PAYLOAD_URL)
getgenv().LoganHubAuth = { Role = "free", Game = "anime-chess", KeyFree = true, VerifiedAt = os.time() }
local runFn, err = loadstring(payloadSrc)
if not runFn then
    error("[LoganHub] Failed to load payload: " .. tostring(err), 0)
end
runFn()
