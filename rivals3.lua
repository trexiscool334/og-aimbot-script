-- Aimbot GUI Script
-- Features: Toggle, Smoothness, FOV adjustment, Keybind (RightShift)

local plrs = game:GetService("Players")
local rs = game:GetService("RunService")
local uis = game:GetService("UserInputService")
local lp = plrs.LocalPlayer
local cam = workspace.CurrentCamera

-- Global Config
getgenv().Aimbot = true
getgenv().Smoothness = 0.5
getgenv().FOV = 300
getgenv().ESP = true
getgenv().ESPBoxes = true
getgenv().ESPNames = true
getgenv().ESPDistance = true
getgenv().ESPHealth = true
getgenv().Chams = true
getgenv().ChamsAlpha = 0.4
getgenv().ChamsVisibleColor = Color3.fromRGB(150, 200, 60)
getgenv().ChamsOccludedColor = Color3.fromRGB(200, 50, 50)

-- Accent color
local ACCENT = Color3.fromRGB(150, 200, 60)

-- FOV Circle setup
local circle = Drawing.new("Circle")
circle.Thickness = 2
circle.Visible = true
circle.Color = Color3.fromRGB(230, 50, 50)
circle.Transparency = 0.6
circle.NumSides = 64

-- GUI Implementation
local CoreGui = game:GetService("CoreGui")
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "og scripts"
screenGui.Parent = CoreGui
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 300, 0, 350)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -175)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "OG SCRIPTS"
title.TextColor3 = ACCENT
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local line = Instance.new("Frame")
line.Size = UDim2.new(0.9, 0, 0, 2)
line.Position = UDim2.new(0.05, 0, 0, 40)
line.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
line.BorderSizePixel = 0
line.Parent = mainFrame

-- Helper UI Function
local function createToggle(name, text, pos, default)
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Name = name
    toggleBtn.Size = UDim2.new(0.8, 0, 0, 35)
    toggleBtn.Position = pos
    toggleBtn.BackgroundColor3 = default and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(40, 40, 40)
    toggleBtn.Text = text .. (default and ": ON" or ": OFF")
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.Font = Enum.Font.Gotham
    toggleBtn.TextSize = 14
    toggleBtn.Parent = mainFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = toggleBtn
    
    return toggleBtn
end

local function createSlider(name, text, pos, min, max, default)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.8, 0, 0, 20)
    label.Position = pos
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.Parent = mainFrame

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.8, 0, 0, 30)
    box.Position = pos + UDim2.new(0, 0, 0, 25)
    box.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    box.Text = tostring(default)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = Enum.Font.Gotham
    box.TextSize = 14
    box.Parent = mainFrame
    
    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 6)
    boxCorner.Parent = box
    
    return box, label
end

-- ESP Utility Functions
local espObjects = {}

local function worldToViewport(pos)
    local screenPos, onScreen = cam:WorldToViewportPoint(pos)
    return Vector2.new(screenPos.X, screenPos.Y), onScreen, screenPos.Z
end

local function isOccluded(character)
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return true end
    local origin = cam.CFrame.Position
    local dir = (hrp.Position - origin)
    local ray = Ray.new(origin, dir)
    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {character, lp.Character})
    return hit ~= nil
end

local function removeESP(player)
    if espObjects[player] then
        if espObjects[player].container then
            espObjects[player].container:Destroy()
        end
        espObjects[player] = nil
    end
end

local function createESP(player)
    if player == lp then return end
    removeESP(player)

    local container = Instance.new("Folder")
    container.Name = player.Name .. "_ESP"
    container.Parent = screenGui

    espObjects[player] = {container = container}

    -- Box
    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 2
    box.BorderColor3 = ACCENT
    box.Size = UDim2.new(0, 0, 0, 0)
    box.Parent = container
    espObjects[player].box = box

    -- Name label
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.new(1,1,1)
    nameLabel.TextStrokeTransparency = 0.5
    nameLabel.TextSize = 13
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Text = player.Name
    nameLabel.Size = UDim2.new(0, 100, 0, 16)
    nameLabel.Parent = container
    espObjects[player].nameLabel = nameLabel

    -- Distance label
    local distLabel = Instance.new("TextLabel")
    distLabel.Name = "DistLabel"
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(200,200,200)
    distLabel.TextStrokeTransparency = 0.5
    distLabel.TextSize = 11
    distLabel.Font = Enum.Font.Gotham
    distLabel.Size = UDim2.new(0, 100, 0, 14)
    distLabel.Parent = container
    espObjects[player].distLabel = distLabel

    -- Health bar background
    local healthBG = Instance.new("Frame")
    healthBG.Name = "HealthBG"
    healthBG.BackgroundColor3 = Color3.fromRGB(30,30,30)
    healthBG.BorderSizePixel = 0
    healthBG.Parent = container
    espObjects[player].healthBG = healthBG

    -- Health bar fill
    local healthFill = Instance.new("Frame")
    healthFill.Name = "HealthFill"
    healthFill.BackgroundColor3 = Color3.fromRGB(100, 220, 60)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBG
    espObjects[player].healthFill = healthFill

    -- Chams (Highlight)
    local chams = Instance.new("Highlight")
    chams.Name = "Chams"
    chams.FillColor = getgenv().ChamsVisibleColor
    chams.OutlineColor = getgenv().ChamsVisibleColor
    chams.FillTransparency = 1 - getgenv().ChamsAlpha
    chams.OutlineTransparency = 0
    chams.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    chams.Enabled = false
    chams.Parent = container
    espObjects[player].chams = chams
