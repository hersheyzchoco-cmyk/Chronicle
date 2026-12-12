if not game:IsLoaded() then
    game.Loaded:Wait()
end

local INVITE = "https://discord.gg/DHeCNzTypH"
local INVITE_CODE = "discord.gg/DHeCNzTypH"
local API = "https://discord.com/api/v10/invites/DHeCNzTypH?with_counts=true"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

-- Discord dark palette
local BG        = Color3.fromRGB(49, 51, 56)
local BG_HOVER  = Color3.fromRGB(60, 63, 68)
local DIVIDER   = Color3.fromRGB(63, 65, 71)
local HEADER    = Color3.fromRGB(181, 186, 193)
local TEXT      = Color3.fromRGB(242, 243, 245)
local MUTED     = Color3.fromRGB(148, 155, 164)
local GREEN     = Color3.fromRGB(36, 128, 70)
local GREEN_HOV = Color3.fromRGB(26, 99, 52)

local function container()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    if ok and core then return core end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local parent = container()
for _, child in ipairs(parent:GetChildren()) do
    if child.Name == "ChronicleGate" then child:Destroy() end
end

local function make(class, props, holder)
    local inst = Instance.new(class)
    for key, value in pairs(props or {}) do
        inst[key] = value
    end
    if holder then inst.Parent = holder end
    return inst
end

local gui = make("ScreenGui", {
    Name = "ChronicleGate",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 12000,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
if not pcall(function() gui.Parent = parent end) then
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local dim = make("Frame", {
    Name = "Dim",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = true,
}, gui)

local card = make("Frame", {
    Name = "Card",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(420, 216),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true,
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
make("UIStroke", { Color = Color3.fromRGB(30, 31, 34), Thickness = 1 }, card)
local cardScale = make("UIScale", { Scale = 0.97 }, card)

local header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = true,
}, card)

make("TextLabel", {
    Name = "Invite",
    Position = UDim2.fromOffset(20, 0),
    Size = UDim2.new(1, -70, 1, 0),
    BackgroundTransparency = 1,
    Text = "Join Discord for script",
    TextColor3 = HEADER,
    TextSize = 14,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local close = make("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 12),
    Size = UDim2.fromOffset(24, 24),
    BackgroundTransparency = 1,
    Text = "×",
    TextColor3 = HEADER,
    TextSize = 20,
    Font = Enum.Font.Gotham,
    AutoButtonColor = false,
}, header)

make("Frame", {
    Name = "Divider",
    Position = UDim2.fromOffset(0, 47),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = DIVIDER,
    BorderSizePixel = 0,
}, card)

-- Server icon: the real Chronicle icon, same asset the in-game window uses
local icon = make("ImageLabel", {
    Name = "ServerIcon",
    Position = UDim2.fromOffset(16, 60),
    Size = UDim2.fromOffset(108, 108),
    BackgroundTransparency = 1,
    Image = "rbxassetid://71565365139830",
    ScaleType = Enum.ScaleType.Fit,
}, card)

make("TextLabel", {
    Name = "ServerName",
    Position = UDim2.fromOffset(134, 64),
    Size = UDim2.new(1, -154, 0, 24),
    BackgroundTransparency = 1,
    Text = "Chronicle",
    TextColor3 = TEXT,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, card)

local onlineDot = make("Frame", {
    Name = "OnlineDot",
    Position = UDim2.fromOffset(134, 98),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = Color3.fromRGB(35, 165, 90),
    BorderSizePixel = 0,
    Visible = false,
}, card)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, onlineDot)

local onlineLabel = make("TextLabel", {
    Name = "Online",
    Position = UDim2.fromOffset(146, 91),
    Size = UDim2.fromOffset(104, 20),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = MUTED,
    TextSize = 13,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
}, card)

local memberDot = make("Frame", {
    Name = "MemberDot",
    Position = UDim2.fromOffset(254, 98),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = Color3.fromRGB(128, 132, 142),
    BorderSizePixel = 0,
    Visible = false,
}, card)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, memberDot)

local memberLabel = make("TextLabel", {
    Name = "Members",
    Position = UDim2.fromOffset(266, 91),
    Size = UDim2.fromOffset(150, 20),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = MUTED,
    TextSize = 13,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
}, card)

local join = make("TextButton", {
    Name = "Join",
    Position = UDim2.fromOffset(268, 158),
    Size = UDim2.fromOffset(132, 38),
    BackgroundColor3 = GREEN,
    BorderSizePixel = 0,
    Text = "Join Server",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = false,
}, card)
make("UICorner", { CornerRadius = UDim.new(0, 3) }, join)

local copy = make("TextButton", {
    Name = "Copy",
    Position = UDim2.fromOffset(184, 158),
    Size = UDim2.fromOffset(76, 38),
    BackgroundTransparency = 1,
    Text = "Copy invite",
    TextColor3 = HEADER,
    TextSize = 13,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = false,
}, card)

local footer = make("TextButton", {
    Name = "Footer",
    Position = UDim2.fromOffset(20, 172),
    Size = UDim2.fromOffset(156, 18),
    BackgroundTransparency = 1,
    Text = INVITE_CODE,
    TextColor3 = MUTED,
    TextSize = 12,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    AutoButtonColor = false,
}, card)

local toastToken = 0
local function toast(text, color)
    toastToken += 1
    local token = toastToken
    -- The notice is wider and larger than the invite code, so give it the space
    -- the Copy button occupies and hide that button until the notice clears.
    if text ~= INVITE_CODE then
        copy.Visible = false
        footer.Size = UDim2.fromOffset(244, 18)
        footer.TextSize = 13
    end
    footer.Text = text
    footer.TextColor3 = color or MUTED
    task.delay(2.6, function()
        if token == toastToken and footer.Parent then
            footer.Text = INVITE_CODE
            footer.TextColor3 = MUTED
            footer.Size = UDim2.fromOffset(156, 18)
            footer.TextSize = 12
            copy.Visible = true
        end
    end)
end

local function copyInvite()
    local fn = setclipboard or toclipboard
    local ok = false
    if type(fn) == "function" then
        ok = pcall(fn, INVITE)
    end
    if ok then
        toast("Invite copied — paste in your browser.", Color3.fromRGB(126, 224, 163))
    else
        toast(INVITE_CODE, TEXT)
    end
end

local function hoverText(button)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.1), { TextColor3 = TEXT }):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.1), { TextColor3 = HEADER }):Play()
    end)
