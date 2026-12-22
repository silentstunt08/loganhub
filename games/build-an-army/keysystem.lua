local HttpService = game:GetService("HttpService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local KeySystem = {}
local function sha256(msg)
local b = bit32
local band, bxor, rrot, rshift = b.band, b.bxor, b.rrotate, b.rshift
local K = {
0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}
local H0, H1, H2, H3 = 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a
local H4, H5, H6, H7 = 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
local len = #msg
local bitLen = len * 8
local padLen = (56 - ((len + 1) % 64)) % 64
msg = msg .. "\128" .. string.rep("\0", padLen)
local hi = math.floor(bitLen / 4294967296)
local lo = bitLen % 4294967296
local function u32be(n)
return string.char(
band(rshift(n, 24), 0xff),
band(rshift(n, 16), 0xff),
band(rshift(n, 8), 0xff),
band(n, 0xff)
)
end
msg = msg .. u32be(hi) .. u32be(lo)
local w = {}
for i = 1, #msg, 64 do
for j = 0, 15 do
local p = i + j * 4
local a, c, d, e = string.byte(msg, p, p + 3)
w[j + 1] = a * 16777216 + c * 65536 + d * 256 + e
end
for j = 17, 64 do
local v15 = w[j - 15]
local v2 = w[j - 2]
local s0 = bxor(rrot(v15, 7), rrot(v15, 18), rshift(v15, 3))
local s1 = bxor(rrot(v2, 17), rrot(v2, 19), rshift(v2, 10))
w[j] = (w[j - 16] + s0 + w[j - 7] + s1) % 4294967296
end
local a, c, d, e, f, g, h, k = H0, H1, H2, H3, H4, H5, H6, H7
for j = 1, 64 do
local S1 = bxor(rrot(f, 6), rrot(f, 11), rrot(f, 25))
local ch = bxor(band(f, g), band(b.bnot(f), h))
local t1 = (k + S1 + ch + K[j] + w[j]) % 4294967296
local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
local maj = bxor(band(a, c), band(a, d), band(c, d))
local t2 = (S0 + maj) % 4294967296
k, h, g, f = h, g, f, (e + t1) % 4294967296
e, d, c, a = d, c, a, (t1 + t2) % 4294967296
end
H0 = (H0 + a) % 4294967296
H1 = (H1 + c) % 4294967296
H2 = (H2 + d) % 4294967296
H3 = (H3 + e) % 4294967296
H4 = (H4 + f) % 4294967296
H5 = (H5 + g) % 4294967296
H6 = (H6 + h) % 4294967296
H7 = (H7 + k) % 4294967296
end
return string.format("%08x%08x%08x%08x%08x%08x%08x%08x", H0, H1, H2, H3, H4, H5, H6, H7)
end
KeySystem.SHA256 = sha256
local function getHWID()
if gethwid then
local ok, id = pcall(gethwid)
if ok and type(id) == "string" and id ~= "" then return id end
end
local ok, id = pcall(function() return RbxAnalyticsService:GetClientId() end)
if ok and type(id) == "string" and id ~= "" then return id end
return "unknown-hwid"
end
KeySystem.GetHWID = getHWID
local function httpGet(url)
local reqFn = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
if reqFn then
local ok, res = pcall(reqFn, { Url = url, Method = "GET", Headers = { ["Accept"] = "application/json" } })
if ok and res and (res.StatusCode == 200 or res.Success) then
return true, res.Body
end
end
local ok, body = pcall(function() return game:HttpGet(url, true) end)
if ok and type(body) == "string" then
return true, body
end
return false, tostring(body)
end
local function trim(s)
return tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")
end
local function saveKey(path, key)
if not (writefile and path) then return end
local dir = path:match("^(.*)/[^/]+$")
if dir and isfolder and makefolder then
pcall(function() if not isfolder(dir) then makefolder(dir) end end)
end
pcall(writefile, path, tostring(key))
end
local function loadSavedKey(path)
if not (isfile and readfile and path) then return nil end
local ok, exists = pcall(isfile, path)
if ok and exists then
local rOk, val = pcall(readfile, path)
if rOk and type(val) == "string" then
local k = trim(val)
if k ~= "" then return k end
end
end
return nil
end
KeySystem.Providers = {
lootlabs = { Name = "LootLabs", Note = "Most popular for Roblox hubs, strong payout, API support" },
linkvertise = { Name = "Linkvertise", Note = "High RPM, widely known, stricter adblock rules" },
workink = { Name = "Work.ink", Note = "Fast, clean UX, anti-bypass token verification" },
platoboost = { Name = "Platoboost", Note = "All-in-one key system with multi-provider routing" },
panda = { Name = "Panda Development", Note = "All-in-one with checkpoints and staff key support" },
custom = { Name = "Custom Link Shortener", Note = "Boost.ink, Link4m, YeuMoney, Shorte.st, etc." },
}
local function verifyViaWorker(cfg, key, hwid)
local base = tostring(cfg.WorkerURL or ""):gsub("/+$", "")
if base == "" then return false, nil, "WorkerURL is not configured!" end
local url = ("%s/api/verify?key=%s&hwid=%s"):format(
base,
HttpService:UrlEncode(key),
HttpService:UrlEncode(hwid)
)
local ok, body = httpGet(url)
if not ok then return false, nil, "Could not reach key server." end
local dOk, data = pcall(HttpService.JSONDecode, HttpService, body)
if not (dOk and type(data) == "table") then return false, nil, "Invalid server response." end
if data.ok == true then
return true, tostring(data.role or "daily"), data.message or ("Verified (" .. tostring(data.role or "daily") .. ")!"), data
end
return false, nil, data.message or "Invalid or expired key."
end
local function verifyViaGithubJson(cfg, key)
local manifestUrl = tostring(cfg.ManifestURL or "")
if manifestUrl == "" then return false, nil, "ManifestURL is not configured!" end
local sep = manifestUrl:find("?") and "&" or "?"
local ok, body = httpGet(manifestUrl .. sep .. "t=" .. tostring(os.time()))
if not ok then return false, nil, "Failed to fetch key manifest from GitHub." end
local dOk, data = pcall(HttpService.JSONDecode, HttpService, body)
if not (dOk and type(data) == "table") then return false, nil, "Invalid daily.json manifest." end
local salt = tostring(data.salt or "")
local candidate = sha256(salt .. ":" .. key)
local candidateRaw = sha256(key)
if type(data.staffHashes) == "table" then
for role, entry in pairs(data.staffHashes) do
if type(entry) == "string" then
if entry == candidate or entry == candidateRaw then
return true, "staff", "Welcome, Staff (" .. tostring(role) .. ")!", data
end
elseif type(entry) == "table" then
for _, h in ipairs(entry) do
if h == candidate or h == candidateRaw then
return true, "staff", "Welcome, Staff!", data
end
end
end
end
end
if type(data.dailyHash) == "string" and (candidate == data.dailyHash or candidateRaw == data.dailyHash) then
return true, "daily", "Daily Key verified (" .. tostring(data.date or "today") .. ")!", data
end
if type(data.graceHash) == "string" and (candidate == data.graceHash or candidateRaw == data.graceHash) then
return true, "daily", "Key verified (grace period).", data
end
return false, nil, "Invalid or expired key (rotates daily)!"
end
local function verifyViaPlatoboost(cfg, key, hwid)
local serviceId = tostring(cfg.ServiceID or "")
if serviceId == "" then return false, nil, "Platoboost ServiceID is not configured!" end
local url = ("https://api.platoboost.com/public/whitelist/%s?identifier=%s&key=%s"):format(
HttpService:UrlEncode(serviceId),
HttpService:UrlEncode(hwid),
HttpService:UrlEncode(key)
)
local ok, body = httpGet(url)
if not ok then return false, nil, "Could not connect to Platoboost." end
local dOk, data = pcall(HttpService.JSONDecode, HttpService, body)
if dOk and type(data) == "table" and data.success == true and type(data.data) == "table" and data.data.valid == true then
return true, "platoboost", "Platoboost key verified!", data
end
return false, nil, (dOk and data and data.message) or "Invalid Platoboost key."
end
local function verifyViaPanda(cfg, key, hwid)
local service = tostring(cfg.ServiceID or "")
if service == "" then return false, nil, "Panda ServiceID is not configured!" end
local url = ("https://pandadevelopment.net/v2_validation?key=%s&service=%s&hwid=%s"):format(
HttpService:UrlEncode(key),
HttpService:UrlEncode(service),
HttpService:UrlEncode(hwid)
)
local ok, body = httpGet(url)
if not ok then return false, nil, "Could not connect to Panda Auth." end
local dOk, data = pcall(HttpService.JSONDecode, HttpService, body)
if dOk and type(data) == "table" and data.V2_Authentication == "success" then
local role = (data.Key_Information and data.Key_Information.Premium_Mode) and "staff" or "daily"
return true, role, "Panda key verified!", data
end
return false, nil, "Invalid or expired Panda key."
end
function KeySystem.Verify(cfg, rawKey)
local key = trim(rawKey)
if key == "" then return false, nil, "Please enter a key." end
local hwid = getHWID()
if type(cfg.LocalStaffHashes) == "table" then
local kh = sha256(key)
for _, h in ipairs(cfg.LocalStaffHashes) do
if kh == h then
return true, "staff", "Welcome, Staff!", { role = "staff", key = key }
end
end
end
local mode = tostring(cfg.Mode or "github_json"):lower()
if mode == "worker" then
return verifyViaWorker(cfg, key, hwid)
elseif mode == "platoboost" then
return verifyViaPlatoboost(cfg, key, hwid)
elseif mode == "panda" then
return verifyViaPanda(cfg, key, hwid)
else
return verifyViaGithubJson(cfg, key)
end
end
function KeySystem.Authenticate(cfg)
cfg = cfg or {}
local savePath = cfg.SavePath or "LoganHub/key.txt"
local savedKey = loadSavedKey(savePath)
if savedKey and cfg.SilentAutoLogin ~= false then
local ok, role, msg, meta = KeySystem.Verify(cfg, savedKey)
if ok then
return true, role, savedKey, meta
end
end
local showFn = cfg.ShowKeyGate
if type(showFn) ~= "function" then
return false, nil, nil, "Missing ShowKeyGate UI callback"
end
local function resolveGetKeyURL()
local configured = trim(cfg.GetKeyURL)
if configured ~= "" and not configured:find("YOUR_", 1, true) then
return configured
end
local manifestUrl = trim(cfg.ManifestURL)
if manifestUrl ~= "" then
local sep = manifestUrl:find("?") and "&" or "?"
local mOk, body = httpGet(manifestUrl .. sep .. "t=" .. tostring(os.time()))
if mOk then
local dOk, data = pcall(HttpService.JSONDecode, HttpService, body)
if dOk and type(data) == "table" and type(data.getKeyUrl) == "string" then
local remoteUrl = trim(data.getKeyUrl)
if remoteUrl ~= "" and not remoteUrl:find("YOUR_", 1, true) then
return remoteUrl
end
end
end
end
return configured
end
local provider = tostring(cfg.LinkProvider or "lootlabs"):lower()
local providerInfo = KeySystem.Providers[provider]
local providerName = providerInfo and providerInfo.Name or "Link"
local defaultSubtitle = ("Complete the %s checkpoint to get a free daily key, or enter a Staff Key."):format(providerName)
local verifiedMeta = nil
local ok, role, key = showFn({
Title = cfg.Title or "LoganHub",
Subtitle = cfg.Subtitle or defaultSubtitle,
Placeholder = cfg.Placeholder or "LOGAN-XXXX-XXXX-XXXX",
InitialKey = savedKey or "",
AutoVerifyInitial = false,
GetKeyURL = resolveGetKeyURL,
AccentColor = cfg.AccentColor,
Footer = cfg.Footer or ("Provider: " .. providerName .. "  •  Resets 00:00 GMT+7  •  Staff keys bypass link"),
OnVerify = function(inputKey)
local vOk, vRole, vMsg, vMeta = KeySystem.Verify(cfg, inputKey)
if vOk then
verifiedMeta = vMeta
saveKey(savePath, inputKey)
end
return vOk, vRole, vMsg
end,
})
if ok then
return true, role, key, verifiedMeta
end
return false, nil, nil, "Cancelled"
end
return KeySystem