end

local function updateESP(player)
    local objs = espObjects[player]
    if not objs then return end

    local char = player.Character
    local humanoid = char and char:FindFirstChild("Humanoid")
    if not char or not humanoid or humanoid.Health <= 0 then
        for _, obj in pairs(objs) do
            if obj:IsA("GuiObject") then obj.Visible = false
            elseif obj:IsA("Highlight") then obj.Enabled = false end
        end
        return
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not hrp or not head then return end

    local topPos, topOnScreen = worldToViewport(head.Position + Vector3.new(0, 0.7, 0))
    local botPos, botOnScreen = worldToViewport(hrp.Position - Vector3.new(0, 3, 0))

    local visible = topOnScreen or botOnScreen
    local occluded = isOccluded(char)

    -- Box
    if objs.box then
        objs.box.Visible = getgenv().ESP and getgenv().ESPBoxes and visible
        if visible then
            local h = math.abs(botPos.Y - topPos.Y)
            local w = h * 0.6
            local cx = (topPos.X + botPos.X) / 2
            objs.box.Position = UDim2.new(0, cx - w/2, 0, topPos.Y)
            objs.box.Size = UDim2.new(0, w, 0, h)
            objs.box.BorderColor3 = occluded and getgenv().ChamsOccludedColor or ACCENT
        end
    end

    -- Name
    if objs.nameLabel then
        objs.nameLabel.Visible = getgenv().ESP and getgenv().ESPNames and visible
        if visible then
            objs.nameLabel.Position = UDim2.new(0, topPos.X - 50, 0, topPos.Y - 18)
        end
    end

    -- Distance
    if objs.distLabel then
        local dist = math.floor((hrp.Position - cam.CFrame.Position).Magnitude)
        objs.distLabel.Visible = getgenv().ESP and getgenv().ESPDistance and visible
        if visible then
            objs.distLabel.Text = dist .. "m"
            objs.distLabel.Position = UDim2.new(0, botPos.X - 50, 0, botPos.Y + 2)
        end
    end

    -- Health bar
    if objs.healthBG and humanoid then
        local h = math.abs(botPos.Y - topPos.Y)
        local w = h * 0.6
        local cx = (topPos.X + botPos.X) / 2
        objs.healthBG.Visible = getgenv().ESP and getgenv().ESPHealth and visible
        objs.healthBG.Position = UDim2.new(0, cx - w/2 - 6, 0, topPos.Y)
        objs.healthBG.Size = UDim2.new(0, 4, 0, h)
        local pct = humanoid.Health / humanoid.MaxHealth
        objs.healthFill.Size = UDim2.new(1, 0, pct, 0)
        objs.healthFill.Position = UDim2.new(0, 0, 1 - pct, 0)
        objs.healthFill.BackgroundColor3 = Color3.fromRGB(
            math.floor(255 * (1 - pct)),
            math.floor(255 * pct),
            0
        )
    end

    -- Chams
    if objs.chams then
        objs.chams.Enabled = getgenv().Chams
        if getgenv().Chams then
            objs.chams.Adornee = char
            local col = occluded and getgenv().ChamsOccludedColor or getgenv().ChamsVisibleColor
            objs.chams.FillColor = col
            objs.chams.OutlineColor = col
            objs.chams.FillTransparency = occluded and (1 - getgenv().ChamsAlpha * 0.5) or (1 - getgenv().ChamsAlpha)
        else
            objs.chams.Adornee = nil
        end
    end
end

-- Controls
local aimbotToggle = createToggle("AimbotToggle", "Enable Aimbot", UDim2.new(0.1, 0, 0, 60), getgenv().Aimbot)
local smoothnessBox, smoothnessLabel = createSlider("SmoothnessSlider", "Smoothness (0-1)", UDim2.new(0.1, 0, 0, 110), 0, 1, getgenv().Smoothness)
local fovBox, fovLabel = createSlider("FOVSlider", "FOV Radius", UDim2.new(0.1, 0, 0, 180), 0, 1000, getgenv().FOV)

