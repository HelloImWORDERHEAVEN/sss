-- RomanceHub для Волшебного Тулево
-- Discord: psychokid00

local Player = game:GetService("Players").LocalPlayer
local Mouse = Player:GetMouse()
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Camera = Workspace.CurrentCamera

-- Настройки
local Settings = {
    Key = "Romance",
    MenuKey = Enum.KeyCode.RightShift,
    
    Aimlock = {
        Enabled = false,
        Key = Enum.KeyCode.V,
        Smoothness = 0.3,
        FOV = 100,
        TeamCheck = true,
        VisibleCheck = true,
        Prediction = 0.1,
        AutoShoot = false,
        Target = nil
    },
    
    ESP = {
        Enabled = false,
        Box = true,
        Name = true,
        Health = true,
        Distance = true,
        Tracers = false
    },
    
    Visual = {
        Sky = "Default",
        FullBright = false,
        NightMode = false,
        Chams = false
    },
    
    Player = {
        WalkSpeed = 16,
        JumpPower = 50,
        SpeedEnabled = false,
        JumpEnabled = false
    }
}

-- Состояния
local ESPFolder = Instance.new("Folder")
local ChamParts = {}
local AimlockActive = false
local CurrentTarget = nil

local SkyBoxes = {
    Default = {
        SkyboxBk = "rbxassetid://7018684000",
        SkyboxDn = "rbxassetid://6334928194",
        SkyboxFt = "rbxassetid://7018684000",
        SkyboxLf = "rbxassetid://7018684000",
        SkyboxRt = "rbxassetid://7018684000",
        SkyboxUp = "rbxassetid://7018684000"
    },
    Purple = {
        SkyboxBk = "rbxassetid://263032154",
        SkyboxDn = "rbxassetid://263032154",
        SkyboxFt = "rbxassetid://263032154",
        SkyboxLf = "rbxassetid://263032154",
        SkyboxRt = "rbxassetid://263032154",
        SkyboxUp = "rbxassetid://263032154"
    },
    Blue = {
        SkyboxBk = "rbxassetid://271042516",
        SkyboxDn = "rbxassetid://271042516",
        SkyboxFt = "rbxassetid://271042516",
        SkyboxLf = "rbxassetid://271042516",
        SkyboxRt = "rbxassetid://271042516",
        SkyboxUp = "rbxassetid://271042516"
    },
    Red = {
        SkyboxBk = "rbxassetid://271042544",
        SkyboxDn = "rbxassetid://271042544",
        SkyboxFt = "rbxassetid://271042544",
        SkyboxLf = "rbxassetid://271042544",
        SkyboxRt = "rbxassetid://271042544",
        SkyboxUp = "rbxassetid://271042544"
    },
    Yellow = {
        SkyboxBk = "rbxassetid://263032188",
        SkyboxDn = "rbxassetid://263032188",
        SkyboxFt = "rbxassetid://263032188",
        SkyboxLf = "rbxassetid://263032188",
        SkyboxRt = "rbxassetid://263032188",
        SkyboxUp = "rbxassetid://263032188"
    }
}

-- Создание Key System
local KeyGui = Instance.new("ScreenGui")
KeyGui.Name = "KeySystem"
KeyGui.Parent = game:GetService("CoreGui")
KeyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local KeyFrame = Instance.new("Frame")
KeyFrame.Size = UDim2.new(0, 400, 0, 200)
KeyFrame.Position = UDim2.new(0.5, -200, 0.5, -100)
KeyFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
KeyFrame.BorderSizePixel = 0
KeyFrame.Parent = KeyGui

local KeyTitle = Instance.new("TextLabel")
KeyTitle.Size = UDim2.new(1, 0, 0, 50)
KeyTitle.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
KeyTitle.Text = "RomanceHub"
KeyTitle.TextColor3 = Color3.fromRGB(220, 220, 220)
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.TextSize = 24
KeyTitle.Parent = KeyFrame

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(0.8, 0, 0, 40)
KeyInput.Position = UDim2.new(0.1, 0, 0.4, 0)
KeyInput.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
KeyInput.TextColor3 = Color3.fromRGB(220, 220, 220)
KeyInput.PlaceholderText = "Введите ключ..."
KeyInput.Font = Enum.Font.Gotham
KeyInput.TextSize = 18
KeyInput.Parent = KeyFrame

