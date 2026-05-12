-- ============================================
-- Johan Admin Commands - Rebuilt UI
-- Matches panel style from reference image
-- ============================================

local prefix = ";"
local player = game.Players.LocalPlayer

local groupRanks = {
    ["Johan"] = "Owner",
    ["sigmaboy2341814"] = "Co-Owner",
    ["PlayerName2"] = "Head Admin",
    ["PlayerName3"] = "Admin",
    ["PlayerName4"] = "Moderator",
    ["PlayerName5"] = "VIP",
}

local rankLevels = {
    ["Owner"] = 100,
    ["Co-Owner"] = 90,
    ["Head Admin"] = 80,
    ["Admin"] = 70,
    ["Moderator"] = 60,
    ["VIP"] = 50,
    ["Member"] = 10,
}

local isSpectating = false
local currentSpectateTarget = nil
local originalCameraSubject = nil
local camera = workspace.CurrentCamera
local antiSitEnabled = false
local antiSitConnection = nil
local antiFlingActive = false
local antiFlingHeartbeat = nil
local flinging = false
local commandCount = 0
local logs = {}

local function getPlayerRank(plr)
    if groupRanks[plr.Name] then return groupRanks[plr.Name] end
    for name, rank in pairs(groupRanks) do
        if plr.DisplayName:lower() == name:lower() then return rank end
    end
    return "Member"
end

local function hasPermission(plr, requiredRank)
    local playerLevel = rankLevels[getPlayerRank(plr)] or 0
    local requiredLevel = rankLevels[requiredRank] or 0
    return playerLevel >= requiredLevel
end

local function findPlayer(searchName)
    local s = searchName:lower()
    for _, plr in pairs(game.Players:GetPlayers()) do
        if plr.Name:lower():sub(1, #s) == s then return plr end
        if plr.DisplayName and plr.DisplayName:lower():sub(1, #s) == s then return plr end
    end
    return nil
end

-- ============================================
-- SCREEN GUI
-- ============================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "JohanAdminGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player.PlayerGui

-- ============================================
-- PILL TITLEBAR (top center, glowing border)
-- ============================================
local pillOuter = Instance.new("Frame")
pillOuter.Size = UDim2.new(0, 420, 0, 44)
pillOuter.Position = UDim2.new(0.5, -210, 0, 8)
pillOuter.BackgroundColor3 = Color3.fromRGB(180, 80, 255)
pillOuter.BorderSizePixel = 0
pillOuter.Parent = screenGui

local pillOuterCorner = Instance.new("UICorner")
pillOuterCorner.CornerRadius = UDim.new(1, 0)
pillOuterCorner.Parent = pillOuter

local pillOuterGradient = Instance.new("UIGradient")
pillOuterGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(180, 60, 255)),
    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(100, 80, 255)),
    ColorSequenceKeypoint.new(0.65, Color3.fromRGB(0, 200, 255)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(80, 255, 160)),
})
pillOuterGradient.Rotation = 90
pillOuterGradient.Parent = pillOuter

local pillInner = Instance.new("Frame")
pillInner.Size = UDim2.new(1, -4, 1, -4)
pillInner.Position = UDim2.new(0, 2, 0, 2)
pillInner.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
pillInner.BackgroundTransparency = 0.05
pillInner.BorderSizePixel = 0
pillInner.Parent = pillOuter

local pillInnerCorner = Instance.new("UICorner")
pillInnerCorner.CornerRadius = UDim.new(1, 0)
pillInnerCorner.Parent = pillInner

-- Shield icon
local iconLabel = Instance.new("TextLabel")
iconLabel.Size = UDim2.new(0, 30, 1, 0)
iconLabel.Position = UDim2.new(0, 10, 0, 0)
iconLabel.BackgroundTransparency = 1
iconLabel.Text = "ðŸ›¡ï¸"
iconLabel.TextSize = 18
iconLabel.Font = Enum.Font.GothamBold
iconLabel.TextXAlignment = Enum.TextXAlignment.Center
iconLabel.Parent = pillInner

-- Rank dot
local rankDot = Instance.new("Frame")
rankDot.Size = UDim2.new(0, 8, 0, 8)
rankDot.Position = UDim2.new(0, 44, 0.5, -4)
rankDot.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
rankDot.BorderSizePixel = 0
rankDot.Parent = pillInner
Instance.new("UICorner", rankDot).CornerRadius = UDim.new(1, 0)

-- Title text
local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(0, 210, 1, 0)
titleText.Position = UDim2.new(0, 58, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "JOHAN'S ADMIN  â€¢  BROOKHAVEN"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.TextSize = 14
titleText.Font = Enum.Font.GothamBold
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = pillInner

-- Divider
local pillDivider = Instance.new("Frame")
pillDivider.Size = UDim2.new(0, 1, 0, 22)
pillDivider.Position = UDim2.new(0, 278, 0.5, -11)
pillDivider.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
pillDivider.BorderSizePixel = 0
pillDivider.Parent = pillInner

-- Rank label (right)
local rankLabel = Instance.new("TextLabel")
rankLabel.Size = UDim2.new(0, 85, 1, 0)
rankLabel.Position = UDim2.new(0, 285, 0, 0)
rankLabel.BackgroundTransparency = 1
rankLabel.Text = getPlayerRank(player)
rankLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
rankLabel.TextSize = 13
rankLabel.Font = Enum.Font.GothamBold
rankLabel.TextXAlignment = Enum.TextXAlignment.Center
rankLabel.Parent = pillInner

-- Player name (far right)
local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.new(0, 48, 1, 0)
nameLabel.Position = UDim2.new(1, -52, 0, 0)
nameLabel.BackgroundTransparency = 1
nameLabel.Text = player.Name
nameLabel.TextColor3 = Color3.fromRGB(140, 140, 170)
nameLabel.TextSize = 11
nameLabel.Font = Enum.Font.Gotham
nameLabel.TextXAlignment = Enum.TextXAlignment.Center
nameLabel.Parent = pillInner

-- Animated glow pulse
local glowStep = 0
game:GetService("RunService").Heartbeat:Connect(function(dt)
    glowStep = glowStep + dt * 0.8
    local t = (math.sin(glowStep) + 1) / 2
    pillOuterGradient.Rotation = 90 + t * 30
    local pulse = t * 2
    pillOuter.Size = UDim2.new(0, 420 + pulse, 0, 44 + pulse * 0.5)
    pillOuter.Position = UDim2.new(0.5, -210 - pulse / 2, 0, 8 - pulse * 0.25)
end)

-- Open Panel Button (below pill, small)
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 110, 0, 22)
openBtn.Position = UDim2.new(0.5, -55, 0, 57)
openBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
openBtn.BackgroundTransparency = 0.2
openBtn.BorderSizePixel = 0
openBtn.Text = "â˜°  COMMANDS"
openBtn.TextColor3 = Color3.fromRGB(160, 180, 255)
openBtn.TextSize = 12
openBtn.Font = Enum.Font.GothamBold
openBtn.Parent = screenGui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)