local closeLabel = Instance.new("TextLabel")
closeLabel.Size = UDim2.new(1, 0, 0, 20)
closeLabel.Position = UDim2.new(0, 0, 1, -30)
closeLabel.BackgroundTransparency = 1
closeLabel.Text = "Press [RightShift] to Toggle Menu"
closeLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
closeLabel.TextSize = 12
closeLabel.Font = Enum.Font.Gotham
closeLabel.Parent = mainFrame

-- UI Logic
aimbotToggle.MouseButton1Click:Connect(function()
    getgenv().Aimbot = not getgenv().Aimbot
    aimbotToggle.Text = "Enable Aimbot: " .. (getgenv().Aimbot and "ON" or "OFF")
    aimbotToggle.BackgroundColor3 = getgenv().Aimbot and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(40, 40, 40)
end)

smoothnessBox.FocusLost:Connect(function()
    local val = tonumber(smoothnessBox.Text)
    if val then
        getgenv().Smoothness = math.clamp(val, 0, 1)
        smoothnessBox.Text = tostring(getgenv().Smoothness)
        smoothnessLabel.Text = "Smoothness (0-1): " .. tostring(getgenv().Smoothness)
    end
end)

fovBox.FocusLost:Connect(function()
    local val = tonumber(fovBox.Text)
    if val then
        getgenv().FOV = math.clamp(val, 0, 2000)
        fovBox.Text = tostring(getgenv().FOV)
        fovLabel.Text = "FOV Radius: " .. tostring(getgenv().FOV)
    end
end)

uis.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

-- Additional ESP Controls
local espToggle = createToggle("ESPToggle", "Enable ESP", UDim2.new(0.1, 0, 0, 250), getgenv().ESP)
local chamsToggle = createToggle("ChamsToggle", "Enable Chams", UDim2.new(0.1, 0, 0, 300), getgenv().Chams)

-- Resize mainFrame to fit new toggles
mainFrame.Size = UDim2.new(0, 300, 0, 450)

-- UI Logic for ESP
espToggle.MouseButton1Click:Connect(function()
    getgenv().ESP = not getgenv().ESP
    espToggle.Text = "Enable ESP: " .. (getgenv().ESP and "ON" or "OFF")
    espToggle.BackgroundColor3 = getgenv().ESP and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(40, 40, 40)
end)

chamsToggle.MouseButton1Click:Connect(function()
    getgenv().Chams = not getgenv().Chams
    chamsToggle.Text = "Enable Chams: " .. (getgenv().Chams and "ON" or "OFF")
    chamsToggle.BackgroundColor3 = getgenv().Chams and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(40, 40, 40)
end)

-- Player hooks
local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function()
        task.wait(1)
        createESP(player)
    end)
    if player.Character then
        task.wait(1)
        createESP(player)
    end
end

for _, player in pairs(plrs:GetPlayers()) do
    if player ~= lp then onPlayerAdded(player) end
end
plrs.PlayerAdded:Connect(onPlayerAdded)
plrs.PlayerRemoving:Connect(removeESP)

-- Aimbot Logic
local function get_target()
    local target = nil
    local dist = getgenv().FOV
    local mouse = uis:GetMouseLocation()

    for _, v in pairs(plrs:GetPlayers()) do
        if v ~= lp and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            local part = v.Character:FindFirstChild("HeadHB") or v.Character:FindFirstChild("Head") or v.Character:FindFirstChild("UpperTorso")
            
            if part then
                local pos, on_screen = cam:WorldToViewportPoint(part.Position)
                if on_screen then
                    local mag = (Vector2.new(pos.X, pos.Y) - mouse).Magnitude
                    if mag < dist then
                        dist = mag
                        target = part
                    end
                end
            end
        end
    end
    return target
end

rs.RenderStepped:Connect(function()
    circle.Visible = getgenv().Aimbot
    circle.Radius = getgenv().FOV
    circle.Position = uis:GetMouseLocation()

    -- ESP Update
    for _, player in pairs(plrs:GetPlayers()) do
        if player ~= lp then
            updateESP(player)
        end
    end

    if uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) and getgenv().Aimbot then
        local target = get_target()
        if target then
            local pos, _ = cam:WorldToViewportPoint(target.Position)
            local mouse_loc = uis:GetMouseLocation()
            
            -- calculate relative movement
            local x = (pos.X - mouse_loc.X) * getgenv().Smoothness
            local y = (pos.Y - mouse_loc.Y) * getgenv().Smoothness
            
            if mousemoverel then
                mousemoverel(x, y)
            end
        end
    end
end)
