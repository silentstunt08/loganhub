-- ============================================================================
-- LoganHub Public Loader — Build an Army!
-- Executor Usage:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/build-an-army/loader.lua"))()
-- ============================================================================

local CONFIG = {
    Title        = "LoganHub | Build an Army!",
    Subtitle     = "Complete the Lootlabs checkpoint to get a free daily key, or enter a Staff Key.",
    -- Auth modes:
    --   "worker"      : Cloudflare Worker (strongest — payload served only after verification)
    --   "github_json" : Verify via salted SHA-256 hashes in daily.json (free GitHub setup)
    --   "platoboost"  : Platoboost API
    --   "panda"       : Panda Development API
    Mode         = "worker",

    -- Link provider ("lootlabs" | "linkvertise" | "workink" | "platoboost" | "panda" | "custom")
    LinkProvider = "lootlabs",
    -- Set your link URL here OR configure GitHub Actions variable GET_KEY_URL (auto-read from daily.json)
    GetKeyURL    = "https://loganhub-key-worker.triet-hoc-arena.workers.dev/start",

    -- Public game asset URLs
    GameRawURL   = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/build-an-army",
    ManifestURL  = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/build-an-army/daily.json",
    PayloadURL   = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/build-an-army/payload.enc.lua",
    WorkerURL    = "https://loganhub-key-worker.triet-hoc-arena.workers.dev",
    ServiceID    = "", -- Required only for Platoboost or Panda Development

    SavePath     = "LoganHub/key.txt",
    SilentAutoLogin = true,
}

local function fetch(url)
    local sep = url:find("?") and "&" or "?"
    return game:HttpGet(url .. sep .. "t=" .. tostring(os.time()), true)
end

-- 1) Load runtime UI & KeySystem modules
local FluentHubUI = loadstring(fetch(CONFIG.GameRawURL .. "/ui.lua"))()
local KeySystem   = loadstring(fetch(CONFIG.GameRawURL .. "/keysystem.lua"))()

-- 2) Run Key Gate (Daily Key or Staff Key)
CONFIG.ShowKeyGate = FluentHubUI.ShowKeyGate
local ok, role, verifiedKey = KeySystem.Authenticate(CONFIG)
if not ok then
    warn("[LoganHub] Key verification cancelled or failed.")
    return
end

-- 3) Fetch & Run Encrypted Payload
local payloadSrc
if CONFIG.Mode == "worker" and CONFIG.WorkerURL ~= "" then
    local hs = game:GetService("HttpService")
    local hwid = KeySystem.GetHWID()
    local url = ("%s/api/payload?key=%s&hwid=%s"):format(
        CONFIG.WorkerURL:gsub("/+$", ""),
        hs:UrlEncode(verifiedKey or ""),
        hs:UrlEncode(hwid)
    )
    payloadSrc = fetch(url)
else
    payloadSrc = fetch(CONFIG.PayloadURL)
end

getgenv().LoganHubAuth = { Role = role, VerifiedAt = os.time() }
local runFn, err = loadstring(payloadSrc)
if not runFn then
    error("[LoganHub] Failed to load payload: " .. tostring(err), 0)
end
runFn()
