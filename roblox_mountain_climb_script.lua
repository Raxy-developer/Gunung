-- Script Naik Gunung Roblox - COMPACT UI + FIXED ALL FEATURES
-- Fitur: Fly (Mobile+PC), Speed, Jump Boost, Noclip, Auto Teleport Checkpoint

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local camera = Workspace.CurrentCamera

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- State Variables
local flyEnabled = false
local noclipEnabled = false
local speedEnabled = false
local jumpBoostEnabled = false
local autoCheckpointEnabled = false

-- Settings
local flySpeed = 100
local walkSpeed = 100
local jumpPower = 150

-- Connections
local flying = false
local flyKeyDown = {}
local noclipConnection
local speedConnection
local jumpConnection

-- Colors
local Colors = {
    BG = Color3.fromRGB(15, 15, 25),
    Secondary = Color3.fromRGB(25, 25, 40),
    Accent = Color3.fromRGB(88, 101, 242),
    Success = Color3.fromRGB(67, 181, 129),
    Danger = Color3.fromRGB(237, 66, 69),
    Text = Color3.fromRGB(255, 255, 255),
    TextDim = Color3.fromRGB(185, 187, 190),
    Border = Color3.fromRGB(40, 40, 60)
}

-- GUI Creation
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local TopBar = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local CloseBtn = Instance.new("TextButton")
local Content = Instance.new("Frame")
local UIList = Instance.new("UIListLayout")
local Logo = Instance.new("ImageButton")
local MobileControls = Instance.new("Frame")

ScreenGui.Name = "MountainGUI"
ScreenGui.Parent = game.CoreGui
ScreenGui.ResetOnSpawn = false

-- LOGO (DRAGGABLE + CUSTOM IMAGE)
Logo.Name = "Logo"
Logo.Parent = ScreenGui
Logo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Logo.BorderSizePixel = 0
Logo.Position = UDim2.new(0, 20, 0.5, -35)
Logo.Size = UDim2.new(0, 70, 0, 70)
Logo.Image = "https://i.ibb.co/zHPLYwbk/956b82659e3ddfcd21bf2a3060cda738.jpg"
Logo.Active = true
Logo.Draggable = true

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(0, 15)
LogoCorner.Parent = Logo

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Color = Colors.Accent
LogoStroke.Thickness = 3
LogoStroke.Parent = Logo

-- MAIN FRAME (COMPACT)
MainFrame.Name = "Main"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Colors.BG
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -125, 0.5, -175)
MainFrame.Size = UDim2.new(0, 250, 0, 350)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Colors.Border
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

-- TOP BAR
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Colors.Secondary
TopBar.BorderSizePixel = 0
TopBar.Size = UDim2.new(1, 0, 0, 45)

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local TopFix = Instance.new("Frame")
TopFix.Parent = TopBar
TopFix.BackgroundColor3 = Colors.Secondary
TopFix.BorderSizePixel = 0
TopFix.Position = UDim2.new(0, 0, 1, -12)
TopFix.Size = UDim2.new(1, 0, 0, 12)