local KeyButton = Instance.new("TextButton")
KeyButton.Size = UDim2.new(0.5, 0, 0, 40)
KeyButton.Position = UDim2.new(0.25, 0, 0.7, 0)
KeyButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
KeyButton.Text = "Активировать"
KeyButton.TextColor3 = Color3.fromRGB(220, 220, 220)
KeyButton.Font = Enum.Font.GothamBold
KeyButton.TextSize = 18
KeyButton.Parent = KeyFrame

local KeyMessage = Instance.new("TextLabel")
KeyMessage.Size = UDim2.new(1, 0, 0, 30)
KeyMessage.Position = UDim2.new(0, 0, 0.9, 0)
KeyMessage.BackgroundTransparency = 1
KeyMessage.Text = "Discord: psychokid00"
KeyMessage.TextColor3 = Color3.fromRGB(150, 150, 150)
KeyMessage.Font = Enum.Font.Gotham
KeyMessage.TextSize = 14
KeyMessage.Parent = KeyFrame

-- Основное меню
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RomanceHub"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")

-- Функции для UI элементов
function CreateLabel(parent, text, x, y, size, color)
    local label = Instance.new("TextLabel")
    label.Parent = parent
    label.Size = UDim2.new(0, 200, 0, size or 20)
    label.Position = UDim2.new(0, x, 0, y)
    label.Text = text
    label.TextColor3 = color or Color3.fromRGB(220, 220, 220)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    return label
end

function CreateToggle(parent, text, x, y, value, callback)
    local toggle = Instance.new("TextButton")
    toggle.Parent = parent
    toggle.Size = UDim2.new(0, 200, 0, 30)
    toggle.Position = UDim2.new(0, x, 0, y)
    toggle.Text = text .. ": " .. (value and "ON" or "OFF")
    toggle.TextColor3 = value and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    toggle.Font = Enum.Font.Gotham
    toggle.TextSize = 14
    toggle.BorderSizePixel = 0
    
    toggle.MouseButton1Click:Connect(function()
        local newVal = not value
        toggle.Text = text .. ": " .. (newVal and "ON" or "OFF")
        toggle.TextColor3 = newVal and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
        callback(newVal)
    end)
    
    return toggle
end

function CreateButton(parent, text, x, y, w, h, callback)
    local button = Instance.new("TextButton")
    button.Parent = parent
    button.Size = UDim2.new(0, w, 0, h)
    button.Position = UDim2.new(0, x, 0, y)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(220, 220, 220)
    button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    button.Font = Enum.Font.Gotham
    button.TextSize = 14
    button.BorderSizePixel = 0
    
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    end)
    
    button.MouseButton1Click:Connect(callback)
    
    return button
end

function CreateSlider(parent, x, y, w, callback, value, min, max, labelText)
    local container = Instance.new("Frame")
    container.Parent = parent
    container.Size = UDim2.new(0, w, 0, 50)
    container.Position = UDim2.new(0, x, 0, y)
    container.BackgroundTransparency = 1
    
    local label = CreateLabel(container, labelText .. ": " .. string.format("%.1f", value), 0, 0, 20)
    
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, 0, 0, 20)
    slider.Position = UDim2.new(0, 0, 0, 25)
    slider.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    slider.BorderSizePixel = 0
    slider.Parent = container
    
    local fill = Instance.new("Frame")
    fill.Parent = slider
    fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(80, 150, 255)
    fill.BorderSizePixel = 0
    
    local button = Instance.new("TextButton")
    button.Parent = slider
    button.Size = UDim2.new(0, 10, 1, 0)
    button.BackgroundColor3 = Color3.fromRGB(220, 220, 220)
    button.Text = ""
    button.Position = UDim2.new((value - min) / (max - min), -5, 0, 0)
    button.ZIndex = 2
    
    local dragging = false
    
    button.MouseButton1Down:Connect(function()
        dragging = true
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local relativeX = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
            local val = min + (max - min) * relativeX
            
            button.Position = UDim2.new(relativeX, -5, 0, 0)
            fill.Size = UDim2.new(relativeX, 0, 1, 0)
            
            label.Text = labelText .. ": " .. string.format("%.1f", val)
            callback(val)
        end
    end)
    
    return container
end

