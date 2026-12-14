-- ==========================================
-- CONFIGURATION (EDIT THIS SECTION)
-- ==========================================
local HubConfig = {
    HubName = "AETHER HUB",
    KeySystemEnabled = true,
    ValidKey = "AETHER-.", -- Change this to whatever key you want
    DiscordLink = "https://discord.gg/bQwaZ3ZUU", -- Put your Discord link here
    SaveFileName = "AetherHub_SavedKey.txt"
}
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local pGui = gethui and gethui() or LP:WaitForChild("PlayerGui")
if pGui:FindFirstChild("ModernCustomHub") then pGui.ModernCustomHub:Destroy() end

local theme = {
    Bg = Color3.fromRGB(15, 16, 22),
    Sidebar = Color3.fromRGB(20, 22, 30),
    Card = Color3.fromRGB(26, 29, 40),
    Accent = Color3.fromRGB(115, 95, 255),
    Text = Color3.fromRGB(240, 242, 248),
    Muted = Color3.fromRGB(145, 150, 170),
    Stroke = Color3.fromRGB(45, 48, 65)
}

local gui = Instance.new("ScreenGui", pGui)
gui.Name = "ModernCustomHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

-- Helper for smooth dragging
local function makeDraggable(frame)
    local dragging, dragInput, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ==========================================