Title.Parent = TopBar
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 10, 0, 0)
Title.Size = UDim2.new(1, -50, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "⛰️ MOUNTAIN"
Title.TextColor3 = Colors.Text
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left

CloseBtn.Parent = TopBar
CloseBtn.BackgroundColor3 = Colors.Danger
CloseBtn.BorderSizePixel = 0
CloseBtn.Position = UDim2.new(1, -35, 0.5, -12)
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Colors.Text
CloseBtn.TextSize = 13

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

-- CONTENT
Content.Parent = MainFrame
Content.BackgroundTransparency = 1
Content.Position = UDim2.new(0, 8, 0, 52)
Content.Size = UDim2.new(1, -16, 1, -60)

UIList.Parent = Content
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Padding = UDim.new(0, 7)

-- CREATE COMPACT BUTTON
local function createBtn(name, icon, text, order, color)
    local btn = Instance.new("Frame")
    btn.Name = name
    btn.Parent = Content
    btn.BackgroundColor3 = Colors.Secondary
    btn.BorderSizePixel = 0
    btn.Size = UDim2.new(1, 0, 0, 48)
    btn.LayoutOrder = order
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Colors.Border
    stroke.Thickness = 1
    stroke.Transparency = 0.7
    stroke.Parent = btn
    
    local ico = Instance.new("TextLabel")
    ico.Parent = btn
    ico.BackgroundTransparency = 1
    ico.Position = UDim2.new(0, 8, 0.5, -12)
    ico.Size = UDim2.new(0, 24, 0, 24)
    ico.Font = Enum.Font.GothamBold
    ico.Text = icon
    ico.TextColor3 = color
    ico.TextSize = 18
    
    local txt = Instance.new("TextLabel")
    txt.Parent = btn
    txt.BackgroundTransparency = 1
    txt.Position = UDim2.new(0, 38, 0, 0)
    txt.Size = UDim2.new(1, -90, 1, 0)
    txt.Font = Enum.Font.GothamBold
    txt.Text = text
    txt.TextColor3 = Colors.Text
    txt.TextSize = 12
    txt.TextXAlignment = Enum.TextXAlignment.Left
    
    local status = Instance.new("TextLabel")
    status.Name = "Status"
    status.Parent = btn
    status.BackgroundTransparency = 1
    status.Position = UDim2.new(1, -50, 0, 2)
    status.Size = UDim2.new(0, 45, 0, 14)
    status.Font = Enum.Font.GothamBold
    status.Text = "OFF"
    status.TextColor3 = Colors.TextDim
    status.TextSize = 9
    
    local toggle = Instance.new("TextButton")
    toggle.Name = "Toggle"
    toggle.Parent = btn
    toggle.BackgroundColor3 = Colors.Border
    toggle.BorderSizePixel = 0
    toggle.Position = UDim2.new(1, -48, 0.5, -9)
    toggle.Size = UDim2.new(0, 40, 0, 18)
    toggle.Text = ""
    
    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = toggle
    
    local circle = Instance.new("Frame")
    circle.Name = "Circle"
    circle.Parent = toggle
    circle.BackgroundColor3 = Colors.TextDim
    circle.BorderSizePixel = 0
    circle.Position = UDim2.new(0, 2, 0.5, -7)
    circle.Size = UDim2.new(0, 14, 0, 14)
    
    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(1, 0)
    cCorner.Parent = circle
    
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(35, 35, 50)}):Play()
    end)
    
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Secondary}):Play()
    end)
    
    return {Frame = btn, Toggle = toggle, Circle = circle, Status = status, Icon = ico}
end

-- CREATE BUTTONS
local FlyBtn = createBtn("Fly", "✈️", "FLY", 1, Color3.fromRGB(88, 101, 242))
local NoclipBtn = createBtn("Noclip", "👻", "NOCLIP", 2, Color3.fromRGB(153, 102, 255))
local SpeedBtn = createBtn("Speed", "⚡", "SPEED", 3, Color3.fromRGB(254, 231, 92))
local JumpBtn = createBtn("Jump", "🦘", "JUMP", 4, Color3.fromRGB(67, 181, 129))
local CheckBtn = createBtn("Check", "🎯", "AUTO TP", 5, Color3.fromRGB(237, 66, 69))

-- INFO
local info = Instance.new("Frame")
info.Parent = Content
info.BackgroundColor3 = Colors.Secondary
info.BorderSizePixel = 0
info.Size = UDim2.new(1, 0, 0, 30)
info.LayoutOrder = 6

local iCorner = Instance.new("UICorner")
iCorner.CornerRadius = UDim.new(0, 10)
iCorner.Parent = info

local infoTxt = Instance.new("TextLabel")
infoTxt.Parent = info
infoTxt.BackgroundTransparency = 1
infoTxt.Size = UDim2.new(1, 0, 1, 0)
infoTxt.Font = Enum.Font.Gotham
infoTxt.Text = (isMobile and "📱 MOBILE" or "🖥️ PC")
infoTxt.TextColor3 = Colors.Accent
infoTxt.TextSize = 10

