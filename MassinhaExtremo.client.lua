-- MASSINHA EXTREMO
-- LocalScript para um jogo seu ou com autorização.
-- Instale em StarterPlayer > StarterPlayerScripts.
-- As alterações são locais: não modificam o servidor nem os outros jogadores para todos.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local original = {}
local mode = "OFF"
local minimized = false

local function remember(obj, property)
    original[obj] = original[obj] or {}
    if original[obj][property] == nil then
        local ok, value = pcall(function() return obj[property] end)
        if ok then original[obj][property] = value end
    end
end

local function setProperty(obj, property, value)
    remember(obj, property)
    pcall(function() obj[property] = value end)
end

local function simplifyObject(obj, extreme)
    if obj:IsA("BasePart") then
        setProperty(obj, "Material", Enum.Material.SmoothPlastic)
        setProperty(obj, "Reflectance", 0)
        if extreme and not obj:IsDescendantOf(localPlayer.Character or Instance.new("Model")) then
            setProperty(obj, "CastShadow", false)
        end
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        setProperty(obj, "Transparency", 1)
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
        setProperty(obj, "Enabled", false)
    elseif obj:IsA("PostEffect") then
        setProperty(obj, "Enabled", false)
    elseif obj:IsA("SurfaceAppearance") then
        for _, prop in ipairs({"ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap"}) do
            setProperty(obj, prop, "")
        end
    elseif obj:IsA("MeshPart") and extreme then
        setProperty(obj, "TextureID", "")
    end
end

local function simplifyCharacter(character)
    if not character then return end
    for _, obj in ipairs(character:GetDescendants()) do
        if obj:IsA("Accessory") then
            for _, part in ipairs(obj:GetDescendants()) do
                if part:IsA("BasePart") then
                    setProperty(part, "LocalTransparencyModifier", 1)
                end
            end
        elseif obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") then
            setProperty(obj, "Parent", nil)
        elseif obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
            setProperty(obj, "Color", Color3.fromRGB(155, 155, 155))
            setProperty(obj, "Material", Enum.Material.SmoothPlastic)
            setProperty(obj, "Reflectance", 0)
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            setProperty(obj, "Transparency", 1)
        end
    end
end

local function restoreAll()
    for obj, properties in pairs(original) do
        if obj and obj.Parent then
            for property, value in pairs(properties) do
                pcall(function() obj[property] = value end)
            end
        end
    end
    original = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then simplifyCharacter(player.Character) end
    end
end

local function applyMode(newMode)
    mode = newMode
    if mode == "OFF" then
        restoreAll()
        return
    end

    local extreme = mode == "EXTREME"
    for _, obj in ipairs(Workspace:GetDescendants()) do
        simplifyObject(obj, extreme)
    end

    if mode ~= "LOW" then
        for _, obj in ipairs(Lighting:GetDescendants()) do
            if obj:IsA("PostEffect") then setProperty(obj, "Enabled", false) end
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then simplifyCharacter(player.Character) end
    end
end

Workspace.DescendantAdded:Connect(function(obj)
    if mode ~= "OFF" then
        task.defer(function()
            if obj.Parent then simplifyObject(obj, mode == "EXTREME") end
        end)
    end
end)

Players.PlayerAdded:Connect(function(player)
    if player ~= localPlayer then
        player.CharacterAdded:Connect(function(character)
            if mode ~= "OFF" then task.wait(0.5); simplifyCharacter(character) end
        end)
    end
end)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= localPlayer then
        player.CharacterAdded:Connect(function(character)
            if mode ~= "OFF" then task.wait(0.5); simplifyCharacter(character) end
        end)
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "MassinhaExtremo"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(245, 210)
panel.Position = UDim2.new(0, 18, 0.35, 0)
panel.BackgroundColor3 = Color3.fromRGB(25, 25, 29)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -42, 0, 38)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "MASSINHA EXTREMO"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 28)
minimize.Position = UDim2.new(1, -36, 0, 5)
minimize.Text = "—"
minimize.TextSize = 18
minimize.Font = Enum.Font.GothamBold
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.BackgroundColor3 = Color3.fromRGB(55, 55, 62)
minimize.Parent = panel
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 24)
status.Position = UDim2.fromOffset(12, 38)
status.BackgroundTransparency = 1
status.Text = "Modo: DESLIGADO"
status.TextColor3 = Color3.fromRGB(190, 190, 195)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

local function makeButton(label, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 30)
    button.Position = UDim2.fromOffset(12, y)
    button.BackgroundColor3 = Color3.fromRGB(54, 86, 130)
    button.Text = label
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 12
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
    button.Activated:Connect(callback)
end

local function choose(name)
    applyMode(name)
    status.Text = "Modo: " .. name
end

makeButton("LOW — otimização leve", 68, function() choose("LOW") end)
makeButton("ULTRA — visual simplificado", 104, function() choose("ULTRA") end)
makeButton("EXTREME — visual mínimo", 140, function() choose("EXTREME") end)
makeButton("RESTAURAR", 176, function() choose("OFF") end)

minimize.Activated:Connect(function()
    minimized = not minimized
    for _, child in ipairs(panel:GetChildren()) do
        if child ~= title and child ~= minimize and not child:IsA("UICorner") then
            child.Visible = not minimized
        end
    end
    panel.Size = minimized and UDim2.fromOffset(245, 40) or UDim2.fromOffset(245, 210)
    minimize.Text = minimized and "+" or "—"
end)

local dragging, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.fromOffset(100, 22)
fpsLabel.Position = UDim2.new(1, -110, 0, 12)
fpsLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
fpsLabel.BackgroundTransparency = 0.15
fpsLabel.TextColor3 = Color3.fromRGB(120, 255, 140)
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextSize = 13
fpsLabel.Parent = gui
Instance.new("UICorner", fpsLabel).CornerRadius = UDim.new(0, 6)

local frames, elapsed = 0, 0
RunService.RenderStepped:Connect(function(dt)
    frames += 1
    elapsed += dt
    if elapsed >= 1 then
        fpsLabel.Text = "FPS: " .. tostring(frames)
        frames, elapsed = 0, 0
    end
end)