-- MAIN HUB LOADER FUNCTION
-- ==========================================
local function loadMainHub()
    local cfg = {
        aimEnabled = false,
        aimTeamCheck = true,
        aimWallCheck = true,
        showFOV = false,
        rainbowFOV = false,
        aimPart = "Head",
        aimFOV = 150,
        aimSmooth = 0.25,
        espEnabled = false,
        espNames = false,
        espHealth = true,
        espTeamCheck = true,
        speed = 16,
        infJump = false,
        toggleKey = Enum.KeyCode.RightShift
    }

    local accentObjects = {}
    local activeToggles = {}

    local function registerAccent(obj, prop)
        table.insert(accentObjects, {obj = obj, prop = prop})
        obj[prop] = theme.Accent
    end

    local function setAccentColor(newColor)
        theme.Accent = newColor
        for _, item in ipairs(accentObjects) do
            if item.obj and item.obj.Parent then
                item.obj[item.prop] = newColor
            end
        end
        for _, t in ipairs(activeToggles) do
            if cfg[t.key] and t.pill and t.pill.Parent then
                t.pill.BackgroundColor3 = newColor
            end
        end
    end

    -- FOV Circle
    local fovCircle = Instance.new("Frame", gui)
    fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    fovCircle.Position = UDim2.fromScale(0.5, 0.5)
    fovCircle.Size = UDim2.fromOffset(cfg.aimFOV * 2, cfg.aimFOV * 2)
    fovCircle.BackgroundTransparency = 1
    fovCircle.Visible = false
    Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
    local fovStroke = Instance.new("UIStroke", fovCircle)
    fovStroke.Thickness = 1.5
    fovStroke.Transparency = 0.25
    registerAccent(fovStroke, "Color")

    -- Floating Mobile Toggle Button
    local mobileBtn = Instance.new("TextButton", gui)
    mobileBtn.Size = UDim2.fromOffset(42, 42)
    mobileBtn.Position = UDim2.new(0, 18, 0.5, -21)
    mobileBtn.BackgroundColor3 = theme.Sidebar
    mobileBtn.Text = "AH"
    mobileBtn.TextColor3 = theme.Text
    mobileBtn.Font = Enum.Font.GothamBlack
    mobileBtn.TextSize = 14
    Instance.new("UICorner", mobileBtn).CornerRadius = UDim.new(1, 0)
    local mobStroke = Instance.new("UIStroke", mobileBtn)
    mobStroke.Thickness = 1.8
    registerAccent(mobStroke, "Color")
    makeDraggable(mobileBtn)

    -- Main Window
    local main = Instance.new("Frame", gui)
    main.Size = UDim2.fromOffset(490, 330)
    main.Position = UDim2.new(0.5, -245, 0.5, -165)
    main.BackgroundColor3 = theme.Bg
    main.ClipsDescendants = true
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
    local mainStroke = Instance.new("UIStroke", main)
    mainStroke.Color = theme.Stroke
    mainStroke.Thickness = 1.2
    makeDraggable(main)

    mobileBtn.MouseButton1Click:Connect(function()
        main.Visible = not main.Visible
    end)

    -- Sidebar
    local sidebar = Instance.new("Frame", main)
    sidebar.Size = UDim2.new(0, 134, 1, 0)
    sidebar.BackgroundColor3 = theme.Sidebar
    sidebar.BorderSizePixel = 0

    local title = Instance.new("TextLabel", sidebar)
    title.Size = UDim2.new(1, -20, 0, 26)
    title.Position = UDim2.fromOffset(14, 14)
    title.BackgroundTransparency = 1
    title.Text = HubConfig.HubName
    title.TextColor3 = theme.Text
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left

    local sub = Instance.new("TextLabel", sidebar)
    sub.Size = UDim2.new(1, -20, 0, 16)
    sub.Position = UDim2.fromOffset(14, 36)
    sub.BackgroundTransparency = 1
    sub.Text = "Tap AH or RightShift"
    sub.TextColor3 = theme.Muted
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left

    local navContainer = Instance.new("Frame", sidebar)
    navContainer.Size = UDim2.new(1, -16, 1, -70)
    navContainer.Position = UDim2.fromOffset(8, 62)
    navContainer.BackgroundTransparency = 1
    Instance.new("UIListLayout", navContainer).Padding = UDim.new(0, 6)

    local contentArea = Instance.new("Frame", main)
    contentArea.Size = UDim2.new(1, -146, 1, -20)
    contentArea.Position = UDim2.fromOffset(140, 10)
    contentArea.BackgroundTransparency = 1

    -- UI Builders
    local pages, navBtns = {}, {}

    local function makeTab(name)
        local btn = Instance.new("TextButton", navContainer)
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = theme.Sidebar
        btn.Text = "   " .. name
        btn.TextColor3 = theme.Muted
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.AutoButtonColor = false
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

        local indicator = Instance.new("Frame", btn)
        indicator.Size = UDim2.new(0, 3, 0, 16)
        indicator.Position = UDim2.new(0, 4, 0.5, -8)
        indicator.Visible = false
        Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)
        registerAccent(indicator, "BackgroundColor3")

        local page = Instance.new("ScrollingFrame", contentArea)
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.ScrollBarThickness = 2
        page.ScrollBarImageColor3 = theme.Stroke
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.CanvasSize = UDim2.new()
        page.Visible = false
        local layout = Instance.new("UIListLayout", page)
        layout.Padding = UDim.new(0, 8)
        local pad = Instance.new("UIPadding", page)
        pad.PaddingRight = UDim.new(0, 6)
        pad.PaddingTop = UDim.new(0, 2)

        btn.MouseButton1Click:Connect(function()
            for _, p in ipairs(pages) do p.Visible = false end
            for _, b in ipairs(navBtns) do
                TweenService:Create(b.btn, TweenInfo.new(0.2), {BackgroundColor3 = theme.Sidebar, TextColor3 = theme.Muted}):Play()
                b.ind.Visible = false
            end
            page.Visible = true
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = theme.Card, TextColor3 = theme.Text}):Play()
            indicator.Visible = true
        end)

        table.insert(pages, page)
        table.insert(navBtns, {btn = btn, ind = indicator})
        if #pages == 1 then
            page.Visible = true
            btn.BackgroundColor3 = theme.Card
            btn.TextColor3 = theme.Text
            indicator.Visible = true
        end
        return page
    end

    local function addToggle(page, labelText, key)
        local card = Instance.new("TextButton", page)
        card.Size = UDim2.new(1, 0, 0, 38)
        card.BackgroundColor3 = theme.Card
        card.Text = ""
        card.AutoButtonColor = false
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
        local st = Instance.new("UIStroke", card)
        st.Color = theme.Stroke
        st.Thickness = 1

        local lbl = Instance.new("TextLabel", card)
        lbl.Size = UDim2.new(1, -60, 1, 0)
        lbl.Position = UDim2.fromOffset(12, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = theme.Text
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local pill = Instance.new("Frame", card)
        pill.Size = UDim2.fromOffset(38, 20)
        pill.Position = UDim2.new(1, -48, 0.5, -10)
        pill.BackgroundColor3 = cfg[key] and theme.Accent or Color3.fromRGB(45, 48, 62)
Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
local knob = Instance.new("Frame", pill)
knob.Size = UDim2.fromOffset(14, 14)
knob.Position = cfg[key] and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
table.insert(activeToggles, {key = key, pill = pill})
card.MouseButton1Click:Connect(function()
cfg[key] = not cfg[key]
local goalPos = cfg[key] and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
local goalCol = cfg[key] and theme.Accent or Color3.fromRGB(45, 48, 62)
TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {Position = goalPos}):Play()
TweenService:Create(pill, TweenInfo.new(0.18), {BackgroundColor3 = goalCol}):Play()
end)
end
local function addSlider(page, labelText, key, minVal, maxVal, decimals)
local card = Instance.new("Frame", page)
card.Size = UDim2.new(1, 0, 0, 50)
card.BackgroundColor3 = theme.Card
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
local st = Instance.new("UIStroke", card)
st.Color = theme.Stroke
st.Thickness = 1
local lbl = Instance.new("TextLabel", card)
lbl.Size = UDim2.new(0.7, 0, 0, 22)
lbl.Position = UDim2.fromOffset(12, 4)
lbl.BackgroundTransparency = 1
lbl.Text = labelText
lbl.TextColor3 = theme.Text
lbl.Font = Enum.Font.GothamMedium
lbl.TextSize = 12
lbl.TextXAlignment = Enum.TextXAlignment.Left
local valLbl = Instance.new("TextLabel", card)
valLbl.Size = UDim2.new(0.3, -12, 0, 22)
valLbl.Position = UDim2.new(0.7, 0, 0, 4)
valLbl.BackgroundTransparency = 1
valLbl.Text = tostring(cfg[key])
valLbl.Font = Enum.Font.GothamBold
valLbl.TextSize = 12
valLbl.TextXAlignment = Enum.TextXAlignment.Right
registerAccent(valLbl, "TextColor3")
local track = Instance.new("TextButton", card)
track.Size = UDim2.new(1, -24, 0, 6)
track.Position = UDim2.fromOffset(12, 34)
track.BackgroundColor3 = Color3.fromRGB(45, 48, 62)
track.Text = ""
track.AutoButtonColor = false
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
local initPct = math.clamp((cfg[key] - minVal) / (maxVal - minVal), 0, 1)
local fill = Instance.new("Frame", track)
fill.Size = UDim2.fromScale(initPct, 1)
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
registerAccent(fill, "BackgroundColor3")
local sliding = false
local function updateSlide(input)
local pct = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
fill.Size = UDim2.fromScale(pct, 1)
local raw = minVal + (maxVal - minVal) * pct
local mult = 10 ^ (decimals or 0)
local val = math.floor(raw * mult + 0.5) / mult
cfg[key] = val
valLbl.Text = tostring(val)
end
track.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
sliding = true
updateSlide(input)
end
end)
UIS.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
sliding = false
end
end)
UIS.InputChanged:Connect(function(input)
if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
updateSlide(input)
end
end)
end
local function addCycle(page, labelText, key, options)
local idx = 1
local card = Instance.new("TextButton", page)
card.Size = UDim2.new(1, 0, 0, 38)
card.BackgroundColor3 = theme.Card
card.Text = ""
card.AutoButtonColor = false
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
local st = Instance.new("UIStroke", card)
st.Color = theme.Stroke
st.Thickness = 1
local lbl = Instance.new("TextLabel", card)
lbl.Size = UDim2.new(0.55, 0, 1, 0)
lbl.Position = UDim2.fromOffset(12, 0)
lbl.BackgroundTransparency = 1
lbl.Text = labelText
lbl.TextColor3 = theme.Text
lbl.Font = Enum.Font.GothamMedium
lbl.TextSize = 12
lbl.TextXAlignment = Enum.TextXAlignment.Left
local valLbl = Instance.new("TextLabel", card)
valLbl.Size = UDim2.new(0.45, -12, 1, 0)
valLbl.Position = UDim2.fromScale(0.55, 0)
valLbl.BackgroundTransparency = 1
valLbl.Text = tostring(cfg[key])
valLbl.Font = Enum.Font.GothamBold
valLbl.TextSize = 12
valLbl.TextXAlignment = Enum.TextXAlignment.Right
registerAccent(valLbl, "TextColor3")
card.MouseButton1Click:Connect(function()
idx = (idx % #options) + 1
cfg[key] = options[idx]
valLbl.Text = tostring(cfg[key])
end)
end
local function addButton(page, labelText, customColor, callback)
local btn = Instance.new("TextButton", page)
btn.Size = UDim2.new(1, 0, 0, 38)
btn.Text = labelText
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 12
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
if customColor then
btn.BackgroundColor3 = customColor
else
registerAccent(btn, "BackgroundColor3")
end
btn.MouseButton1Click:Connect(callback)
end
-- ==========================================
-- POPULATE TABS
-- ==========================================
local aimTab = makeTab("Aimbot")
local espTab = makeTab("Visuals")
local miscTab = makeTab("Player")
local settingsTab = makeTab("Settings")
-- Aimbot Tab
addToggle(aimTab, "Enable Aimbot (Hold Right-Click)", "aimEnabled")
addToggle(aimTab, "Wall Check (Visible Only)", "aimWallCheck")
addToggle(aimTab, "Team Check", "aimTeamCheck")
addToggle(aimTab, "Show FOV Circle", "showFOV")
addToggle(aimTab, "Rainbow FOV Circle", "rainbowFOV")
addCycle(aimTab, "Target Part", "aimPart", {"Head", "HumanoidRootPart"})
addSlider(aimTab, "FOV Radius", "aimFOV", 40, 450, 0)
addSlider(aimTab, "Smoothness (1 = Instant)", "aimSmooth", 0.05, 1, 2)
-- Visuals Tab
addToggle(espTab, "Player Highlight ESP", "espEnabled")
addToggle(espTab, "Name & Distance Tags", "espNames")
addToggle(espTab, "Show Health in Tag", "espHealth")
addToggle(espTab, "Team Check", "espTeamCheck")
-- Player Tab
addSlider(miscTab, "WalkSpeed", "speed", 16, 120, 0)
addToggle(miscTab, "Infinite Jump", "infJump")
-- Prison Life Tab (Auto-loads in Prison Life)
if game.PlaceId == 155615604 then
local prisonTab = makeTab("Prison Life")
addButton(prisonTab, "Grab All Armory Guns", nil, function()
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if not hrp then return end
local oldPos = hrp.CFrame
local targets = {"Remington 870", "AK-47", "M9"}
for _, obj in ipairs(workspace:GetDescendants()) do
if table.find(targets, obj.Name) and obj:FindFirstChild("ITEMPICKUP") then
hrp.CFrame = obj.ITEMPICKUP.CFrame
task.wait(0.15)
if workspace:FindFirstChild("Remote") and workspace.Remote:FindFirstChild("ItemHandler") then
workspace.Remote.ItemHandler:InvokeServer(obj.ITEMPICKUP)
end
end
end
hrp.CFrame = oldPos
end)
end
-- Settings Tab (Theme Color Picker + Keybind + Unload)
local colorCard = Instance.new("Frame", settingsTab)
colorCard.Size = UDim2.new(1, 0, 0, 68)
colorCard.BackgroundColor3 = theme.Card
Instance.new("UICorner", colorCard).CornerRadius = UDim.new(0, 8)
local cStroke = Instance.new("UIStroke", colorCard)
cStroke.Color = theme.Stroke
cStroke.Thickness = 1
local cLbl = Instance.new("TextLabel", colorCard)
cLbl.Size = UDim2.new(1, -24, 0, 24)
cLbl.Position = UDim2.fromOffset(12, 4)
cLbl.BackgroundTransparency = 1
cLbl.Text = "Theme Accent Color"
cLbl.TextColor3 = theme.Text
cLbl.Font = Enum.Font.GothamMedium
cLbl.TextSize = 12
cLbl.TextXAlignment = Enum.TextXAlignment.Left
local swatchRow = Instance.new("Frame", colorCard)
swatchRow.Size = UDim2.new(1, -24, 0, 26)
swatchRow.Position = UDim2.fromOffset(12, 32)
swatchRow.BackgroundTransparency = 1
local swLayout = Instance.new("UIListLayout", swatchRow)
swLayout.FillDirection = Enum.FillDirection.Horizontal
swLayout.Padding = UDim.new(0, 10)
local presets = {
Color3.fromRGB(115, 95, 255),  -- Indigo
Color3.fromRGB(235, 65, 85),   -- Crimson
Color3.fromRGB(45, 195, 115),  -- Emerald
Color3.fromRGB(45, 175, 245),  -- Cyan
Color3.fromRGB(240, 145, 45)   -- Amber
}
for _, col in ipairs(presets) do
local sw = Instance.new("TextButton", swatchRow)
sw.Size = UDim2.fromOffset(26, 26)
sw.BackgroundColor3 = col
sw.Text = ""
Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)
sw.MouseButton1Click:Connect(function()
setAccentColor(col)
end)
end
addButton(settingsTab, "Copy Discord Invite", nil, function()
if setclipboard then setclipboard(HubConfig.DiscordLink) end
end)
-- Loops & Connections
local connections = {}
table.insert(connections, UIS.InputBegan:Connect(function(input, gpe)
if not gpe and input.KeyCode == cfg.toggleKey then
main.Visible = not main.Visible
end
end))
table.insert(connections, UIS.JumpRequest:Connect(function()
if cfg.infJump and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
LP.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
end
end))
local function isVisible(targetPart)
if not cfg.aimWallCheck then return true end
local origin = Cam.CFrame.Position
local direction = targetPart.Position - origin
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = {LP.Character, targetPart.Parent}
local result = workspace:Raycast(origin, direction, params)
return result == nil
end
local function getClosestTarget()
local bestTarget, shortestDist = nil, cfg.aimFOV
local screenCenter = Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y / 2)
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LP and p.Character then
if cfg.aimTeamCheck and p.Team and LP.Team and p.Team == LP.Team then continue end
local part = p.Character:FindFirstChild(cfg.aimPart)
local hum = p.Character:FindFirstChildOfClass("Humanoid")
if part and hum and hum.Health > 0 and isVisible(part) then
local screenPos, onScreen = Cam:WorldToViewportPoint(part.Position)
if onScreen then
local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
if dist < shortestDist then
bestTarget = part
shortestDist = dist
end
end
end
end
end
return bestTarget
end
table.insert(connections, RunService.RenderStepped:Connect(function()
fovCircle.Visible = cfg.showFOV
fovCircle.Size = UDim2.fromOffset(cfg.aimFOV * 2, cfg.aimFOV * 2)
if cfg.rainbowFOV then
fovStroke.Color = Color3.fromHSV((tick() % 5) / 5, 0.85, 1)
else
fovStroke.Color = theme.Accent
end
if cfg.aimEnabled and (UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or UIS.TouchEnabled) then
local target = getClosestTarget()
if target then
Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, target.Position), cfg.aimSmooth)
end
end
local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LP and p.Character then
local sameTeam = cfg.espTeamCheck and p.Team and LP.Team and p.Team == LP.Team
local head = p.Character:FindFirstChild("Head")
local hum = p.Character:FindFirstChildOfClass("Humanoid")
local hl = p.Character:FindFirstChild("CustomHubESP")
if cfg.espEnabled and not sameTeam then
if not hl then
hl = Instance.new("Highlight", p.Character)
hl.Name = "CustomHubESP"
hl.FillTransparency = 0.5
end
hl.FillColor = p.Team and p.TeamColor.Color or Color3.fromRGB(255, 60, 60)
elseif hl then
hl:Destroy()
end
local tag = head and head:FindFirstChild("CustomHubTag")
if cfg.espNames and head and not sameTeam then
if not tag then
tag = Instance.new("BillboardGui", head)
tag.Name = "CustomHubTag"
tag.Size = UDim2.fromOffset(180, 32)
tag.StudsOffset = Vector3.new(0, 2.6, 0)
tag.AlwaysOnTop = true
local lbl = Instance.new("TextLabel", tag)
lbl.Name = "Info"
lbl.Size = UDim2.fromScale(1, 1)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 12
lbl.TextStrokeTransparency = 0.4
end
local distStr = myRoot and string.format(" [%dm]", math.floor((myRoot.Position - head.Position).Magnitude)) or ""
local hpStr = (cfg.espHealth and hum) and string.format(" | %d HP", math.floor(hum.Health)) or ""
tag.Info.Text = p.Name .. distStr .. hpStr
tag.Info.TextColor3 = p.Team and p.TeamColor.Color or Color3.new(1, 1, 1)
elseif tag then
tag:Destroy()
end
end
end
local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if hum and cfg.speed ~= 16 then
hum.WalkSpeed = cfg.speed
end
end))
-- Unload Button
addButton(settingsTab, "Unload & Destroy Hub", Color3.fromRGB(200, 55, 70), function()
for _, c in ipairs(connections) do c:Disconnect() end
for _, p in ipairs(Players:GetPlayers()) do
if p.Character then
if p.Character:FindFirstChild("CustomHubESP") then p.Character.CustomHubESP:Destroy() end
local h = p.Character:FindFirstChild("Head")
if h and h:FindFirstChild("CustomHubTag") then h.CustomHubTag:Destroy() end
end
end
gui:Destroy()
end)
end
-- ==========================================
-- KEY SYSTEM GATE
-- ==========================================
local savedKey = (isfile and readfile and isfile(HubConfig.SaveFileName)) and readfile(HubConfig.SaveFileName) or ""
if not HubConfig.KeySystemEnabled or savedKey == HubConfig.ValidKey then
loadMainHub()
else
local keyFrame = Instance.new("Frame", gui)
keyFrame.Size = UDim2.fromOffset(340, 210)
keyFrame.Position = UDim2.new(0.5, -170, 0.5, -105)
keyFrame.BackgroundColor3 = theme.Bg
Instance.new("UICorner", keyFrame).CornerRadius = UDim.new(0, 12)
local kStroke = Instance.new("UIStroke", keyFrame)
kStroke.Color = theme.Stroke
kStroke.Thickness = 1.2
makeDraggable(keyFrame)
local kTitle = Instance.new("TextLabel", keyFrame)
kTitle.Size = UDim2.new(1, -32, 0, 28)
kTitle.Position = UDim2.fromOffset(16, 14)
kTitle.BackgroundTransparency = 1
kTitle.Text = HubConfig.HubName .. " — Key System"
kTitle.TextColor3 = theme.Text
kTitle.Font = Enum.Font.GothamBlack
kTitle.TextSize = 15
kTitle.TextXAlignment = Enum.TextXAlignment.Left
local kSub = Instance.new("TextLabel", keyFrame)
kSub.Size = UDim2.new(1, -32, 0, 20)
kSub.Position = UDim2.fromOffset(16, 40)
kSub.BackgroundTransparency = 1
kSub.Text = "Join our Discord to get today's access key."
kSub.TextColor3 = theme.Muted
kSub.Font = Enum.Font.Gotham
kSub.TextSize = 11
kSub.TextXAlignment = Enum.TextXAlignment.Left
local keyBox = Instance.new("TextBox", keyFrame)
keyBox.Size = UDim2.new(1, -32, 0, 38)
keyBox.Position = UDim2.fromOffset(16, 72)
keyBox.BackgroundColor3 = theme.Card
keyBox.PlaceholderText = "Paste key here..."
keyBox.PlaceholderColor3 = theme.Muted
keyBox.Text = ""
keyBox.TextColor3 = theme.Text
keyBox.Font = Enum.Font.GothamMedium
keyBox.TextSize = 12
keyBox.ClearTextOnFocus = false
Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 8)
local bStroke = Instance.new("UIStroke", keyBox)
bStroke.Color = theme.Stroke
local statusLbl = Instance.new("TextLabel", keyFrame)
statusLbl.Size = UDim2.new(1, -32, 0, 18)
statusLbl.Position = UDim2.fromOffset(16, 116)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = ""
statusLbl.TextColor3 = Color3.fromRGB(235, 75, 85)
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
local getBtn = Instance.new("TextButton", keyFrame)
getBtn.Size = UDim2.new(0.48, -18, 0, 38)
getBtn.Position = UDim2.fromOffset(16, 146)
getBtn.BackgroundColor3 = theme.Card
getBtn.Text = "Get Key (Discord)"
getBtn.TextColor3 = theme.Text
getBtn.Font = Enum.Font.GothamBold
getBtn.TextSize = 12
Instance.new("UICorner", getBtn).CornerRadius = UDim.new(0, 8)
local gStroke = Instance.new("UIStroke", getBtn)
gStroke.Color = theme.Stroke
local checkBtn = Instance.new("TextButton", keyFrame)
checkBtn.Size = UDim2.new(0.48, -18, 0, 38)
checkBtn.Position = UDim2.new(0.52, 2, 0, 146)
checkBtn.BackgroundColor3 = theme.Accent
checkBtn.Text = "Verify Key"
checkBtn.TextColor3 = Color3.new(1, 1, 1)
checkBtn.Font = Enum.Font.GothamBold
checkBtn.TextSize = 12
Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 8)
getBtn.MouseButton1Click:Connect(function()
if setclipboard then
setclipboard(HubConfig.DiscordLink)
statusLbl.TextColor3 = Color3.fromRGB(55, 200, 120)
statusLbl.Text = "Discord link copied to clipboard!"
else
statusLbl.TextColor3 = theme.Muted
statusLbl.Text = HubConfig.DiscordLink
end
end)
checkBtn.MouseButton1Click:Connect(function()
if keyBox.Text == HubConfig.ValidKey then
if writefile then writefile(HubConfig.SaveFileName, keyBox.Text) end
keyFrame:Destroy()
loadMainHub()
else
statusLbl.TextColor3 = Color3.fromRGB(235, 75, 85)
statusLbl.Text = "Invalid key! Click 'Get Key' to join Discord."
end
end)
end