-- MOBILE CONTROLS
if isMobile then
    MobileControls.Parent = ScreenGui
    MobileControls.BackgroundColor3 = Colors.BG
    MobileControls.BorderSizePixel = 0
    MobileControls.Position = UDim2.new(1, -160, 1, -180)
    MobileControls.Size = UDim2.new(0, 150, 0, 160)
    MobileControls.Visible = false
    
    local mCorner = Instance.new("UICorner")
    mCorner.CornerRadius = UDim.new(0, 12)
    mCorner.Parent = MobileControls
    
    local mStroke = Instance.new("UIStroke")
    mStroke.Color = Colors.Border
    mStroke.Thickness = 2
    mStroke.Parent = MobileControls
    
    local mTitle = Instance.new("TextLabel")
    mTitle.Parent = MobileControls
    mTitle.BackgroundTransparency = 1
    mTitle.Size = UDim2.new(1, 0, 0, 22)
    mTitle.Font = Enum.Font.GothamBold
    mTitle.Text = "✈️ FLY"
    mTitle.TextColor3 = Colors.Accent
    mTitle.TextSize = 11
    
    local function makeMBtn(name, txt, pos, sz)
        local b = Instance.new("TextButton")
        b.Name = name
        b.Parent = MobileControls
        b.BackgroundColor3 = Colors.Secondary
        b.BorderSizePixel = 0
        b.Position = pos
        b.Size = sz
        b.Font = Enum.Font.GothamBold
        b.Text = txt
        b.TextColor3 = Colors.Text
        b.TextSize = 16
        
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 8)
        c.Parent = b
        return b
    end
    
    local mW = makeMBtn("W", "▲", UDim2.new(0.5, -18, 0, 28), UDim2.new(0, 36, 0, 36))
    local mS = makeMBtn("S", "▼", UDim2.new(0.5, -18, 1, -44), UDim2.new(0, 36, 0, 36))
    local mA = makeMBtn("A", "◄", UDim2.new(0, 8, 0.5, -8), UDim2.new(0, 36, 0, 36))
    local mD = makeMBtn("D", "►", UDim2.new(1, -44, 0.5, -8), UDim2.new(0, 36, 0, 36))
    local mUp = makeMBtn("Up", "↑", UDim2.new(0.5, -16, 0, 68), UDim2.new(0, 32, 0, 26))
    local mDn = makeMBtn("Dn", "↓", UDim2.new(0.5, -16, 1, -78), UDim2.new(0, 32, 0, 26))
    
    local function setup(btn, key)
        btn.MouseButton1Down:Connect(function()
            flyKeyDown[key] = true
            btn.BackgroundColor3 = Colors.Success
        end)
        btn.MouseButton1Up:Connect(function()
            flyKeyDown[key] = false
            btn.BackgroundColor3 = Colors.Secondary
        end)
    end
    
    setup(mW, "w")
    setup(mS, "s")
    setup(mA, "a")
    setup(mD, "d")
    setup(mUp, "space")
    setup(mDn, "shift")
end

-- UPDATE STATE
local function updateState(btn, active, clr)
    local targetClr = active and (clr or Colors.Success) or Colors.Border
    local targetPos = active and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    local circleClr = active and Colors.Text or Colors.TextDim
    
    TweenService:Create(btn.Toggle, TweenInfo.new(0.3), {BackgroundColor3 = targetClr}):Play()
    TweenService:Create(btn.Circle, TweenInfo.new(0.3), {Position = targetPos, BackgroundColor3 = circleClr}):Play()
    
    btn.Status.Text = active and "ON" or "OFF"
    btn.Status.TextColor3 = active and Colors.Success or Colors.TextDim
    btn.Icon.TextColor3 = active and (clr or Colors.Success) or clr
end

