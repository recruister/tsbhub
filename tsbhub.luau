-- ============================================================
-- ЧИСТЫЙ СКРИПТ (БАЗА OBSIDIAN + ZOMBIEMAN)
-- ============================================================
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- НАСТРОЙКИ (БАЗОВЫЕ)
-- ============================================================
local Settings = {
    ESPEnabled = false,
    ESPMode = "SNIPER",
    ShowFOV = false,
    AIM_SPEED = 0.25,
    FOV = 300,
    FOVColorOff = Color3.fromRGB(255, 255, 255), -- Белый (выключен)
    FOVColorOn = Color3.fromRGB(255, 0, 0)
}

local isAiming = false
local currentTarget = nil
local running = true
local mainConnection = nil

local GlobalStates = {}
local Highlights = {}

-- FOV Круг
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 2
fovCircle.Transparency = 1
fovCircle.Filled = false
fovCircle.Visible = false
fovCircle.Color = Color3.fromRGB(255, 255, 255) -- Белый цвет

-- ============================================================
-- 2D ОКНО ВИДЖЕТОВ
-- ============================================================
local TargetPlayer = nil

local WidgetGui = Instance.new("ScreenGui")
WidgetGui.Name = "WidgetGui"
WidgetGui.ResetOnSpawn = false
WidgetGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
WidgetGui.Enabled = false -- Изначально скрыто

local WidgetFrame = Instance.new("Frame")
WidgetFrame.Size = UDim2.new(0, 180, 0, 0) -- Высота 0, будет расти сама
WidgetFrame.AutomaticSize = Enum.AutomaticSize.Y -- АВТО-ВЫСОТА
WidgetFrame.Position = UDim2.new(0, 20, 0.4, 0)
WidgetFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
WidgetFrame.BorderSizePixel = 0
WidgetFrame.Parent = WidgetGui
Instance.new("UICorner", WidgetFrame).CornerRadius = UDim.new(0, 6)

-- ============================================================
-- ОКНО СПИСКА БИНДОВ (ОТДЕЛЬНЫЙ GUI)
-- ============================================================
local BindGui = Instance.new("ScreenGui")
BindGui.Name = "BindGui"
BindGui.ResetOnSpawn = false
BindGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
BindGui.Enabled = true -- Всегда включен

local BindListFrame = Instance.new("Frame")
BindListFrame.Size = UDim2.new(0, 180, 0, 0)
BindListFrame.AutomaticSize = Enum.AutomaticSize.Y
BindListFrame.Position = UDim2.new(0, 210, 0.4, 0) -- Справа от виджетов
BindListFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
BindListFrame.BorderSizePixel = 0
BindListFrame.Visible = false -- Скрыт, пока не нажмем тумблер
BindListFrame.Parent = BindGui -- <-- ПРИВЯЗЫВАЕМ К НОВОМУ GUI
Instance.new("UICorner", BindListFrame).CornerRadius = UDim.new(0, 6)

local strokeBind = Instance.new("UIStroke", BindListFrame)
strokeBind.Color = Color3.fromRGB(50, 50, 50)
strokeBind.Thickness = 1

local BindTitle = Instance.new("TextLabel")
BindTitle.Size = UDim2.new(1, -10, 0, 30)
BindTitle.Position = UDim2.new(0, 5, 0, 5)
BindTitle.BackgroundTransparency = 1
BindTitle.TextXAlignment = Enum.TextXAlignment.Center
BindTitle.Font = Enum.Font.GothamBold
BindTitle.TextSize = 14
BindTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
BindTitle.Text = "Активные бинды"
BindTitle.Parent = BindListFrame

local dividerBind = Instance.new("Frame")
dividerBind.Size = UDim2.new(1, 0, 0, 2)
dividerBind.Position = UDim2.new(0, 0, 0, 35)
dividerBind.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
dividerBind.BorderSizePixel = 0
dividerBind.Parent = BindListFrame

local BindText = Instance.new("TextLabel")
BindText.Size = UDim2.new(1, -20, 0, 0) -- Отступ по 10 пикселей с каждой стороны
BindText.AutomaticSize = Enum.AutomaticSize.Y
BindText.Position = UDim2.new(0, 10, 0, 42)
BindText.BackgroundTransparency = 1
BindText.TextXAlignment = Enum.TextXAlignment.Left
BindText.TextYAlignment = Enum.TextYAlignment.Top
BindText.Font = Enum.Font.Gotham
BindText.TextSize = 13
BindText.TextColor3 = Color3.fromRGB(200, 200, 210)
BindText.RichText = true
BindText.Text = ""
BindText.Parent = BindListFrame

-- Перетаскивание
local draggingBind = false
local dragStartBind = nil
local startPosBind = nil
local dragConnectionBind = nil

BindListFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingBind = true
        dragStartBind = input.Position
        startPosBind = BindListFrame.Position
        if dragConnectionBind then dragConnectionBind:Disconnect() end
        dragConnectionBind = game:GetService("UserInputService").InputChanged:Connect(function(input)
            if draggingBind and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStartBind
                BindListFrame.Position = UDim2.new(startPosBind.X.Scale, startPosBind.X.Offset + delta.X, startPosBind.Y.Scale, startPosBind.Y.Offset + delta.Y)
            end
        end)
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingBind = false
        if dragConnectionBind then
            dragConnectionBind:Disconnect()
            dragConnectionBind = nil
        end
    end
end)

local stroke = Instance.new("UIStroke", WidgetFrame)
stroke.Color = Color3.fromRGB(50, 50, 50)
stroke.Thickness = 1

-- Верхняя часть с ником (фиксированная высота)
local NameText = Instance.new("TextLabel")
NameText.Size = UDim2.new(1, -10, 0, 30)
NameText.Position = UDim2.new(0, 5, 0, 5)
NameText.BackgroundTransparency = 1
NameText.TextXAlignment = Enum.TextXAlignment.Center
NameText.Font = Enum.Font.GothamBold
NameText.TextSize = 14
NameText.TextColor3 = Color3.fromRGB(240, 240, 240)
NameText.Text = "Name"
NameText.Parent = WidgetFrame

-- Разделитель
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, 0, 0, 2)
divider.Position = UDim2.new(0, 0, 0, 35)
divider.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
divider.BorderSizePixel = 0
divider.Parent = WidgetFrame

-- Контейнер для виджетов (тоже авто-высота)
local WidgetText = Instance.new("TextLabel")
WidgetText.Size = UDim2.new(1, -20, 0, 0) -- Высота 0, растет сама
WidgetText.AutomaticSize = Enum.AutomaticSize.Y
WidgetText.Position = UDim2.new(0, 10, 0, 42)
WidgetText.BackgroundTransparency = 1
WidgetText.TextXAlignment = Enum.TextXAlignment.Left
WidgetText.TextYAlignment = Enum.TextYAlignment.Top
WidgetText.Font = Enum.Font.Gotham
WidgetText.TextSize = 14
WidgetText.TextColor3 = Color3.fromRGB(200, 200, 210)
WidgetText.RichText = true
WidgetText.Text = ""
WidgetText.Parent = WidgetFrame

-- Небольшой отступ внизу окна (чтобы текст не прилипал к краю)
local padding = Instance.new("Frame")
padding.Size = UDim2.new(1, 0, 0, 8) -- Отступ 8 пикселей внизу
padding.Position = UDim2.new(0, 0, 1, 0) -- Привязка к низу
padding.BackgroundTransparency = 1
padding.Parent = WidgetFrame

-- Логика перетаскивания (Drag)
local dragging = false
local dragStart = nil
local startPos = nil
local dragConnection = nil

WidgetFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = WidgetFrame.Position
        
        -- Подключаем движение только когда зажали кнопку
        if dragConnection then dragConnection:Disconnect() end
        dragConnection = game:GetService("UserInputService").InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                local newX = startPos.X.Offset + delta.X
                local newY = startPos.Y.Offset + delta.Y
                
                WidgetFrame.Position = UDim2.new(0, newX, 0, newY)
                
                -- Записываем в слайдеры для конфига
                if Options.WidgetPosX then Options.WidgetPosX:SetValue(math.clamp(newX, 0, 2000)) end
                if Options.WidgetPosY then Options.WidgetPosY:SetValue(math.clamp(newY, 0, 2000)) end
            end
        end)
    end
end)

-- Отпускание мыши (работает даже если курсор ушел за пределы окна)
game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        if dragConnection then
            dragConnection:Disconnect()
            dragConnection = nil
        end
    end
end)

-- ============================================================
-- ОКНО
-- ============================================================
local Window = Library:CreateWindow({
    Title = "MellstroyHub",
    Footer = "v3.0 | Clean",
    NotifySide = "Right",
    ShowCustomCursor = false,
    AutoShow = true,
    Center = true
})

local Tabs = {
    Main = Window:AddTab("Main", "crosshair"),
    Settings = Window:AddTab("Settings", "settings"),
}

-- ============================================================
-- ВКЛАДКА MAIN (VISUALS)
-- ============================================================
local VisualsGroup = Tabs.Main:AddGroupbox({
    Side = "Left", -- Левый блок
    Name = "Visuals",
    IconName = "eye"
})

-- Тумблер Включить ESP
VisualsGroup:AddToggle("EnableESP", {
    Text = "Включить ESP",
    Default = false,
    Callback = function(state) 
        Settings.ESPEnabled = state 
    end
})

-- Режим ESP
VisualsGroup:AddDropdown("ESPModeDropdown", {
    Text = "Режим ESP",
    Values = { "ALWAYS", "SNIPER" },
    Default = "ALWAYS",
    Callback = function(val) Settings.ESPMode = val end
})