-- ============================================
-- MAIN PANEL (matches image layout)
-- ============================================
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 520, 0, 400)
panel.Position = UDim2.new(0.5, -260, 0.5, -200)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
panel.BackgroundTransparency = 0.05
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = screenGui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

-- Panel border gradient frame
local panelBorder = Instance.new("UIStroke")
panelBorder.Thickness = 1.5
panelBorder.Color = Color3.fromRGB(80, 60, 140)
panelBorder.Parent = panel

-- Panel title bar
local panelTitleBar = Instance.new("Frame")
panelTitleBar.Size = UDim2.new(1, 0, 0, 38)
panelTitleBar.Position = UDim2.new(0, 0, 0, 0)
panelTitleBar.BackgroundColor3 = Color3.fromRGB(14, 14, 22)
panelTitleBar.BorderSizePixel = 0
panelTitleBar.Parent = panel
Instance.new("UICorner", panelTitleBar).CornerRadius = UDim.new(0, 10)

local panelTitleText = Instance.new("TextLabel")
panelTitleText.Size = UDim2.new(1, -80, 1, 0)
panelTitleText.Position = UDim2.new(0, 12, 0, 0)
panelTitleText.BackgroundTransparency = 1
panelTitleText.Text = "Johan Admin Panel"
panelTitleText.TextColor3 = Color3.fromRGB(220, 220, 255)
panelTitleText.TextSize = 16
panelTitleText.Font = Enum.Font.GothamBold
panelTitleText.TextXAlignment = Enum.TextXAlignment.Left
panelTitleText.Parent = panelTitleBar

-- Minimize button
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
minimizeBtn.Position = UDim2.new(1, -64, 0.5, -14)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
minimizeBtn.Text = "â€”"
minimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
minimizeBtn.TextSize = 14
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Parent = panelTitleBar
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -32, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
closeBtn.Text = "âœ•"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = panelTitleBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)
minimizeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)
openBtn.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)

-- ============================================
-- LEFT SIDEBAR
-- ============================================
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 140, 1, -38)
sidebar.Position = UDim2.new(0, 0, 0, 38)
sidebar.BackgroundColor3 = Color3.fromRGB(13, 13, 20)
sidebar.BorderSizePixel = 0
sidebar.Parent = panel

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.Padding = UDim.new(0, 2)
sidebarLayout.Parent = sidebar

local sidebarPad = Instance.new("UIPadding")
sidebarPad.PaddingTop = UDim.new(0, 8)
sidebarPad.PaddingLeft = UDim.new(0, 8)
sidebarPad.PaddingRight = UDim.new(0, 8)
sidebarPad.Parent = sidebar

-- Sidebar vertical divider
local sidebarDiv = Instance.new("Frame")
sidebarDiv.Size = UDim2.new(0, 1, 1, -38)
sidebarDiv.Position = UDim2.new(0, 140, 0, 38)
sidebarDiv.BackgroundColor3 = Color3.fromRGB(40, 40, 65)
sidebarDiv.BorderSizePixel = 0
sidebarDiv.Parent = panel

-- ============================================
-- RIGHT CONTENT AREA
-- ============================================
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -142, 1, -38)
contentArea.Position = UDim2.new(0, 142, 0, 38)
contentArea.BackgroundTransparency = 1
contentArea.BorderSizePixel = 0
contentArea.Parent = panel

-- ============================================
-- LOG SYSTEM
-- ============================================
local logPanel = Instance.new("Frame")
logPanel.Size = UDim2.new(0, 340, 0, 220)
logPanel.Position = UDim2.new(1, -350, 0, 85)
logPanel.BackgroundColor3 = Color3.fromRGB(13, 13, 20)
logPanel.BackgroundTransparency = 0.05
logPanel.BorderSizePixel = 0
logPanel.Visible = false
logPanel.Parent = screenGui
Instance.new("UICorner", logPanel).CornerRadius = UDim.new(0, 8)

local logStroke = Instance.new("UIStroke")
logStroke.Color = Color3.fromRGB(80, 60, 140)
logStroke.Thickness = 1
logStroke.Parent = logPanel

local logTitleBar = Instance.new("Frame")
logTitleBar.Size = UDim2.new(1, 0, 0, 28)
logTitleBar.BackgroundColor3 = Color3.fromRGB(10, 10, 18)
logTitleBar.BorderSizePixel = 0
logTitleBar.Parent = logPanel
Instance.new("UICorner", logTitleBar).CornerRadius = UDim.new(0, 8)

local logTitleLabel = Instance.new("TextLabel")
logTitleLabel.Size = UDim2.new(1, -10, 1, 0)
logTitleLabel.Position = UDim2.new(0, 10, 0, 0)
logTitleLabel.BackgroundTransparency = 1
logTitleLabel.Text = "ðŸ“‹  COMMAND LOG"
logTitleLabel.TextColor3 = Color3.fromRGB(180, 160, 255)
logTitleLabel.TextSize = 13
logTitleLabel.Font = Enum.Font.GothamBold
logTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
logTitleLabel.Parent = logTitleBar

local logList = Instance.new("ScrollingFrame")
logList.Size = UDim2.new(1, -10, 1, -34)
logList.Position = UDim2.new(0, 5, 0, 30)
logList.BackgroundTransparency = 1
logList.CanvasSize = UDim2.new(0, 0, 0, 0)
logList.ScrollBarThickness = 3
logList.Parent = logPanel