-- FLY
local function startFly()
    flying = true
    flyEnabled = true
    updateState(FlyBtn, true, Color3.fromRGB(88, 101, 242))
    
    if isMobile then MobileControls.Visible = true end
    
    local BV = Instance.new('BodyVelocity')
    local BG = Instance.new('BodyGyro')
    BV.Name = "FlyV"
    BG.Name = "FlyG"
    BV.maxForce = Vector3.new(9e9, 9e9, 9e9)
    BV.velocity = Vector3.new(0, 0, 0)
    BG.maxTorque = Vector3.new(9e9, 9e9, 9e9)
    BG.cframe = rootPart.CFrame
    BV.Parent = rootPart
    BG.Parent = rootPart
    
    if not isMobile then
        UserInputService.InputBegan:Connect(function(i)
            if i.KeyCode == Enum.KeyCode.W then flyKeyDown["w"] = true end
            if i.KeyCode == Enum.KeyCode.S then flyKeyDown["s"] = true end
            if i.KeyCode == Enum.KeyCode.A then flyKeyDown["a"] = true end
            if i.KeyCode == Enum.KeyCode.D then flyKeyDown["d"] = true end
            if i.KeyCode == Enum.KeyCode.Space then flyKeyDown["space"] = true end
            if i.KeyCode == Enum.KeyCode.LeftShift or i.KeyCode == Enum.KeyCode.RightShift then flyKeyDown["shift"] = true end
        end)
        
        UserInputService.InputEnded:Connect(function(i)
            if i.KeyCode == Enum.KeyCode.W then flyKeyDown["w"] = false end
            if i.KeyCode == Enum.KeyCode.S then flyKeyDown["s"] = false end
            if i.KeyCode == Enum.KeyCode.A then flyKeyDown["a"] = false end
            if i.KeyCode == Enum.KeyCode.D then flyKeyDown["d"] = false end
            if i.KeyCode == Enum.KeyCode.Space then flyKeyDown["space"] = false end
            if i.KeyCode == Enum.KeyCode.LeftShift or i.KeyCode == Enum.KeyCode.RightShift then flyKeyDown["shift"] = false end
        end)
    end
    
    spawn(function()
        repeat wait()
            if not flying or not rootPart or not rootPart.Parent then break end
            
            local cam = camera
            local spd = flySpeed
            local dir = Vector3.new(0, 0, 0)
            
            if flyKeyDown["w"] then dir = dir + cam.CFrame.LookVector end
            if flyKeyDown["s"] then dir = dir - cam.CFrame.LookVector end
            if flyKeyDown["a"] then dir = dir - cam.CFrame.RightVector end
            if flyKeyDown["d"] then dir = dir + cam.CFrame.RightVector end
            if flyKeyDown["space"] then dir = dir + Vector3.new(0, 1, 0) end
            if flyKeyDown["shift"] then dir = dir - Vector3.new(0, 1, 0) end
            
            BV.velocity = (dir.Magnitude > 0) and dir.Unit * spd or Vector3.new(0, 0, 0)
            BG.cframe = cam.CFrame
        until not flying
    end)
end

local function stopFly()
    flying = false
    flyEnabled = false
    flyKeyDown = {}
    updateState(FlyBtn, false, Color3.fromRGB(88, 101, 242))
    
    if isMobile then MobileControls.Visible = false end
    if rootPart:FindFirstChild("FlyV") then rootPart.FlyV:Destroy() end
    if rootPart:FindFirstChild("FlyG") then rootPart.FlyG:Destroy() end
end

