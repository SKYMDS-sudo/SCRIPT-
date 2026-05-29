--[[
    SCRIPT: SUKi liar - DELTA HP EDITION
    DEVELOPER: RANZX (via MBOT)
    DEVICE: Mobile (Delta Executor)
    STATUS: SEMUA FITUR OFF SAAT EXECUTE
    CARA NYALAKAN: Lewat GUI yang muncul
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local VirtualInputManager = game:GetService("VirtualInputManager")

-- ========== KONFIGURASI (SEMUA FALSE = OFF) ==========
local Config = {
    Aimkill = {
        Enabled = false,  -- OFF di awal
        InstantKill = true,
        TargetPart = "Head"
    },
    Aimbot = {
        Enabled = false,  -- OFF di awal
        Part = "Head",
        FOV = 250,
        AutoShoot = true
    },
    Wallbang = {
        Enabled = false,  -- OFF di awal
        IgnoreWalls = true
    },
    HitboxExpander = {
        Enabled = false,  -- OFF di awal
        Size = Vector3.new(3, 3.5, 3),
        ShowBox = true,
        Color = Color3.fromRGB(255, 0, 255)
    },
    ESP = {
        Enabled = false,  -- OFF di awal
        Box = true,
        Line = true,
        Name = true,
        Distance = true,
        Health = true
    },
    AutoRusuh = {
        AutoJump = false,   -- OFF di awal
        AutoSpin = false,   -- OFF di awal
        AutoSprint = false  -- OFF di awal
    },
    KillAura = {
        Enabled = false,    -- OFF di awal
        Radius = 30,
        HitPart = "Head"
    },
    SpeedHack = {
        Enabled = false,    -- OFF di awal
        WalkSpeed = 50,
        JumpPower = 80
    },
    AntiBan = {
        Enabled = true  -- Ini tetep ON biar aman, tapi ga ngaruh ke gameplay
    }
}

-- ========== VARIABEL GLOBAL ==========
local CurrentTarget = nil
local HitboxBoxes = {}
local killCount = 0
local loopsRunning = {
    aimkillLoop = false,
    killAuraLoop = false,
    hitboxUpdater = false,
    espUpdater = false
}

-- ========== UTILITY FUNCTIONS ==========

local function isAlive(plr)
    local char = plr.Character
    if not char then return false end
    local humanoid = char:FindFirstChild("Humanoid")
    return humanoid and humanoid.Health > 0
end

local function getPart(plr, partName)
    local char = plr.Character
    if not char then return nil end
    return char:FindFirstChild(partName) or char:FindFirstChild("HumanoidRootPart")
end

local function canSee(part)
    if Config.Wallbang.Enabled then
        return true
    end
    local origin = Camera.CFrame.Position
    local ray = Ray.new(origin, (part.Position - origin).Unit * 500)
    local hit = workspace:FindPartOnRay(ray, LocalPlayer.Character)
    return hit == part or hit == part.Parent:FindFirstChild(part.Name)
end

-- ========== FITUR AIMKILL ==========

local function aimkill(target)
    if not Config.Aimkill.Enabled then return false end
    if not target then return false end
    if not isAlive(target) then return false end
    
    local part = getPart(target, Config.Aimkill.TargetPart)
    if not part then return false end
    
    local vector, onScreen = Camera:WorldToViewportPoint(part.Position)
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local distance = (Vector2.new(vector.X, vector.Y) - center).Magnitude
    
    if onScreen and distance < 50 then
        if canSee(part) then
            if Config.Aimkill.InstantKill then
                local humanoid = target.Character:FindFirstChild("Humanoid")
                if humanoid and humanoid.Health > 0 then
                    humanoid.Health = 0
                    killCount = killCount + 1
                    
                    -- Efek kill
                    local attachment = Instance.new("Attachment")
                    attachment.Parent = part
                    local smoke = Instance.new("Smoke")
                    smoke.Color = Color3.fromRGB(255, 0, 0)
                    smoke.RiseVelocity = 10
                    smoke.Opacity = 0.8
                    smoke.Enabled = true
                    smoke.Parent = part
                    
                    spawn(function()
                        wait(1)
                        smoke:Destroy()
                        attachment:Destroy()
                    end)
                    
                    -- Update kill counter di GUI
                    updateKillCounterDisplay()
                    
                    return true
                end
            end
        end
    end
    return false
end

-- ========== AIMKILL LOOP (BISA DI-STOP) ==========

local aimkillLoopConnection = nil

local function startAimkillLoop()
    if aimkillLoopConnection then return end
    aimkillLoopConnection = RunService.RenderStepped:Connect(function()
        if not Config.Aimkill.Enabled then return end
        
        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local closest = nil
        local shortest = 100
        
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and isAlive(plr) then
                local part = getPart(plr, Config.Aimkill.TargetPart)
                if part then
                    local vector, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local dist = (Vector2.new(vector.X, vector.Y) - center).Magnitude
                        if dist < shortest then
                            shortest = dist
                            closest = plr
                        end
                    end
                end
            end
        end
        
        if closest then
            aimkill(closest)
        end
    end)
end

local function stopAimkillLoop()
    if aimkillLoopConnection then
        aimkillLoopConnection:Disconnect()
        aimkillLoopConnection = nil
    end
end

-- ========== KILL AURA LOOP ==========

local killAuraConnection = nil

local function startKillAura()
    if killAuraConnection then return end
    killAuraConnection = RunService.RenderStepped:Connect(function()
        if not Config.KillAura.Enabled then return end
        
        local myRoot = getPart(LocalPlayer, "HumanoidRootPart")
        if not myRoot then return end
        
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and isAlive(plr) then
                local targetRoot = getPart(plr, "HumanoidRootPart")
                if targetRoot then
                    local dist = (targetRoot.Position - myRoot.Position).Magnitude
                    if dist < Config.KillAura.Radius then
                        local humanoid = plr.Character:FindFirstChild("Humanoid")
                        if humanoid and humanoid.Health > 0 then
                            humanoid.Health = 0
                            killCount = killCount + 1
                            updateKillCounterDisplay()
                        end
                    end
                end
            end
        end
    end)
end

local function stopKillAura()
    if killAuraConnection then
        killAuraConnection:Disconnect()
        killAuraConnection = nil
    end
end

-- ========== HITBOX EXPANDER ==========

local function createHitbox(plr)
    if not Config.HitboxExpander.Enabled then return end
    
    local char = plr.Character
    if not char then return end
    
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    -- Hapus hitbox lama kalo ada
    local oldHitbox = char:FindFirstChild("SUKiHitbox")
    if oldHitbox then oldHitbox:Destroy() end
    
    local hitbox = Instance.new("Part")
    hitbox.Size = Config.HitboxExpander.Size
    hitbox.Transparency = Config.HitboxExpander.ShowBox and 0.5 or 1
    hitbox.Color = Config.HitboxExpander.Color
    hitbox.Material = Enum.Material.Neon
    hitbox.Anchored = false
    hitbox.CanCollide = false
    hitbox.Name = "SUKiHitbox"
    
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = hitbox
    weld.Part1 = root
    weld.Parent = hitbox
    
    hitbox.Parent = char
    HitboxBoxes[plr] = hitbox
end

local function removeAllHitboxes()
    for plr, box in pairs(HitboxBoxes) do
        if box and box.Parent then
            box:Destroy()
        end
    end
    HitboxBoxes = {}
end

local hitboxUpdaterConnection = nil

local function startHitboxUpdater()
    if hitboxUpdaterConnection then return end
    hitboxUpdaterConnection = RunService.RenderStepped:Connect(function()
        if not Config.HitboxExpander.Enabled then
            removeAllHitboxes()
            return
        end
        
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                if isAlive(plr) then
                    if not HitboxBoxes[plr] or not HitboxBoxes[plr].Parent then
                        createHitbox(plr)
                    end
                else
                    if HitboxBoxes[plr] then
                        HitboxBoxes[plr]:Destroy()
                        HitboxBoxes[plr] = nil
                    end
                end
            end
        end
    end)
end

local function stopHitboxUpdater()
    if hitboxUpdaterConnection then
        hitboxUpdaterConnection:Disconnect()
        hitboxUpdaterConnection = nil
    end
    removeAllHitboxes()
end

-- ========== ESP (LIGHTWEIGHT) ==========

local espBillboards = {}

local function createESP(plr)
    if not Config.ESP.Enabled then return end
    if plr == LocalPlayer then return end
    
    plr.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if not char then return end
        if not Config.ESP.Enabled then return end
        
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        -- Hapus ESP lama
        local oldESP = char:FindFirstChild("ESP_" .. plr.Name)
        if oldESP then oldESP:Destroy() end
        
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_" .. plr.Name
        billboard.Size = UDim2.new(0, 200, 0, 60)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = char
        
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1
        frame.Parent = billboard
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0.4, 0)
        nameLabel.Position = UDim2.new(0, 0, 0, 0)
        nameLabel.Text = plr.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextStrokeTransparency = 0.3
        nameLabel.BackgroundTransparency = 1
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 14
        nameLabel.Parent = frame
        
        local distanceLabel = Instance.new("TextLabel")
        distanceLabel.Size = UDim2.new(1, 0, 0.3, 0)
        distanceLabel.Position = UDim2.new(0, 0, 0.4, 0)
        distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
        distanceLabel.BackgroundTransparency = 1
        distanceLabel.Font = Enum.Font.Gotham
        distanceLabel.TextSize = 12
        distanceLabel.Parent = frame
        
        espBillboards[plr] = billboard
        
        local connection
        connection = RunService.RenderStepped:Connect(function()
            if not Config.ESP.Enabled then
                if billboard then billboard:Destroy() end
                if connection then connection:Disconnect() end
                return
            end
            if not char or not char.Parent then
                connection:Disconnect()
                return
            end
            if root and LocalPlayer.Character then
                local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if myRoot then
                    local dist = (root.Position - myRoot.Position).Magnitude
                    distanceLabel.Text = math.floor(dist) .. " studs"
                end
            end
        end)
    end)
