-- ============================================================================
-- LoganHub Public Loader — THE BLEAK (Key-Free)
-- Executor Usage:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/the-bleak/loader.lua"))()
-- ============================================================================

local PAYLOAD_URL = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/the-bleak/payload.enc.lua"

local function fetch(url)
    local sep = url:find("?") and "&" or "?"
    return game:HttpGet(url .. sep .. "t=" .. tostring(os.time()), true)
end

local payloadSrc = fetch(PAYLOAD_URL)
getgenv().LoganHubAuth = { Role = "free", Game = "the-bleak", KeyFree = true, VerifiedAt = os.time() }
local runFn, err = loadstring(payloadSrc)
if not runFn then
    error("[LoganHub] Failed to load payload: " .. tostring(err), 0)
end
runFn()