-- NOCLIP (FIXED)
local function startNoclip()
    noclipEnabled = true
    updateState(NoclipBtn, true, Color3.fromRGB(153, 102, 255))
    
    noclipConnection = RunService.Stepped:Connect(function()
        if character and noclipEnabled then
            for _, v in pairs(character:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end)
end

local function stopNoclip()
    noclipEnabled = false
    updateState(NoclipBtn, false, Color3.fromRGB(153, 102, 255))
    
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
end

-- SPEED (FIXED)
local function startSpeed()
    speedEnabled = true
    updateState(SpeedBtn, true, Color3.fromRGB(254, 231, 92))
    
    speedConnection = RunService.Heartbeat:Connect(function()
        if humanoid and speedEnabled then
            humanoid.WalkSpeed = walkSpeed
        end
    end)
end

local function stopSpeed()
    speedEnabled = false
    updateState(SpeedBtn, false, Color3.fromRGB(254, 231, 92))
    
    if speedConnection then
        speedConnection:Disconnect()
        speedConnection = nil
    end
    
    if humanoid then humanoid.WalkSpeed = 16 end
end

-- JUMP (FIXED)
local function startJump()
    jumpBoostEnabled = true
    updateState(JumpBtn, true, Color3.fromRGB(67, 181, 129))
    
    jumpConnection = RunService.Heartbeat:Connect(function()
        if humanoid and jumpBoostEnabled then
            humanoid.JumpPower = jumpPower
            humanoid.UseJumpPower = true
        end
    end)
end

local function stopJump()
    jumpBoostEnabled = false
    updateState(JumpBtn, false, Color3.fromRGB(67, 181, 129))
    
    if jumpConnection then
        jumpConnection:Disconnect()
        jumpConnection = nil
    end
    
    if humanoid then humanoid.JumpPower = 50 end
end

-- AUTO CHECKPOINT
local checkLoop
local lastCheck = nil

local function startCheck()
    autoCheckpointEnabled = true
    updateState(CheckBtn, true, Color3.fromRGB(237, 66, 69))
    
    checkLoop = RunService.Heartbeat:Connect(function()
        if not autoCheckpointEnabled then return end
        
        local checks = {}
        for _, o in pairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") then
                local n = o.Name:lower()
                if n:find("checkpoint") or n:find("check") or n:find("stage") or n:find("level") or n:find("point") or n:find("finish") or n:find("spawn") then
                    table.insert(checks, o)
                end
            end
        end
        
        table.sort(checks, function(a, b)
            return (rootPart.Position - a.Position).Magnitude < (rootPart.Position - b.Position).Magnitude
        end)
        
        if #checks > 0 then
            local near = checks[1]
            if near ~= lastCheck then
                lastCheck = near
                rootPart.CFrame = near.CFrame + Vector3.new(0, 5, 0)
                
                if firetouchinterest then
                    firetouchinterest(rootPart, near, 0)
                    wait(0.1)
                    firetouchinterest(rootPart, near, 1)
                end
                wait(1)
            end
        end
    end)
end

local function stopCheck()
    autoCheckpointEnabled = false
    lastCheck = nil
    updateState(CheckBtn, false, Color3.fromRGB(237, 66, 69))
    
    if checkLoop then
        checkLoop:Disconnect()
        checkLoop = nil
    end
end

-- BUTTON CLICKS
FlyBtn.Toggle.MouseButton1Click:Connect(function()
    if flying then stopFly() else startFly() end
end)

NoclipBtn.Toggle.MouseButton1Click:Connect(function()
    if noclipEnabled then stopNoclip() else startNoclip() end
end)

SpeedBtn.Toggle.MouseButton1Click:Connect(function()
    if speedEnabled then stopSpeed() else startSpeed() end
end)

JumpBtn.Toggle.MouseButton1Click:Connect(function()
    if jumpBoostEnabled then stopJump() else startJump() end
end)

CheckBtn.Toggle.MouseButton1Click:Connect(function()
    if autoCheckpointEnabled then stopCheck() else startCheck() end
end)

-- LOGO & CLOSE
Logo.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- HOVER EFFECTS
Logo.MouseEnter:Connect(function()
    TweenService:Create(Logo, TweenInfo.new(0.2), {Size = UDim2.new(0, 75, 0, 75)}):Play()
end)

Logo.MouseLeave:Connect(function()
    TweenService:Create(Logo, TweenInfo.new(0.2), {Size = UDim2.new(0, 70, 0, 70)}):Play()
end)

CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 76, 79)}):Play()
end)

CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Danger}):Play()
end)

-- KEYBOARD TOGGLE
if not isMobile then
    UserInputService.InputBegan:Connect(function(i, p)
        if not p and i.KeyCode == Enum.KeyCode.RightControl then
            MainFrame.Visible = not MainFrame.Visible
        end
    end)
end

-- RESPAWN HANDLER
player.CharacterAdded:Connect(function(char)
    wait(0.5)
    character = char
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    camera = Workspace.CurrentCamera
    
    if flying then stopFly() end
    if noclipEnabled then stopNoclip() end
    if speedEnabled then stopSpeed() end
    if jumpBoostEnabled then stopJump() end
    if autoCheckpointEnabled then stopCheck() end
end)

-- LOADING
wait(0.3)
game.StarterGui:SetCore("SendNotification", {
    Title = "⛰️ MOUNTAIN SCRIPT";
    Text = "Loaded! " .. (isMobile and "📱 Mobile" or "🖥️ PC");
    Duration = 4;
})

print("=====================================")
print("⛰️ Mountain Script - Compact UI")
print("=====================================")
print("✅ Logo: Custom Image (Draggable)")
print("✅ All Features: FIXED & Working!")
print("✅ Noclip: Universal (All Games)")
print("✅ Speed: Continuous Update")
print("✅ Jump: Force Update")
print("")
print("📱 Click Logo to Open Menu")
if not isMobile then print("🖥️ Or Press Right Control") end
print("=====================================")
