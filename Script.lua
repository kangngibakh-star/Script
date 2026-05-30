-- Инициализация графического интерфейса
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 220, 0, 550)
MainFrame.Position = UDim2.new(0.5, -110, 0.5, -275)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Active = true
MainFrame.Draggable = true

-- Создание подписи создателя
local CreatorLabel = Instance.new("TextLabel", MainFrame)
CreatorLabel.Size = UDim2.new(0, 200, 0, 30)
CreatorLabel.Position = UDim2.new(0.05, 0, 0.94, 0)
CreatorLabel.Text = "Creator: ABSS_66660"
CreatorLabel.TextColor3 = Color3.new(0.7, 0.7, 0.7)
CreatorLabel.BackgroundTransparency = 1

-- Настройки
local aimEnabled = false
local espEnabled = false
local teamCheck = true 
local espColor = Color3.new(1, 0, 0) -- По умолчанию красный
local targetFOV = 1000
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local playerBoxes = {}

-- Создание кнопок
local function createBtn(text, pos)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0, 200, 0, 40)
    btn.Position = pos
    btn.Text = text
    return btn
end

local AimBtn = createBtn("Aim: OFF", UDim2.new(0.05, 0, 0.05, 0))
local ESPBtn = createBtn("ESP: OFF", UDim2.new(0.05, 0, 0.18, 0))
local TeamCheckBtn = createBtn("Team Check: ON", UDim2.new(0.05, 0, 0.31, 0))
local ColorBtn = createBtn("ESP Color: RED", UDim2.new(0.05, 0, 0.44, 0))

-- Цикл смены цветов
local colors = {Color3.new(1, 0, 0), Color3.new(0, 1, 0), Color3.new(0, 0, 1), Color3.new(1, 1, 0)}
local colorNames = {"RED", "GREEN", "BLUE", "YELLOW"}
local colorIdx = 1

-- Логика переключения
AimBtn.MouseButton1Click:Connect(function()
    aimEnabled = not aimEnabled
    AimBtn.Text = aimEnabled and "Aim: ON" or "Aim: OFF"
    Camera.FieldOfView = aimEnabled and targetFOV or 70
end)

ESPBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    ESPBtn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
end)

TeamCheckBtn.MouseButton1Click:Connect(function()
    teamCheck = not teamCheck
    TeamCheckBtn.Text = teamCheck and "Team Check: ON" or "Team Check: OFF"
end)

ColorBtn.MouseButton1Click:Connect(function()
    colorIdx = (colorIdx % #colors) + 1
    espColor = colors[colorIdx]
    ColorBtn.Text = "ESP Color: " .. colorNames[colorIdx]
end)

-- Функция проверки цели
local function isValidTarget(p)
    if not p.Character or not p.Character:FindFirstChild("Head") or not p.Character:FindFirstChild("Humanoid") or p.Character.Humanoid.Health <= 0 then return false end
    if teamCheck and p.Team == LocalPlayer.Team then return false end
    
    local origin = Camera.CFrame.Position
    local direction = p.Character.Head.Position - origin
    local ray = Ray.new(origin, direction)
    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    return hit and hit:IsDescendantOf(p.Character)
end

-- Основной цикл
RunService.RenderStepped:Connect(function()
    -- Aim Logic
    if aimEnabled then
        local closest = nil
        local minDist = math.huge
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and isValidTarget(p) then
                local pos, vis = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if vis then
                    local d = (Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2) - Vector2.new(pos.X, pos.Y)).Magnitude
                    if d < minDist then minDist = d; closest = p.Character.Head end
                end
            end
        end
        if closest then Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position) end
    end

    -- ESP Logic
    for _, p in pairs(Players:GetPlayers()) do
        if not playerBoxes[p] then playerBoxes[p] = Drawing.new("Square") playerBoxes[p].Filled = false end
        local box = playerBoxes[p]
        
        local isTeammate = teamCheck and (p.Team == LocalPlayer.Team)
        
        if espEnabled and not isTeammate and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character.Humanoid.Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onScreen then
                box.Size = Vector2.new(40, 60)
                box.Position = Vector2.new(pos.X - 20, pos.Y - 30)
                box.Color = espColor
                box.Visible = true
            else box.Visible = false end
            
            local highlight = p.Character:FindFirstChild("Highlight") or Instance.new("Highlight", p.Character)
            highlight.Enabled = true
            highlight.FillColor = espColor
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        else 
            box.Visible = false 
            if p.Character and p.Character:FindFirstChild("Highlight") then p.Character.Highlight.Enabled = false end
        end
    end
end)
