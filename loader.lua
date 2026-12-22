-- ============================================================================
-- LoganHub Universal Loader (Single Loadstring for All Supported Games)
-- Executor Usage:
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/silentstunt08/loganhub/main/loader.lua"))()
-- ============================================================================

local HttpService = game:GetService("HttpService")
local StarterGui  = game:GetService("StarterGui")
local Players     = game:GetService("Players")

local PUBLIC_RAW   = "https://raw.githubusercontent.com/silentstunt08/loganhub/main"
local SHARED_RAW   = "https://raw.githubusercontent.com/silentstunt08/loganhub/main/shared"
local CATALOG_URL  = PUBLIC_RAW .. "/games.json"
local WORKER_URL   = "https://loganhub-key-worker.loganvu08.workers.dev"
local LINK_PROV    = "lootlabs"
local DISCORD_URL  = "https://discord.gg/ZkBfTx6z9"

local function fetch(url)
    local sep = url:find("?") and "&" or "?"
    return game:HttpGet(url .. sep .. "t=" .. tostring(os.time()), true)
end

local function notify(title, text, duration)
    duration = duration or 6
    local sent = pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration,
        })
    end)
    if sent then return end

    -- Fallback lightweight toast if SetCore is disabled/unavailable
    pcall(function()
        local parent = (gethui and gethui()) or game:GetService("CoreGui") or (Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
        if not parent then return end
        local old = parent:FindFirstChild("LoganHubNoticeUI")
        if old then pcall(old.Destroy, old) end

        local gui = Instance.new("ScreenGui")
        gui.Name = "LoganHubNoticeUI"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.Parent = parent

        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromOffset(330, 68)
        frame.AnchorPoint = Vector2.new(1, 1)
        frame.Position = UDim2.new(1, -20, 1, -20)
        frame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
        frame.BackgroundTransparency = 0.08
        frame.BorderSizePixel = 0
        frame.Parent = gui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(0, 162, 255)
        stroke.Transparency = 0.45
        stroke.Thickness = 1
        stroke.Parent = frame

        local ttl = Instance.new("TextLabel")
        ttl.Size = UDim2.new(1, -24, 0, 20)
        ttl.Position = UDim2.fromOffset(12, 10)
        ttl.BackgroundTransparency = 1
        ttl.Text = title
        ttl.TextColor3 = Color3.fromRGB(246, 248, 252)
        ttl.TextXAlignment = Enum.TextXAlignment.Left
        ttl.Font = Enum.Font.GothamBold
        ttl.TextSize = 14
        ttl.Parent = frame

        local body = Instance.new("TextLabel")
        body.Size = UDim2.new(1, -24, 0, 28)
        body.Position = UDim2.fromOffset(12, 30)
        body.BackgroundTransparency = 1
        body.Text = text
        body.TextColor3 = Color3.fromRGB(182, 188, 198)
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.TextWrapped = true
        body.Font = Enum.Font.Gotham
        body.TextSize = 12
        body.Parent = frame

        task.delay(duration, function()
            pcall(gui.Destroy, gui)
        end)
    end)
end

local function listContainsId(list, target)
    if type(list) ~= "table" or not target or target == 0 then return false end
    for _, id in ipairs(list) do
        if tonumber(id) == target or tostring(id) == tostring(target) then
            return true
        end
    end
    return false
end

-- 1) Fetch public game catalog
local okCat, catRaw = pcall(fetch, CATALOG_URL)
if not okCat or type(catRaw) ~= "string" or catRaw == "" then
    notify("LoganHub", "Failed to load the game catalog. Please try again.", 6)
    warn("[LoganHub] Failed to fetch catalog: " .. tostring(catRaw))
    return
end

local okJson, catalog = pcall(HttpService.JSONDecode, HttpService, catRaw)
if not okJson or type(catalog) ~= "table" or type(catalog.games) ~= "table" then
    notify("LoganHub", "Invalid game catalog response. Please try again.", 6)
    warn("[LoganHub] Invalid games.json catalog.")
    return
end

-- 2) Detect current Roblox game by PlaceId or Universe GameId
local placeId = game.PlaceId
local gameId  = game.GameId
local matchedSlug, matchedInfo = nil, nil

for slug, info in pairs(catalog.games) do
    if type(info) == "table" then
        if listContainsId(info.placeIds, placeId) or listContainsId(info.gameIds, gameId) then
            matchedSlug = slug
            matchedInfo = info
            break
        end
    end