local logLayout2 = Instance.new("UIListLayout")
logLayout2.Padding = UDim.new(0, 2)
logLayout2.Parent = logList

local function addLog(message)
    commandCount = commandCount + 1
    table.insert(logs, 1, os.date("%H:%M:%S") .. " â€” " .. message)
    if #logs > 30 then table.remove(logs) end
    for _, c in pairs(logList:GetChildren()) do
        if c:IsA("TextLabel") then c:Destroy() end
    end
    for _, log in ipairs(logs) do
        local ll = Instance.new("TextLabel")
        ll.Size = UDim2.new(1, -6, 0, 17)
        ll.BackgroundTransparency = 1
        ll.Text = log
        ll.TextColor3 = Color3.fromRGB(190, 190, 210)
        ll.TextSize = 11
        ll.Font = Enum.Font.Gotham
        ll.TextXAlignment = Enum.TextXAlignment.Left
        ll.Parent = logList
    end
    logList.CanvasSize = UDim2.new(0, 0, 0, #logs * 19)
end

-- Log toggle button (top right near pill)
local logToggleBtn = Instance.new("TextButton")
logToggleBtn.Size = UDim2.new(0, 80, 0, 22)
logToggleBtn.Position = UDim2.new(1, -88, 0, 57)
logToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
logToggleBtn.BackgroundTransparency = 0.2
logToggleBtn.BorderSizePixel = 0
logToggleBtn.Text = "ðŸ“‹  LOG"
logToggleBtn.TextColor3 = Color3.fromRGB(160, 180, 255)
logToggleBtn.TextSize = 12
logToggleBtn.Font = Enum.Font.GothamBold
logToggleBtn.Parent = screenGui
Instance.new("UICorner", logToggleBtn).CornerRadius = UDim.new(1, 0)

logToggleBtn.MouseButton1Click:Connect(function()
    logPanel.Visible = not logPanel.Visible
end)

-- ============================================
-- HELPER: Make sidebar category button
-- ============================================
local activePage = nil
local sidebarButtons = {}

local function makeSidebarBtn(labelText, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(30, 28, 48)
    btn.BackgroundTransparency = 0.3
    btn.BorderSizePixel = 0
    btn.Text = icon .. "  " .. labelText
    btn.TextColor3 = Color3.fromRGB(180, 175, 210)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    return btn
end

-- ============================================
-- HELPER: Clear content area
-- ============================================
local function clearContent()
    for _, c in pairs(contentArea:GetChildren()) do
        c:Destroy()
    end
end

-- ============================================
-- HELPER: Make a content page frame
-- ============================================
local function makeContentPage()
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -10, 1, -10)
    page.Position = UDim2.new(0, 5, 0, 5)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollBarThickness = 4
    page.Parent = contentArea
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = page
    return page, layout
end

-- ============================================
-- SELECT PLAYER DROPDOWN (for player commands page)
-- ============================================
local selectedTarget = nil

local function makeSelectPlayerRow(parent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 36)
    row.BackgroundColor3 = Color3.fromRGB(24, 22, 38)
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 110, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = "Select Player"
    label.TextColor3 = Color3.fromRGB(200, 195, 230)
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    -- Dropdown button
    local dropdown = Instance.new("TextButton")
    dropdown.Size = UDim2.new(1, -125, 0, 26)
    dropdown.Position = UDim2.new(0, 118, 0.5, -13)
    dropdown.BackgroundColor3 = Color3.fromRGB(35, 33, 55)
    dropdown.BorderSizePixel = 0
    dropdown.Text = "â€” pick player â€”"
    dropdown.TextColor3 = Color3.fromRGB(180, 175, 220)
    dropdown.TextSize = 12
    dropdown.Font = Enum.Font.Gotham
    dropdown.Parent = row
    Instance.new("UICorner", dropdown).CornerRadius = UDim.new(0, 6)

    -- Dropdown list (hidden by default)
    local dropList = Instance.new("Frame")
    dropList.Size = UDim2.new(0, dropdown.AbsoluteSize.X, 0, 0)
    dropList.Position = UDim2.new(0, 118, 0, 40)
    dropList.BackgroundColor3 = Color3.fromRGB(28, 26, 46)
    dropList.BorderSizePixel = 0
    dropList.Visible = false
    dropList.ZIndex = 10
    dropList.Parent = row
    Instance.new("UICorner", dropList).CornerRadius = UDim.new(0, 6)

    local dropLayout = Instance.new("UIListLayout")
    dropLayout.Padding = UDim.new(0, 0)
    dropLayout.Parent = dropList

    local dropOpen = false

    local function refreshDropdown()
        for _, c in pairs(dropList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local players = game.Players:GetPlayers()
        for _, plr in ipairs(players) do
            if plr ~= player then
                local item = Instance.new("TextButton")
                item.Size = UDim2.new(1, 0, 0, 28)
                item.BackgroundColor3 = Color3.fromRGB(35, 33, 55)
                item.BackgroundTransparency = 0.2
                item.BorderSizePixel = 0
                item.Text = "  " .. plr.Name
                item.TextColor3 = Color3.fromRGB(210, 205, 240)
                item.TextSize = 12
                item.Font = Enum.Font.Gotham
                item.TextXAlignment = Enum.TextXAlignment.Left
                item.ZIndex = 11
                item.Parent = dropList

                item.MouseButton1Click:Connect(function()
                    selectedTarget = plr
                    dropdown.Text = plr.Name .. "  âŒ„"
                    dropList.Visible = false
                    dropOpen = false
                    dropList.Size = UDim2.new(0, 200, 0, 0)
                end)
            end
        end
        local count = #players - 1
        if count < 1 then count = 1 end
        dropList.Size = UDim2.new(0, 200, 0, count * 28)
    end

    dropdown.MouseButton1Click:Connect(function()
        dropOpen = not dropOpen
        if dropOpen then
            refreshDropdown()
            dropList.Visible = true
        else
            dropList.Visible = false
        end
    end)

    return row
end

-- ============================================
-- HELPER: Player command button row
-- ============================================
local function makePlayerCmdBtn(parent, label, icon, onExecute)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(22, 20, 36)
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -54, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. "  " .. icon
    lbl.TextColor3 = Color3.fromRGB(210, 205, 235)
    lbl.TextSize = 14
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local execBtn = Instance.new("TextButton")
    execBtn.Size = UDim2.new(0, 40, 0, 28)
    execBtn.Position = UDim2.new(1, -46, 0.5, -14)
    execBtn.BackgroundColor3 = Color3.fromRGB(50, 40, 90)
    execBtn.BorderSizePixel = 0
    execBtn.Text = "â–¶"
    execBtn.TextColor3 = Color3.fromRGB(180, 160, 255)
    execBtn.TextSize = 16
    execBtn.Font = Enum.Font.GothamBold
    execBtn.Parent = row
    Instance.new("UICorner", execBtn).CornerRadius = UDim.new(0, 7)

    execBtn.MouseButton1Click:Connect(function()
        if not selectedTarget then
            addLog("âš  No player selected!")
            return
        end
        onExecute(selectedTarget)
    end)

    return row
end

-- ============================================
-- HELPER: Simple command button (no player)
-- ============================================
local function makeSimpleCmdBtn(parent, label, icon, onExecute)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(22, 20, 36)
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -54, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. "  " .. icon
    lbl.TextColor3 = Color3.fromRGB(210, 205, 235)
    lbl.TextSize = 14
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local execBtn = Instance.new("TextButton")
    execBtn.Size = UDim2.new(0, 40, 0, 28)
    execBtn.Position = UDim2.new(1, -46, 0.5, -14)
    execBtn.BackgroundColor3 = Color3.fromRGB(40, 80, 50)
    execBtn.BorderSizePixel = 0
    execBtn.Text = "â–¶"
    execBtn.TextColor3 = Color3.fromRGB(100, 220, 130)
    execBtn.TextSize = 16
    execBtn.Font = Enum.Font.GothamBold
    execBtn.Parent = row
    Instance.new("UICorner", execBtn).CornerRadius = UDim.new(0, 7)

    execBtn.MouseButton1Click:Connect(function()
        onExecute()
    end)

    return row
end

-- ============================================
-- HELPER: Toggle row (on/off switch style)
-- ============================================
local function makeToggleRow(parent, label, icon, getState, onToggle)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(22, 20, 36)
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. "  " .. icon
    lbl.TextColor3 = Color3.fromRGB(210, 205, 235)
    lbl.TextSize = 14
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    -- Toggle pill
    local toggleBg = Instance.new("Frame")
    toggleBg.Size = UDim2.new(0, 44, 0, 24)
    toggleBg.Position = UDim2.new(1, -50, 0.5, -12)
    toggleBg.BackgroundColor3 = Color3.fromRGB(50, 45, 80)
    toggleBg.BorderSizePixel = 0
    toggleBg.Parent = row
    Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(1, 0)

    local toggleKnob = Instance.new("Frame")
    toggleKnob.Size = UDim2.new(0, 18, 0, 18)
    toggleKnob.Position = UDim2.new(0, 3, 0.5, -9)
    toggleKnob.BackgroundColor3 = Color3.fromRGB(140, 130, 180)
    toggleKnob.BorderSizePixel = 0
    toggleKnob.Parent = toggleBg
    Instance.new("UICorner", toggleKnob).CornerRadius = UDim.new(1, 0)

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, 0, 1, 0)
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Text = ""
    toggleBtn.Parent = toggleBg

    local function refreshToggle()
        local on = getState()
        if on then
            toggleBg.BackgroundColor3 = Color3.fromRGB(60, 180, 100)
            toggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            toggleKnob.Position = UDim2.new(1, -21, 0.5, -9)
        else
            toggleBg.BackgroundColor3 = Color3.fromRGB(50, 45, 80)
            toggleKnob.BackgroundColor3 = Color3.fromRGB(140, 130, 180)
            toggleKnob.Position = UDim2.new(0, 3, 0.5, -9)
        end
    end

    refreshToggle()

    toggleBtn.MouseButton1Click:Connect(function()
        onToggle()
        refreshToggle()
    end)

    return row, refreshToggle
end

-- ============================================
-- CMDBAR2 GUI
-- ============================================
local cmdbarGui = Instance.new("ScreenGui")
cmdbarGui.Name = "Cmdbar2Gui"
cmdbarGui.ResetOnSpawn = false
cmdbarGui.Parent = player.PlayerGui

local cmdbarFrame = Instance.new("Frame")
cmdbarFrame.Size = UDim2.new(0, 520, 0, 90)
cmdbarFrame.Position = UDim2.new(0.5, -260, 1, -110)
cmdbarFrame.BackgroundColor3 = Color3.fromRGB(80, 60, 180)
cmdbarFrame.BorderSizePixel = 0
cmdbarFrame.Visible = false
cmdbarFrame.Parent = cmdbarGui

local cmdbarCorner = Instance.new("UICorner")
cmdbarCorner.CornerRadius = UDim.new(0, 10)
cmdbarCorner.Parent = cmdbarFrame

local cmdbarTitle = Instance.new("TextLabel")
cmdbarTitle.Size = UDim2.new(1, -40, 0, 35)
cmdbarTitle.Position = UDim2.new(0, 10, 0, 0)
cmdbarTitle.BackgroundTransparency = 1
cmdbarTitle.Text = "Cmdbar2 [" .. getPlayerRank(player) .. "]"
cmdbarTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
cmdbarTitle.TextSize = 18
cmdbarTitle.Font = Enum.Font.GothamBold
cmdbarTitle.TextXAlignment = Enum.TextXAlignment.Left
cmdbarTitle.Parent = cmdbarFrame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = cmdbarFrame

local closeBtnCorner = Instance.new("UICorner")
closeBtnCorner.CornerRadius = UDim.new(0, 6)
closeBtnCorner.Parent = closeBtn

local cmdbarInput = Instance.new("TextBox")
cmdbarInput.Size = UDim2.new(1, -130, 0, 35)
cmdbarInput.Position = UDim2.new(0, 10, 0, 40)
cmdbarInput.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
cmdbarInput.Text = prefix
cmdbarInput.TextColor3 = Color3.fromRGB(255, 255, 255)
cmdbarInput.TextSize = 16
cmdbarInput.Font = Enum.Font.Gotham
cmdbarInput.TextXAlignment = Enum.TextXAlignment.Left
cmdbarInput.ClearTextOnFocus = false
cmdbarInput.Parent = cmdbarFrame

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 6)
inputCorner.Parent = cmdbarInput

