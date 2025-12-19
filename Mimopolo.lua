local player = game:GetService("Players").LocalPlayer
local runService = game:GetService("RunService")
local uis = game:GetService("UserInputService")
local soundService = game:GetService("SoundService")

local walkValue, jumpValue, spinPower = 16, 50, 50
local espActive, tracersActive, spinActive = false, false, false
local noclipActive, invisibleActive = false, false
local tptActive = false
local selectedPlayer = nil
local minimized = false

-- МУЗИКА
local playlist = {"119202700760169", "76578817848504", "82696338249251"}
local currentSound = Instance.new("Sound", game:GetService("SoundService"))
currentSound.Volume = 2

local function playTrack(id)
    currentSound:Stop()
    currentSound.SoundId = "rbxassetid://"..id
    currentSound:Play()
end

local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "Mimopolo_Script"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 560, 0, 580)
frame.Position = UDim2.new(0.5, -280, 0.5, -290)
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0

-- РАЙДУЖНИЙ ФОН
runService.RenderStepped:Connect(function()
    if not minimized then
        frame.BackgroundColor3 = Color3.fromHSV(tick() % 5 / 5, 0.4, 0.3)
    end
end)

local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 3
runService.RenderStepped:Connect(function() stroke.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1) end)

local content = Instance.new("Frame", frame)
content.Size = UDim2.new(1, 0, 1, -40)
content.Position = UDim2.new(0, 0, 0, 40)
content.BackgroundTransparency = 1

-- ТЕКСТ ПУЛЬСАР (BY MIMOPOLO)
local title = Instance.new("TextLabel", frame)
title.Text = "SCRIPT BY MIMOPOLO"
title.Size = UDim2.new(0, 300, 0, 35)
title.Position = UDim2.new(0, 10, 0, 2)
title.BackgroundTransparency = 1
title.Font = Enum.Font.SourceSansBold
title.TextSize = 24

runService.RenderStepped:Connect(function()
    local hue = tick() % 5 / 5
    local brightness = 0.6 + math.sin(tick() * 4) * 0.4
    title.TextColor3 = Color3.fromHSV(hue, 1, brightness)
end)

-- ЗГОРТАННЯ
local minBtn = Instance.new("TextButton", frame)
minBtn.Size = UDim2.new(0, 35, 0, 30)
minBtn.Position = UDim2.new(1, -75, 0, 5)
minBtn.Text = "_"
minBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    content.Visible = not minimized
    frame:TweenSize(minimized and UDim2.new(0, 560, 0, 40) or UDim2.new(0, 560, 0, 580), "Out", "Quart", 0.3, true)
end)