-- Тумблер включения виджетов
VisualsGroup:AddToggle("EnableWidgets", {
    Text = "Включить Виджеты",
    Default = false,
    Callback = function(state)
        if not state then
            WidgetGui.Enabled = false
            TargetPlayer = nil
        end
    end
})

-- Бинд для виджетов (вешаем на Label, а не на тумблер)
VisualsGroup:AddLabel("Бинд Виджета"):AddKeyPicker("WidgetBind", {
    Default = "V",
    Mode = "Press",
    Text = "Бинд Виджета",
    Callback = function()
        -- Ищем игрока в центре экрана (в твоем FOV)
        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local closest, shortest = nil, Settings.FOV
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local torso = player.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                if torso and humanoid and humanoid.Health > 0 then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(torso.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < shortest then shortest = dist; closest = player end
                    end
                end
            end
        end
        TargetPlayer = closest
        if not TargetPlayer then
            WidgetGui.Enabled = false -- Если нажали в воздух, выключаем
        end
    end
})

-- Дропдаун для виджетов (пока пустой, но готовый)
VisualsGroup:AddDropdown("WidgetsList", {
    Text = "Виджеты",
    Values = { "HP", "Evade", "Death Counter", "Iframe", "Character", "Ulted", "Ultimate" },
    Default = {},
    Multi = true,
    Callback = function(val) end
})

VisualsGroup:AddToggle("ReturnAfterDeath", {
    Text = "Возвращать после смерти",
    Default = false,
    Callback = function(state) end
})

-- Скрытые слайдеры для сохранения позиции окна (они не видны в меню)
VisualsGroup:AddSlider("WidgetPosX", {
    Text = "", Default = 20, Min = 0, Max = 2000, Rounding = 0, Visible = false,
    Callback = function(val) WidgetFrame.Position = UDim2.new(0, val, 0, WidgetFrame.Position.Y.Offset) end
})

VisualsGroup:AddSlider("WidgetPosY", {
    Text = "", Default = 500, Min = 0, Max = 2000, Rounding = 0, Visible = false,
    Callback = function(val) WidgetFrame.Position = UDim2.new(0, WidgetFrame.Position.X.Offset, 0, val) end
})

-- Применяем сохраненную позицию при старте
task.delay(1, function()
    if Options.WidgetPosX and Options.WidgetPosY then
        WidgetFrame.Position = UDim2.new(0, Options.WidgetPosX.Value, 0, Options.WidgetPosY.Value)
    end
end)

VisualsGroup:AddToggle("ShowBindsList", {
    Text = "Список активных биндов",
    Default = false,
    Callback = function(state)
        BindListFrame.Visible = state -- Показываем/скрываем окно
    end
})

-- ============================================================
-- ПЕРЕМЕННЫЕ (НАСТАВНИК)
-- ============================================================
-- Создаем сканер, который работает в фоне независимо от всего
task.spawn(function()
    while running do
        task.wait(0.1) -- Сканируем 10 раз в секунду, чтобы не грузить ПК
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                
                if humanoid then
                    -- Инициализируем игрока в таблице, если его там нет
                    if not GlobalStates[player] then
                        GlobalStates[player] = {}
                    end
                    
                    -- Переменная ХП: записываем текущее здоровье в Наставника
                    GlobalStates[player].Health = humanoid.Health
                end
            end
        end
    end
end)

-- Сканер Дез Каунтера (Сайтама)
task.spawn(function()
    while running do
        task.wait(0.1)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local char = player.Character
                local humanoid = char:FindFirstChildOfClass("Humanoid")
                
                if humanoid then
                    -- Жесткая инициализация всех полей при первом заходе или респавне
                    if not GlobalStates[player] then
                        GlobalStates[player] = {}
                    end
                    local state = GlobalStates[player]
                    
                    -- Если поля нет, создаем его
                    if state.CheckTimer == nil then state.CheckTimer = 0 end
                    if state.IsCounter == nil then state.IsCounter = false end
                    if state.WasUlting == nil then state.WasUlting = false end

                    local isBald = char:GetAttribute("Character") == "Bald"
                    local isUlting = isBald and (char:GetAttribute("Ulted") == true)

                    if isBald then
                        -- 1. Если он в ульте, запоминаем это
                        if isUlting then
                            state.WasUlting = true
                            state.IsCounter = false
                            state.CheckTimer = 0
                        
                        -- 2. Если ульта только что закончилась
                        elseif state.WasUlting and not state.IsCounter then
                            state.CheckTimer = 1.0 -- Ждем 1 секунду!
                            state.WasUlting = false
                        end

                        -- 3. Проверяем скорость через 1 сек
                        if state.CheckTimer > 0 then
                            state.CheckTimer = state.CheckTimer - 0.1
                            if state.CheckTimer <= 0 then
                                if humanoid.WalkSpeed > 0 then
                                    state.IsCounter = true
                                    state.CounterEndTime = tick() + 12.5
                                end
                            end
                        end

                        -- 4. Снимаем каунтер по таймеру
                        if state.IsCounter and tick() >= (state.CounterEndTime or 0) then
                            state.IsCounter = false
                        end
                    else
                        state.IsCounter = false
                        state.WasUlting = false
                    end
                end
            end
        end
    end
end)

-- Сканер Ифрейма (ForceField)
task.spawn(function()
    while running do
        task.wait(0.1)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local char = player.Character
                if not GlobalStates[player] then GlobalStates[player] = {} end
                
                -- Проверяем наличие ForceField в персонаже
                GlobalStates[player].IsIframe = (char:FindFirstChildOfClass("ForceField") ~= nil)
            end
        end
    end
end)

-- Сканер Эвейда
task.spawn(function()
    while running do
        task.wait(0.1)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local char = player.Character
                if not GlobalStates[player] then GlobalStates[player] = {} end
                local state = GlobalStates[player]
                local humanoid = char:FindFirstChildOfClass("Humanoid")

                if humanoid and humanoid.Health <= 0 then
                    -- Если умер, сбрасываем всё
                    state.EvadeTime = 0
                    state.OldEvade = 1
                else
                    local justEvaded = char:GetAttribute("JustEvasived")
                    
                    -- Если атрибута нет, значит эвейд готов, ставим заглушку 1
                    if not justEvaded then
                        state.OldEvade = 1
                        state.EvadeEndTime = 0
                    else
                        -- Если атрибут есть, но мы видим его в первый раз
                        if not state.OldEvade then
                            state.OldEvade = justEvaded
                            state.EvadeEndTime = 0 -- При заходе не запускаем, просто запоминаем
                        -- Если число ИЗМЕНИЛОСЬ (игрок нажал кнопку)
                        elseif state.OldEvade ~= justEvaded then
                            state.OldEvade = justEvaded
                            state.EvadeEndTime = tick() + 30 -- Запускаем таймер 30 секунд
                        end
                    end

                    -- Считаем, сколько секунд осталось (для виджета)
                    if state.EvadeEndTime and state.EvadeEndTime > tick() then
                        state.EvadeTime = math.ceil(state.EvadeEndTime - tick())
                    else
                        state.EvadeTime = 0
                    end
                end
            end
        end
    end
end)

-- Сканер Персонажа (Character)
task.spawn(function()
    while running do
        task.wait(0.5)
        local CharacterMap = {
            Bald = "Saitama", Hunter = "Garou", Monster = "MonsterGarou",
            Cyborg = "Genos", Ninja = "Sonic", Batter = "MetalBat",
            Blade = "AtomicSamurai", Esper = "Tatsumaki", Purple = "Suiryu",
            Tech = "ImperialChild", Zombie = "ZombieMan", KJ = "KJ", Sorcerer = "Gojo"
        }
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if not GlobalStates[player] then GlobalStates[player] = {} end
                local charAttr = player.Character:GetAttribute("Character")
                
                if charAttr and CharacterMap[charAttr] then
                    GlobalStates[player].CharacterName = CharacterMap[charAttr]
                else
                    GlobalStates[player].CharacterName = "Unknown"
                end
            end
        end
    end
end)

-- Сканер Ulted (галочка)
task.spawn(function()
    while running do
        task.wait(0.1)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if not GlobalStates[player] then GlobalStates[player] = {} end
                -- Смотрим атрибут Ulted у персонажа
                GlobalStates[player].Ulted = (player.Character:GetAttribute("Ulted") == true)
            end
        end
    end
end)

-- Сканер Ultimate (число в Player)
task.spawn(function()
    while running do
        task.wait(0.1)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if not GlobalStates[player] then GlobalStates[player] = {} end
                -- Смотрим атрибут Ultimate в самом Player
                local ultValue = player:GetAttribute("Ultimate")
                if ultValue then
                    GlobalStates[player].Ultimate = math.floor(ultValue + 0.5) -- Округление до целых
                else
                    GlobalStates[player].Ultimate = 0
                end
            end
        end
    end
end)

-- ============================================================
-- ВКЛАДКА MAIN (ZOMBIEMAN)
-- ============================================================
local ZombieGroup = Tabs.Main:AddGroupbox({
    Side = "Right",
    Name = "ZombieMan",
    IconName = "zap"
})

-- Тумблер АвтоБота + Бинд
ZombieGroup:AddToggle("AutoBotToggle", {
    Text = "Включить АвтоБота",
    Default = false,
    Callback = function(state)
        if state then
            -- Запоминаем текущий FOV (который был до включения бота)
            Settings.SavedFOV = Settings.FOV
            
            -- Автоматически включаем Аимбот (чтобы он наводил)
            if not Toggles.AimbotToggle.Value then
                Toggles.AimbotToggle:SetValue(true)
                isAiming = true
            end
        else
            -- При выключении возвращаем FOV и выключаем аимбот
            if Settings.SavedFOV then
                Settings.FOV = Settings.SavedFOV
                if Options.AimFOV then Options.AimFOV:SetValue(Settings.FOV) end
            end
            if Toggles.AimbotToggle.Value then
                Toggles.AimbotToggle:SetValue(false)
                isAiming = false
                currentTarget = nil
            end
        end
    end
}):AddKeyPicker("AutoBotKey", {
    Default = "Q",
    Mode = "Toggle",
    Text = "AutoBot Key",
    Callback = function(state)
        if Toggles.AutoBotToggle.Value ~= state then 
            Toggles.AutoBotToggle:SetValue(state) 
        end
    end
})

ZombieGroup:AddDropdown("ChecksList", {
    Text = "Проверки",
    Values = { "Check HP < 70" },
    Default = {},
    Multi = true,
    Callback = function(val) end
})

ZombieGroup:AddDivider()

-- Тумблер Аимбота + Бинд
ZombieGroup:AddToggle("AimbotToggle", {
    Text = "Включить Аимбот",
    Default = false,
    Callback = function(state)
        isAiming = state
        if not isAiming then currentTarget = nil end
    end
}):AddKeyPicker("AimKey", {
    Default = "E",
    Mode = "Toggle",
    Text = "Aim Key",
    Callback = function(state)
        isAiming = state
        if not isAiming then currentTarget = nil end
        if Toggles.AimbotToggle.Value ~= state then 
            Toggles.AimbotToggle:SetValue(state) 
        end
    end
})

-- Настройки Аимбота
ZombieGroup:AddSlider("AimFOV", {
    Text = "FOV (Радиус)",
    Default = Settings.FOV,
    Min = 10,
    Max = 1000,
    Rounding = 0,
    Callback = function(val) Settings.FOV = val end
})

ZombieGroup:AddSlider("AimSpeed", {
    Text = "Скорость наведения",
    Default = Settings.AIM_SPEED,
    Min = 0.05,
    Max = 1,
    Rounding = 2,
    Callback = function(val) Settings.AIM_SPEED = val end
})

-- FOV Vizualizer
ZombieGroup:AddToggle("ShowFOVToggle", {
    Text = "Vizualize FOV",
    Default = false,
    Callback = function(val) Settings.ShowFOV = val end
})

ZombieGroup:AddLabel("Цвет FOV (OFF)"):AddColorPicker("FOVColorOff", {
    Default = Settings.FOVColorOff,
    Callback = function(val) Settings.FOVColorOff = val end
})

ZombieGroup:AddLabel("Цвет FOV (ON)"):AddColorPicker("FOVColorOn", {
    Default = Settings.FOVColorOn,
    Callback = function(val) Settings.FOVColorOn = val end
})

-- ============================================================
-- ВКЛАДКА SETTINGS (UI + UNLOAD)
-- ============================================================
local SettingsGroup = Tabs.Settings:AddGroupbox({
    Side = "Left",
    Name = "Настройки UI",
    IconName = "wrench"
})

SettingsGroup:AddLabel("Меню"):AddKeyPicker("MenuKeybind", {
    Default = "RightShift",
    NoUI = true,
    Text = "Menu keybind"
})
Library.ToggleKeybind = Options.MenuKeybind

SettingsGroup:AddDivider()
SettingsGroup:AddButton({
    Text = "Unload Script",
    Func = function()
        running = false
        isAiming = false
        currentTarget = nil
        if mainConnection then pcall(function() mainConnection:Disconnect() end) end
        if fovCircle then 
            pcall(function() fovCircle.Visible = false; fovCircle:Remove() end) 
        end
        if WidgetGui then pcall(function() WidgetGui:Destroy() end) end
        if BindGui then pcall(function() BindGui:Destroy() end) end
        pcall(function() Library:Unload() end)
        print("[БАЗА] Скрипт выгружен.")
    end,
    Tooltip = "Полностью выгружает скрипт"
})

-- ============================================================
-- КОНФИГИ (СОХРАНЕНИЕ ВСЕГО)
-- ============================================================
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({}) -- Разрешаем сохранять ВСЁ (включая бинды)
SaveManager.ConfigFlags = { Keybinds = true } -- Принудительно сохраняем бинды
SaveManager:SetFolder("MellstroyHub")
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)
SaveManager:LoadAutoloadConfig()