local executeBtn = Instance.new("TextButton")
executeBtn.Size = UDim2.new(0, 110, 0, 35)
executeBtn.Position = UDim2.new(1, -115, 0, 40)
executeBtn.BackgroundColor3 = Color3.fromRGB(100, 80, 220)
executeBtn.Text = "Execute"
executeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
executeBtn.TextSize = 15
executeBtn.Font = Enum.Font.GothamBold
executeBtn.Parent = cmdbarFrame

local executeBtnCorner = Instance.new("UICorner")
executeBtnCorner.CornerRadius = UDim.new(0, 6)
executeBtnCorner.Parent = executeBtn

closeBtn.MouseButton1Click:Connect(function()
    cmdbarFrame.Visible = false
end)

-- Bring Functions
local function messyFling(target)
    if flinging then return end
    flinging = true

    local targetChar = target.Character
    local myChar = player.Character
    if not targetChar or not myChar then flinging = false return end

    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if not targetRoot or not myRoot then flinging = false return end

    local originalCFrame = myRoot.CFrame
    local hum = myChar:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Physics)
        hum.PlatformStand = true
    end

    myRoot.AssemblyLinearVelocity = Vector3.zero
    myRoot.AssemblyAngularVelocity = Vector3.zero

    local bp = Instance.new("BodyPosition")
    bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bp.D = 100; bp.P = 50000; bp.Parent = myRoot

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bg.D = 10; bg.P = 10000; bg.Parent = myRoot

    local bav = Instance.new("BodyAngularVelocity")
    bav.AngularVelocity = Vector3.new(math.random(-30,30), math.random(-60,60), math.random(-30,30))
    bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bav.Parent = myRoot

    local connection
    local elapsed = 0

    connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt
        targetChar = target.Character
        myChar = player.Character
        if not targetChar or not myChar then connection:Disconnect() flinging = false return end

        targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
        myRoot = myChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot or not myRoot then connection:Disconnect() flinging = false return end

        bp.Position = targetRoot.Position + Vector3.new(math.random(-2,2), math.random(0,3), math.random(-2,2))
        bg.CFrame = CFrame.Angles(math.random(-10,10)*0.05, math.random(-10,10)*0.05, math.random(-10,10)*0.05)

        local bv = Instance.new("BodyVelocity")
        bv.Velocity = Vector3.new(math.random(-200,200), math.random(50,300), math.random(-200,200))
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Parent = targetRoot
        game:GetService("Debris"):AddItem(bv, 0.05)

        local ba = Instance.new("BodyAngularVelocity")
        ba.AngularVelocity = Vector3.new(math.random(-40,40), math.random(-40,40), math.random(-40,40))
        ba.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        ba.Parent = targetRoot
        game:GetService("Debris"):AddItem(ba, 0.05)

        if elapsed >= 1 then
            connection:Disconnect()
            bp:Destroy(); bg:Destroy(); bav:Destroy()
            flinging = false
            if myRoot then
                myRoot.CFrame = originalCFrame
                myRoot.AssemblyLinearVelocity = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end
            if hum then
                hum.PlatformStand = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end
    end)