end

local function removeAllESP()
    for plr, esp in pairs(espBillboards) do
        if esp and esp.Parent then
            esp:Destroy()
        end
    end
    espBillboards = {}
end

local espUpdaterConnection = nil

local function startESPUpdater()
    if espUpdaterConnection then return end
    
    removeAllESP()
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            createESP(plr)
        end
    end
    
    Players.PlayerAdded:Connect(function(plr)
        if plr ~= LocalPlayer then
            createESP(plr)
        end
    end)
end

local function stopESPUpdater()
    if espUpdaterConnection then
        espUpdaterConnection:Disconnect()
        espUpdaterConnection = nil
    end
    removeAllESP()
end

-- ========== AUTO RUSUH (AUTO JUMP, SPRINT, SPIN) ==========

local autoJumpConnection = nil
local autoSpinConnection = nil
local speedConnection = nil

local function startAutoRusuh()
    -- Auto Jump
    if Config.AutoRusuh.AutoJump and not autoJumpConnection then
        autoJumpConnection = RunService.RenderStepped:Connect(function()
            if not Config.AutoRusuh.AutoJump then return end
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                local humanoid = LocalPlayer.Character.Humanoid
                local state = humanoid:GetState()
                if state ~= Enum.HumanoidStateType.Jumping and state ~= Enum.HumanoidStateType.Freefall then
                    if tick() % 1.5 < 0.05 then
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end
        end)
    end
    
    -- Auto Spin
    if Config.AutoRusuh.AutoSpin and not autoSpinConnection then
        autoSpinConnection = RunService.RenderStepped:Connect(function()
            if not Config.AutoRusuh.AutoSpin then return end
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local root = LocalPlayer.Character.HumanoidRootPart
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(10), 0)
            end
        end)
    end
    
    -- Auto Sprint + Speed
    if Config.SpeedHack.Enabled and not speedConnection then
        LocalPlayer.CharacterAdded:Connect(function(char)
            task.wait(0.5)
            if not Config.SpeedHack.Enabled then return end
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = Config.SpeedHack.WalkSpeed
                humanoid.JumpPower = Config.SpeedHack.JumpPower
            end
        end)
        
        if LocalPlayer.Character then
            local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = Config.SpeedHack.WalkSpeed
                humanoid.JumpPower = Config.SpeedHack.JumpPower
            end
        end
    end