local function CreateESP(player, character)
    if player == LocalPlayer then return end
    if Highlights[player] then Highlights[player]:Destroy() end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "PlayerESP"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.8 
    highlight.OutlineTransparency = 0.3
    highlight.Enabled = false
    highlight.Parent = character
    Highlights[player] = highlight

    -- Создаем единый BillboardGui для текста
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "PlayerText"
    billboard.Adornee = character:FindFirstChild("Head") or character
    billboard.Size = UDim2.new(0, 200, 0, 40) -- Уменьшили высоту до 40
    billboard.StudsOffset = Vector3.new(0, 2.8, 0) -- Чуть выше макушки
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = character

    -- Выравниваем по центру (текст будет расти вниз от центра)
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Center -- ТЕПЕРЬ ЦЕНТР, А НЕ BOTTOM
    layout.Padding = UDim.new(0, 2)
    layout.Parent = billboard

    -- 1. Ник (Первый сверху)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(1, 0, 0, 16)
    nameLabel.LayoutOrder = 1
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextStrokeTransparency = 0
    nameLabel.Parent = billboard

    -- 2. Дез Каунтер (Второй, ПОД ником)
    local counterLabel = Instance.new("TextLabel")
    counterLabel.Name = "CounterLabel"
    counterLabel.Size = UDim2.new(1, 0, 0, 16)
    counterLabel.LayoutOrder = 2
    counterLabel.BackgroundTransparency = 1
    counterLabel.Text = "Death Counter"
    counterLabel.TextColor3 = Color3.fromRGB(255, 165, 0) -- Оранжевый
    counterLabel.Font = Enum.Font.GothamBold
    counterLabel.TextSize = 13
    counterLabel.TextStrokeTransparency = 0
    counterLabel.Visible = false
    counterLabel.Parent = billboard

    -- Сохраняем ссылки в глобальные таблицы
    _G.CounterTexts = _G.CounterTexts or {}
    _G.CounterTexts[player] = counterLabel
    _G.NameTexts = _G.NameTexts or {}
    _G.NameTexts[player] = billboard -- Сохраняем весь Billboard, чтобы включать его