-- Создание основного меню
function CreateMainGUI()
    if game:GetService("CoreGui"):FindFirstChild("RomanceHub") then
        game:GetService("CoreGui").RomanceHub:Destroy()
    end
    
    ScreenGui.Parent = game:GetService("CoreGui")
    
    -- Основной фрейм
    MainFrame.Name = "MainFrame"
    MainFrame.Parent = ScreenGui
    MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    MainFrame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    MainFrame.BorderSizePixel = 2
    MainFrame.Size = UDim2.new(0, 500, 0, 400)
    MainFrame.Position = UDim2.new(0.5, -250, 0.5, -200)
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Visible = false
    
    -- Звездный фон на меню
    local starsContainer = Instance.new("Frame")
    starsContainer.Name = "StarsContainer"
    starsContainer.Size = UDim2.new(1, 0, 1, 0)
    starsContainer.BackgroundTransparency = 1
    starsContainer.Parent = MainFrame
    starsContainer.ZIndex = 0
    
    -- Анимация звезд
    spawn(function()
        while wait(0.3) and starsContainer.Parent do
            for i = 1, 8 do
                local star = Instance.new("Frame")
                star.Size = UDim2.new(0, 2, 0, 2)
                star.Position = UDim2.new(0, math.random(0, 480), 0, math.random(0, 380))
                star.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                star.BorderSizePixel = 0
                star.ZIndex = 1
                star.Parent = starsContainer
                
                spawn(function()
                    for i = 0, 1, 0.1 do
                        if star then
                            star.BackgroundTransparency = i
                            wait(0.05)
                        end
                    end
                    if star then
                        star:Destroy()
                    end
                end)
            end
        end
    end)
    
    -- Заголовок
    Title.Name = "Title"
    Title.Parent = MainFrame
    Title.Size = UDim2.new(1, 0, 0, 40)
    Title.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    Title.Text = "RomanceHub - Mics"
    Title.TextColor3 = Color3.fromRGB(220, 220, 220)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 20
    Title.ZIndex = 2
    
    -- Создание контента
    CreateContent()
end