end

local function stopAutoRusuh()
    if autoJumpConnection then
        autoJumpConnection:Disconnect()
        autoJumpConnection = nil
    end
    if autoSpinConnection then
        autoSpinConnection:Disconnect()
        autoSpinConnection = nil
    end
    -- Reset speed
    if LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
        end
    end
end

-- ========== SPEED HACK ==========

local function applySpeedHack()
    if not Config.SpeedHack.Enabled then return end
    if LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = Config.SpeedHack.WalkSpeed
            humanoid.JumpPower = Config.SpeedHack.JumpPower
        end
    end
end

local function resetSpeed()
    if LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
        end
    end
end

-- ========== ANTI BAN ==========

local function antiBan()
    if not Config.AntiBan.Enabled then return end
    
    pcall(function()
        local logService = game:GetService("LogService")
        spawn(function()
            while wait(3) do
                pcall(function()
                    logService:Clear()
                end)
            end
        end)
    end)
    
    pcall(function()
        local originalWarn = warn
        warn = function(...) end
        local originalPrint = print
        print = function(...) end
    end)
end

-- ========== KILL COUNTER GUI ==========

local killCounterLabel = nil
local killCounterFrame = nil

local function updateKillCounterDisplay()
    if killCounterLabel then
        killCounterLabel.Text = tostring(killCount)
    end
