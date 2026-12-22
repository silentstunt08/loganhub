-- ============================================================================
-- LoganHub Public Loader — Throw An Egg Into Space
-- Executor Usage:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/throw-an-egg-into-space/loader.lua"))()
-- ============================================================================

local CONFIG = {
    Title        = "LoganHub | Throw An Egg Into Space",
    Subtitle     = "Complete the Lootlabs checkpoint to get your daily key.",
    GameSlug     = "throw-an-egg-into-space",
    -- Auth modes:
    --   "worker"      : Cloudflare Worker (strongest — payload served only after verification)
    --   "github_json" : Verify via salted SHA-256 hashes in daily.json (free GitHub setup)
    --   "platoboost"  : Platoboost API
    --   "panda"       : Panda Development API
    Mode         = "worker",

    -- Link provider ("lootlabs" | "linkvertise" | "workink" | "platoboost" | "panda" | "custom")
    LinkProvider = "lootlabs",
    -- Set your link URL here OR configure GitHub Actions variable GET_KEY_URL (auto-read from daily.json)
    GetKeyURL    = "https://loganhub-key-worker.loganvu08.workers.dev/start?game=throw-an-egg-into-space",

    -- Public shared & game asset URLs
    SharedRawURL = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/shared",
    GameRawURL   = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/throw-an-egg-into-space",
    ManifestURL  = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/shared/daily.json",
    PayloadURL   = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/games/throw-an-egg-into-space/payload.enc.lua",
    WorkerURL    = "https://loganhub-key-worker.loganvu08.workers.dev",
    ServiceID    = "", -- Required only for Platoboost or Panda Development

    SavePath     = "LoganHub/key.txt",
    SilentAutoLogin = true,
}

local function fetch(url)
    local sep = url:find("?") and "&" or "?"
    return game:HttpGet(url .. sep .. "t=" .. tostring(os.time()), true)
end

-- 1) Load shared runtime UI & KeySystem modules
local FluentHubUI = loadstring(fetch(CONFIG.SharedRawURL .. "/ui.lua"))()
local KeySystem   = loadstring(fetch(CONFIG.SharedRawURL .. "/keysystem.lua"))()

-- 2) Run Key Gate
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
    local url = ("%s/api/payload?key=%s&hwid=%s&game=%s"):format(
        CONFIG.WorkerURL:gsub("/+$", ""),
        hs:UrlEncode(verifiedKey or ""),
        hs:UrlEncode(hwid),
        hs:UrlEncode(CONFIG.GameSlug or "")
    )
    payloadSrc = fetch(url)
else
    payloadSrc = fetch(CONFIG.PayloadURL)
end

getgenv().LoganHubAuth = { Role = role, Game = CONFIG.GameSlug, VerifiedAt = os.time() }
local runFn, err = loadstring(payloadSrc)
if not runFn then
    error("[LoganHub] Failed to load payload: " .. tostring(err), 0)
end
runFn()