end

-- Dex/Explorer function (Admin rank)
local function openDexExplorer()
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Dex-Explorer-DPP-73687"))()
    end)
    if success then
        addLog("Dex Explorer opened successfully (Admin+ rank required)")
    else
        addLog("Failed to load Dex Explorer: " .. tostring(err))
    end
end

-- Tool Teleport function (Moderator rank)
local function loadToolTeleport()
    if not hasPermission(player, "Moderator") then
        addLog("Permission denied: You need Moderator+ rank to use Tool Teleport")
        return false
    end
    
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Teleport-tool-131546"))()
    end)
    
    if success then
        addLog("Tool Teleport loaded successfully (Moderator+ rank required)")
        return true
    else
        addLog("Failed to load Tool Teleport: " .. tostring(err))
        return false
    end
end

-- Server Info function (Member rank)
local function showServerInfo()
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Johan319/Universal-server-info/refs/heads/main/info"))()
    end)
    if success then
        addLog("Server Info displayed successfully")
    else
        addLog("Failed to load Server Info: " .. tostring(err))
    end
end

-- AntiFling functions (YOUR ORIGINAL)
local function enableAntiFling()
    if antiFlingActive then
        addLog("Anti-Fling is already enabled")
        return
    end
    
    antiFlingActive = true
    antiFlingIndicator.Visible = true
    
    task.wait(10)
    
    if not game.IsLoaded(game) then
        repeat task.wait() until game.IsLoaded(game)
    end
    
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "anti fling activated";
        Text = "script by Johan756#7155";
        Icon = "rbxthumb://type=Asset&id=5107182114&w=150&h=150";
        Duration = 16;
    })
    
    local function AntiFling()
        local HeartbeatLoop = nil
        
        for _, v in next, game:GetDescendants() do
            if v and v:IsA("Part") and v.Parent ~= player.Character and v.Anchored == false and v.Name == "HumanoidRootPart" then
                HeartbeatLoop = game:GetService("RunService").Heartbeat:Connect(function()
                    v.CustomPhysicalProperties = PhysicalProperties.new(0,0,0,0,0)
                    v.Velocity = Vector3.new(0,0,0)
                    v.RotVelocity = Vector3.new(0,0,0)
                    v.CanCollide = false
                    task.wait(1)
                end)
            end
        end
        
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.Died:Connect(function()
                if HeartbeatLoop then
                    HeartbeatLoop:Disconnect()
                    HeartbeatLoop = nil
                end
            end)
        end
        
        antiFlingHeartbeat = HeartbeatLoop
    end
    
    AntiFling()
    
    workspace.DescendantAdded:Connect(function(part)
        if antiFlingActive and part:IsA("Part") and part.Name == "HumanoidRootPart" and part.Parent ~= player.Character then
            task.wait(2)
            if antiFlingActive then
                if antiFlingHeartbeat then
                    antiFlingHeartbeat:Disconnect()
                    antiFlingHeartbeat = nil
                end
                AntiFling()
            end
        end
    end)
    
    addLog("Anti-Fling enabled - You are protected from being flung")
