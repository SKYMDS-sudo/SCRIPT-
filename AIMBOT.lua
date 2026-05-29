local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "KUZE UNIVERSAL HUB 💀",
   LoadingTitle = "Welcoming Back Vio...",
   LoadingSubtitle = "by ZRar",
})

-- // VARIABLES
local Config = {
    Aimbot = false,
    AimbotPart = "Head",
    WallCheck = false,
    FOV = 150,
    ShowFOV = false, -- Status lingkaran FOV
    FOVColor = Color3.fromRGB(255, 0, 0), -- Warna merah
    FOVThickness = 1
}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")

-- // DRAWING API FOR FOV CIRCLE
local FOVCircle = Drawing.new("Circle")
FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
FOVCircle.Radius = Config.FOV
FOVCircle.Color = Config.FOVColor
FOVCircle.Thickness = Config.FOVThickness
FOVCircle.Filled = false
FOVCircle.Visible = Config.ShowFOV

-- // WALL CHECK FUNCTION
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

-- // GET CLOSEST PLAYER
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

-- // MAIN LOOP
RunService.RenderStepped:Connect(function()
    -- Update Posisi dan Ukuran FOV secara Real-time di Tengah Layar
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    FOVCircle.Radius = Config.FOV
    FOVCircle.Visible = Config.ShowFOV

    -- Aimbot Logic
    if Config.Aimbot then
        local target = GetClosestPlayer()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- // UI TABS
local CombatTab = Window:CreateTab("Combat (Aim)", 4483362458)

CombatTab:CreateToggle({
   Name = "Enable Aimbot",
   CurrentValue = false,
   Callback = function(Value)
      Config.Aimbot = Value
   end,
})

CombatTab:CreateDropdown({
   Name = "Target Part",
   Options = {"Head", "HumanoidRootPart"},
   CurrentOption = {"Head"},
   MultipleOptions = false,
   Callback = function(Option)
      Config.AimbotPart = Option[1] == "HumanoidRootPart" and "HumanoidRootPart" or "Head"
   end,
})

CombatTab:CreateToggle({
   Name = "Wall Check (Anti-Wall Lock)",
   CurrentValue = false,
   Callback = function(Value)
      Config.WallCheck = Value
   end,
})

-- // SETTING FOV DI UI
CombatTab:CreateSection("FOV Settings")

CombatTab:CreateToggle({
   Name = "Show FOV Circle",
   CurrentValue = false,
   Callback = function(Value)
      Config.ShowFOV = Value
   end,
})

CombatTab:CreateSlider({
   Name = "FOV Size (Radius)",
   Range = {50, 500},
   Increment = 5,
   CurrentValue = 150,
   Callback = function(Value)
      Config.FOV = Value
   end,
})

Rayfield:Notify({
   Title = "FOV FEATURE READY",
   Content = "Lingkaran FOV berhasil dipasang, Vio!",
   Duration = 5
})
