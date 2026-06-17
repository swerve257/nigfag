--[[
  🌟 BLADE BALL VIP UTILITY SCRIPT
  🎮 Optimized for: Delta, Codex, Fluxus, and Universal Executors
  🚀 Features: Configurable Auto-Block & Responsive Range Visual Indicator
  📅 Generated: 6/17/2026
--]]

-- User Configured Variables (Synced from Web Interface)
_G.AutoBlock_Spam = true
_G.Block_CPS = 35 -- Clicks per second interval
_G.Block_Interval = 0.0286 -- Derived interval: 1 / CPS
_G.Indicator_Enabled = true
_G.Indicator_Threshold = 32 -- Max range in studs
_G.Visual_Style = "sidebar" -- ring, vignette, sidebar
_G.Remote_Name = "Parry" -- Dynamic Remote hook

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local PrimaryPart = Character:WaitForChild("HumanoidRootPart")

-- Watch for Character changes
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    PrimaryPart = char:WaitForChild("HumanoidRootPart")
end)

-- Find Active Ball Utility
local function getActiveBall()
    -- Look in workspace.Balls (typical Blade Ball structure)
    local ballsFolder = workspace:FindFirstChild("Balls")
    if ballsFolder then
        for _, ball in ipairs(ballsFolder:GetChildren()) do
            if ball:GetAttribute("Zooming") or ball:FindFirstChild("zoom") or ball:IsA("BasePart") then
                return ball
            end
        end
    end
    -- Fallback: standard recursive scan for typical names
    for _, ball in ipairs(workspace:GetChildren()) do
        if ball.Name == "Ball" or ball.Name == "BladeBall" or ball:FindFirstChild("BallType") then
            return ball
        end
    end
    return nil
end

-- Core Parry Action Function
local function triggerParry()
    -- Method 1: Target Roblox Remote (The most efficient and lag-free method)
    local remote = ReplicatedStorage:FindFirstChild(_G.Remote_Name, true) or ReplicatedStorage:FindFirstChild("Parry", true)
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer()
    else
        -- Method 2: Fallback key actuation (Universal standard)
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
        task.wait(0.01)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
    end
end

-- Create Executive ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BladeBallVIPGui"
ScreenGui.ResetOnSpawn = false
-- Safe check for exploit execution environments
if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
end
ScreenGui.Parent = game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")

-- MAIN HUD FRAME
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 240)
MainFrame.Position = UDim2.new(0.5, -160, 0.4, -120)
MainFrame.BackgroundColor3 = Color3.fromHex("#0F172A")
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromHex("#10B981")
MainFrame.Active = true
MainFrame.Parent = ScreenGui

-- Corner Styling
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = MainFrame

-- Custom Modern Dragging Implementation (Optimized for Mobile & Delta Executor Touch Controls)
local dragging
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- GUI HEADER
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromHex("#1E293B")
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 8)
HeaderCorner.Parent = Header

-- Title Line
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -50, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "BLADE BALL VIP v1.4"
TitleLabel.TextColor3 = Color3.fromHex("#F8FAFC")
TitleLabel.Font = Enum.Font.RobotoMono
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(239, 68, 68) -- Red Accent
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- AUTOBLOCK TOGGLE BUTTON (SPAMMER ENGINE)
local AutoBlockToggle = Instance.new("TextButton")
AutoBlockToggle.Name = "AutoBlockToggle"
AutoBlockToggle.Size = UDim2.new(0, 296, 0, 46)
AutoBlockToggle.Position = UDim2.new(0, 12, 0, 55)
AutoBlockToggle.BackgroundColor3 = Color3.fromHex("#1E293B")
AutoBlockToggle.BorderSizePixel = 1
AutoBlockToggle.BorderColor3 = Color3.fromHex("#10B981")
AutoBlockToggle.Text = "AUTO BLOCK: OFF"
AutoBlockToggle.TextColor3 = Color3.fromRGB(239, 68, 68) -- Set red by default
AutoBlockToggle.Font = Enum.Font.SourceSansBold
AutoBlockToggle.TextSize = 14
AutoBlockToggle.Parent = MainFrame

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = AutoBlockToggle