function CreateContent()
    local ContentFrame = Instance.new("ScrollingFrame")
    ContentFrame.Name = "ContentFrame"
    ContentFrame.Parent = MainFrame
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.BorderSizePixel = 0
    ContentFrame.Position = UDim2.new(0, 0, 0, 40)
    ContentFrame.Size = UDim2.new(1, 0, 1, -40)
    ContentFrame.ScrollBarThickness = 4
    ContentFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
    ContentFrame.ZIndex = 2
    
    local yOffset = 10
    
    -- Раздел: Aimlock
    local aimTitle = CreateLabel(ContentFrame, "Aimlock", 10, yOffset, 20, Color3.fromRGB(255, 100, 100))
    aimTitle.TextSize = 18
    aimTitle.Font = Enum.Font.GothamBold
    yOffset = yOffset + 30
    
    -- Включение Aimlock
    local aimToggle = CreateToggle(ContentFrame, "Включить Aimlock", 10, yOffset, Settings.Aimlock.Enabled, function(val)
        Settings.Aimlock.Enabled = val
        if not val then
            CurrentTarget = nil
        end
    end)
    yOffset = yOffset + 40
    
    -- Клавиша Aimlock
    local keyLabel = CreateLabel(ContentFrame, "Клавиша: V", 10, yOffset, 16)
    yOffset = yOffset + 25
    
    local keyButton = CreateButton(ContentFrame, "Изменить клавишу", 10, yOffset, 150, 30, function()
        keyLabel.Text = "Нажмите клавишу..."
        local conn
        conn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                Settings.Aimlock.Key = input.KeyCode
                keyLabel.Text = "Клавиша: " .. tostring(input.KeyCode)
                conn:Disconnect()
            end
        end)
    end)
    yOffset = yOffset + 45
    
    -- Сглаживание
    local smoothSlider = CreateSlider(ContentFrame, 10, yOffset, 250, function(val)
        Settings.Aimlock.Smoothness = val
    end, Settings.Aimlock.Smoothness, 0.1, 1, "Сглаживание")
    yOffset = yOffset + 60
    
    -- FOV
    local fovSlider = CreateSlider(ContentFrame, 10, yOffset, 250, function(val)
        Settings.Aimlock.FOV = val
    end, Settings.Aimlock.FOV, 10, 200, "Поле зрения")
    yOffset = yOffset + 60
    
    -- Предсказание
    local predSlider = CreateSlider(ContentFrame, 10, yOffset, 250, function(val)
        Settings.Aimlock.Prediction = val
    end, Settings.Aimlock.Prediction, 0, 0.3, "Предсказание")
    yOffset = yOffset + 60
    
    -- Проверка команды
    local teamToggle = CreateToggle(ContentFrame, "Проверка команды", 10, yOffset, Settings.Aimlock.TeamCheck, function(val)
        Settings.Aimlock.TeamCheck = val
    end)
    yOffset = yOffset + 40
    
    -- Проверка видимости
    local visibleToggle = CreateToggle(ContentFrame, "Проверка видимости", 10, yOffset, Settings.Aimlock.VisibleCheck, function(val)
        Settings.Aimlock.VisibleCheck = val
    end)
    yOffset = yOffset + 40
    
    -- Автострельба
    local autoToggle = CreateToggle(ContentFrame, "Авто-стрельба", 10, yOffset, Settings.Aimlock.AutoShoot, function(val)
        Settings.Aimlock.AutoShoot = val
    end)
    yOffset = yOffset + 50
    
    -- Разделитель
    local separator1 = Instance.new("Frame")
    separator1.Parent = ContentFrame
    separator1.Size = UDim2.new(1, -20, 0, 1)
    separator1.Position = UDim2.new(0, 10, 0, yOffset)
    separator1.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    separator1.BorderSizePixel = 0
    yOffset = yOffset + 20
    
    -- Раздел: ESP
    local espTitle = CreateLabel(ContentFrame, "ESP", 10, yOffset, 20, Color3.fromRGB(100, 200, 100))
    espTitle.TextSize = 18
    espTitle.Font = Enum.Font.GothamBold
    yOffset = yOffset + 30
    
    -- Включение ESP
    local espToggle = CreateToggle(ContentFrame, "Включить ESP", 10, yOffset, Settings.ESP.Enabled, function(val)
        Settings.ESP.Enabled = val
        if val then
            StartESP()
        else
            StopESP()
        end
    end)
    yOffset = yOffset + 40
    
    -- Box ESP
    local boxToggle = CreateToggle(ContentFrame, "Box ESP", 30, yOffset, Settings.ESP.Box, function(val)
        Settings.ESP.Box = val
    end)
    yOffset = yOffset + 35
    
    -- Имена игроков
    local nameToggle = CreateToggle(ContentFrame, "Имена игроков", 30, yOffset, Settings.ESP.Name, function(val)
        Settings.ESP.Name = val
    end)
    yOffset = yOffset + 35
    
    -- Здоровье
    local healthToggle = CreateToggle(ContentFrame, "Полоска здоровья", 30, yOffset, Settings.ESP.Health, function(val)
        Settings.ESP.Health = val
    end)
    yOffset = yOffset + 35
    
    -- Дистанция
    local distanceToggle = CreateToggle(ContentFrame, "Дистанция", 30, yOffset, Settings.ESP.Distance, function(val)
        Settings.ESP.Distance = val
    end)
    yOffset = yOffset + 35
    
    -- Линии
    local tracerToggle = CreateToggle(ContentFrame, "Линии к игрокам", 30, yOffset, Settings.ESP.Tracers, function(val)
        Settings.ESP.Tracers = val
    end)
    yOffset = yOffset + 50
    
    -- Разделитель
    local separator2 = Instance.new("Frame")
    separator2.Parent = ContentFrame
    separator2.Size = UDim2.new(1, -20, 0, 1)
    separator2.Position = UDim2.new(0, 10, 0, yOffset)
    separator2.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    separator2.BorderSizePixel = 0
    yOffset = yOffset + 20
    
    -- Раздел: Visual
    local visualTitle = CreateLabel(ContentFrame, "Visual", 10, yOffset, 20, Color3.fromRGB(100, 150, 255))
    visualTitle.TextSize = 18
    visualTitle.Font = Enum.Font.GothamBold
    yOffset = yOffset + 30
    
    -- Выбор неба
    CreateLabel(ContentFrame, "Тип неба:", 10, yOffset, 16)
    yOffset = yOffset + 25
    
    local skyTypes = {"Default", "Purple", "Blue", "Red", "Yellow"}
    local currentSky = Settings.Visual.Sky
    
    for i, skyType in ipairs(skyTypes) do
        local btn = CreateButton(ContentFrame, skyType, 10 + ((i-1)*70), yOffset, 60, 30, function()
            Settings.Visual.Sky = skyType
            ApplySkybox()
            
            for j = 1, #skyTypes do
                local otherBtnName = skyTypes[j] .. "Btn"
                local otherBtn = ContentFrame:FindFirstChild(otherBtnName)
                if otherBtn then
                    otherBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                    otherBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
                end
            end
            
            btn.BackgroundColor3 = Color3.fromRGB(70, 120, 200)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end)
        
        btn.Name = skyType .. "Btn"
        
        if skyType == currentSky then
            btn.BackgroundColor3 = Color3.fromRGB(70, 120, 200)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    yOffset = yOffset + 45
    
    -- FullBright
    local fullbrightToggle = CreateToggle(ContentFrame, "FullBright", 10, yOffset, Settings.Visual.FullBright, function(val)
        Settings.Visual.FullBright = val
        UpdateFullBright()
    end)
    yOffset = yOffset + 40
    
    -- Ночной режим
    local nightToggle = CreateToggle(ContentFrame, "Ночной режим", 10, yOffset, Settings.Visual.NightMode, function(val)
        Settings.Visual.NightMode = val
        UpdateNightMode()
    end)
    yOffset = yOffset + 40
    
    -- Chams
    local chamsToggle = CreateToggle(ContentFrame, "Chams", 10, yOffset, Settings.Visual.Chams, function(val)
        Settings.Visual.Chams = val
        if val then
            StartChams()
        else
            StopChams()
        end
    end)
    yOffset = yOffset + 50
    
    -- Разделитель
    local separator3 = Instance.new("Frame")
    separator3.Parent = ContentFrame
    separator3.Size = UDim2.new(1, -20, 0, 1)
    separator3.Position = UDim2.new(0, 10, 0, yOffset)
    separator3.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    separator3.BorderSizePixel = 0
    yOffset = yOffset + 20
    
    -- Раздел: Player
    local playerTitle = CreateLabel(ContentFrame, "Player", 10, yOffset, 20, Color3.fromRGB(255, 200, 100))
    playerTitle.TextSize = 18
    playerTitle.Font = Enum.Font.GothamBold
    yOffset = yOffset + 30
    
    -- Скорость ходьбы
    local speedToggle = CreateToggle(ContentFrame, "Изменить скорость", 10, yOffset, Settings.Player.SpeedEnabled, function(val)
        Settings.Player.SpeedEnabled = val
        UpdateWalkSpeed()
    end)
    yOffset = yOffset + 40
    
    local speedSlider = CreateSlider(ContentFrame, 10, yOffset, 250, function(val)
        Settings.Player.WalkSpeed = val
        UpdateWalkSpeed()
    end, Settings.Player.WalkSpeed, 16, 100, "Скорость ходьбы")
    yOffset = yOffset + 60
    
    -- Сила прыжка
    local jumpToggle = CreateToggle(ContentFrame, "Изменить прыжок", 10, yOffset, Settings.Player.JumpEnabled, function(val)
        Settings.Player.JumpEnabled = val
        UpdateJumpPower()
    end)
    yOffset = yOffset + 40
    
    local jumpSlider = CreateSlider(ContentFrame, 10, yOffset, 250, function(val)
        Settings.Player.JumpPower = val
        UpdateJumpPower()
    end, Settings.Player.JumpPower, 50, 200, "Сила прыжка")
    yOffset = yOffset + 60
    
    -- Устанавливаем размер контента
    ContentFrame.CanvasSize = UDim2.new(0, 0, 0, yOffset + 20)