end

-- ============================================================
-- ЛОГИКА АИМБОТА
-- ============================================================
mainConnection = RunService.RenderStepped:Connect(function()
    if not running then return end

    if isAiming then
        -- Ищем ближайшего к прицелу
        if not currentTarget or not currentTarget.Character then
            local closest, shortest = nil, Settings.FOV
            local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local torso = player.Character:FindFirstChild("HumanoidRootPart")
                    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    local state = GlobalStates[player]
                    
                    if torso and humanoid and humanoid.Health > 0 and state then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(torso.Position)
                        if onScreen then
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            if dist < shortest then
                                
                                -- ЛОГИКА АВТОБОТА (Фильтр проверок)
                                local isValid = true
                                if Toggles.AutoBotToggle and Toggles.AutoBotToggle.Value then
                                    -- Если включен АвтоБот, проверяем ХП
                                    if Options.ChecksList and Options.ChecksList.Value and Options.ChecksList.Value["Check HP < 70"] then
                                        if state.Health >= 70 then
                                            isValid = false -- Пропускаем, если ХП больше 70
                                        end
                                    end
                                end
                                
                                if isValid then
                                    shortest = dist
                                    closest = player 
                                end
                            end
                        end
                    end
                end
            end
            currentTarget = closest
        end

        -- Наводимся на цель
        if currentTarget and currentTarget.Character then
            local torso = currentTarget.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = currentTarget.Character:FindFirstChildOfClass("Humanoid")
            
            if torso and humanoid and humanoid.Health > 0 then
                Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, torso.Position), Settings.AIM_SPEED)
                
                -- ЛОГИКА ВЫСТРЕЛА (Если это АвтоБот)
                if Toggles.AutoBotToggle and Toggles.AutoBotToggle.Value then
                    -- Стреляем только если снайперка готова
                    local isSniperReady = false
                    if LocalPlayer.Character then
                        if LocalPlayer.Character:GetAttribute("SniperAim") ~= nil or LocalPlayer.Character:GetAttribute("Sniper Aim") ~= nil then 
                            isSniperReady = true 
                        end
                    end

                    if isSniperReady then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(torso.Position)
                        if onScreen then
                            local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            -- Если прицел точно на цели
                            if dist < 15 then
                                if mouse1press then
                                    mouse1press()
                                    task.wait(0.05)
                                    if mouse1release then mouse1release() end
                                end
                            end
                        end
                    end
                end
                
            else 
                currentTarget = nil 
            end
        end
    end

    -- ============================================================
    -- ESP ОТРИСОВКА (Спрашиваем у Наставника)
    -- ============================================================
    for player, highlight in pairs(Highlights) do
        local state = GlobalStates[player]
        local character = player.Character
        
        if character and highlight.Parent and state then
                -- Проверка режима (Снайпер / Всегда)
    local isSniper = false
    if LocalPlayer.Character then
        if LocalPlayer.Character:GetAttribute("SniperAim") ~= nil or LocalPlayer.Character:GetAttribute("Sniper Aim") ~= nil then 
            isSniper = true 
        end
    end
    local shouldDraw = (Settings.ESPMode == "ALWAYS") or isSniper

    if Settings.ESPEnabled and shouldDraw and state.Health and state.Health > 0 then
                highlight.Enabled = true
                
                -- Включаем сам Billboard с ником (если ESP включен)
                if _G.NameTexts and _G.NameTexts[player] then
                    _G.NameTexts[player].Enabled = true
                end

                -- Приоритет 1: Iframe (Голубой) - если есть ForceField
                if state.IsIframe then
                    highlight.OutlineColor = Color3.fromRGB(0, 150, 255)
                    highlight.FillColor = Color3.fromRGB(0, 150, 255)
                    if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end
                
                -- Приоритет 2: Дез Каунтер (Черный)
                elseif state.IsCounter then
                    highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
                    highlight.FillColor = Color3.fromRGB(0, 0, 0)
                    if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = true end
                
                -- Приоритет 3: ХП
                elseif state.Health > 70 then
                    highlight.OutlineColor = Color3.fromRGB(255, 0, 0) -- Красный
                    highlight.FillColor = Color3.fromRGB(255, 0, 0)
                    if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end
                
                elseif state.Health <= 70 and state.Health > 15 then
                    highlight.OutlineColor = Color3.fromRGB(0, 255, 0) -- Зеленый
                    highlight.FillColor = Color3.fromRGB(0, 255, 0)
                    if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end
                
                else
                    highlight.OutlineColor = Color3.fromRGB(180, 0, 255) -- Фиолетовый
                    highlight.FillColor = Color3.fromRGB(180, 0, 255)
                    if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end

                    
                end
                
            else
                highlight.Enabled = false
                if _G.NameTexts and _G.NameTexts[player] then
                    _G.NameTexts[player].Enabled = false -- Скрываем ник вместе с обводкой
                end
            end
        end
    end

    -- ============================================================
    -- ОТРИСОВКА FOV
    -- ============================================================
    if Settings.ShowFOV then
        fovCircle.Visible = true
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        fovCircle.Radius = Settings.FOV
        
        -- Меняем цвет в зависимости от того, наводится ли Аимбот
        if isAiming then
            fovCircle.Color = Settings.FOVColorOn
        else
            fovCircle.Color = Settings.FOVColorOff
        end
    else
        fovCircle.Visible = false
    end

    -- ============================================================
    -- ЛОГИКА 2D ВИДЖЕТА
    -- ============================================================
    if TargetPlayer and Toggles.EnableWidgets.Value then
        local humanoid = TargetPlayer.Character and TargetPlayer.Character:FindFirstChildOfClass("Humanoid")
        local state = GlobalStates[TargetPlayer]
        
        if humanoid and humanoid.Health > 0 and state then
            WidgetGui.Enabled = true
            NameText.Text = TargetPlayer.Name
            
            -- Собираем текст для виджетов
            local widgetTextContent = ""
            
             if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["HP"] then
                local hp = math.floor(state.Health)
                local hpColor = "#00FF00" -- Зеленый
                if hp <= 15 then hpColor = "#FF0000" -- Красный
                elseif hp <= 70 then hpColor = "#FFFF00" end -- Желтый
                
                -- Красивый формат: Серый текст "HP:" и цветное значение
                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">HP:</font> <font color="'..hpColor..'">'..hp..'</font>\n'
            end

            -- Если выбран Evade
            if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Evade"] then
                local evaText = "READY"
                local evaColor = "#00FF00"
                
                -- Берем готовое число от Наставника
                if state.EvadeTime and state.EvadeTime > 0 then
                    evaText = state.EvadeTime .. "s"
                    evaColor = "#FF6666"
                end
                
                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">EVA:</font> <font color="'..evaColor..'">'..evaText..'</font>\n'
            end

                        -- Если выбран Death Counter
                        if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Death Counter"] then
                            local dcText = "OUT"
                            local dcColor = "#AAAAAA" -- Серый (не в каунтере)
                            
                            if state.IsCounter then
                                dcText = "IN"
                                dcColor = "#FF0000" -- Красный (в каунтере)
                            end
                            
                            widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">DC:</font> <font color="'..dcColor..'">'..dcText..'</font>\n'
                        end
            
                        -- Если выбран Iframe
                        if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Iframe"] then
                            local iframeText = "OUT"
                            local iframeColor = "#AAAAAA"
                            
                            if state.IsIframe then
                                iframeText = "IN"
                                iframeColor = "#00FFFF" -- Голубой (в ифрейме)
                            end
                            
                            widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">IFRAME:</font> <font color="'..iframeColor..'">'..iframeText..'</font>\n'
                        end

                                    -- Если выбран Character
            if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Character"] then
                local charName = state.CharacterName or "Unknown"
                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">CHAR:</font> <font color="#FFFFFF">'..charName..'</font>\n'
            end

            -- Если выбран Ulted
            if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Ulted"] then
                local isUlt = state.Ulted
                local uText = isUlt and "ON" or "OFF"
                local uColor = isUlt and "#00FF00" or "#FF6666"
                
                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">ULT:</font> <font color="'..uColor..'">'..uText..'</font>\n'
            end

            -- Если выбран Ultimate
            if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Ultimate"] then
                local ultVal = state.Ultimate or 0
                local ultColor = "#FFFFFF"
                if ultVal >= 100 then ultColor = "#00FF00" end -- Зеленый если шкала полная
                
                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">ULT %:</font> <font color="'..ultColor..'">'..ultVal..'</font>\n'
            end
            
            -- Убираем лишний перенос строки в конце
            if string.sub(widgetTextContent, -1) == "\n" then
                widgetTextContent = string.sub(widgetTextContent, 1, -2)
            end
            
            WidgetText.Text = widgetTextContent
            
        else
            -- ЕСЛИ ИГРОК УМЕР
            if Toggles.ReturnAfterDeath.Value then
                WidgetGui.Enabled = false -- Просто скрываем окно, TargetPlayer НЕ стираем
            else
                WidgetGui.Enabled = false
                TargetPlayer = nil -- Стираем, если тумблер выключен
            end
        end
    else
        WidgetGui.Enabled = false
    end

         -- ============================================================
    -- ЛОГИКА ОБНОВЛЕНИЯ СПИСКА БИНДОВ
    -- ============================================================
    if Toggles.ShowBindsList and Toggles.ShowBindsList.Value then
        local bindTextContent = ""
        
        local function cleanKey(key)
            return tostring(key):gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
        end

        local function AddBind(name, key, isActive)
            local statusText = isActive and '<font color="#00FF00">ON</font>' or '<font color="#FF6666">OFF</font>'
            bindTextContent = bindTextContent .. '<font color="#AAAAAA">' .. name .. ':</font> <font color="#FFFFFF">' .. cleanKey(key) .. '</font> - ' .. statusText .. '\n'
        end

        -- 1. Аимбот
        if Toggles.AimbotToggle and Options.AimKey then
            AddBind("Aimbot", Options.AimKey.Value, Toggles.AimbotToggle.Value)
        end

        -- 2. АвтоБот
        if Toggles.AutoBotToggle and Options.AutoBotKey then
            AddBind("AutoBot", Options.AutoBotKey.Value, Toggles.AutoBotToggle.Value)
        end

        -- 3. Виджеты (БЕЗ ON/OFF, ПРОСТО БИНД)
        if Options.WidgetBind then
            local cleanKey = cleanKey(Options.WidgetBind.Value)
            bindTextContent = bindTextContent .. '<font color="#AAAAAA">Widgets:</font> <font color="#FFFFFF">' .. cleanKey .. '</font>\n'
        end

        -- Убираем лишний перенос строки в конце
        if string.sub(bindTextContent, -1) == "\n" then
            bindTextContent = string.sub(bindTextContent, 1, -2)
        end

        -- ДОБАВЛЯЕМ ОТСТУП СНИЗУ (невидимая точка, чтобы окно растянулось)
        bindTextContent = bindTextContent .. '\n<font color="#000000" size="4">.</font>'

        BindText.Text = bindTextContent
    end