-- VISUAL TRACKER TOGGLE
local IndicatorToggle = Instance.new("TextButton")
IndicatorToggle.Name = "IndicatorToggle"
IndicatorToggle.Size = UDim2.new(0, 296, 0, 46)
IndicatorToggle.Position = UDim2.new(0, 12, 0, 110)
IndicatorToggle.BackgroundColor3 = Color3.fromHex("#1E293B")
IndicatorToggle.BorderSizePixel = 1
IndicatorToggle.BorderColor3 = Color3.fromRGB(50, 50, 50)
IndicatorToggle.Text = "VISUAL INDICATOR: " .. (triggered and "ON" or "OFF")
IndicatorToggle.Text = _G.Indicator_Enabled and "BALL INDICATOR: ON" or "BALL INDICATOR: OFF"
IndicatorToggle.TextColor3 = _G.Indicator_Enabled and Color3.fromHex("#10B981") or Color3.fromRGB(150, 150, 150)
IndicatorToggle.Font = Enum.Font.SourceSansBold
IndicatorToggle.TextSize = 14
IndicatorToggle.Parent = MainFrame

local IndicatorCorner = Instance.new("UICorner")
IndicatorCorner.CornerRadius = UDim.new(0, 6)
IndicatorCorner.Parent = IndicatorToggle

-- CPS SHOW AND SLIDE DISPLAY
local StatLabel = Instance.new("TextLabel")
StatLabel.Name = "StatLabel"
StatLabel.Size = UDim2.new(0, 296, 0, 30)
StatLabel.Position = UDim2.new(0, 12, 0, 165)
StatLabel.BackgroundTransparency = 1
StatLabel.Text = "Spam Frequency: " .. tostring(_G.Block_CPS) .. " CPS (" .. tostring(_G.Block_Interval) .. "s wait)"
StatLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
StatLabel.Font = Enum.Font.SourceSans
StatLabel.TextSize = 13
StatLabel.Parent = MainFrame

-- Credit tagline for Delta compatibility
local FooterLabel = Instance.new("TextLabel")
FooterLabel.Name = "FooterLabel"
FooterLabel.Size = UDim2.new(0, 296, 0, 25)
FooterLabel.Position = UDim2.new(0, 12, 0, 205)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Text = "Platform Mode: MOBILE | Delta Core Checked ✅"
FooterLabel.TextColor3 = Color3.fromRGB(100, 116, 139)
FooterLabel.Font = Enum.Font.SourceSansItalic
FooterLabel.TextSize = 12
FooterLabel.Parent = MainFrame

-- VISUAL CORNER INDICATOR OR RING (On Screen Overlay)
local IndicatorOverlay = Instance.new("Frame")
IndicatorOverlay.Name = "BallIndicatorOverlay"
if _G.Visual_Style == "ring" then
    IndicatorOverlay.Size = UDim2.new(0, 80, 0, 80)
    IndicatorOverlay.Position = UDim2.new(0.5, -40, 0.5, -40)
    IndicatorOverlay.BackgroundTransparency = 1
    
    local RingBorder = Instance.new("UIStroke")
    RingBorder.Thickness = 4
    RingBorder.Color = Color3.fromRGB(0, 255, 0)
    RingBorder.Parent = IndicatorOverlay
    
    local OverlayCorner = Instance.new("UICorner")
    OverlayCorner.CornerRadius = UDim.new(1, 0)
    OverlayCorner.Parent = IndicatorOverlay
elseif _G.Visual_Style == "vignette" then
    IndicatorOverlay.Size = UDim2.new(1, 0, 1, 0)
    IndicatorOverlay.Position = UDim2.new(0, 0, 0, 0)
    IndicatorOverlay.BackgroundTransparency = 0.85
    IndicatorOverlay.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    IndicatorOverlay.BorderSizePixel = 0
else -- Side bar indicator
    IndicatorOverlay.Size = UDim2.new(0, 200, 0, 35)
    IndicatorOverlay.Position = UDim2.new(0.5, -100, 0, 50)
    IndicatorOverlay.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    IndicatorOverlay.BorderSizePixel = 1
    
    local OverlayCorner = Instance.new("UICorner")
    OverlayCorner.CornerRadius = UDim.new(0, 6)
    OverlayCorner.Parent = IndicatorOverlay
    
    local SideText = Instance.new("TextLabel")
    SideText.Name = "SideText"
    SideText.Size = UDim2.new(1, 0, 1, 0)
    SideText.BackgroundTransparency = 1
    SideText.Text = "BALL APPROACH RATE: SAFE"
    SideText.TextColor3 = Color3.fromRGB(0, 255, 0)
    SideText.Font = Enum.Font.SourceSansBold
    SideText.TextSize = 14
    SideText.Parent = IndicatorOverlay
end
IndicatorOverlay.Visible = _G.Indicator_Enabled
IndicatorOverlay.Parent = ScreenGui