end

-- Aimlock System
function FindTarget()
    if not Settings.Aimlock.Enabled then return nil end
    
    local mousePos = Vector2.new(Mouse.X, Mouse.Y)
    local closestTarget = nil
    local closestDistance = Settings.Aimlock.FOV
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == Player then continue end
        if not player.Character then continue end
        
        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
        local head = player.Character:FindFirstChild("Head")
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        
        if not humanoid or humanoid.Health <= 0 then continue end
        if not head or not root then continue end
        
        -- Проверка команды
        if Settings.Aimlock.TeamCheck and player.Team == Player.Team then
            continue
        end
        
        -- Проверка видимости
        if Settings.Aimlock.VisibleCheck then
            local ray = Ray.new(Camera.CFrame.Position, (head.Position - Camera.CFrame.Position).Unit * 1000)
            local part = Workspace:FindPartOnRayWithIgnoreList(ray, {Player.Character, Camera})
            if part and not part:IsDescendantOf(player.Character) then
                continue
            end
        end
        
        -- Проверка на экране
        local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
        if onScreen then
            local pos = Vector2.new(screenPos.X, screenPos.Y)
            local distance = (pos - mousePos).Magnitude
            
            if distance < closestDistance then
                closestDistance = distance
                closestTarget = {
                    Player = player,
                    Head = head,
                    Root = root,
                    Humanoid = humanoid
                }
            end
        end
    end
    
    return closestTarget