end)

-- ============================================================
-- АВТО-ФИКСЕР ESP (Каждую секунду перерисовывает всё с нуля)
-- ============================================================
task.spawn(function()
    while running do
        task.wait(1) -- Перерисовываем раз в секунду
        
        local liveFolder = Workspace:FindFirstChild("Live")
        if liveFolder then
            -- 1. Сначала ПОЛНОСТЬЮ чистим старые обводки и текст
            for plr, highlight in pairs(Highlights) do
                if highlight then highlight:Destroy() end
                if _G.CounterTexts and _G.CounterTexts[plr] then
                    if _G.CounterTexts[plr].Parent then
                        _G.CounterTexts[plr].Parent:Destroy()
                    end
                    _G.CounterTexts[plr] = nil
                end
            end
            Highlights = {} -- Очищаем таблицу
            
            -- 2. Заново проходимся по всем в Live и создаем обводки
            for _, child in ipairs(liveFolder:GetChildren()) do
                if child:IsA("Model") then
                    local plr = Players:GetPlayerFromCharacter(child)
                    if plr and plr ~= LocalPlayer then
                        CreateESP(plr, child) -- Создаем заново
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- АВТОБОТ ЛОГИКА (Управление Аимботом)
-- ============================================================
task.spawn(function()
    while running do
        task.wait(0.1)
        
        if Toggles.AutoBotToggle and Toggles.AutoBotToggle.Value then
            -- 1. Проверяем готовность снайперки (SniperAim)
            local isSniperReady = false
            if LocalPlayer.Character then
                if LocalPlayer.Character:GetAttribute("SniperAim") ~= nil or LocalPlayer.Character:GetAttribute("Sniper Aim") ~= nil then 
                    isSniperReady = true 
                end
            end

            -- 2. Управляем FOV
            if isSniperReady then
                -- Если снайперка готова, ставим макс FOV для поиска
                Settings.FOV = 1000
                if Options.AimFOV then Options.AimFOV:SetValue(1000) end
            else
                -- Если идет перезарядка, возвращаем старый FOV
                if Settings.SavedFOV then
                    Settings.FOV = Settings.SavedFOV
                    if Options.AimFOV then Options.AimFOV:SetValue(Settings.SavedFOV) end
                end
            end
        end
    end
end)
