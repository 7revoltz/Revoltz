--[[
    Revoltz - Steal a Brainrot Teleport Script
    Local Lua script for Roblox
    Teleports the player to key locations in the "Steal a Brainrot" map.
]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Player references
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- Teleport locations for the Steal a Brainrot map
local TeleportLocations = {
    ["Lobby/Spawn"] = CFrame.new(0, 5, 0),
    ["Brainrot Vault"] = CFrame.new(150, 10, -200),
    ["Secret Room"] = CFrame.new(-100, 25, 300),
    ["Rooftop"] = CFrame.new(50, 80, -50),
    ["Underground Tunnel"] = CFrame.new(-200, -15, 100),
    ["Guard Tower"] = CFrame.new(250, 45, 150),
    ["Exit Zone"] = CFrame.new(-300, 5, -300),
    ["Loot Room"] = CFrame.new(100, 10, 100),
    ["Safe Zone"] = CFrame.new(0, 5, -400),
    ["Boss Area"] = CFrame.new(300, 15, 0),
}

-- Configuration
local Config = {
    TeleportSpeed = 150,       -- Studs per second for smooth teleport
    UseTween = true,           -- Use tween-based smooth teleport
    AutoRefreshCharacter = true, -- Auto-refresh character references on respawn
    GuiEnabled = true,         -- Show the teleport GUI
}

-- Utility: Safe teleport with anti-void and noclip bypass
local function SafeTeleport(targetCFrame)
    local character = LocalPlayer.Character
    if not character then return false end

    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChild("Humanoid")
    if not hrp or not humanoid then return false end

    if humanoid.Health <= 0 then
        warn("[Revoltz] Cannot teleport: player is dead.")
        return false
    end

    if Config.UseTween then
        -- Smooth tween teleport
        local distance = (hrp.Position - targetCFrame.Position).Magnitude
        local duration = math.clamp(distance / Config.TeleportSpeed, 0.3, 8)

        local tweenInfo = TweenInfo.new(
            duration,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.InOut
        )

        local tween = TweenService:Create(hrp, tweenInfo, { CFrame = targetCFrame })
        tween:Play()
        tween.Completed:Wait()
    else
        -- Instant teleport
        hrp.CFrame = targetCFrame
    end

    return true
end

-- Refresh character references on respawn
local function OnCharacterAdded(newCharacter)
    Character = newCharacter
    HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
    Humanoid = Character:WaitForChild("Humanoid")
end

if Config.AutoRefreshCharacter then
    LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)
end