end

function AimAt(target)
    if not target or not target.Head then return end
    
    -- Предсказание движения
    local predictedPosition = target.Head.Position + 
        (target.Root.Velocity * Settings.Aimlock.Prediction)
    
    -- Получаем текущее положение камеры
    local camera = Workspace.CurrentCamera
    local currentCFrame = camera.CFrame
    
    -- Вычисляем целевой CFrame
    local targetCFrame = CFrame.lookAt(
        currentCFrame.Position,
        predictedPosition
    )
    
    -- Применяем сглаживание
    local smoothCFrame = currentCFrame:Lerp(targetCFrame, Settings.Aimlock.Smoothness)
    
    -- Применяем к камере
    camera.CFrame = smoothCFrame
    
    -- Авто-стрельба
    if Settings.Aimlock.AutoShoot and Player.Character then
        local tool = Player.Character:FindFirstChildOfClass("Tool")
        if tool then
            local remote = tool:FindFirstChildOfClass("RemoteEvent") or tool:FindFirstChildOfClass("RemoteFunction")
            if remote then
                remote:FireServer("Fire", predictedPosition)
            end
        end
    end
end

-- ESP System
ESPFolder.Name = "RomanceHubESP"

function StartESP()
    StopESP()
    
    ESPFolder.Parent = game:GetService("CoreGui")
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= Player then
            CreateESP(player)
        end
    end
    
    Players.PlayerAdded:Connect(function(player)
        if player ~= Player then
            CreateESP(player)
        end
    end)
    
    Players.PlayerRemoving:Connect(function(player)
        RemoveESP(player)
    end)
    
    -- Обновление ESP
    RunService.RenderStepped:Connect(function()
        if not Settings.ESP.Enabled then return end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= Player and player.Character then
                UpdateESP(player)
            end
        end
    end)
end