end

if not matchedSlug or not matchedInfo then
    local msg = "There is no script available for this game yet."
    notify("LoganHub", msg, 7)
    warn(("[LoganHub] %s (PlaceId=%s, GameId=%s)"):format(msg, tostring(placeId), tostring(gameId)))
    return
end

local title = tostring(matchedInfo.title or matchedSlug)
local status = tostring(matchedInfo.status or "Online")
if status:lower() ~= "online" then
    local msg = ("%s is currently %s."):format(title, status:lower())
    notify("LoganHub", msg, 6)
    warn("[LoganHub] " .. msg)
    return
end

local workerUrl    = tostring((catalog.workerUrl and catalog.workerUrl ~= "") and catalog.workerUrl or WORKER_URL):gsub("/+$", "")
local linkProvider = tostring((catalog.linkProvider and catalog.linkProvider ~= "") and catalog.linkProvider or LINK_PROV)
local discordUrl   = tostring((catalog.discordUrl and catalog.discordUrl ~= "") and catalog.discordUrl or DISCORD_URL)
local payloadUrl   = tostring(matchedInfo.payloadUrl or (PUBLIC_RAW .. "/games/" .. matchedSlug .. "/payload.enc.lua"))

-- 3) Key-Free path: run payload directly
if matchedInfo.keyFree == true then
    notify("LoganHub", "Loading " .. title .. "...", 3)
    local okPay, payloadSrc = pcall(fetch, payloadUrl)
    if not okPay or type(payloadSrc) ~= "string" then
        notify("LoganHub", "Failed to download script for " .. title .. ".", 6)
        warn("[LoganHub] Payload fetch failed: " .. tostring(payloadSrc))
        return
    end
    getgenv().LoganHubAuth = { Role = "free", Game = matchedSlug, KeyFree = true, VerifiedAt = os.time() }
    local runFn, err = loadstring(payloadSrc)
    if not runFn then
        error("[LoganHub] Failed to load payload: " .. tostring(err), 0)
    end
    runFn()
    return
end

-- 4) Key-Required path: load KeySystem first, then fetch & run gated payload
notify("LoganHub", title .. " requires a key. Opening Key System...", 4)
local LoganHubUI = loadstring(fetch(SHARED_RAW .. "/ui.lua"))()
local KeySystem  = loadstring(fetch(SHARED_RAW .. "/keysystem.lua"))()

local mode = (workerUrl ~= "") and "worker" or "github_json"
local getKeyUrl = (workerUrl ~= "") and (workerUrl .. "/start?game=" .. HttpService:UrlEncode(matchedSlug)) or ""

local ksConfig = {
    Title           = "LoganHub | " .. title,
    Subtitle        = "Complete the " .. linkProvider:gsub("^%l", string.upper) .. " checkpoint to get your daily key.",
    GameSlug        = matchedSlug,
    Mode            = mode,
    LinkProvider    = linkProvider,
    GetKeyURL       = getKeyUrl,
    DiscordURL      = discordUrl ~= "" and discordUrl or nil,
    SharedRawURL    = SHARED_RAW,
    ManifestURL     = SHARED_RAW .. "/daily.json",
    PayloadURL      = payloadUrl,
    WorkerURL       = workerUrl,
    SavePath        = "LoganHub/key.txt",
    SilentAutoLogin = true,
    ShowKeyGate     = LoganHubUI.ShowKeyGate,
}

local okAuth, role, verifiedKey = KeySystem.Authenticate(ksConfig)
if not okAuth then
    warn("[LoganHub] Key verification cancelled or failed.")
    return
end

local payloadSrc
if mode == "worker" and workerUrl ~= "" then
    local hwid = KeySystem.GetHWID()
    local url = ("%s/api/payload?key=%s&hwid=%s&game=%s"):format(
        workerUrl,
        HttpService:UrlEncode(verifiedKey or ""),
        HttpService:UrlEncode(hwid),
        HttpService:UrlEncode(matchedSlug)
    )
    payloadSrc = fetch(url)
else
    payloadSrc = fetch(payloadUrl)
end

getgenv().LoganHubAuth = { Role = role, Game = matchedSlug, VerifiedAt = os.time() }
local runFn, err = loadstring(payloadSrc)
if not runFn then
    error("[LoganHub] Failed to load payload: " .. tostring(err), 0)
end
runFn()