local closeBtn = Instance.new("TextButton", frame)
closeBtn.Size = UDim2.new(0, 35, 0, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.Text = "X"
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

-- СПИСОК ГРАВЦІВ
local listFrame = Instance.new("ScrollingFrame", content)
listFrame.Size = UDim2.new(0, 180, 0, 240)
listFrame.Position = UDim2.new(0, 10, 0, 10)
listFrame.BackgroundColor3 = Color3.new(0,0,0)
listFrame.BackgroundTransparency = 0.5
local layout = Instance.new("UIListLayout", listFrame)

local function updateList()
    for _, v in pairs(listFrame:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= player then
            local pBtn = Instance.new("TextButton", listFrame)
            pBtn.Size = UDim2.new(1, 0, 0, 30)
            pBtn.Text = p.DisplayName or p.Name
            pBtn.Font = Enum.Font.SourceSansBold
            runService.RenderStepped:Connect(function()
                if selectedPlayer == p then
                    pBtn.BackgroundColor3, pBtn.TextColor3, pBtn.BackgroundTransparency = Color3.new(1,1,1), Color3.new(0,0,0), 0
                else
                    pBtn.TextColor3, pBtn.BackgroundTransparency = Color3.new(1,1,1), 1
                end
            end)
            pBtn.MouseButton1Click:Connect(function() selectedPlayer = p end)
        end
    end
end
game.Players.PlayerAdded:Connect(updateList); game.Players.PlayerRemoving:Connect(updateList); updateList()

-- КНОПКИ
local function createBtn(text, x, y, sx, cb)
    local b = Instance.new("TextButton", content)
    b.Size, b.Position = UDim2.new(0, sx, 0, 32), UDim2.new(0, x, 0, y)
    b.BackgroundColor3, b.Text, b.Font = Color3.new(1,1,1), text, Enum.Font.SourceSansBold
    local act = false
    b.MouseButton1Click:Connect(function()
        act = not act
        if text ~= "TP" and not text:find("M") then b.BackgroundColor3 = act and Color3.fromRGB(150, 255, 150) or Color3.new(1,1,1) end
        cb(act)
    end)
end

-- ЛОГІКА ТЕЛЕПОРТ-ТУЛА (TPT)
local tpTool = Instance.new("Tool")
tpTool.Name = "Teleport Tool"
tpTool.RequiresHandle = false
tpTool.Activated:Connect(function()
    local mouse = player:GetMouse()
    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        player.Character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
    end
end)

createBtn("Invisible", 200, 10, 110, function(v) invisibleActive = v end)
createBtn("ESP", 320, 10, 110, function(v) espActive = v end)
createBtn("Tracers", 440, 10, 100, function(v) tracersActive = v end)
createBtn("Noclip", 200, 50, 110, function(v) noclipActive = v end)
createBtn("Spin", 320, 50, 110, function(v) spinActive = v end)
createBtn("TPT", 440, 50, 100, function(v) 
    if v then tpTool.Parent = player.Backpack else tpTool.Parent = nil end 
end)

createBtn("TP Player", 200, 95, 110, function() if selectedPlayer then player.Character:MoveTo(selectedPlayer.Character.HumanoidRootPart.Position) end end)
createBtn("M1", 320, 95, 40, function() playTrack(playlist[1]) end)
createBtn("M2", 365, 95, 40, function() playTrack(playlist[2]) end)
createBtn("M3", 410, 95, 40, function() playTrack(playlist[3]) end)
createBtn("STOP", 455, 95, 85, function() currentSound:Stop() end)

-- ЛОГІКА ПОВЗУНКІВ
local function createSlider(text, y, min, max, def, cb)
    local sFrame = Instance.new("Frame", content)
    sFrame.Size, sFrame.Position, sFrame.BackgroundColor3 = UDim2.new(0, 540, 0, 65), UDim2.new(0, 10, 0, y), Color3.new(0,0,0)
    sFrame.BackgroundTransparency = 0.5
    
    local label = Instance.new("TextLabel", sFrame)
    label.Size, label.Position, label.Text = UDim2.new(1, 0, 0, 25), UDim2.new(0,0,0,5), text..": "..def
    label.TextColor3, label.BackgroundTransparency = Color3.new(1,1,1), 1
    label.Font = Enum.Font.SourceSansBold
    
    local bar = Instance.new("Frame", sFrame)
    bar.Size, bar.Position, bar.BackgroundColor3 = UDim2.new(0.9, 0, 0, 12), UDim2.new(0.05, 0, 0, 35), Color3.new(0.2,0.2,0.2)
    
    local dot = Instance.new("TextButton", bar)
    dot.Size, dot.Position, dot.BackgroundColor3 = UDim2.new(0, 25, 0, 25), UDim2.new((def-min)/(max-min), -12.5, 0.5, -12.5), Color3.new(1,1,1)
    dot.Text, dot.BorderSizePixel = "", 0
    
    local isDragging = false
    local function move(input)
        local inputPos = input.Position.X
        local barPos = bar.AbsolutePosition.X
        local barSize = bar.AbsoluteSize.X
        local percent = math.clamp((inputPos - barPos) / barSize, 0, 1)
        dot.Position = UDim2.new(percent, -12.5, 0.5, -12.5)
        local value = math.floor(min + (max - min) * percent)
        label.Text = text..": "..value
        cb(value)
    end

    dot.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDragging = true end
    end)
    uis.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDragging = false end
    end)
    uis.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then move(input) end
    end)
end

createSlider("Walk Speed", 260, 16, 500, 16, function(v) walkValue = v end)
createSlider("Jump Power", 345, 0, 500, 50, function(v) jumpValue = v end)
createSlider("Spin Speed", 430, 0, 2000, 50, function(v) spinPower = v end)

-- ГОЛОВНИЙ ЦИКЛ
runService.Heartbeat:Connect(function()
    local char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed, char.Humanoid.JumpPower = walkValue, jumpValue
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then
                if v.Name ~= "HumanoidRootPart" then v.Transparency = invisibleActive and 1 or 0 end
                if noclipActive then v.CanCollide = false end
            end
            if v:IsA("Accessory") then
                local h = v:FindFirstChild("Handle")
                if h then h.Transparency = invisibleActive and 1 or 0 end
            end
        end
        if spinActive then char.HumanoidRootPart.RotVelocity = Vector3.new(0, spinPower, 0) end
    end
end)

-- ESP / TRACERS
local lines = {}
runService.RenderStepped:Connect(function()
    for _, l in pairs(lines) do l:Remove() end table.clear(lines)
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            if tracersActive then
                local pos, vis = workspace.CurrentCamera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
                if vis then
                    local l = Drawing.new("Line")
                    l.Visible, l.From, l.To = true, Vector2.new(workspace.CurrentCamera.ViewportSize.X/2, workspace.CurrentCamera.ViewportSize.Y), Vector2.new(pos.X, pos.Y)
                    l.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
                    table.insert(lines, l)
                end
            end
            local h = p.Character:FindFirstChild("Highlight")
            if espActive then
                if not h then h = Instance.new("Highlight", p.Character) end
                h.FillColor = Color3.fromHSV(tick() % 5 / 5, 1, 1)
            elseif h then h:Destroy() end
        end
    end
end)
