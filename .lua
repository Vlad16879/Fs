local player = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local screenGui = Instance.new("ScreenGui", player.PlayerGui)
screenGui.Name = "GhostRoomESP"

-- Кнопка включения
local toggleBtn = Instance.new("TextButton", screenGui)
toggleBtn.Size = UDim2.new(0, 170, 0, 45)
toggleBtn.Position = UDim2.new(0.5, -85, 0.05, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
toggleBtn.TextColor3 = Color3.new(0, 1, 0)
toggleBtn.Text = "🏠 КОМНАТА ПРИЗРАКА"
toggleBtn.TextScaled = true
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.BorderSizePixel = 0

local corner = Instance.new("UICorner", toggleBtn)
corner.CornerRadius = UDim.new(0, 10)

-- Статус
local statusLabel = Instance.new("TextLabel", screenGui)
statusLabel.Size = UDim2.new(0, 170, 0, 30)
statusLabel.Position = UDim2.new(0.5, -85, 0.12, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "ВЫКЛ"
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextScaled = true

local espEnabled = false
local roomMarker = nil
local ghostStartPos = nil
local ghostModel = nil

-- Поиск призрака
local function findGhost()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj ~= player.Character then
            local humanoid = obj.Humanoid
            if humanoid.Health > 0 then
                return obj
            end
        end
    end
    return nil
end

-- Создание / обновление маркера комнаты
local function updateRoomMarker(position)
    if not roomMarker then
        -- Создаём сферу-метку
        roomMarker = Instance.new("Part")
        roomMarker.Size = Vector3.new(8, 8, 8)
        roomMarker.Shape = Enum.PartType.Ball
        roomMarker.Position = position
        roomMarker.Anchored = true
        roomMarker.CanCollide = false
        roomMarker.Material = Enum.Material.Neon
        roomMarker.Color = Color3.fromRGB(0, 255, 0)
        roomMarker.Transparency = 0.7
        roomMarker.Parent = workspace

        -- Текст над меткой
        local billboard = Instance.new("BillboardGui", roomMarker)
        billboard.Size = UDim2.new(0, 200, 0, 40)
        billboard.AlwaysOnTop = true

        local text = Instance.new("TextLabel", billboard)
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.Text = "👻 КОМНАТА ПРИЗРАКА"
        text.TextColor3 = Color3.fromRGB(0, 255, 0)
        text.TextScaled = true
        text.Font = Enum.Font.GothamBold
    end
end

-- Основной цикл
local function update()
    if not espEnabled then return end

    ghostModel = findGhost()

    if not ghostModel then
        statusLabel.Text = "❌ ПРИЗРАК НЕ НАЙДЕН"
        return
    end

    local hrp = ghostModel:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Запоминаем первую позицию как комнату
    if not ghostStartPos then
        ghostStartPos = hrp.Position
        updateRoomMarker(ghostStartPos)
        statusLabel.Text = "✅ КОМНАТА НАЙДЕНА"
    end
end

-- Включение / выключение
toggleBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled

    if espEnabled then
        statusLabel.Text = "🔍 ИЩУ КОМНАТУ..."
        ghostModel = nil
        ghostStartPos = nil
        if roomMarker then
            roomMarker:Destroy()
            roomMarker = nil
        end
    else
        statusLabel.Text = "ВЫКЛ"
        if roomMarker then
            roomMarker:Destroy()
            roomMarker = nil
        end
        ghostStartPos = nil
    end
end)

-- Обновление
RunService.Heartbeat:Connect(update)

-- Перетаскивание кнопки
local dragging = false
local dragStart, startPos

toggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = toggleBtn.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        toggleBtn.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