end

local function disableAntiFling()
    if not antiFlingActive then
        addLog("Anti-Fling is not enabled")
        return
    end
    
    if antiFlingHeartbeat then
        antiFlingHeartbeat:Disconnect()
        antiFlingHeartbeat = nil
    end
    
    antiFlingActive = false
    antiFlingIndicator.Visible = false
    
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Anti-Fling Deactivated",
        Text = "You are no longer protected from being flung",
        Duration = 3
    })
    
    addLog("Anti-Fling disabled - You can now be flung")
end

local function toggleAntiFling()
    if antiFlingActive then
        disableAntiFling()
    else
        enableAntiFling()
    end
end

-- Spectate functions
local function stopSpectating()
    if isSpectating then
        isSpectating = false
        if originalCameraSubject then
            camera.CameraSubject = originalCameraSubject
        else
            local character = player.Character
            if character and character:FindFirstChild("Humanoid") then
                camera.CameraSubject = character.Humanoid
            end
        end
        currentSpectateTarget = nil
        spectateIndicator.Visible = false
        addLog("Stopped spectating")
    end
end

local function startSpectating(targetPlayer)
    if not hasPermission(player, "Moderator") then
        addLog("Permission denied: You need Moderator+ rank to spectate")
        return false
    end
    
    if not targetPlayer or not targetPlayer.Character then
        addLog("Cannot spectate: Player has no character")
        return false
    end
    
    if isSpectating then
        stopSpectating()
    end
    
    originalCameraSubject = camera.CameraSubject
    currentSpectateTarget = targetPlayer
    
    local character = targetPlayer.Character
    local humanoid = character:FindFirstChild("Humanoid")
    if humanoid then
        camera.CameraSubject = humanoid
        isSpectating = true
        
        spectateText.Text = "SPECTATING: " .. targetPlayer.Name
        spectateIndicator.Visible = true
        
        addLog(player.Name .. " [" .. getPlayerRank(player) .. "] started spectating " .. targetPlayer.Name .. " [" .. getPlayerRank(targetPlayer) .. "]")
        return true
    end
    return false
end

local function viewPlayer(targetPlayer)
    return startSpectating(targetPlayer)
end

-- AntiSit functions
local function enableAntiSit()
    if antiSitEnabled then
        addLog("Anti-Sit is already enabled")
        return
    end
    
    antiSitEnabled = true
    antiSitConnection = game:GetService("RunService").Heartbeat:Connect(function()
        local character = player.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid and humanoid.Sit then
                humanoid.Sit = false
            end
        end
    end)
    
    antiSitIndicator.Visible = true
    addLog("Anti-Sit enabled - You cannot sit down")
end

local function disableAntiSit()
    if not antiSitEnabled then
        addLog("Anti-Sit is not enabled")
        return
    end
    
    if antiSitConnection then
        antiSitConnection:Disconnect()
        antiSitConnection = nil
    end
    
    antiSitEnabled = false
    antiSitIndicator.Visible = false
    addLog("Anti-Sit disabled - You can now sit down")
end

local function toggleAntiSit()
    if antiSitEnabled then
        disableAntiSit()
    else
        enableAntiSit()
    end
end

-- Stop spectate button
stopSpectateButton.MouseButton1Click:Connect(function()
    stopSpectating()
end)

-- Handle character respawn
player.CharacterAdded:Connect(function(character)
    if isSpectating then
        stopSpectating()
    end
end)

-- Handle target player leaving
game.Players.PlayerRemoving:Connect(function(leavingPlayer)
    if isSpectating and currentSpectateTarget == leavingPlayer then
        addLog("Spectate target left the game!")
        stopSpectating()
    end
end)

-- Toggle log panel
local rightSectionButton = Instance.new("TextButton")
rightSectionButton.Size = UDim2.new(1, 0, 1, 0)
rightSectionButton.Position = UDim2.new(0, 0, 0, 0)
rightSectionButton.BackgroundTransparency = 1
rightSectionButton.Text = ""
rightSectionButton.Parent = rightSection

local commandCount = 0
local logs = {}