end

local function createKillCounter()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "KillCounterGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    killCounterFrame = Instance.new("Frame")
    killCounterFrame.Size = UDim2.new(0, 100, 0, 40)
    killCounterFrame.Position = UDim2.new(0, 10, 1, -50)
    killCounterFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    killCounterFrame.BackgroundTransparency = 0.4
    killCounterFrame.BorderSizePixel = 0
    killCounterFrame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = killCounterFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0.5, 0)
    title.Text = "💀 KILLS"
    title.TextColor3 = Color3.fromRGB(255, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 10
    title.Parent = killCounterFrame
    
    killCounterLabel = Instance.new("TextLabel")
    killCounterLabel.Size = UDim2.new(1, 0, 0.5, 0)
    killCounterLabel.Position = UDim2.new(0, 0, 0.5, 0)
    killCounterLabel.Text = "0"
    killCounterLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    killCounterLabel.BackgroundTransparency = 1
    killCounterLabel.Font = Enum.Font.GothamBold
    killCounterLabel.TextSize = 18
    killCounterLabel.Parent = killCounterFrame
end

-- ========== GUI TOGGLE (TOUCH FRIENDLY) ==========

local function createMobileGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SUKiLiarControl"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    -- Tombol utama (floating)
    local mainBtn = Instance.new("ImageButton")
    mainBtn.Size = UDim2.new(0, 65, 0, 65)
    mainBtn.Position = UDim2.new(1, -80, 1, -80)
    mainBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    mainBtn.BackgroundTransparency = 0.15
    mainBtn.Image = "rbxassetid://0"
    mainBtn.Parent = screenGui
    
    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(1, 0)
    mainCorner.Parent = mainBtn
    
    -- Label di tombol
    local btnLabel = Instance.new("TextLabel")
    btnLabel.Size = UDim2.new(1, 0, 1, 0)
    btnLabel.Text = "⚡"
    btnLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnLabel.TextSize = 30
    btnLabel.BackgroundTransparency = 1
    btnLabel.Parent = mainBtn
    
    -- Menu panel
    local menu = Instance.new("Frame")
    menu.Size = UDim2.new(0, 220, 0, 420)
    menu.Position = UDim2.new(1, -240, 1, -440)
    menu.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    menu.BackgroundTransparency = 0.1
    menu.Visible = false
    menu.Parent = screenGui
    
    local menuCorner = Instance.new("UICorner")
    menuCorner.CornerRadius