function CreateESP(player)
    if not player.Character then return end
    
    local esp = {
        Box = nil,
        Name = nil,
        HealthBar = nil,
        HealthFill = nil,
        Tracer = nil
    }
    
    -- Box ESP
    if Settings.ESP.Box then
        local box = Instance.new("BoxHandleAdornment")
        box.Name = player.Name .. "_Box"
        box.Adornee = player.Character:WaitForChild("HumanoidRootPart", 5)
        box.AlwaysOnTop = true
        box.ZIndex = 10
        box.Size = Vector3.new(4, 6, 1)
        box.Color3 = Color3.fromRGB(255, 50, 50)
        box.Transparency = 0.3
        box.Parent = ESPFolder
        esp.Box = box
    end
    
    -- Name ESP
    if Settings.ESP.Name then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = player.Name .. "_Name"
        billboard.Adornee = player.Character:WaitForChild("Head", 5)
        billboard.Size = UDim2.new(0, 200, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = player.Name
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.TextStrokeTransparency = 0.5
        label.Parent = billboard
        
        billboard.Parent = ESPFolder
        esp.Name = billboard
    end
    
    -- Health Bar
    if Settings.ESP.Health then
        local healthBar = Instance.new("BillboardGui")
        healthBar.Name = player.Name .. "_HealthBar"
        healthBar.Adornee = player.Character:WaitForChild("HumanoidRootPart", 5)
        healthBar.Size = UDim2.new(0, 50, 0, 6)
        healthBar.StudsOffset = Vector3.new(0, 3.5, 0)
        healthBar.AlwaysOnTop = true
        
        local background = Instance.new("Frame")
        background.Size = UDim2.new(1, 0, 1, 0)
        background.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        background.BorderSizePixel = 1
        background.BorderColor3 = Color3.fromRGB(80, 80, 80)
        background.Parent = healthBar
        
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(1, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        fill.BorderSizePixel = 0
        fill.Parent = background
        
        healthBar.Parent = ESPFolder
        esp.HealthBar = healthBar
        esp.HealthFill = fill
    end
    
    -- Tracers
    if Settings.ESP.Tracers then
        local tracer = Instance.new("Frame")
        tracer.Name = player.Name .. "_Tracer"
        tracer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        tracer.BorderSizePixel = 0
        tracer.Size = UDim2.new(0, 1, 0, 1)
        tracer.Parent = ESPFolder
        esp.Tracer = tracer
    end
    
    player.ESPObjects = esp
end

function UpdateESP(player)
    if not player.ESPObjects then return end
    
    local esp = player.ESPObjects
    local character = player.Character
    if not character then return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    local head = character:FindFirstChild("Head")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if not root or not head then return end
    
    local camera = Workspace.CurrentCamera
    local screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
    local distance = (Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")) and 
                     (root.Position - Player.Character.HumanoidRootPart.Position).Magnitude or 0
    
    -- Обновление Box ESP
    if esp.Box then
        esp.Box.Visible = onScreen and Settings.ESP.Enabled and Settings.ESP.Box
    end
    
    -- Обновление Name ESP
    if esp.Name then
        esp.Name.Enabled = Settings.ESP.Enabled and Settings.ESP.Name
        
        if Settings.ESP.Enabled and Settings.ESP.Name then
            local label = esp.Name:FindFirstChildOfClass("TextLabel")
            if label then
                if Settings.ESP.Distance then
                    label.Text = player.Name .. " [" .. math.floor(distance) .. " studs]"
                else
                    label.Text = player.Name
                end
            end
        end
    end
    
    -- Обновление Health Bar
    if esp.HealthBar and esp.HealthFill and humanoid then
        esp.HealthBar.Enabled = Settings.ESP.Enabled and Settings.ESP.Health
        
        if Settings.ESP.Enabled and Settings.ESP.Health then
            local healthPercent = humanoid.Health / humanoid.MaxHealth
            esp.HealthFill.Size = UDim2.new(healthPercent, 0, 1, 0)
            esp.HealthFill.BackgroundColor3 = Color3.fromRGB(
                255 * (1 - healthPercent),
                255 * healthPercent,
                0
            )
        end
    end
    
    -- Обновление Tracers
    if esp.Tracer and onScreen then
        esp.Tracer.Visible = Settings.ESP.Enabled and Settings.ESP.Tracers
        
        if Settings.ESP.Enabled and Settings.ESP.Tracers then
            local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
            local playerPos = Vector2.new(screenPos.X, screenPos.Y)
            local distanceVec = playerPos - center
            
            esp.Tracer.Size = UDim2.new(0, distanceVec.Magnitude, 0, 1)
            esp.Tracer.Position = UDim2.new(0, center.X, 0, center.Y)
            esp.Tracer.Rotation = math.deg(math.atan2(distanceVec.Y, distanceVec.X))
        end
    end
end

function RemoveESP(player)
    if player.ESPObjects then
        for _, obj in pairs(player.ESPObjects) do
            if obj then
                obj:Destroy()
            end
        end
        player.ESPObjects = nil
    end
end

function StopESP()
    ESPFolder:ClearAllChildren()
end

-- Chams System
function StartChams()
    StopChams()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= Player and player.Character then
            CreateChams(player)
        end
    end
    
    Players.PlayerAdded:Connect(function(player)
        if player ~= Player then
            CreateChams(player)
        end
    end)
    
    Players.PlayerRemoving:Connect(function(player)
        RemoveChams(player)
    end)
end

function CreateChams(player)
    if not player.Character then return end
    
    local chams = {}
    
    for _, part in pairs(player.Character:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            local highlight = Instance.new("Highlight")
            highlight.Name = "Cham_" .. player.Name
            highlight.Adornee = part
            highlight.FillColor = Color3.fromRGB(255, 50, 50)
            highlight.OutlineColor = Color3.fromRGB(255, 100, 100)
            highlight.FillTransparency = 0.5
            highlight.OutlineTransparency = 0
            highlight.Parent = part
            
            table.insert(chams, highlight)
        end
    end
    
    ChamParts[player] = chams
end

function RemoveChams(player)
    if ChamParts[player] then
        for _, highlight in pairs(ChamParts[player]) do
            highlight:Destroy()
        end
        ChamParts[player] = nil
    end
end

function StopChams()
    for player, chams in pairs(ChamParts) do
        for _, highlight in pairs(chams) do
            highlight:Destroy()
        end
    end
    ChamParts = {}
end

-- Visual Effects
function ApplySkybox()
    local skybox = SkyBoxes[Settings.Visual.Sky] or SkyBoxes.Default
    
    -- Применяем текстуры к небу
    for property, textureId in pairs(skybox) do
        if Lighting[property] then
            Lighting[property] = textureId
        end
    end
    
    -- Меняем цвет атмосферы в соответствии с небом
    local skyColors = {
        Default = Color3.fromRGB(178, 178, 178),
        Purple = Color3.fromRGB(150, 50, 200),
        Blue = Color3.fromRGB(50, 100, 200),
        Red = Color3.fromRGB(200, 50, 50),
        Yellow = Color3.fromRGB(200, 200, 50)
    }
    
    local color = skyColors[Settings.Visual.Sky] or skyColors.Default
    Lighting.Ambient = color
    Lighting.OutdoorAmbient = color
end

function UpdateFullBright()
    if Settings.Visual.FullBright then
        Lighting.GlobalShadows = false
        Lighting.Brightness = 2
    else
        Lighting.GlobalShadows = true
        Lighting.Brightness = 1
    end
end

function UpdateNightMode()
    if Settings.Visual.NightMode then
        Lighting.Ambient = Color3.fromRGB(50, 50, 50)
        Lighting.OutdoorAmbient = Color3.fromRGB(50, 50, 50)
        Lighting.Brightness = 0.5
        Lighting.ClockTime = 0
    else
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
        Lighting.Brightness = 1
        Lighting.ClockTime = 14
    end
end

-- Player Settings
function UpdateWalkSpeed()
    if Player.Character then
        local humanoid = Player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if Settings.Player.SpeedEnabled then
                humanoid.WalkSpeed = Settings.Player.WalkSpeed
            else
                humanoid.WalkSpeed = 16
            end
        end
    end
end

function UpdateJumpPower()
    if Player.Character then
        local humanoid = Player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if Settings.Player.JumpEnabled then
                humanoid.JumpPower = Settings.Player.JumpPower
            else
                humanoid.JumpPower = 50
            end
        end
    end
end

-- Character added connection for player settings
Player.CharacterAdded:Connect(function(character)
    wait(1)
    UpdateWalkSpeed()
    UpdateJumpPower()
    
    if Settings.Visual.Chams then
        StartChams()
    end
end)

-- Aimlock Input Handler
UserInputService.InputBegan:Connect(function(input)
    -- Открытие меню
    if input.KeyCode == Settings.MenuKey then
        if MainFrame then
            MainFrame.Visible = not MainFrame.Visible
        end
    end
    
    -- Активация Aimlock
    if input.KeyCode == Settings.Aimlock.Key then
        AimlockActive = true
        if Settings.Aimlock.Enabled then
            CurrentTarget = FindTarget()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Settings.Aimlock.Key then
        AimlockActive = false
        CurrentTarget = nil
    end
end)

-- Aimlock Loop
RunService.RenderStepped:Connect(function()
    if AimlockActive and Settings.Aimlock.Enabled and CurrentTarget then
        AimAt(CurrentTarget)
    elseif AimlockActive and Settings.Aimlock.Enabled then
        CurrentTarget = FindTarget()
        if CurrentTarget then
            AimAt(CurrentTarget)
        end
    end
end)

-- Key System
KeyButton.MouseButton1Click:Connect(function()
    local inputKey = KeyInput.Text
    
    if inputKey == Settings.Key then
        KeyGui.Enabled = false
        CreateMainGUI()
        MainFrame.Visible = true
        ApplySkybox()
        UpdateFullBright()
        UpdateNightMode()
        print("RomanceHub активирован!")
    else
        KeyInput.Text = ""
        KeyInput.PlaceholderText = "Неверный ключ!"
        wait(1)
        KeyInput.PlaceholderText = "Введите ключ..."
    end
end)

print("RomanceHub загружен. Введите ключ 'Romance' в появившемся окне.")