-- Wire toggle handlers
AutoBlockToggle.MouseButton1Click:Connect(function()
    _G.AutoBlock_Spam = not _G.AutoBlock_Spam
    if _G.AutoBlock_Spam then
        AutoBlockToggle.Text = "AUTO BLOCK: SPAM ACTIVE"
        AutoBlockToggle.TextColor3 = Color3.fromHex("#10B981")
    else
        AutoBlockToggle.Text = "AUTO BLOCK: OFF"
        AutoBlockToggle.TextColor3 = Color3.fromRGB(239, 68, 68)
    end
end)

IndicatorToggle.MouseButton1Click:Connect(function()
    _G.Indicator_Enabled = not _G.Indicator_Enabled
    IndicatorOverlay.Visible = _G.Indicator_Enabled
    if _G.Indicator_Enabled then
        IndicatorToggle.Text = "BALL INDICATOR: ON"
        IndicatorToggle.TextColor3 = Color3.fromHex("#10B981")
    else
        IndicatorToggle.Text = "BALL INDICATOR: OFF"
        IndicatorToggle.TextColor3 = Color3.fromRGB(150, 150, 150)
    end
end)

-- Main Looping Engine for Parrying & Ball Distance Checks
task.spawn(function()
    while true do
        task.wait(0.01) -- Constant fast validation cycle
        
        if not ScreenGui or not ScreenGui.Parent then break end
        if not PrimaryPart then 
            local char = LocalPlayer.Character
            if char then PrimaryPart = char:FindFirstChild("HumanoidRootPart") end
        end
        
        if PrimaryPart then
            local activeBall = getActiveBall()
            if activeBall and activeBall:IsA("BasePart") then
                local ballPos = activeBall.Position
                local playerPos = PrimaryPart.Position
                local distance = (ballPos - playerPos).Magnitude
                
                -- Update Visual Indicator state
                if _G.Indicator_Enabled then
                    if distance <= _G.Indicator_Threshold then
                        -- Change to Alert (Red/Warning state)
                        if _G.Visual_Style == "ring" then
                            local stroke = IndicatorOverlay:FindFirstChildOfClass("UIStroke")
                            if stroke then stroke.Color = Color3.fromRGB(255, 0, 0) end
                        elseif _G.Visual_Style == "vignette" then
                            IndicatorOverlay.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                            IndicatorOverlay.BackgroundTransparency = 0.70
                        else
                            IndicatorOverlay.BackgroundColor3 = Color3.fromRGB(120, 10, 10)
                            local sideText = IndicatorOverlay:FindFirstChild("SideText")
                            if sideText then
                                sideText.Text = "BALL IN RANGE (" .. string.format("%.1f", distance) .. " STUDS)"
                                sideText.TextColor3 = Color3.fromRGB(255, 30, 30)
                            end
                        end
                        
                        -- Execute Autoblock trigger inside range if enabled
                        if _G.AutoBlock_Spam then
                            triggerParry()
                            -- Throttle according to user chosen CPS settings
                            task.wait(_G.Block_Interval)
                        end
                    else
                        -- Ball is outside range (Safe state)
                        if _G.Visual_Style == "ring" then
                            local stroke = IndicatorOverlay:FindFirstChildOfClass("UIStroke")
                            if stroke then stroke.Color = Color3.fromRGB(0, 255, 0) end
                        elseif _G.Visual_Style == "vignette" then
                            IndicatorOverlay.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                            IndicatorOverlay.BackgroundTransparency = 0.90
                        else
                            IndicatorOverlay.BackgroundColor3 = Color3.fromRGB(10, 40, 10)
                            local sideText = IndicatorOverlay:FindFirstChild("SideText")
                            if sideText then
                                sideText.Text = "BALL RANGE: SAFE (" .. string.format("%.1f", distance) .. " STUDS)"
                                sideText.TextColor3 = Color3.fromRGB(0, 240, 10)
                            end
                        end
                    end
                else
                    -- Standard raw auto block cycle if overlay indicator is turned off
                    if _G.AutoBlock_Spam and distance <= _G.Indicator_Threshold then
                        triggerParry()
                        task.wait(_G.Block_Interval)
                    end
                end
            end
        end
    end
end)

-- Notify successful execution on the player's client console
print("[BLADE BALL VIP] Executed successfully! Works splendidly with Delta.")
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Blade Ball VIP Utility",
    Text = "Script Load Perfect! Developed for Delta.",
    Duration = 5,
    Icon = "rbxassetid://15286203005"
})
