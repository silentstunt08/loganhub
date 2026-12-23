local LoganHubUI = {}
LoganHubUI.__index = LoganHubUI
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local okVU, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)
if not okVU then VirtualUser = nil end
LoganHubUI.Tokens = {
BgBase      = Color3.fromRGB(26, 27, 31),
BgGradTop   = Color3.fromRGB(40, 42, 48),
BgGradBot   = Color3.fromRGB(20, 21, 25),
SidebarBg   = Color3.fromRGB(12, 13, 16),
DarkControl = Color3.fromRGB(18, 19, 23),
InputBg     = Color3.fromRGB(20, 22, 26),
CardBg      = Color3.fromRGB(255, 255, 255),
Text        = Color3.fromRGB(242, 244, 248),
TextStrong  = Color3.fromRGB(246, 248, 252),
Sub         = Color3.fromRGB(168, 174, 184),
Muted       = Color3.fromRGB(130, 136, 148),
Success     = Color3.fromRGB(36, 198, 128),
Warning     = Color3.fromRGB(245, 168, 42),
Danger      = Color3.fromRGB(196, 52, 62),
Info        = Color3.fromRGB(0, 162, 255),
}
LoganHubUI.OpacityPresets = { "Glass (18%)", "Balanced (14%)", "Solid (4%)" }
LoganHubUI.OpacityValues  = { 0.18, 0.14, 0.04 }
LoganHubUI.AccentPresets  = { "Logan Blue", "Violet", "Emerald", "Amber", "Rose" }
LoganHubUI.AccentColors   = {
Color3.fromRGB(0, 162, 255),
Color3.fromRGB(152, 108, 255),
Color3.fromRGB(36, 198, 128),
Color3.fromRGB(245, 168, 42),
Color3.fromRGB(244, 76, 114),
}
LoganHubUI.DiscordURL     = "https://discord.gg/ZkBfTx6z9"
local function getGuiParent()
local ok, p = pcall(function()
return (gethui and gethui()) or game:GetService("CoreGui")
end)
if ok and p then return p end
local lp = Players.LocalPlayer
return lp and lp:FindFirstChildOfClass("PlayerGui") or game:GetService("CoreGui")
end
local function make(class, props, parent)
local obj = Instance.new(class)
if props then
for k, v in pairs(props) do
obj[k] = v
end
end
if parent then obj.Parent = parent end
return obj
end
local function addCorner(obj, radius)
return make("UICorner", { CornerRadius = UDim.new(0, radius or 7) }, obj)
end
local function addStroke(obj, color, transparency, thickness)
return make("UIStroke", {
Color = color or Color3.fromRGB(255, 255, 255),
Transparency = transparency or 0.88,
Thickness = thickness or 1,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, obj)
end
local function tween(obj, dur, props, style, dir)
local tw = TweenService:Create(
obj,
TweenInfo.new(dur or 0.16, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
props
)
tw:Play()
return tw
end
local function copyText(str)
if setclipboard then
return pcall(setclipboard, tostring(str))
elseif toclipboard then
return pcall(toclipboard, tostring(str))
end
return false
end
local function resolveDiscordUrl(opts)
if opts and opts.DiscordURL == false then return "" end
local raw = (opts and opts.DiscordURL ~= nil) and opts.DiscordURL or LoganHubUI.DiscordURL
return tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
end
local function makeDiscordBtn(parent, pos, conns, url, onCopy)
if not url or url == "" then return nil end
local blurple = Color3.fromRGB(88, 101, 242)
local success = LoganHubUI.Tokens.Success
local btn = make("TextButton", {
Name = "DiscordBtn",
Size = UDim2.fromOffset(70, 24),
Position = pos,
BackgroundColor3 = blurple,
BackgroundTransparency = 0.2,
Text = "Discord",
TextColor3 = Color3.new(1, 1, 1),
Font = Enum.Font.GothamBold,
TextSize = 11,
AutoButtonColor = false,
BorderSizePixel = 0,
ZIndex = 6,
}, parent)
addCorner(btn, 6)
addStroke(btn, Color3.fromRGB(255, 255, 255), 0.78, 1)
local resetToken = 0
table.insert(conns, btn.MouseEnter:Connect(function()
if btn.Text == "Discord" then
tween(btn, 0.12, { BackgroundTransparency = 0.04 })
end
end))
table.insert(conns, btn.MouseLeave:Connect(function()
if btn.Text == "Discord" then
tween(btn, 0.12, { BackgroundTransparency = 0.2 })
end
end))
table.insert(conns, btn.Activated:Connect(function()
local copied = copyText(url)
resetToken = resetToken + 1
local tok = resetToken
btn.Text = copied and "Copied!" or "Link"
tween(btn, 0.12, { BackgroundColor3 = copied and success or blurple, BackgroundTransparency = 0.08 })
if type(onCopy) == "function" then
pcall(onCopy, copied, url)
end
task.delay(1.6, function()
if tok == resetToken and btn.Parent then
btn.Text = "Discord"
tween(btn, 0.16, { BackgroundColor3 = blurple, BackgroundTransparency = 0.2 })
end
end)
end))
return btn
end
local function ensureFolder(path)
if not (isfolder and makefolder) then return end
local dir = path:match("^(.*)/[^/]+$")
if dir and dir ~= "" then
pcall(function()
if not isfolder(dir) then makefolder(dir) end
end)
end
end
local function makeDraggable(handle, target, conns)
local dragging, dragStart, startPos
table.insert(conns, handle.InputBegan:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
dragging = true
dragStart = inp.Position
startPos = target.Position
end
end))
table.insert(conns, UserInputService.InputChanged:Connect(function(inp)
if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
local delta = inp.Position - dragStart
target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
end))
table.insert(conns, UserInputService.InputEnded:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end))
end
local function keyCodeFromName(name)
if typeof(name) == "EnumItem" then return name end
if type(name) == "string" and Enum.KeyCode[name] then
return Enum.KeyCode[name]
end
return Enum.KeyCode.RightControl
end
local function attachNotifier(gui, conns, getAccent)
local holder = make("Frame", {
Name = "ToastHolder",
Size = UDim2.new(0, 290, 1, -24),
Position = UDim2.new(1, -304, 0, 12),
BackgroundTransparency = 1,
ZIndex = 200,
}, gui)
make("UIListLayout", {
Padding = UDim.new(0, 8),
VerticalAlignment = Enum.VerticalAlignment.Bottom,
HorizontalAlignment = Enum.HorizontalAlignment.Right,
SortOrder = Enum.SortOrder.LayoutOrder,
}, holder)
local orderSeq = 0
return function(opts)
if type(opts) == "string" then opts = { Title = opts } end
opts = opts or {}
orderSeq += 1
local T = LoganHubUI.Tokens
local kind = tostring(opts.Type or "info"):lower()
local barColor = getAccent()
if kind == "success" then barColor = T.Success
elseif kind == "warn" or kind == "warning" then barColor = T.Warning
elseif kind == "error" or kind == "danger" then barColor = T.Danger end
local wrap = make("Frame", {
Size = UDim2.new(1, 0, 0, opts.Content and 58 or 40),
BackgroundTransparency = 1,
LayoutOrder = orderSeq,
ZIndex = 201,
}, holder)
local toast = make("Frame", {
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromOffset(320, 0),
BackgroundColor3 = Color3.fromRGB(24, 26, 32),
BackgroundTransparency = 0.08,
BorderSizePixel = 0,
ZIndex = 202,
}, wrap)
addCorner(toast, 8)
addStroke(toast, Color3.fromRGB(255, 255, 255), 0.80, 1)
make("Frame", {
Size = UDim2.new(0, 3, 1, -14),
Position = UDim2.fromOffset(0, 7),
BackgroundColor3 = barColor,
BorderSizePixel = 0,
ZIndex = 203,
}, toast)
make("TextLabel", {
Size = UDim2.new(1, -22, 0, 18),
Position = UDim2.fromOffset(12, opts.Content and 8 or 11),
BackgroundTransparency = 1,
Text = tostring(opts.Title or "Notice"),
TextColor3 = T.TextStrong,
Font = Enum.Font.GothamSemibold,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 203,
}, toast)
if opts.Content then
make("TextLabel", {
Size = UDim2.new(1, -22, 0, 26),
Position = UDim2.fromOffset(12, 26),
BackgroundTransparency = 1,
Text = tostring(opts.Content),
TextColor3 = T.Sub,
Font = Enum.Font.Gotham,
TextSize = 11,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ZIndex = 203,
}, toast)
end
tween(toast, 0.22, { Position = UDim2.fromOffset(0, 0) })
local dur = tonumber(opts.Duration) or 3.2
task.delay(dur, function()
if toast and toast.Parent then
local tw = tween(toast, 0.2, { Position = UDim2.fromOffset(320, 0), BackgroundTransparency = 1 })
tw.Completed:Wait()
if wrap and wrap.Parent then wrap:Destroy() end
end
end)
end
end
function LoganHubUI.CreateWindow(opts)
opts = opts or {}
local T = LoganHubUI.Tokens
local guiName = tostring(opts.GuiName or (opts.Name or "LoganHub"):gsub("%s+", "") .. "UI")
local parent = getGuiParent()
local old = parent:FindFirstChild(guiName)
if old then pcall(old.Destroy, old) end
local gui = make("ScreenGui", {
Name = guiName,
ResetOnSpawn = false,
IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)
local self = setmetatable({
_gui = gui,
_conns = {},
_tabs = {},
_tabButtons = {},
_tabPages = {},
_tabOrder = {},
_pageOrders = {},
_themeCallbacks = {},
_activeTab = nil,
_uiHidden = false,
_isMinimized = false,
_isExpanded = false,
_destroyed = false,
_accentIdx = tonumber(opts.AccentIdx) or 1,
_customAccent = (typeof(opts.AccentColor) == "Color3") and opts.AccentColor or nil,
_opacityIdx = tonumber(opts.OpacityIdx) or 2,
_keybind = keyCodeFromName(opts.Keybind or "RightControl"),
_configPath = opts.ConfigPath or (tostring(opts.Name or "LoganHub"):gsub("%W+", "") .. "/config.json"),
_onDestroy = opts.OnDestroy,
_autoSave = (opts.AutoSave ~= false),
_autoSaveDelay = math.max(0.25, tonumber(opts.AutoSaveDelay) or 1.0),
_autoSavePoll = math.max(0.1, tonumber(opts.AutoSavePoll) or 0.25),
_autoSaveDirty = false,
_autoSaveDirtyAt = 0,
_autoSaveCount = 0,
_autoSaveStatus = writefile and "Watching for changes" or "Unavailable (no writefile)",
_autoSaveSnapshot = nil,
_autoSavePendingSnap = nil,
_autoSaveInfo = nil,
_autoSaveStarted = false,
_autoSaveLeaveHooked = false,
_antiAfk = (opts.AntiAfk ~= false),
_antiAfkConn = nil,
_antiAfkCount = 0,
_antiAfkLast = nil,
_antiAfkInfo = nil,
Flags = {},
}, LoganHubUI)
local function getAccent()
return self._customAccent or LoganHubUI.AccentColors[self._accentIdx] or LoganHubUI.AccentColors[1]
end
local function getBgAlpha()
return LoganHubUI.OpacityValues[self._opacityIdx] or 0.14
end
self._getAccent = getAccent
self._notify = attachNotifier(gui, self._conns, getAccent)
local baseSz = opts.Size or Vector2.new(600, 410)
local largeSz = opts.LargeSize or Vector2.new(700, 470)
local HEADER_H = 40
local SIDEBAR_W = tonumber(opts.SidebarWidth) or 168
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
local WIN_W = math.min(baseSz.X, math.max(460, vp.X - 36))
local WIN_H = math.min(baseSz.Y, math.max(320, vp.Y - 60))
local LARGE_W = math.min(largeSz.X, math.max(520, vp.X - 24))
local LARGE_H = math.min(largeSz.Y, math.max(360, vp.Y - 36))
self._sizes = { win = Vector2.new(WIN_W, WIN_H), large = Vector2.new(LARGE_W, LARGE_H), headerH = HEADER_H }
local winWrap = make("Frame", {
Size = UDim2.fromOffset(WIN_W, WIN_H),
Position = UDim2.new(0.5, -math.floor(WIN_W / 2), 0.5, -math.floor(WIN_H / 2)),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, gui)
self._winWrap = winWrap
local shadow = make("ImageLabel", {
Size = UDim2.new(1, 34, 1, 34),
Position = UDim2.fromOffset(-17, -15),
BackgroundTransparency = 1,
Image = "rbxassetid://6014261993",
ImageColor3 = Color3.fromRGB(0, 0, 0),
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Slice,
SliceCenter = Rect.new(49, 49, 450, 450),
ZIndex = 0,
}, winWrap)
local main = make("Frame", {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = T.BgBase,
BackgroundTransparency = getBgAlpha(),
BorderSizePixel = 0,
ClipsDescendants = true,
Active = true,
ZIndex = 1,
}, winWrap)
addCorner(main, 10)
addStroke(main, Color3.fromRGB(255, 255, 255), 0.80, 1)
make("UIGradient", {
Rotation = 90,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, T.BgGradTop),
ColorSequenceKeypoint.new(1, T.BgGradBot),
}),
}, main)
self._main = main
local restorePill = make("TextButton", {
Size = UDim2.fromOffset(118, 32),
Position = UDim2.new(0, 18, 0.5, -16),
BackgroundColor3 = T.BgBase,
BackgroundTransparency = 0.14,
Text = tostring(opts.Name or "LoganHub"),
TextColor3 = T.Text,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Right,
BorderSizePixel = 0,
Visible = false,
AutoButtonColor = false,
ZIndex = 50,
}, gui)
addCorner(restorePill, 16)
addStroke(restorePill, Color3.fromRGB(255, 255, 255), 0.78, 1)
make("UIPadding", { PaddingRight = UDim.new(0, 14) }, restorePill)
local restoreDot = make("Frame", {
Size = UDim2.fromOffset(7, 7),
Position = UDim2.new(0, 12, 0.5, -3.5),
BackgroundColor3 = getAccent(),
BorderSizePixel = 0,
ZIndex = 51,
}, restorePill)
addCorner(restoreDot, 4)
self._restorePill = restorePill
self._restoreDot = restoreDot
local header = make("Frame", {
Size = UDim2.new(1, 0, 0, HEADER_H),
BackgroundTransparency = 1,
ZIndex = 5,
}, main)
local subTxt = opts.Subtitle and ('  <font color="#9BA2B0">[ ' .. tostring(opts.Subtitle) .. ' ]</font>') or ""
make("TextLabel", {
Size = UDim2.new(0, 260, 1, 0),
Position = UDim2.fromOffset(16, 0),
BackgroundTransparency = 1,
RichText = true,
Text = tostring(opts.Name or "LoganHub") .. subTxt,
TextColor3 = T.Text,
Font = Enum.Font.GothamSemibold,
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 6,
}, header)
local discordUrl = resolveDiscordUrl(opts)
local subHeaderLbl = make("TextLabel", {
Size = UDim2.new(1, discordUrl ~= "" and -482 or -400, 1, 0),
Position = UDim2.fromOffset(276, 0),
BackgroundTransparency = 1,
Text = tostring(opts.StatusText or ""),
TextColor3 = Color3.fromRGB(165, 192, 222),
Font = Enum.Font.GothamMedium,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 6,
}, header)
self._subHeaderLbl = subHeaderLbl
makeDiscordBtn(header, UDim2.new(1, -200, 0.5, -12), self._conns, discordUrl, function(copied, url)
self:Notify({
Title = copied and "Discord Copied" or "Discord Link",
Content = copied and url or ("Link: " .. url),
Type = copied and "success" or "info",
Duration = 3,
})
end)
local function makeIconBtn(xOff, kind)
local btn = make("TextButton", {
Size = UDim2.fromOffset(38, 30),
Position = UDim2.new(1, xOff, 0.5, -15),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
BorderSizePixel = 0,
ZIndex = 6,
}, header)
addCorner(btn, 6)
if kind == "min" then
make("Frame", {
Size = UDim2.fromOffset(11, 1.5),
Position = UDim2.new(0.5, -5.5, 0.5, 0),
BackgroundColor3 = T.Text,
BorderSizePixel = 0,
ZIndex = 7,
}, btn)
elseif kind == "max" then
local sq = make("Frame", {
Size = UDim2.fromOffset(10, 10),
Position = UDim2.new(0.5, -5, 0.5, -5),
BackgroundTransparency = 1,
ZIndex = 7,
}, btn)
addCorner(sq, 2)
addStroke(sq, T.Text, 0.15, 1.2)
elseif kind == "close" then
for _, rot in ipairs({ 45, -45 }) do
make("Frame", {
Size = UDim2.fromOffset(13, 1.5),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Rotation = rot,
BackgroundColor3 = T.Text,
BorderSizePixel = 0,
ZIndex = 7,
}, btn)
end
end
table.insert(self._conns, btn.MouseEnter:Connect(function()
tween(btn, 0.12, {
BackgroundColor3 = (kind == "close") and T.Danger or Color3.fromRGB(255, 255, 255),
BackgroundTransparency = (kind == "close") and 0.18 or 0.90,
})
end))
table.insert(self._conns, btn.MouseLeave:Connect(function()
tween(btn, 0.12, { BackgroundTransparency = 1 })
end))
return btn
end
local minBtn = makeIconBtn(-124, "min")
local maxBtn = makeIconBtn(-84, "max")
local closeBtn = makeIconBtn(-44, "close")
make("Frame", {
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.fromOffset(0, HEADER_H),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.91,
BorderSizePixel = 0,
ZIndex = 5,
}, main)
local bodyWrap = make("Frame", {
Size = UDim2.new(1, 0, 1, -(HEADER_H + 1)),
Position = UDim2.fromOffset(0, HEADER_H + 1),
BackgroundTransparency = 1,
ZIndex = 2,
}, main)
local sidebar = make("Frame", {
Size = UDim2.new(0, SIDEBAR_W, 1, 0),
BackgroundColor3 = T.SidebarBg,
BackgroundTransparency = 0.86,
BorderSizePixel = 0,
ZIndex = 3,
}, bodyWrap)
local sidebarList = make("ScrollingFrame", {
Size = UDim2.new(1, 0, 1, -48),
Position = UDim2.fromOffset(0, 8),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 2,
ScrollBarImageTransparency = 0.7,
AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(),
ZIndex = 4,
}, sidebar)
make("UIPadding", {
PaddingLeft = UDim.new(0, 10),
PaddingRight = UDim.new(0, 10),
PaddingTop = UDim.new(0, 2),
PaddingBottom = UDim.new(0, 4),
}, sidebarList)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sidebarList)
self._sidebarList = sidebarList
local footerLbl = make("TextLabel", {
Size = UDim2.new(1, -20, 0, 36),
Position = UDim2.new(0, 12, 1, -40),
BackgroundTransparency = 1,
Text = tostring(opts.FooterText or ("Hide: " .. self._keybind.Name)),
TextColor3 = T.Muted,
Font = Enum.Font.Gotham,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ZIndex = 4,
}, sidebar)
self._footerLbl = footerLbl
local activePill = make("Frame", {
Size = UDim2.fromOffset(3, 18),
Position = UDim2.fromOffset(10, 18),
BackgroundColor3 = getAccent(),
BorderSizePixel = 0,
ZIndex = 6,
}, sidebar)
addCorner(activePill, 2)
self._activePill = activePill
make("Frame", {
Size = UDim2.new(0, 1, 1, 0),
Position = UDim2.fromOffset(SIDEBAR_W, 0),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.92,
BorderSizePixel = 0,
ZIndex = 4,
}, bodyWrap)
local contentHost = make("Frame", {
Size = UDim2.new(1, -(SIDEBAR_W + 1), 1, 0),
Position = UDim2.fromOffset(SIDEBAR_W + 1, 0),
BackgroundTransparency = 1,
ZIndex = 2,
}, bodyWrap)
self._contentHost = contentHost
makeDraggable(header, winWrap, self._conns)
table.insert(self._conns, minBtn.Activated:Connect(function()
self._isMinimized = not self._isMinimized
bodyWrap.Visible = not self._isMinimized
local sz = self._isExpanded and self._sizes.large or self._sizes.win
tween(winWrap, 0.18, { Size = UDim2.fromOffset(sz.X, self._isMinimized and (HEADER_H + 2) or sz.Y) })
shadow.Visible = not self._isMinimized
end))
table.insert(self._conns, maxBtn.Activated:Connect(function()
if self._isMinimized then
self._isMinimized = false
bodyWrap.Visible = true
shadow.Visible = true
end
self._isExpanded = not self._isExpanded
local sz = self._isExpanded and self._sizes.large or self._sizes.win
tween(winWrap, 0.2, { Size = UDim2.fromOffset(sz.X, sz.Y) })
end))
table.insert(self._conns, closeBtn.Activated:Connect(function()
self:Destroy()
end))
table.insert(self._conns, restorePill.Activated:Connect(function()
self:SetVisible(true)
end))
table.insert(self._conns, UserInputService.InputBegan:Connect(function(inp, gpe)
if not gpe and inp.KeyCode == self._keybind then
self:SetVisible(self._uiHidden)
end
end))
if self._autoSave then
self:_hookAutoSaveLeave()
task.defer(function()
if not self._destroyed and self._autoSave then
self:StartAutoSave()
end
end)
end
if self._antiAfk then
task.defer(function()
if not self._destroyed and self._antiAfk and not self._antiAfkConn then
self:_bindAntiAfk()
end
end)
end
return self
end
function LoganHubUI:_applyTheme()
self._main.BackgroundTransparency = LoganHubUI.OpacityValues[self._opacityIdx] or 0.14
local acc = self._getAccent()
self._restoreDot.BackgroundColor3 = acc
self._activePill.BackgroundColor3 = acc
for _, fn in ipairs(self._themeCallbacks) do
pcall(fn, acc)
end
end
function LoganHubUI:SetAccent(idxOrColor)
if typeof(idxOrColor) == "Color3" then
self._customAccent = idxOrColor
else
self._customAccent = nil
self._accentIdx = math.clamp(tonumber(idxOrColor) or 1, 1, #LoganHubUI.AccentColors)
end
self:_applyTheme()
end
function LoganHubUI:SetOpacity(idx)
self._opacityIdx = math.clamp(tonumber(idx) or 2, 1, #LoganHubUI.OpacityValues)
self:_applyTheme()
end
function LoganHubUI:SetSubHeader(text)
if self._subHeaderLbl then self._subHeaderLbl.Text = tostring(text or "") end
end
function LoganHubUI:SetFooter(text)
if self._footerLbl then self._footerLbl.Text = tostring(text or "") end
end
function LoganHubUI:SetVisible(vis)
self._uiHidden = not vis
self._winWrap.Visible = vis
self._restorePill.Visible = not vis
end
function LoganHubUI:Center()
local sz = self._isExpanded and self._sizes.large or self._sizes.win
tween(self._winWrap, 0.2, { Position = UDim2.new(0.5, -math.floor(sz.X / 2), 0.5, -math.floor(sz.Y / 2)) })
end
function LoganHubUI:Notify(opts)
return self._notify(opts)
end
local function serializeConfigValue(v, seen)
local t = type(v)
if t == "table" then
seen = seen or {}
if seen[v] then return "<cycle>" end
seen[v] = true
local keys = {}
for k in pairs(v) do table.insert(keys, tostring(k)) end
table.sort(keys)
local parts = {}
for _, k in ipairs(keys) do
local raw = v[k]
if raw == nil then raw = v[tonumber(k)] end
table.insert(parts, k .. "=" .. serializeConfigValue(raw, seen))
end
seen[v] = nil
return "{" .. table.concat(parts, ",") .. "}"
end
return t .. ":" .. tostring(v)
end
function LoganHubUI:_configSnapshot()
return tostring(self._accentIdx)
.. "|" .. tostring(self._opacityIdx)
.. "|" .. tostring(self._autoSave)
.. "|" .. tostring(self._antiAfk)
.. "|" .. serializeConfigValue(self.Flags)
end
function LoganHubUI:_updateAutoSaveInfo()
local card = self._autoSaveInfo
if not (card and card.SetText) then return end
local stateTxt = self._autoSave and "ON" or "OFF"
if not writefile then
stateTxt = "UNAVAILABLE (no writefile)"
elseif self._autoSave and self._autoSaveDirty then
stateTxt = "ON (Pending...)"
end
card.SetText(string.format(
"Auto-Save : %s\nStatus    : %s\nFile      : %s\nSaves     : %d",
stateTxt,
tostring(self._autoSaveStatus or "Ready"),
tostring(self._configPath or "LoganHub/config.json"),
tonumber(self._autoSaveCount) or 0
))
end
function LoganHubUI:_hookAutoSaveLeave()
if self._autoSaveLeaveHooked then return end
self._autoSaveLeaveHooked = true
local lp = Players.LocalPlayer
if lp and Players.PlayerRemoving then
table.insert(self._conns, Players.PlayerRemoving:Connect(function(plr)
if plr == lp then
pcall(function() self:FlushAutoSave("leave") end)
end
end))
end
end
function LoganHubUI:SaveConfig(reason)
if not (writefile and self._configPath) then
self._autoSaveStatus = "Unavailable (no writefile)"
self:_updateAutoSaveInfo()
return false, "writefile unavailable"
end
ensureFolder(self._configPath)
local payload = {
_meta = {
accentIdx = self._accentIdx,
opacityIdx = self._opacityIdx,
autoSave = self._autoSave,
antiAfk = self._antiAfk,
},
flags = self.Flags,
}
local ok, err = pcall(function()
writefile(self._configPath, HttpService:JSONEncode(payload))
end)
if ok then
local snap = self:_configSnapshot()
self._autoSaveSnapshot = snap
self._autoSavePendingSnap = snap
self._autoSaveDirty = false
self._autoSaveDirtyAt = 0
self._autoSaveCount = (self._autoSaveCount or 0) + 1
self._autoSaveStatus = string.format("Saved (%s) at %s", tostring(reason or "manual"), os.date("%H:%M:%S"))
else
self._autoSaveStatus = "Failed: " .. tostring(err or "unknown")
end
self:_updateAutoSaveInfo()
return ok, err
end
function LoganHubUI:LoadConfig()
if not (isfile and readfile and self._configPath) then return false end
local ok, exists = pcall(isfile, self._configPath)
if not (ok and exists) then return false end
local okRead, raw = pcall(readfile, self._configPath)
if not (okRead and type(raw) == "string") then return false end
local okDec, data = pcall(HttpService.JSONDecode, HttpService, raw)
if not (okDec and type(data) == "table") then return false end
if type(data._meta) == "table" then
if tonumber(data._meta.accentIdx) then self._accentIdx = data._meta.accentIdx end
if tonumber(data._meta.opacityIdx) then self._opacityIdx = data._meta.opacityIdx end
if type(data._meta.autoSave) == "boolean" then self._autoSave = data._meta.autoSave end
if type(data._meta.antiAfk) == "boolean" then self:SetAntiAfk(data._meta.antiAfk, true) end
self:_applyTheme()
end
if type(data.flags) == "table" then
for k, v in pairs(data.flags) do
self.Flags[k] = v
end
end
local snap = self:_configSnapshot()
self._autoSaveSnapshot = snap
self._autoSavePendingSnap = snap
self._autoSaveDirty = false
self._autoSaveDirtyAt = 0
self:_updateAutoSaveInfo()
return true
end
function LoganHubUI:FlushAutoSave(reason)
if not (self._autoSave and writefile) then return false end
local snap = self:_configSnapshot()
if self._autoSaveDirty or (self._autoSaveSnapshot ~= nil and snap ~= self._autoSaveSnapshot) then
return self:SaveConfig(reason or "auto")
end
return false
end
function LoganHubUI:SetAutoSave(enabled)
self._autoSave = (enabled == true)
if self._autoSave then
self:_hookAutoSaveLeave()
self:StartAutoSave()
end
self:SaveConfig(self._autoSave and "auto-save on" or "auto-save off")
self:_updateAutoSaveInfo()
end
function LoganHubUI:StartAutoSave()
if self._autoSaveStarted or self._destroyed then return end
self._autoSaveStarted = true
self:_hookAutoSaveLeave()
task.spawn(function()
task.wait(0.2)
if self._destroyed then return end
local base = self:_configSnapshot()
self._autoSaveSnapshot = base
self._autoSavePendingSnap = base
self._autoSaveDirty = false
self._autoSaveDirtyAt = 0
self._autoSaveStatus = writefile and "Watching for changes" or "Unavailable (no writefile)"
self:_updateAutoSaveInfo()
while not self._destroyed do
task.wait(self._autoSavePoll or 0.25)
if self._destroyed then break end
if self._autoSave and writefile then
local now = os.clock()
local snap = self:_configSnapshot()
if snap ~= self._autoSavePendingSnap then
self._autoSavePendingSnap = snap
if snap ~= self._autoSaveSnapshot then
self._autoSaveDirty = true
self._autoSaveDirtyAt = now
self._autoSaveStatus = "Pending changes..."
self:_updateAutoSaveInfo()
else
self._autoSaveDirty = false
self._autoSaveDirtyAt = 0
self._autoSaveStatus = "Synced"
self:_updateAutoSaveInfo()
end
elseif self._autoSaveDirty and (now - self._autoSaveDirtyAt) >= (self._autoSaveDelay or 1.0) then
self:SaveConfig("auto")
end
end
end
end)
end
function LoganHubUI:SelectTab(tabId, instant)
self._activeTab = tabId
local T = LoganHubUI.Tokens
for id, page in pairs(self._tabPages) do
page.Visible = (id == tabId)
end
for id, btn in pairs(self._tabButtons) do
local sel = (id == tabId)
if instant then
btn.BackgroundTransparency = sel and 0.90 or 1
btn.TextColor3 = sel and Color3.new(1, 1, 1) or T.Sub
else
tween(btn, 0.14, {
BackgroundTransparency = sel and 0.90 or 1,
TextColor3 = sel and Color3.new(1, 1, 1) or T.Sub,
})
end
btn.Font = sel and Enum.Font.GothamSemibold or Enum.Font.GothamMedium
end
local idx = table.find(self._tabOrder, tabId) or 1
local targetY = 10 + (idx - 1) * 38 + 8
if instant then
self._activePill.Position = UDim2.fromOffset(10, targetY)
else
tween(self._activePill, 0.18, { Position = UDim2.fromOffset(10, targetY) })
end
end
function LoganHubUI:_updateAntiAfkInfo()
local card = self._antiAfkInfo
if not (card and card.SetText) then return end
local lp = Players.LocalPlayer
local stateTxt = self._antiAfk and "ON" or "OFF"
if not (VirtualUser and lp) then
stateTxt = "UNAVAILABLE"
end
card.SetText(string.format(
"Anti-AFK  : %s\nPrevented : %d\nLast      : %s",
stateTxt,
tonumber(self._antiAfkCount) or 0,
tostring(self._antiAfkLast or "Never")
))
end
function LoganHubUI:_unbindAntiAfk()
if self._antiAfkConn then
pcall(function() self._antiAfkConn:Disconnect() end)
self._antiAfkConn = nil
end
end
function LoganHubUI:_bindAntiAfk()
self:_unbindAntiAfk()
if self._destroyed or not self._antiAfk then
self:_updateAntiAfkInfo()
return false
end
local lp = Players.LocalPlayer
if not (lp and VirtualUser) then
self:_updateAntiAfkInfo()
return false
end
local ok, conn = pcall(function()
return lp.Idled:Connect(function()
if self._destroyed or not self._antiAfk then return end
local okClick = pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
if okClick then
self._antiAfkCount = (self._antiAfkCount or 0) + 1
self._antiAfkLast = os.date("%H:%M:%S")
self:_updateAntiAfkInfo()
end
end)
end)
if ok and conn then
self._antiAfkConn = conn
end
self:_updateAntiAfkInfo()
return ok and conn ~= nil
end
function LoganHubUI:SetAntiAfk(enabled, silent)
self._antiAfk = (enabled == true)
if self._antiAfk then
self:_bindAntiAfk()
else
self:_unbindAntiAfk()
self:_updateAntiAfkInfo()
end
if not silent then
if self._autoSave then
self:SaveConfig(self._antiAfk and "anti-afk on" or "anti-afk off")
end
end
end
function LoganHubUI:Destroy()
if self._destroyed then return end
if setthreadidentity then pcall(setthreadidentity, 8) end
if self._autoSave then
pcall(function() self:FlushAutoSave("exit") end)
end
self._destroyed = true
self:_unbindAntiAfk()
if type(self._onDestroy) == "function" then
pcall(self._onDestroy)
end
for _, c in ipairs(self._conns) do
pcall(function() c:Disconnect() end)
end
local gui = self._gui
self._gui = nil
if gui then
pcall(function()
if setthreadidentity then pcall(setthreadidentity, 8) end
gui:Destroy()
end)
end
end
function LoganHubUI:AddTab(opts)
if type(opts) == "string" then opts = { Id = opts, Label = opts } end
opts = opts or {}
local T = LoganHubUI.Tokens
local id = tostring(opts.Id or opts.Label or ("Tab" .. tostring(#self._tabOrder + 1)))
local label = tostring(opts.Label or id)
local order = #self._tabOrder + 1
table.insert(self._tabOrder, id)
local tb = make("TextButton", {
Size = UDim2.new(1, 0, 0, 34),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Text = label,
TextColor3 = T.Sub,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
BorderSizePixel = 0,
AutoButtonColor = false,
LayoutOrder = order,
ZIndex = 5,
}, self._sidebarList)
addCorner(tb, 6)
make("UIPadding", { PaddingLeft = UDim.new(0, 14) }, tb)
self._tabButtons[id] = tb
table.insert(self._conns, tb.MouseEnter:Connect(function()
if self._activeTab ~= id then tween(tb, 0.12, { BackgroundTransparency = 0.95 }) end
end))
table.insert(self._conns, tb.MouseLeave:Connect(function()
if self._activeTab ~= id then tween(tb, 0.12, { BackgroundTransparency = 1 }) end
end))
table.insert(self._conns, tb.Activated:Connect(function()
self:SelectTab(id, false)
end))
local page = make("ScrollingFrame", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 3,
ScrollBarImageColor3 = Color3.fromRGB(190, 196, 210),
ScrollBarImageTransparency = 0.65,
AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(),
Visible = false,
ZIndex = 3,
}, self._contentHost)
make("UIPadding", {
PaddingLeft = UDim.new(0, 20),
PaddingRight = UDim.new(0, 20),
PaddingTop = UDim.new(0, 16),
PaddingBottom = UDim.new(0, 20),
}, page)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
make("TextLabel", {
Size = UDim2.new(1, 0, 0, 28),
BackgroundTransparency = 1,
Text = label,
TextColor3 = T.TextStrong,
Font = Enum.Font.GothamBold,
TextSize = 22,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = 0,
ZIndex = 4,
}, page)
self._tabPages[id] = page
self._pageOrders[page] = 0
if not self._activeTab then self:SelectTab(id, true) end
local win = self
local tab = {}
local function nextOrder()
win._pageOrders[page] += 1
return win._pageOrders[page]
end
local function makeCard(height)
local card = make("Frame", {
Size = UDim2.new(1, 0, 0, height or 42),
BackgroundColor3 = T.CardBg,
BackgroundTransparency = 0.92,
BorderSizePixel = 0,
LayoutOrder = nextOrder(),
ZIndex = 4,
}, page)
addCorner(card, 7)
addStroke(card, Color3.fromRGB(255, 255, 255), 0.88, 1)
return card
end
function tab:AddSection(title)
local lbl = make("TextLabel", {
Size = UDim2.new(1, 0, 0, 22),
BackgroundTransparency = 1,
Text = tostring(title),
TextColor3 = Color3.fromRGB(234, 238, 244),
Font = Enum.Font.GothamBold,
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = nextOrder(),
ZIndex = 4,
}, page)
make("UIPadding", { PaddingTop = UDim.new(0, 6) }, lbl)
return lbl
end
function tab:AddToggle(o)
o = o or {}
local hasDesc = o.Desc and o.Desc ~= ""
local card = makeCard(hasDesc and 50 or 42)
local flag = o.Flag
if flag and win.Flags[flag] == nil then win.Flags[flag] = (o.Default == true) end
local function getVal()
if o.Get then return o.Get() == true end
if flag then return win.Flags[flag] == true end
return o.Default == true
end
local state = getVal()
local function setVal(v, silent)
state = (v == true)
if flag then win.Flags[flag] = state end
if o.Set then o.Set(state) end
if not silent and o.Callback then task.spawn(o.Callback, state) end
end
local click = make("TextButton", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
ZIndex = 6,
}, card)
make("TextLabel", {
Size = UDim2.new(1, -74, 0, 18),
Position = UDim2.fromOffset(14, hasDesc and 8 or 12),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Toggle"),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
}, card)
local descLbl
if hasDesc then
descLbl = make("TextLabel", {
Size = UDim2.new(1, -74, 0, 14),
Position = UDim2.fromOffset(14, 27),
BackgroundTransparency = 1,
Text = tostring(o.Desc),
TextColor3 = T.Sub,
Font = Enum.Font.Gotham,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
}, card)
end
local track = make("Frame", {
Size = UDim2.fromOffset(40, 20),
Position = UDim2.new(1, -54, 0.5, -10),
BackgroundColor3 = T.DarkControl,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
ZIndex = 5,
}, card)
addCorner(track, 10)
local trStroke = addStroke(track, Color3.fromRGB(165, 172, 186), 0.35, 1.1)
local knob = make("Frame", {
Size = UDim2.fromOffset(12, 12),
Position = UDim2.new(0, 4, 0.5, -6),
BackgroundColor3 = Color3.fromRGB(190, 196, 206),
BorderSizePixel = 0,
ZIndex = 6,
}, track)
addCorner(knob, 6)
local function sync()
local on = (o.Get or flag) and getVal() or state
local acc = win._getAccent()
tween(track, 0.16, {
BackgroundColor3 = on and acc or T.DarkControl,
BackgroundTransparency = on and 0.05 or 0.28,
})
tween(trStroke, 0.16, {
Color = on and acc or Color3.fromRGB(165, 172, 186),
Transparency = on and 0.10 or 0.35,
})
tween(knob, 0.16, {
Position = on and UDim2.new(1, -16, 0.5, -6) or UDim2.new(0, 4, 0.5, -6),
BackgroundColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(190, 196, 206),
})
end
table.insert(win._conns, click.MouseEnter:Connect(function() tween(card, 0.12, { BackgroundTransparency = 0.88 }) end))
table.insert(win._conns, click.MouseLeave:Connect(function() tween(card, 0.12, { BackgroundTransparency = 0.92 }) end))
table.insert(win._conns, click.Activated:Connect(function()
local cur = (o.Get or flag) and getVal() or state
setVal(not cur, false)
sync()
end))
table.insert(win._themeCallbacks, sync)
sync()
return {
Card = card,
Get = function() return (o.Get or flag) and getVal() or state end,
Set = function(v, silent) setVal(v, silent); sync() end,
Refresh = sync,
SetDesc = function(t) if descLbl then descLbl.Text = tostring(t) end end,
}
end
function tab:AddButton(o)
o = o or {}
local hasDesc = o.Desc and o.Desc ~= ""
local w = tonumber(o.Width) or 112
local card = makeCard(hasDesc and 50 or 42)
make("TextLabel", {
Size = UDim2.new(1, -(w + 36), 0, 18),
Position = UDim2.fromOffset(14, hasDesc and 8 or 12),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Button"),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
}, card)
local descLbl
if hasDesc then
descLbl = make("TextLabel", {
Size = UDim2.new(1, -(w + 36), 0, 14),
Position = UDim2.fromOffset(14, 27),
BackgroundTransparency = 1,
Text = tostring(o.Desc),
TextColor3 = T.Sub,
Font = Enum.Font.Gotham,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
}, card)
end
local col = o.Color or Color3.fromRGB(255, 255, 255)
local alpha = o.Color and 0.14 or 0.86
local btn = make("TextButton", {
Size = UDim2.fromOffset(w, 26),
Position = UDim2.new(1, -w - 12, 0.5, -13),
BackgroundColor3 = col,
BackgroundTransparency = alpha,
Text = tostring(o.ButtonText or "Run"),
TextColor3 = Color3.new(1, 1, 1),
Font = Enum.Font.GothamSemibold,
TextSize = 11,
BorderSizePixel = 0,
AutoButtonColor = false,
ZIndex = 6,
}, card)
addCorner(btn, 6)
addStroke(btn, Color3.fromRGB(255, 255, 255), o.Color and 0.72 or 0.84, 1)
table.insert(win._conns, btn.MouseEnter:Connect(function() tween(btn, 0.12, { BackgroundTransparency = math.max(0, alpha - 0.1) }) end))
table.insert(win._conns, btn.MouseLeave:Connect(function() tween(btn, 0.12, { BackgroundTransparency = alpha }) end))
table.insert(win._conns, btn.Activated:Connect(function()
if o.Callback then task.spawn(o.Callback) end
end))
return {
Card = card,
Button = btn,
SetText = function(t) btn.Text = tostring(t) end,
SetDesc = function(t) if descLbl then descLbl.Text = tostring(t) end end,
}
end
function tab:AddDropdown(o)
o = o or {}
local items = o.Items or {}
local expanded = false
local baseH, itemH = 42, 28
local flag = o.Flag
if flag and win.Flags[flag] == nil then win.Flags[flag] = o.Default or 1 end
local curIdx = tonumber(o.Default) or 1
local function getIdx()
if o.GetIndex then return o.GetIndex() end
if flag then return tonumber(win.Flags[flag]) or 1 end
return curIdx
end
local function setIdx(i, silent)
curIdx = math.clamp(tonumber(i) or 1, 1, math.max(1, #items))
if flag then win.Flags[flag] = curIdx end
if o.SetIndex then o.SetIndex(curIdx) end
if not silent and o.Callback then task.spawn(o.Callback, curIdx, items[curIdx]) end
end
local card = makeCard(baseH)
card.ClipsDescendants = true
make("TextLabel", {
Size = UDim2.new(1, -185, 0, baseH),
Position = UDim2.fromOffset(14, 0),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Select"),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
}, card)
local selector = make("TextButton", {
Size = UDim2.fromOffset(158, 28),
Position = UDim2.new(1, -170, 0, 7),
BackgroundColor3 = T.InputBg,
BackgroundTransparency = 0.25,
Text = "",
BorderSizePixel = 0,
AutoButtonColor = false,
ZIndex = 6,
}, card)
addCorner(selector, 6)
addStroke(selector, Color3.fromRGB(255, 255, 255), 0.84, 1)
local valLbl = make("TextLabel", {
Size = UDim2.new(1, -28, 1, 0),
Position = UDim2.fromOffset(10, 0),
BackgroundTransparency = 1,
Text = tostring(items[getIdx()] or "--"),
TextColor3 = T.Text,
Font = Enum.Font.Gotham,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 7,
}, selector)
local chev = make("TextLabel", {
Size = UDim2.fromOffset(18, 28),
Position = UDim2.new(1, -22, 0, 0),
BackgroundTransparency = 1,
Text = "v",
TextColor3 = T.Sub,
Font = Enum.Font.GothamBold,
TextSize = 11,
ZIndex = 7,
}, selector)
local listFrame = make("Frame", {
Size = UDim2.new(1, -24, 0, #items * itemH),
Position = UDim2.fromOffset(12, baseH + 4),
BackgroundTransparency = 1,
ZIndex = 6,
}, card)
make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)
local optBtns = {}
local function refresh()
local idxNow = getIdx()
valLbl.Text = tostring(items[idxNow] or "--")
local acc = win._getAccent()
for idx, b in ipairs(optBtns) do
local sel = (idx == idxNow)
b.BackgroundTransparency = sel and 0.82 or 0.96
b.TextColor3 = sel and Color3.new(1, 1, 1) or T.Sub
local dot = b:FindFirstChild("Dot")
if dot then dot.Visible = sel; dot.BackgroundColor3 = acc end
end
end
local function rebuild(newItems)
items = newItems or {}
for _, c in ipairs(listFrame:GetChildren()) do
if c:IsA("TextButton") then c:Destroy() end
end
table.clear(optBtns)
listFrame.Size = UDim2.new(1, -24, 0, #items * itemH)
for idx, lbl in ipairs(items) do
local b = make("TextButton", {
Size = UDim2.new(1, 0, 0, itemH - 2),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.96,
Text = tostring(lbl),
TextColor3 = T.Sub,
Font = Enum.Font.GothamMedium,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
BorderSizePixel = 0,
AutoButtonColor = false,
LayoutOrder = idx,
ZIndex = 7,
}, listFrame)
addCorner(b, 5)
make("UIPadding", { PaddingLeft = UDim.new(0, 14) }, b)
local dot = make("Frame", {
Name = "Dot",
Size = UDim2.fromOffset(3, 14),
Position = UDim2.new(0, -10, 0.5, -7),
BackgroundColor3 = win._getAccent(),
BorderSizePixel = 0,
Visible = false,
ZIndex = 8,
}, b)
addCorner(dot, 2)
optBtns[idx] = b
table.insert(win._conns, b.Activated:Connect(function()
setIdx(idx, false)
expanded = false
tween(card, 0.16, { Size = UDim2.new(1, 0, 0, baseH) })
chev.Text = "v"
refresh()
end))
end
refresh()
end
rebuild(items)
table.insert(win._conns, selector.Activated:Connect(function()
expanded = not expanded
tween(card, 0.16, { Size = UDim2.new(1, 0, 0, expanded and (baseH + 10 + #items * itemH) or baseH) })
chev.Text = expanded and "^" or "v"
end))
table.insert(win._themeCallbacks, refresh)
return {
Card = card,
Refresh = refresh,
GetIndex = getIdx,
SetIndex = function(i, silent) setIdx(i, silent); refresh() end,
SetItems = rebuild,
}
end
function tab:AddSlider(o)
o = o or {}
local minV = tonumber(o.Min) or 0
local maxV = tonumber(o.Max) or 100
local step = tonumber(o.Step) or 1
local suffix = tostring(o.Suffix or "")
local flag = o.Flag
local val = math.clamp(tonumber((flag and win.Flags[flag]) or o.Default) or minV, minV, maxV)
if flag then win.Flags[flag] = val end
local card = makeCard(54)
make("TextLabel", {
Size = UDim2.new(0.65, 0, 0, 18),
Position = UDim2.fromOffset(14, 8),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Slider"),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
}, card)
local valLbl = make("TextLabel", {
Size = UDim2.new(0.35, -14, 0, 18),
Position = UDim2.new(0.65, 0, 0, 8),
BackgroundTransparency = 1,
Text = "",
TextColor3 = T.Sub,
Font = Enum.Font.GothamMedium,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Right,
ZIndex = 5,
}, card)
local track = make("Frame", {
Size = UDim2.new(1, -28, 0, 6),
Position = UDim2.fromOffset(14, 36),
BackgroundColor3 = Color3.fromRGB(16, 18, 22),
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
ZIndex = 5,
}, card)
addCorner(track, 3)
local fill = make("Frame", {
Size = UDim2.new(0, 0, 1, 0),
BackgroundColor3 = win._getAccent(),
BorderSizePixel = 0,
ZIndex = 6,
}, track)
addCorner(fill, 3)
local knob = make("Frame", {
Size = UDim2.fromOffset(14, 14),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
ZIndex = 7,
}, track)
addCorner(knob, 7)
local function roundStep(v)
local snapped = math.floor(((v - minV) / step) + 0.5) * step + minV
return math.clamp(snapped, minV, maxV)
end
local function formatNum(v)
return (step < 1 and ("%.2f"):format(v) or tostring(math.floor(v + 0.5))) .. suffix
end
local function render()
local frac = (maxV > minV) and ((val - minV) / (maxV - minV)) or 0
fill.Size = UDim2.new(frac, 0, 1, 0)
fill.BackgroundColor3 = win._getAccent()
knob.Position = UDim2.new(frac, 0, 0.5, 0)
valLbl.Text = formatNum(val)
end
local function setVal(v, silent)
val = roundStep(tonumber(v) or minV)
if flag then win.Flags[flag] = val end
render()
if not silent and o.Callback then task.spawn(o.Callback, val) end
end
local dragging = false
local function updateFromX(x)
local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
setVal(minV + (maxV - minV) * rel, false)
end
table.insert(win._conns, track.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging = true
updateFromX(i.Position.X)
end
end))
table.insert(win._conns, UserInputService.InputChanged:Connect(function(i)
if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
updateFromX(i.Position.X)
end
end))
table.insert(win._conns, UserInputService.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end))
table.insert(win._themeCallbacks, render)
render()
return { Card = card, Get = function() return val end, Set = setVal }
end
function tab:AddInput(o)
o = o or {}
local w = tonumber(o.Width) or 140
local flag = o.Flag
local init = (flag and win.Flags[flag] ~= nil) and win.Flags[flag] or (o.Initial or "")
local card = makeCard(42)
make("TextLabel", {
Size = UDim2.new(1, -(w + 34), 1, 0),
Position = UDim2.fromOffset(14, 0),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Input"),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
}, card)
local box = make("TextBox", {
Size = UDim2.fromOffset(w, 26),
Position = UDim2.new(1, -w - 12, 0.5, -13),
BackgroundColor3 = T.InputBg,
BackgroundTransparency = 0.25,
PlaceholderText = tostring(o.Placeholder or ""),
PlaceholderColor3 = T.Muted,
Text = tostring(init),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 11,
BorderSizePixel = 0,
ClearTextOnFocus = false,
ZIndex = 6,
}, card)
addCorner(box, 6)
addStroke(box, Color3.fromRGB(255, 255, 255), 0.84, 1)
table.insert(win._conns, box.FocusLost:Connect(function()
local v = box.Text
if o.Numeric then
v = tonumber(v) or 0
box.Text = tostring(v)
end
if flag then win.Flags[flag] = v end
if o.Callback then task.spawn(o.Callback, v, box) end
end))
return {
Card = card,
Box = box,
Get = function() return o.Numeric and (tonumber(box.Text) or 0) or box.Text end,
Set = function(v) box.Text = tostring(v); if flag then win.Flags[flag] = v end end,
}
end
function tab:AddChipGroup(o)
o = o or {}
local items = o.Items or {}
local colors = o.Colors or {}
local flag = o.Flag
local selected = (flag and type(win.Flags[flag]) == "table" and win.Flags[flag]) or o.Default or {}
if flag then win.Flags[flag] = selected end
local card = makeCard(68)
make("TextLabel", {
Size = UDim2.new(1, -24, 0, 18),
Position = UDim2.fromOffset(14, 8),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Filters"),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
}, card)
local wrap = make("Frame", {
Size = UDim2.new(1, -28, 0, 32),
Position = UDim2.fromOffset(14, 30),
BackgroundTransparency = 1,
ZIndex = 5,
}, card)
local layout = make("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal,
Wraps = true,
Padding = UDim.new(0, 5),
SortOrder = Enum.SortOrder.LayoutOrder,
}, wrap)
local chips = {}
local function refresh()
local acc = win._getAccent()
for name, b in pairs(chips) do
local on = selected[name] == true
local c = colors[name] or acc
b.BackgroundColor3 = on and c or Color3.fromRGB(38, 42, 52)
b.BackgroundTransparency = on and 0.08 or 0.35
b.TextColor3 = on and Color3.fromRGB(16, 18, 22) or T.Sub
end
end
for i, name in ipairs(items) do
local key = tostring(name)
local b = make("TextButton", {
Size = UDim2.fromOffset(math.max(54, #key * 7 + 16), 24),
BackgroundColor3 = Color3.fromRGB(38, 42, 52),
Text = key,
Font = Enum.Font.GothamSemibold,
TextSize = 10,
BorderSizePixel = 0,
AutoButtonColor = false,
LayoutOrder = i,
ZIndex = 6,
}, wrap)
addCorner(b, 5)
chips[key] = b
table.insert(win._conns, b.Activated:Connect(function()
if o.Multi == false then
table.clear(selected)
selected[key] = true
else
selected[key] = not (selected[key] == true)
end
refresh()
if o.Callback then task.spawn(o.Callback, selected) end
end))
end
task.defer(function()
local h = math.max(28, layout.AbsoluteContentSize.Y)
wrap.Size = UDim2.new(1, -28, 0, h)
card.Size = UDim2.new(1, 0, 0, 38 + h)
end)
table.insert(win._themeCallbacks, refresh)
refresh()
return { Card = card, Get = function() return selected end, Refresh = refresh }
end
function tab:AddInfoCard(o)
o = o or {}
local card = makeCard(tonumber(o.Height) or 96)
local lbl = make("TextLabel", {
Size = UDim2.new(1, -24, 1, -16),
Position = UDim2.fromOffset(12, 8),
BackgroundTransparency = 1,
Text = tostring(o.Text or ""),
TextColor3 = Color3.fromRGB(214, 220, 232),
Font = Enum.Font.Code,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
TextWrapped = true,
LineHeight = 1.25,
ZIndex = 5,
}, card)
return { Card = card, Label = lbl, SetText = function(t) lbl.Text = tostring(t) end }
end
function tab:AddProgressCard(o)
o = o or {}
local card = makeCard(54)
make("TextLabel", {
Size = UDim2.new(0.55, 0, 0, 18),
Position = UDim2.fromOffset(14, 8),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Progress"),
TextColor3 = T.Text,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
}, card)
local rightLbl = make("TextLabel", {
Size = UDim2.new(0.45, -14, 0, 18),
Position = UDim2.new(0.55, 0, 0, 8),
BackgroundTransparency = 1,
Text = tostring(o.InitialText or "0%"),
TextColor3 = T.Sub,
Font = Enum.Font.GothamMedium,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Right,
ZIndex = 5,
}, card)
local bg = make("Frame", {
Size = UDim2.new(1, -28, 0, 8),
Position = UDim2.fromOffset(14, 34),
BackgroundColor3 = Color3.fromRGB(16, 18, 22),
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
ZIndex = 5,
}, card)
addCorner(bg, 4)
local fill = make("Frame", {
Size = UDim2.new(math.clamp(tonumber(o.InitialFrac) or 0, 0, 1), 0, 1, 0),
BackgroundColor3 = win._getAccent(),
BorderSizePixel = 0,
ZIndex = 6,
}, bg)
addCorner(fill, 4)
table.insert(win._themeCallbacks, function(acc) fill.BackgroundColor3 = acc end)
return {
Card = card,
Set = function(frac, text, col)
frac = math.clamp(tonumber(frac) or 0, 0, 1)
tween(fill, 0.22, { Size = UDim2.new(frac, 0, 1, 0), BackgroundColor3 = col or win._getAccent() })
if text ~= nil then rightLbl.Text = tostring(text) end
end,
}
end
function tab:AddStepBar(o)
o = o or {}
local steps = o.Steps or { "Step 1", "Step 2", "Step 3" }
local card = makeCard(56)
make("TextLabel", {
Size = UDim2.new(1, -24, 0, 16),
Position = UDim2.fromOffset(14, 6),
BackgroundTransparency = 1,
Text = tostring(o.Title or "Workflow"),
TextColor3 = T.Sub,
Font = Enum.Font.GothamMedium,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
}, card)
local row = make("Frame", {
Size = UDim2.new(1, -28, 0, 24),
Position = UDim2.fromOffset(14, 25),
BackgroundTransparency = 1,
ZIndex = 5,
}, card)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, row)
local pills = {}
local activeStep = tonumber(o.InitialStep) or 0
local gapTotal = (#steps - 1) * 6
for i, name in ipairs(steps) do
local p = make("TextLabel", {
Size = UDim2.new(1 / #steps, -math.ceil(gapTotal / #steps), 1, 0),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.94,
Text = tostring(name),
TextColor3 = T.Sub,
Font = Enum.Font.GothamSemibold,
TextSize = 10,
BorderSizePixel = 0,
ZIndex = 6,
}, row)
addCorner(p, 5)
pills[i] = p
end
local function render()
local acc = win._getAccent()
for i, p in ipairs(pills) do
local on = (activeStep == i)
p.BackgroundColor3 = on and acc or Color3.fromRGB(255, 255, 255)
p.BackgroundTransparency = on and 0.12 or 0.94
p.TextColor3 = on and Color3.new(1, 1, 1) or T.Sub
end
end
table.insert(win._themeCallbacks, render)
render()
return { Card = card, SetStep = function(idx) activeStep = tonumber(idx) or 0; render() end }
end
return tab
end
function LoganHubUI:AddSettingsTab(label, opts)
opts = opts or {}
local tab = self:AddTab({ Id = "Settings", Label = label or "Settings" })
tab:AddSection("Appearance")
tab:AddDropdown({
Title = "Accent Color",
Items = LoganHubUI.AccentPresets,
GetIndex = function() return self._accentIdx end,
SetIndex = function(i) self:SetAccent(i) end,
})
tab:AddDropdown({
Title = "Window Transparency",
Items = LoganHubUI.OpacityPresets,
GetIndex = function() return self._opacityIdx end,
SetIndex = function(i) self:SetOpacity(i) end,
})
if opts.AutoSaveUI ~= false then
tab:AddSection("Auto-Save Settings")
self._autoSaveInfo = tab:AddInfoCard({
Height = 72,
Text = "Auto-Save : Initializing...\nStatus    : Ready\nFile      : " .. tostring(self._configPath) .. "\nSaves     : 0",
})
tab:AddToggle({
Title = "Auto-Save Settings",
Desc = string.format("Automatically save changes (%.1fs debounce) and on unload/leave", self._autoSaveDelay or 1.0),
Get = function() return self._autoSave == true end,
Set = function(v) self:SetAutoSave(v) end,
})
self:_updateAutoSaveInfo()
if self._autoSave then self:StartAutoSave() end
end
if opts.AntiAfkUI ~= false then
tab:AddSection("Anti-AFK")
self._antiAfkInfo = tab:AddInfoCard({
Height = 58,
Text = "Anti-AFK  : Initializing...\nPrevented : 0\nLast      : Never",
})
tab:AddToggle({
Title = "Anti-AFK",
Desc = "Prevents Roblox's 20-minute idle kick via VirtualUser on Idled",
Get = function() return self._antiAfk == true end,
Set = function(v)
self:SetAntiAfk(v)
self:Notify({
Title = "Anti-AFK",
Content = v and "Anti-AFK enabled" or "Anti-AFK disabled",
Type = v and "success" or "warn",
})
end,
})
self:_updateAntiAfkInfo()
if self._antiAfk and not self._antiAfkConn then
self:_bindAntiAfk()
end
end
tab:AddSection("Config & Controls")
tab:AddButton({
Title = "Save Config",
Desc = "Save current settings to " .. tostring(self._configPath),
ButtonText = "Save",
Color = LoganHubUI.Tokens.Success,
Callback = function()
local ok = self:SaveConfig("manual")
self:Notify({ Title = ok and "Config Saved" or "Save Failed", Type = ok and "success" or "error" })
end,
})
tab:AddButton({
Title = "Reset Window Position",
Desc = "Re-center the window on screen",
ButtonText = "Center",
Callback = function() self:Center() end,
})
tab:AddButton({
Title = "Unload Script",
Desc = "Stops loops and closes the UI completely",
ButtonText = "Destroy",
Color = LoganHubUI.Tokens.Danger,
Callback = function() self:Destroy() end,
})
return tab
end
function LoganHubUI.ShowKeyGate(opts)
opts = opts or {}
local T = LoganHubUI.Tokens
local accent = opts.AccentColor or LoganHubUI.AccentColors[1]
local parent = getGuiParent()
local old = parent:FindFirstChild("LoganKeyGateUI")
if old then pcall(old.Destroy, old) end
local gui = make("ScreenGui", {
Name = "LoganKeyGateUI",
ResetOnSpawn = false,
IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)
local conns = {}
local done = false
local resultOk, resultRole, resultKey = false, nil, nil
local W, H = 410, 290
local wrap = make("Frame", {
Size = UDim2.fromOffset(W, H),
Position = UDim2.new(0.5, -math.floor(W / 2), 0.5, -math.floor(H / 2)),
BackgroundTransparency = 1,
}, gui)
make("ImageLabel", {
Size = UDim2.new(1, 34, 1, 34),
Position = UDim2.fromOffset(-17, -15),
BackgroundTransparency = 1,
Image = "rbxassetid://6014261993",
ImageColor3 = Color3.fromRGB(0, 0, 0),
ImageTransparency = 0.42,
ScaleType = Enum.ScaleType.Slice,
SliceCenter = Rect.new(49, 49, 450, 450),
ZIndex = 0,
}, wrap)
local card = make("Frame", {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = T.BgBase,
BackgroundTransparency = 0.08,
BorderSizePixel = 0,
Active = true,
ZIndex = 1,
}, wrap)
addCorner(card, 12)
addStroke(card, Color3.fromRGB(255, 255, 255), 0.78, 1)
make("UIGradient", {
Rotation = 90,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, T.BgGradTop),
ColorSequenceKeypoint.new(1, T.BgGradBot),
}),
}, card)
local header = make("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, ZIndex = 4 }, card)
makeDraggable(header, wrap, conns)
make("Frame", {
Size = UDim2.fromOffset(4, 20),
Position = UDim2.fromOffset(18, 15),
BackgroundColor3 = accent,
BorderSizePixel = 0,
ZIndex = 5,
}, header)
local discordUrl = resolveDiscordUrl(opts)
make("TextLabel", {
Size = UDim2.new(1, discordUrl ~= "" and -150 or -76, 1, 0),
Position = UDim2.fromOffset(30, 0),
BackgroundTransparency = 1,
RichText = true,
Text = tostring(opts.Title or "Script") .. '  <font color="#9BA2B0">Key System</font>',
TextColor3 = T.TextStrong,
Font = Enum.Font.GothamBold,
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
}, header)
local closeBtn = make("TextButton", {
Size = UDim2.fromOffset(30, 30),
Position = UDim2.new(1, -38, 0.5, -15),
BackgroundTransparency = 1,
Text = "X",
TextColor3 = T.Sub,
Font = Enum.Font.GothamBold,
TextSize = 12,
ZIndex = 6,
}, header)
local setStatusRef
makeDiscordBtn(header, UDim2.new(1, -114, 0.5, -12), conns, discordUrl, function(copied, url)
if setStatusRef then
setStatusRef(copied and ("Copied Discord: " .. url) or ("Discord: " .. url), copied and T.Success or T.Info)
end
end)
make("Frame", {
Size = UDim2.new(1, -36, 0, 1),
Position = UDim2.fromOffset(18, 46),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.90,
BorderSizePixel = 0,
ZIndex = 4,
}, card)
make("TextLabel", {
Size = UDim2.new(1, -36, 0, 34),
Position = UDim2.fromOffset(18, 58),
BackgroundTransparency = 1,
Text = tostring(opts.Subtitle or "Complete the link checkpoint to get your daily key."),
TextColor3 = T.Sub,
Font = Enum.Font.Gotham,
TextSize = 11,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 5,
}, card)
local keyBox = make("TextBox", {
Size = UDim2.new(1, -36, 0, 40),
Position = UDim2.fromOffset(18, 102),
BackgroundColor3 = T.InputBg,
BackgroundTransparency = 0.15,
PlaceholderText = tostring(opts.Placeholder or "LOGAN-XXXX-XXXX-XXXX"),
PlaceholderColor3 = T.Muted,
Text = tostring(opts.InitialKey or ""),
TextColor3 = T.TextStrong,
Font = Enum.Font.Code,
TextSize = 13,
ClearTextOnFocus = false,
BorderSizePixel = 0,
ZIndex = 5,
}, card)
addCorner(keyBox, 8)
local boxStroke = addStroke(keyBox, Color3.fromRGB(255, 255, 255), 0.80, 1)
local statusLbl = make("TextLabel", {
Size = UDim2.new(1, -36, 0, 22),
Position = UDim2.fromOffset(18, 148),
BackgroundTransparency = 1,
Text = tostring(opts.StatusText or "Waiting for key..."),
TextColor3 = T.Muted,
Font = Enum.Font.GothamMedium,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 5,
}, card)
local getKeyBtn = make("TextButton", {
Size = UDim2.new(0.5, -23, 0, 38),
Position = UDim2.fromOffset(18, 182),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.88,
Text = "Copy Get-Key Link",
TextColor3 = T.TextStrong,
Font = Enum.Font.GothamSemibold,
TextSize = 12,
BorderSizePixel = 0,
AutoButtonColor = false,
ZIndex = 5,
}, card)
addCorner(getKeyBtn, 8)
addStroke(getKeyBtn, Color3.fromRGB(255, 255, 255), 0.82, 1)
local verifyBtn = make("TextButton", {
Size = UDim2.new(0.5, -23, 0, 38),
Position = UDim2.new(0.5, 5, 0, 182),
BackgroundColor3 = accent,
BackgroundTransparency = 0.08,
Text = "Verify Key",
TextColor3 = Color3.new(1, 1, 1),
Font = Enum.Font.GothamBold,
TextSize = 12,
BorderSizePixel = 0,
AutoButtonColor = false,
ZIndex = 5,
}, card)
addCorner(verifyBtn, 8)
local footerLbl = make("TextLabel", {
Size = UDim2.new(1, -36, 0, 32),
Position = UDim2.fromOffset(18, 236),
BackgroundTransparency = 1,
Text = tostring(opts.Footer or "Daily key resets every day at 00:00 (GMT+7)"),
TextColor3 = T.Muted,
Font = Enum.Font.Gotham,
TextSize = 10,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
ZIndex = 5,
}, card)
local _ = footerLbl
local function setStatus(msg, col)
statusLbl.Text = tostring(msg)
statusLbl.TextColor3 = col or T.Muted
if col then
tween(boxStroke, 0.16, { Color = col, Transparency = 0.35 })
end
end
setStatusRef = setStatus
local function cleanup()
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
pcall(gui.Destroy, gui)
end
local checking = false
local function doVerify(rawKey)
if checking or done then return end
local k = tostring(rawKey or ""):gsub("^%s+", ""):gsub("%s+$", "")
if k == "" then
setStatus("Please enter a key first!", T.Warning)
return
end
checking = true
verifyBtn.Text = "Checking..."
setStatus("Verifying key...", T.Info)
local ok, role, msg = false, nil, "Invalid key"
if type(opts.OnVerify) == "function" then
local pOk, r1, r2, r3 = pcall(opts.OnVerify, k)
if pOk then ok, role, msg = r1, r2, r3 else msg = tostring(r1) end
end
checking = false
verifyBtn.Text = "Verify Key"
if ok then
setStatus(msg or ("Verified (" .. tostring(role or "OK") .. ")!"), T.Success)
resultOk, resultRole, resultKey = true, role, k
task.wait(0.45)
done = true
else
setStatus(msg or "Invalid or expired key!", T.Danger)
end
end
table.insert(conns, getKeyBtn.Activated:Connect(function()
local url = (type(opts.GetKeyURL) == "function") and opts.GetKeyURL() or tostring(opts.GetKeyURL or "")
if url ~= "" then
local copied = copyText(url)
setStatus(copied and "Copied get-key link! Open it in your browser." or ("Link: " .. url), T.Success)
else
setStatus("GetKeyURL is not configured!", T.Warning)
end
end))
table.insert(conns, verifyBtn.Activated:Connect(function()
doVerify(keyBox.Text)
end))
table.insert(conns, keyBox.FocusLost:Connect(function(enter)
if enter then doVerify(keyBox.Text) end
end))
table.insert(conns, closeBtn.Activated:Connect(function()
done = true
end))
if opts.AutoVerifyInitial and opts.InitialKey and opts.InitialKey ~= "" then
task.spawn(function() doVerify(opts.InitialKey) end)
end
while not done do
task.wait(0.08)
end
cleanup()
return resultOk, resultRole, resultKey
end
return LoganHubUI