-- ====================================================================
-- 🔥 KUZE UNIVERSAL HUB V4 - ULTRA EXTENDED EDITION 🔥
-- ====================================================================
-- Author: Kuze Project / Powered by Vioo
-- Description: Highly optimized universal framework for Roblox Mobile

-- // INITIALIZE RAYFIELD LIBRARY
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "KUZE UNIVERSAL HUB 💀",
   LoadingTitle = "Executing Obsidian Systems...",
   LoadingSubtitle = "Welcome Back, Vioo",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "KuzeUniversalConfig",
      FileName = "UniversalSettings"
   }
})

-- // SERVICES CACHE
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

-- // MASTER CONFIGURATION TABLE
local Config = {
    -- Combat settings
    Aimbot = false,
    AimbotPart = "Head",
    WallCheck = false,
    FOV = 150,
    ShowFOV = false,
    Smoothness = 0.1,
    FOVColor = Color3.fromRGB(0, 255, 255),
    
    -- Visual / ESP settings
    ESP_Box = false,
    ESP_Line = false,
    ESP_Name = false,
    ESP_Color = Color3.fromRGB(255, 0, 100),
    LineOrigin = "Bottom", -- "Bottom", "Center", "Mouse"
    
    -- Movement settings
    WalkSpeedEnabled = false,
    WalkSpeedValue = 16,
    JumpPowerEnabled = false,
    JumpPowerValue = 50,
    NoClip = false,
    InfiniteJump = false,
    FlyEnabled = false,
    FlySpeed = 50,
    
    -- Character/Misc settings
    FullBright = false,
    NoFog = false,
    AntiRagdoll = false
}

-- // ENVIRONMENT VARIABLES
local ESP_Cache = {}
local OriginalLighting = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd
}

-- // DRAWING API: FOV CIRCLE INITIALIZATION
local FOVCircle = Drawing.new("Circle")
FOVCircle.Filled = false
FOVCircle.Thickness = 1.5
FOVCircle.Color = Config.FOVColor
FOVCircle.Visible = false

-- // COMBAT CORE FUNCTIONS
local function IsVisible(targetPart)
    if not Config.WallCheck then return true end
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin).Unit * (targetPart.Position - origin).Magnitude
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    
    local raycastResult = workspace:Raycast(origin, direction, raycastParams)
    if raycastResult and raycastResult.Instance:IsDescendantOf(targetPart.Parent) then
        return true
    end
    return false
end

local function GetClosestPlayer()
    local target = nil
    local shortestDistance = Config.FOV
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(Config.AimbotPart) then
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local part = player.Character[Config.AimbotPart]
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                
                if onScreen and IsVisible(part) then
                    local magnitude = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(pos.X, pos.Y)).Magnitude
                    if magnitude < shortestDistance then
                        shortestDistance = magnitude
                        target = part
                    end
                end
            end
        end
    end
    return target
end

-- // VISUAL CORE FUNCTIONS (DRAWING ESP)
local function CreateESP(player)
    if ESP_Cache[player] then return end
    
    local Box = Drawing.new("Square")
    Box.Visible = false
    Box.Color = Config.ESP_Color
    Box.Thickness = 1.2
    Box.Filled = false

    local Line = Drawing.new("Line")
    Line.Visible = false
    Line.Color = Config.ESP_Color
    Line.Thickness = 1.0

    local Text = Drawing.new("Text")
    Text.Visible = false
    Text.Color = Color3.fromRGB(255, 255, 255)
    Text.Size = 14
    Text.Center = true
    Text.Outline = true

    ESP_Cache[player] = {Box = Box, Line = Line, Text = Text}
end

local function RemoveESP(player)
    if ESP_Cache[player] then
        ESP_Cache[player].Box:Remove()
        ESP_Cache[player].Line:Remove()
        ESP_Cache[player].Text:Remove()
        ESP_Cache[player] = nil
    end
end