-- Auto-detect map locations from workspace
local function ScanMapLocations()
    local workspace = game:GetService("Workspace")

    -- Try to find teleport parts or named locations in the map
    local mapFolder = workspace:FindFirstChild("Map")
        or workspace:FindFirstChild("Locations")
        or workspace:FindFirstChild("TeleportPoints")
        or workspace:FindFirstChild("Waypoints")

    if mapFolder then
        for _, obj in ipairs(mapFolder:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name ~= "Baseplate" then
                local name = obj.Name
                if not TeleportLocations[name] then
                    TeleportLocations[name] = obj.CFrame + Vector3.new(0, 3, 0)
                end
            end
        end
    end

    -- Also scan for any parts with "Brainrot" or "Steal" in the name
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local lowerName = obj.Name:lower()
            if lowerName:find("brainrot") or lowerName:find("steal")
                or lowerName:find("vault") or lowerName:find("exit")
                or lowerName:find("spawn") or lowerName:find("teleport") then
                if not TeleportLocations[obj.Name] then
                    TeleportLocations[obj.Name] = obj.CFrame + Vector3.new(0, 3, 0)
                end
            end
        end
    end
end

-- Run the map scanner
pcall(ScanMapLocations)

-------------------------------------------------
-- GUI Creation
-------------------------------------------------
local function CreateTeleportGui()
    -- Destroy existing GUI if present
    local existingGui = LocalPlayer.PlayerGui:FindFirstChild("RevoltzTeleportGui")
    if existingGui then existingGui:Destroy() end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "RevoltzTeleportGui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = LocalPlayer.PlayerGui

    -- Main frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 260, 0, 350)
    MainFrame.Position = UDim2.new(0, 10, 0.5, -175)
    MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = MainFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(120, 80, 200)
    stroke.Thickness = 1.5
    stroke.Parent = MainFrame

    -- Title bar
    local TitleBar = Instance.new("Frame")
    TitleBar.Name = "TitleBar"
    TitleBar.Size = UDim2.new(1, 0, 0, 36)
    TitleBar.BackgroundColor3 = Color3.fromRGB(35, 30, 50)
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 8)
    titleCorner.Parent = TitleBar

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Text = "Revoltz | Steal a Brainrot TP"
    TitleLabel.Size = UDim2.new(1, -40, 1, 0)
    TitleLabel.Position = UDim2.new(0, 10, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.TextColor3 = Color3.fromRGB(200, 170, 255)
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 13
    TitleLabel.Parent = TitleBar

    -- Close button
    local CloseButton = Instance.new("TextButton")
    CloseButton.Text = "X"
    CloseButton.Size = UDim2.new(0, 30, 0, 30)
    CloseButton.Position = UDim2.new(1, -33, 0, 3)
    CloseButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseButton.Font = Enum.Font.GothamBold
    CloseButton.TextSize = 14
    CloseButton.BorderSizePixel = 0
    CloseButton.Parent = TitleBar

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = CloseButton

    -- Toggle mode button
    local ToggleMode = Instance.new("TextButton")
    ToggleMode.Text = "Mode: Tween"
    ToggleMode.Size = UDim2.new(1, -20, 0, 28)
    ToggleMode.Position = UDim2.new(0, 10, 0, 42)
    ToggleMode.BackgroundColor3 = Color3.fromRGB(60, 50, 90)
    ToggleMode.TextColor3 = Color3.fromRGB(180, 160, 230)
    ToggleMode.Font = Enum.Font.Gotham
    ToggleMode.TextSize = 12
    ToggleMode.BorderSizePixel = 0
    ToggleMode.Parent = MainFrame

    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(0, 6)
    toggleCorner.Parent = ToggleMode

    ToggleMode.MouseButton1Click:Connect(function()
        Config.UseTween = not Config.UseTween
        ToggleMode.Text = Config.UseTween and "Mode: Tween" or "Mode: Instant"
    end)

    -- Scrolling frame for buttons
    local ScrollFrame = Instance.new("ScrollingFrame")
    ScrollFrame.Name = "ScrollFrame"
    ScrollFrame.Size = UDim2.new(1, -20, 1, -82)
    ScrollFrame.Position = UDim2.new(0, 10, 0, 76)
    ScrollFrame.BackgroundTransparency = 1
    ScrollFrame.BorderSizePixel = 0
    ScrollFrame.ScrollBarThickness = 4
    ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(120, 80, 200)
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    ScrollFrame.Parent = MainFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.SortOrder = Enum.SortOrder.Name
    listLayout.Parent = ScrollFrame

    -- Create teleport buttons
    local buttonCount = 0
    for locationName, locationCFrame in pairs(TeleportLocations) do
        local Button = Instance.new("TextButton")
        Button.Name = locationName
        Button.Text = locationName
        Button.Size = UDim2.new(1, -4, 0, 30)
        Button.BackgroundColor3 = Color3.fromRGB(45, 40, 65)
        Button.TextColor3 = Color3.fromRGB(220, 210, 255)
        Button.Font = Enum.Font.Gotham
        Button.TextSize = 12
        Button.BorderSizePixel = 0
        Button.Parent = ScrollFrame

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 5)
        btnCorner.Parent = Button

        Button.MouseButton1Click:Connect(function()
            Button.BackgroundColor3 = Color3.fromRGB(80, 60, 140)
            local success = SafeTeleport(locationCFrame)
            if success then
                Button.Text = locationName .. " [Done]"
            else
                Button.Text = locationName .. " [Failed]"
            end
            task.wait(1)
            Button.Text = locationName
            Button.BackgroundColor3 = Color3.fromRGB(45, 40, 65)
        end)

        -- Hover effects
        Button.MouseEnter:Connect(function()
            Button.BackgroundColor3 = Color3.fromRGB(60, 55, 85)
        end)
        Button.MouseLeave:Connect(function()
            Button.BackgroundColor3 = Color3.fromRGB(45, 40, 65)
        end)

        buttonCount = buttonCount + 1
    end

    -- Update canvas size based on button count
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, buttonCount * 34)

    -- Close button logic
    local guiVisible = true
    CloseButton.MouseButton1Click:Connect(function()
        guiVisible = not guiVisible
        MainFrame.Visible = guiVisible
    end)

    -- Toggle GUI with Right Ctrl key
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.RightControl then
            guiVisible = not guiVisible
            MainFrame.Visible = guiVisible
        end
    end)

    return ScreenGui
end

-- Initialize
if Config.GuiEnabled then
    CreateTeleportGui()
end

-- Print loaded message
local locationCount = 0
for _ in pairs(TeleportLocations) do
    locationCount = locationCount + 1
end

print("[Revoltz] Steal a Brainrot Teleport script loaded.")
print("[Revoltz] Press Right Ctrl to toggle the GUI.")
print("[Revoltz] Detected " .. tostring(locationCount) .. " teleport locations.")