local function addLog(message)
    table.insert(logs, 1, os.date("%H:%M:%S") .. " - " .. message)
    if #logs > 30 then table.remove(logs) end
    
    for _, child in pairs(logList:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
    
    for i, log in ipairs(logs) do
        local logLabel = Instance.new("TextLabel")
        logLabel.Size = UDim2.new(1, -10, 0, 18)
        logLabel.Position = UDim2.new(0, 5, 0, 0)
        logLabel.Text = log
        logLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
        logLabel.TextSize = 11
        logLabel.TextXAlignment = Enum.TextXAlignment.Left
        logLabel.BackgroundTransparency = 1
        logLabel.Parent = logList
    end
    
    logList.CanvasSize = UDim2.new(0, 0, 0, #logs * 20)
end

rightSectionButton.MouseButton1Click:Connect(function()
    logPanel.Visible = not logPanel.Visible
    if commandPanel.Visible then commandPanel.Visible = false end
end)

-- Teleport function
local function teleportTo(targetPlayer, executor)
    local character = player.Character
    local targetChar = targetPlayer.Character
    if character and targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            rootPart.CFrame = targetChar.HumanoidRootPart.CFrame
            addLog(executor.Name .. " [" .. getPlayerRank(executor) .. "] teleported to " .. targetPlayer.Name .. " [" .. getPlayerRank(targetPlayer) .. "]")
        end
    end
end

-- Find player function
local function findPlayer(searchName)
    local searchLower = searchName:lower()
    for _, plr in pairs(game.Players:GetPlayers()) do
        if plr.Name:lower():sub(1, #searchLower) == searchLower then
            return plr
        end
        if plr.DisplayName and plr.DisplayName:lower():sub(1, #searchLower) == searchLower then
            return plr
        end
    end
    return nil
end

-- Update prefix display
local function updatePrefixDisplay()
    prefixLabel.Text = "Prefix: " .. prefix .. " | Type " .. prefix .. "cmds"
end

-- Load Anti-Void
local function loadAntiVoid()
    if hasPermission(player, "Admin") then
        local success, err = pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/5zcfvyhT"))()
        end)
        if success then
            addLog("Anti-Void loaded successfully (Admin+ rank required)")
        else
            addLog("Failed to load Anti-Void: " .. tostring(err))
        end
    else
        addLog("Permission denied: You need Admin+ rank to use Anti-Void")
    end
end

-- Load Infinite Jump
local function loadInfiniteJump()
    if hasPermission(player, "Moderator") then
        local success, err = pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/Johan319/fe-infjump-/refs/heads/main/fe%20infjump"))()
        end)
        if success then
            addLog("Infinite Jump loaded successfully (Moderator+ rank required)")
        else
            addLog("Failed to load Infinite Jump: " .. tostring(err))
        end
    else
        addLog("Permission denied: You need Moderator+ rank to use Infinite Jump")
    end
end

-- Show commands panel
local function showCommandsPanel()
    for _, child in pairs(commandList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    
    local commands = {
        {cmd = "cmdbar2", desc = "Open command bar", rank = "Moderator", rankLevel = 60},
        {cmd = "bring <player>", desc = "Fling/bring a player to you", rank = "Head Admin", rankLevel = 80},
        {cmd = "toolteleport", desc = "Load tool teleport script", rank = "Moderator", rankLevel = 60},
        {cmd = "dex / explorer", desc = "Open Dex Explorer (exploit tool)", rank = "Admin", rankLevel = 70},
        {cmd = "antivoid", desc = "Load anti-void script", rank = "Admin", rankLevel = 70},
        {cmd = "antisit", desc = "Toggle anti-sit", rank = "Admin", rankLevel = 70},
        {cmd = "tp/goto/to <player>", desc = "Teleport to player", rank = "Moderator", rankLevel = 60},
        {cmd = "view/spectate <player>", desc = "Spectate player", rank = "Moderator", rankLevel = 60},
        {cmd = "infjump", desc = "Infinite jump", rank = "Moderator", rankLevel = 60},
        {cmd = "prefix <char>", desc = "Change prefix", rank = "Moderator", rankLevel = 60},
        {cmd = "antifling", desc = "Toggle anti-fling protection", rank = "Moderator", rankLevel = 60},
        {cmd = "serverinfo / info", desc = "Display server information", rank = "Member", rankLevel = 10},
        {cmd = "rejoin", desc = "Rejoin game", rank = "Member", rankLevel = 10},
        {cmd = "reset", desc = "Reset character", rank = "Member", rankLevel = 10},
        {cmd = "cmds/commands", desc = "Show this list", rank = "Member", rankLevel = 10},
    }
    
    table.sort(commands, function(a, b)
        return a.rankLevel > b.rankLevel
    end)
    
    for _, cmdInfo in ipairs(commands) do
        local cmdFrame = Instance.new("Frame")
        cmdFrame.Size = UDim2.new(1, 0, 0, 24)
        cmdFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
        cmdFrame.BackgroundTransparency = 0.3
        cmdFrame.BorderSizePixel = 0
        cmdFrame.Parent = commandList
        
        local cmdCorner = Instance.new("UICorner")
        cmdCorner.CornerRadius = UDim.new(0, 5)
        cmdCorner.Parent = cmdFrame
        
        local cmdText = Instance.new("TextLabel")
        cmdText.Size = UDim2.new(0.35, -5, 1, 0)
        cmdText.Position = UDim2.new(0, 5, 0, 0)
        cmdText.BackgroundTransparency = 1
        cmdText.Text = cmdInfo.cmd
        cmdText.TextColor3 = Color3.fromRGB(255, 215, 0)
        cmdText.TextSize = 12
        cmdText.Font = Enum.Font.GothamBold
        cmdText.TextXAlignment = Enum.TextXAlignment.Left
        cmdText.Parent = cmdFrame
        
        local descText = Instance.new("TextLabel")
        descText.Size = UDim2.new(0.45, -5, 1, 0)
        descText.Position = UDim2.new(0.35, 5, 0, 0)
        descText.BackgroundTransparency = 1
        descText.Text = cmdInfo.desc
        descText.TextColor3 = Color3.fromRGB(200, 200, 200)
        descText.TextSize = 12
        descText.Font = Enum.Font.Gotham
        descText.TextXAlignment = Enum.TextXAlignment.Left
        descText.Parent = cmdFrame
        
        local rankText = Instance.new("TextLabel")
        rankText.Size = UDim2.new(0.18, -5, 1, 0)
        rankText.Position = UDim2.new(0.8, 0, 0, 0)
        rankText.BackgroundTransparency = 1
        rankText.Text = cmdInfo.rank
        rankText.TextColor3 = cmdInfo.rank == "Head Admin" and Color3.fromRGB(0, 150, 255) or
                              cmdInfo.rank == "Admin" and Color3.fromRGB(0, 255, 100) or
                              cmdInfo.rank == "Moderator" and Color3.fromRGB(255, 170, 0) or
                              Color3.fromRGB(150, 150, 150)
        rankText.TextSize = 11
        rankText.Font = Enum.Font.GothamBold
        rankText.TextXAlignment = Enum.TextXAlignment.Center
        rankText.Parent = cmdFrame
    end
    
    commandList.CanvasSize = UDim2.new(0, 0, 0, #commands * 32)
    commandPanel.Visible = true
    if logPanel.Visible then logPanel.Visible = false end
end

-- ============================================
-- MAIN COMMAND EXECUTOR (used by BOTH chat and cmdbar2)
-- ============================================
local function executeCommand(msg)
    if msg:sub(1, 1) ~= prefix then return end
    local args = {}
    for arg in msg:sub(2):gmatch("%S+") do
        table.insert(args, arg)
    end
    local command = args[1] and args[1]:lower()
    local targetName = args[2]

    if command == "tp" or command == "goto" or command == "to" then
        if not hasPermission(player, "Moderator") then
            addLog("Permission denied: Moderator required")
            return
        end
        if targetName then
            local target = findPlayer(targetName)
            if target then
                teleportTo(target, player)
                commandCount = commandCount + 1
                counterLabel.Text = tostring(commandCount)
            else
                addLog("Player not found: " .. targetName)
            end
        else
            addLog("Usage: " .. prefix .. command .. " <player name>")
        end

    elseif command == "view" or command == "spectate" then
        if not hasPermission(player, "Moderator") then
            addLog("Permission denied: Moderator required")
            return
        end
        if targetName then
            local target = findPlayer(targetName)
            if target then
                if target == player then
                    addLog("You cannot spectate yourself!")
                else
                    viewPlayer(target)
                    commandCount = commandCount + 1
                    counterLabel.Text = tostring(commandCount)
                end
            else
                addLog("Player not found: " .. targetName)
            end
        else
            addLog("Usage: " .. prefix .. command .. " <player name>")
        end

    elseif command == "bring" then
        if not hasPermission(player, "Head Admin") then
            addLog("Permission denied: Head Admin required")
            return
        end
        if targetName then
            local target = findPlayer(targetName)
            if target then
                if target == player then
                    addLog("You cannot bring yourself!")
                else
                    messyFling(target)
                    commandCount = commandCount + 1
                    counterLabel.Text = tostring(commandCount)
                    addLog(player.Name .. " used bring on " .. target.Name)
                end
            else
                addLog("Player not found: " .. targetName)
            end
        else
            addLog("Usage: " .. prefix .. "bring <player name>")
        end

    elseif command == "dex" or command == "explorer" then
        if not hasPermission(player, "Admin") then
            addLog("Permission denied: Admin required")
            return
        end
        openDexExplorer()
        commandCount = commandCount + 1
        counterLabel.Text = tostring(commandCount)

    elseif command == "toolteleport" then
        if not hasPermission(player, "Moderator") then
            addLog("Permission denied: Moderator required")
            return
        end
        loadToolTeleport()
        commandCount = commandCount + 1
        counterLabel.Text = tostring(commandCount)

    elseif command == "antivoid" then
        if not hasPermission(player, "Admin") then
            addLog("Permission denied: Admin required")
            return
        end
        loadAntiVoid()
        commandCount = commandCount + 1
        counterLabel.Text = tostring(commandCount)

    elseif command == "antisit" then
        if not hasPermission(player, "Admin") then
            addLog("Permission denied: Admin required")
            return
        end
        toggleAntiSit()
        commandCount = commandCount + 1
        counterLabel.Text = tostring(commandCount)

    elseif command == "infjump" then
        if not hasPermission(player, "Moderator") then
            addLog("Permission denied: Moderator required")
            return
        end
        loadInfiniteJump()
        commandCount = commandCount + 1
        counterLabel.Text = tostring(commandCount)

    elseif command == "antifling" then
        if not hasPermission(player, "Moderator") then
            addLog("Permission denied: Moderator required")
            return
        end
        toggleAntiFling()
        commandCount = commandCount + 1
        counterLabel.Text = tostring(commandCount)

    elseif command == "cmdbar2" then
        if not hasPermission(player, "Moderator") then
            addLog("Permission denied: Moderator required")
            return
        end
        cmdbarFrame.Visible = not cmdbarFrame.Visible
        if cmdbarFrame.Visible then cmdbarInput:CaptureFocus() end

    elseif command == "serverinfo" or command == "info" then
        showServerInfo()
        commandCount = commandCount + 1
        counterLabel.Text = tostring(commandCount)
        addLog(player.Name .. " viewed server info")

    elseif command == "prefix" then
        if not hasPermission(player, "Moderator") then
            addLog("Permission denied: Moderator required")
            return
        end
        if targetName and #targetName == 1 then
            prefix = targetName
            updatePrefixDisplay()
            addLog("Prefix changed to: " .. prefix)
        else
            addLog("Usage: " .. prefix .. "prefix <single character>")
        end

    elseif command == "rejoin" then
        game:GetService("TeleportService"):Teleport(game.PlaceId)

    elseif command == "reset" then
        if player.Character then
            player.Character:BreakJoints()
            addLog(player.Name .. " reset their character")
        end

    elseif command == "cmds" or command == "commands" then
        showCommandsPanel()
        addLog(player.Name .. " viewed the commands list")
    end
end

-- ============================================
-- CMDBAR2 EXECUTE BUTTON (defined AFTER executeCommand)
-- ============================================
local function executeCmdbarCommand()
    local text = cmdbarInput.Text
    if text ~= "" then
        addLog("Cmdbar2 executed: " .. text)
        executeCommand(text)
        cmdbarInput.Text = prefix
    end
end

executeBtn.MouseButton1Click:Connect(executeCmdbarCommand)

cmdbarInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then executeCmdbarCommand() end
end)

-- ============================================
-- CHAT HANDLER
-- ============================================
player.Chatted:Connect(function(msg)
    executeCommand(msg)
end)

-- ============================================
-- LOG PANEL TOGGLE BUTTON
-- ============================================
local rightSectionButton = Instance.new("TextButton")
rightSectionButton.Size = UDim2.new(1, 0, 1, 0)
rightSectionButton.Position = UDim2.new(0, 0, 0, 0)
rightSectionButton.BackgroundTransparency = 1
rightSectionButton.Text = ""
rightSectionButton.Parent = rightSection

rightSectionButton.MouseButton1Click:Connect(function()
    logPanel.Visible = not logPanel.Visible
    if commandPanel.Visible then commandPanel.Visible = false end
end)

-- ============================================
-- EVENT CONNECTIONS
-- ============================================
stopSpectateButton.MouseButton1Click:Connect(function()
    stopSpectating()
end)

player.CharacterAdded:Connect(function(character)
    if isSpectating then stopSpectating() end
end)

game.Players.PlayerRemoving:Connect(function(leavingPlayer)
    if isSpectating and currentSpectateTarget == leavingPlayer then
        addLog("Spectate target left the game!")
        stopSpectating()
    end
end)

-- ============================================
-- STARTUP
-- ============================================
updateBorderColor()
addLog("=== ADMIN TITLEBAR LOADED ===")
addLog("Your rank: " .. getPlayerRank(player))
addLog("Type " .. prefix .. "cmds to see all commands")

print("=== Admin Commands + Titlebar Loaded ===")
print("Current prefix: " .. prefix)
print("Your rank: " .. getPlayerRank(player))