end
hoverText(close)
hoverText(copy)

join.MouseEnter:Connect(function()
    TweenService:Create(join, TweenInfo.new(0.1), { BackgroundColor3 = GREEN_HOV }):Play()
end)
join.MouseLeave:Connect(function()
    TweenService:Create(join, TweenInfo.new(0.1), { BackgroundColor3 = GREEN }):Play()
end)

join.MouseButton1Click:Connect(copyInvite)
copy.MouseButton1Click:Connect(copyInvite)
footer.MouseButton1Click:Connect(copyInvite)
footer.Active = true

-- Live counts make the card feel like the real invite. If the request fails,
-- the counts stay hidden and the card still works.
task.spawn(function()
    local ok, body = pcall(function() return game:HttpGet(API) end)
    if not ok or type(body) ~= "string" then return end
    local okDecode, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not okDecode or type(data) ~= "table" then return end

    local function commas(n)
        local s = tostring(math.floor(tonumber(n) or 0))
        local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        return (out:gsub("^,", ""))
    end

    local members = tonumber(data.approximate_member_count)
    local online = tonumber(data.approximate_presence_count)
    if not members and not online then return end

    if online and online > 0 then
        onlineLabel.Text = commas(online) .. " Online"
        onlineLabel.Visible = true
        onlineDot.Visible = true
    end
    if members and members > 0 then
        memberLabel.Text = commas(members) .. " Members"
        memberLabel.Visible = true
        memberDot.Visible = true
        memberLabel.Position = UDim2.fromOffset(232, 91)
    end
    if online and members then
        memberDot.Position = UDim2.fromOffset(
            146 + math.max(#onlineLabel.Text * 7 + 14, 86), 98
        )
        memberLabel.Position = memberDot.Position + UDim2.fromOffset(12, -7)
    end

    local guild = data.guild
    if type(guild) == "table" and type(guild.name) == "string" then
        local clean = guild.name:gsub("[^\32-\126]", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if clean ~= "" then
            local nameLabel = card:FindFirstChild("ServerName")
            if nameLabel then nameLabel.Text = clean end
        end
    end
end)

local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = card.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if not dragging or not dragStart or not card.Parent then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        card.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        dragStart = nil
    end
end)

local closing = false
local function closeGate()
    if closing then return end
    closing = true
    TweenService:Create(cardScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.97 }):Play()
    TweenService:Create(dim, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
    task.delay(0.16, function()
        if gui then gui:Destroy() end
    end)
end
close.MouseButton1Click:Connect(closeGate)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Escape and gui.Parent then
        closeGate()
    end
end)

TweenService:Create(dim, TweenInfo.new(0.18), { BackgroundTransparency = 0.45 }):Play()
TweenService:Create(cardScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