-- Monitor system memory and connections
for _, p in pairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then CreateESP(p) end
end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- // MOVEMENT UTILITIES: INFINITE JUMP
UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- // MAIN ENGINE CYCLE (RenderStepped & Heartbeat Integration)
RunService.RenderStepped:Connect(function()
    -- 1. Maintain FOV Circle Positioning
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    FOVCircle.Radius = Config.FOV
    FOVCircle.Visible = Config.ShowFOV
    FOVCircle.Color = Config.FOVColor

    -- 2. Humanized Smooth Aimbot Operations
    if Config.Aimbot then
        local target = GetClosestPlayer()
        if target then
            local targetCFrame = CFrame.new(Camera.CFrame.Position, target.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.Smoothness)
        end
    end

    -- 3. High Performance Rendering for Draw ESP Suite
    for player, obj in pairs(ESP_Cache) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid") then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            local hrp = player.Character.HumanoidRootPart
            
            if hum.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

                if onScreen then
                    local distance = (Camera.CFrame.Position - hrp.Position).Magnitude
                    local sizeX = math.clamp(2000 / distance, 10, 150)
                    local sizeY = math.clamp(3000 / distance, 15, 200)

                    -- Render ESP Box Component
                    if Config.ESP_Box then
                        obj.Box.Size = Vector2.new(sizeX, sizeY)
                        obj.Box.Position = Vector2.new(pos.X - sizeX / 2, pos.Y - sizeY / 2)
                        obj.Box.Color = Config.ESP_Color
                        obj.Box.Visible = true
                    else
                        obj.Box.Visible = false
                    end

                    -- Render ESP Line Component
                    if Config.ESP_Line then
                        if Config.LineOrigin == "Bottom" then
                            obj.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                        elseif Config.LineOrigin == "Center" then
                            obj.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                        else
                            obj.Line.From = Vector2.new(Mouse.X, Mouse.Y)
                        end
                        obj.Line.To = Vector2.new(pos.X, pos.Y)
                        obj.Line.Color = Config.ESP_Color
                        obj.Line.Visible = true
                    else
                        obj.Line.Visible = false
                    end

                    -- Render ESP Name / Info Component
                    if Config.ESP_Name then
                        obj.Text.Position = Vector2.new(pos.X, (pos.Y - sizeY / 2) - 18)
                        obj.Text.Text = string.format("%s [%d HP]", player.Name, math.floor(hum.Health))
                        obj.Text.Visible = true
                    else
                        obj.Text.Visible = false
                    end
                else
                    obj.Box.Visible = false
                    obj.Line.Visible = false
                    obj.Text.Visible = false
                end
            else
                obj.Box.Visible = false
                obj.Line.Visible = false
                obj.Text.Visible = false
            end
        else
            obj.Box.Visible = false
            obj.Line.Visible = false
            obj.Text.Visible = false
        end
    end
end)

-- Auxiliary Thread for Physics-Based Exploits (NoClip / Attribute Modifiers)
RunService.Heartbeat:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        
        -- Safe Attribute Alterations
        if Config.WalkSpeedEnabled then hum.WalkSpeed = Config.WalkSpeedValue end
        if Config.JumpPowerEnabled then hum.JumpPower = Config.JumpPowerValue end
        
        -- Advanced NoClip Processor
        if Config.NoClip then
            for _, child in pairs(LocalPlayer.Character:GetDescendants()) do
                if child:IsA("BasePart") and child.CanCollide then
                    child.CanCollide = false
                end
            end
        end
    end
end)

-- // CREATING EXTENDED UI TABS AND ELEMENTS

-- 🎯 COMBAT MANAGEMENT
local CombatTab = Window:CreateTab("Combat Suite", 4483362458)
CombatTab:CreateSection("Aimbot Parameters")

CombatTab:CreateToggle({
   Name = "Master Aimbot Switch",
   CurrentValue = false,
   Callback = function(v) Config.Aimbot = v end,
})

CombatTab:CreateSlider({
   Name = "Lock Smoothness Level",
   Range = {1, 20},
   Increment = 1,
   CurrentValue = 4,
   Callback = function(v) Config.Smoothness = (21 - v) / 100 end, -- Inverts scaling safely
})

CombatTab:CreateDropdown({
   Name = "Target Component",
   Options = {"Head", "HumanoidRootPart"},
   CurrentOption = {"Head"},
   MultipleOptions = false,
   Callback = function(v) Config.AimbotPart = v[1] end,
})

CombatTab:CreateToggle({
   Name = "Wall Detection Engine",
   CurrentValue = false,
   Callback = function(v) Config.WallCheck = v end,
})

CombatTab:CreateSection("Target Window (FOV)")

CombatTab:CreateToggle({
   Name = "Render FOV Ring",
   CurrentValue = false,
   Callback = function(v) Config.ShowFOV = v end,
})

CombatTab:CreateSlider({
   Name = "Field Of View Scale",
   Range = {30, 600},
   Increment = 10,
   CurrentValue = 150,
   Callback = function(v) Config.FOV = v end,
})

CombatTab:CreateColorPicker({
    Name = "FOV Ring Vector Color",
    Color = Color3.fromRGB(0, 255, 255),
    Callback = function(color) Config.FOVColor = color end
})

-- 👁️ VISUAL MANIPULATION
local VisualTab = Window:CreateTab("Visual Suite", 4483362458)
VisualTab:CreateSection("ESP Rasterizers")

VisualTab:CreateToggle({
   Name = "Structured ESP Box",
   CurrentValue = false,
   Callback = function(v) Config.ESP_Box = v end,
})

VisualTab:CreateToggle({
   Name = "Tracer Line System",
   CurrentValue = false,
   Callback = function(v) Config.ESP_Line = v end,
})

VisualTab:CreateDropdown({
   Name = "Tracer Vector Origin",
   Options = {"Bottom", "Center", "Mouse"},
   CurrentOption = {"Bottom"},
   MultipleOptions = false,
   Callback = function(v) Config.LineOrigin = v[1] end,
})

VisualTab:CreateToggle({
   Name = "Identity & Vital Tags",
   CurrentValue = false,
   Callback = function(v) Config.ESP_Name = v end,
})

VisualTab:CreateColorPicker({
    Name = "Global ESP Palette",
    Color = Color3.fromRGB(255, 0, 100),
    Callback = function(color) Config.ESP_Color = color end
})

-- ⚡ MOVEMENT SYSTEMS
local MoveTab = Window:CreateTab("Movement Utilities", 4483362458)
MoveTab:CreateSection("Velocity Vector Tweaks")

MoveTab:CreateToggle({
   Name = "Override Velocity Speed",
   CurrentValue = false,
   Callback = function(v) Config.WalkSpeedEnabled = v end,
})

MoveTab:CreateSlider({
   Name = "Custom WalkSpeed Target",
   Range = {16, 250},
   Increment = 2,
   CurrentValue = 16,
   Callback = function(v) Config.WalkSpeedValue = v end,
})

MoveTab:CreateToggle({
   Name = "Override Jump Impulse",
   CurrentValue = false,
   Callback = function(v) Config.JumpPowerEnabled = v end,
})

MoveTab:CreateSlider({
   Name = "Custom JumpPower Target",
   Range = {50, 350},
   Increment = 5,
   CurrentValue = 50,
   Callback = function(v) Config.JumpPowerValue = v end,
})

MoveTab:CreateSection("State Modifications")

MoveTab:CreateToggle({
   Name = "Phase-Through Solid Geometry (Noclip)",
   CurrentValue = false,
   Callback = function(v) Config.NoClip = v end,
})

MoveTab:CreateToggle({
   Name = "Sub-Atmospheric Infinite Jump",
   CurrentValue = false,
   Callback = function(v) Config.InfiniteJump = v end,
})

-- 🛠️ ENVIRONMENTAL MIXED
local MiscTab = Window:CreateTab("Environment / Client", 4483362458)
MiscTab:CreateSection("Lighting & Ambient Filters")

MiscTab:CreateToggle({
   Name = "Full Brightness (Force-Ambiance)",
   CurrentValue = false,
   Callback = function(v)
       Config.FullBright = v
       if v then
           Lighting.Ambient = Color3.fromRGB(255, 255, 255)
           Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
       else
           Lighting.Ambient = OriginalLighting.Ambient
           Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
       end
   end,
})

MiscTab:CreateToggle({
   Name = "Volumetric Atmospheric Strip (No Fog)",
   CurrentValue = false,
   Callback = function(v)
       Config.NoFog = v
       if v then
           Lighting.FogEnd = 999999
       else
           Lighting.FogEnd = OriginalLighting.FogEnd
       end
   end,
})

MiscTab:CreateSection("Performance Optimization")

MiscTab:CreateButton({
   Name = "Purge Rendering Garbage (Lag Reducer)",
   Callback = function()
       for _, obj in pairs(workspace:GetDescendants()) do
           if obj:IsA("BasePart") and (obj:IsA("MeshPart") or obj:IsA("UnionOperation")) and not obj.Parent:FindFirstChildOfClass("Humanoid") then
               obj.Material = Enum.Material.SmoothPlastic
               obj.CastShadow = false
           end
       end
       Rayfield:Notify({Title = "Optimizer Engine", Content = "Client textures compressed successfully!", Duration = 3})
   end,
})

-- // SEND STARTUP NOTIFICATION FLAG
Rayfield:Notify({
   Title = "KUZE ENTERPRISE SYSTEMS V4",
   Content = "Framework initialization successful. UI active.",
   Duration = 6
})
