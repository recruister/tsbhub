    -- ============================================================
    -- ЧИСТЫЙ СКРИПТ (БАЗА OBSIDIAN + ZOMBIEMAN)
    -- ============================================================
    local ObsidianBase = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"

    local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
    local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/ThemeManager.lua"))()
    local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/SaveManager.lua"))()

    local Options = Library.Options
    local Toggles = Library.Toggles

    local Workspace = game:GetService("Workspace")
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local LocalPlayer = Players.LocalPlayer
    local Camera = Workspace.CurrentCamera
    local LastAttackTime = 0 -- Таймер атаки
    local TimeOverrideEnabled = false
    local SavedClockTime = 12 -- Время до включения
    local LastCustomTime = 12 -- Время, которое ты крутишь


    -- ============================================================
    -- НАСТРОЙКИ (БАЗОВЫЕ)
    -- ============================================================
    local Settings = {
        ESPEnabled = false,
        ESPMode = "SNIPER",
        ShowFOV = false,
        AIM_SPEED = 0.25,
        FOV = 300,
        FOVColorOff = Color3.fromRGB(255, 255, 255),
        FOVColorOn = Color3.fromRGB(255, 0, 0),
        AutoTargetEnabled = false,
        AutoTargetDistance = 5,
        PlasmaEnabled = false,
        
    }

    -- ============================================================
    -- ТАБЛИЦЫ СКИЛЛОВ
    -- ============================================================
    local SkillMap = {
        -- Saitama
        ["10468665991"] = { name = "Normal Punch", cd = 20, slot = 1 },
        ["10466974800"] = { name = "Consecutive Punches", cd = 15, slot = 2 },
        ["10471336737"] = { name = "Shove", cd = 10, slot = 3 },
        ["12510170988"] = { name = "Uppercut", cd = 20, slot = 4 },
        ["11365563255"] = { name = "Table Flip", cd = 0, isUlt = true, slot = 2 },
        ["12983333733"] = { name = "Serious Punch", cd = 0, isUlt = true, slot = 3 },
        ["13927612951"] = { name = "Omni Directional Punch", cd = 0, isUlt = true, slot = 4 },
        -- Garou
        ["12272894215"] = { name = "Flowing Water", cd = 17.5, slot = 1 },
        ["12296882427"] = { name = "Lethal Whirlwind Stream", cd = 20, slot = 2 },
        ["12307656616"] = { name = "Hunter's Grasp", cd = 15, slot = 3 },
        ["12351854556"] = { name = "Prey's Peril", cd = 17.5, slot = 4 },
        ["12460977270"] = { name = "Water Stream Cutting Fist", cd = 8.5, slot = 1 },
        ["12463072679"] = { name = "The Final Hunt", cd = 9999, slot = 2 },
        ["14057231976"] = { name = "Rock Splitting Fist", cd = 14, slot = 3 },
        ["13630786846"] = { name = "Crushed Rock", cd = 9.5, slot = 4 },
        ["72451715583225"] = { name = "Crushed Rock", cd = 9.5, slot = 4 },
        -- Monster Garou
        ["101588604872680"] = { name = "Doom Dive", cd = 25, slot = 1 },
        ["105442749844047"] = { name = "Crowd Buster", cd = 22, slot = 2 },
        ["109617620932970"] = { name = "Hammer Heel", cd = 20, slot = 3 },
        ["135289891173395"] = { name = "Hammer Heel", cd = 20, slot = 3 },
        ["125955606488863"] = { name = "Binding Cloth", cd = 20, slot = 4 },
        ["85025226664507"] = { name = "Hunter's Mark", cd = 22.5, slot = 1 },
        ["84363696088617"] = { name = "Great Fajin", cd = 21, slot = 2 },
        ["107484339495811"] = { name = "God Slayer", cd = 26.5, slot = 3 },
        ["136465810903839"] = { name = "Sky Ripping Fist", cd = 16.5, slot = 4 },
        -- Cosmic Garou
        ["79527508933159"] = { name = "Nuclear Fission", cd = 22.5, slot = 1 },
        ["139070970861356"] = { name = "Singularity", cd = 27.5, slot = 2 },
        ["121326674097055"] = { name = "Gamma Ray Burst", cd = 100, slot = 3 },
        -- Genos
        ["12534735382"] = { name = "Machine Gun Blows", cd = 15, slot = 1 },
        ["12502664044"] = { name = "Ignition Burst", cd = 17.5, slot = 2 },
        ["12618271998"] = { name = "Blitz Shot", cd = 25, slot = 3 },
        ["12684390285"] = { name = "Jet Dive", cd = 17.5, slot = 4 },
        ["14721837245"] = { name = "Thunder Kick", cd = 15, slot = 1 },
        ["12832505612"] = { name = "Speedblitz Dropkick", cd = 20, slot = 2 },
        ["13083332742"] = { name = "Flamewave Cannon", cd = 25, slot = 3 },
        ["13146710762"] = { name = "Incinerate", cd = 9999, slot = 4 },
        -- Sonic
        ["13376869471"] = { name = "Flash Strike", cd = 17.5, slot = 1 },
        ["13294790250"] = { name = "Whirlwind Kick", cd = 20, slot = 2 },
        ["13362587853"] = { name = "Scatter", cd = 21.3, slot = 3 },
        ["13501296372"] = { name = "Explosive Shuriken", cd = 17.5, slot = 4 },
        ["13556985475"] = { name = "Explosive Shuriken", cd = 17.5, slot = 4 },
        ["13632347366"] = { name = "Twinblade Rush", cd = 20, slot = 1 },
        ["13643152947"] = { name = "Straight On", cd = 17, slot = 2 },
        ["13723174078"] = { name = "Carnage", cd = 25, slot = 3 },
        ["13881335713"] = { name = "Fourfold Flashstrike", cd = 25, slot = 4 },
        -- MetaBat
        ["14004235777"] = { name = "Homerun", cd = 17.5, slot = 1 },
        ["14046756619"] = { name = "Beatdown", cd = 23, slot = 2 },
        ["14299135500"] = { name = "Grand Slam", cd = 20, slot = 3 },
        ["14351441234"] = { name = "Foul Ball", cd = 23, slot = 4 },
        ["14719290328"] = { name = "Savage Tornado", cd = 17, slot = 1 },
        ["14701242661"] = { name = "Brutal Beatdown", cd = 30, slot = 2 },
        ["14900168720"] = { name = "Strength Difference", cd = 20, slot = 3 },
        ["15128849047"] = { name = "Death Blow", cd = 9999, slot = 4 },
        -- AtomicSamurai
        ["15290930205"] = { name = "Quick Slice", cd = 20, slot = 1 },
        ["15145462680"] = { name = "Atmos Cleave", cd = 22, slot = 2 },
        ["15295895753"] = { name = "Pinpoint Cut", cd = 17, slot = 3 },
        ["15311685628"] = { name = "Split Second Counter", cd = 17.5, slot = 4 },
        ["15520132233"] = { name = "Sunset", cd = 15, slot = 1 },
        ["15676072469"] = { name = "Solar Cleave", cd = 15, slot = 2 },
        ["16062410809"] = { name = "Sunrise", cd = 20, slot = 3 },
        ["16082123712"] = { name = "Atomic Slash", cd = 9999, slot = 4 },
        -- Tatsumaki
        ["16139108718"] = { name = "Crushing Pull", cd = 21, slot = 1 },
        ["16515850153"] = { name = "Windstorm Fury", cd = 20, slot = 2 },
        ["16431491215"] = { name = "Stone Coffin", cd = 25, slot = 3 },
        ["16597322398"] = { name = "Expulsive Push", cd = 19, slot = 4 },
        ["16737255386"] = { name = "Cosmic Strike", cd = 30, slot = 1 },
        ["17464644182"] = { name = "Psychic Ricochet", cd = 15, slot = 2 },
        ["17275150809"] = { name = "Terrible Tornado", cd = 9999, slot = 3 },
        ["17860467628"] = { name = "Sky Snatcher", cd = 17, slot = 4 },
        -- Suiryu
        ["17799224866"] = { name = "Bullet Barrage", cd = 20, slot = 1 },
        ["17838006839"] = { name = "Vanishing Kick", cd = 23, slot = 2 },
        ["17857788598"] = { name = "Whirlwind Drop", cd = 15, slot = 3 },
        ["18179181663"] = { name = "Head First", cd = 20, slot = 4 },
        ["129651400898906"] = { name = "Grand Fissure", cd = 18, slot = 1 },
        ["18896229321"] = { name = "Twin Fangs", cd = 15, slot = 2 },
        ["18897119503"] = { name = "Earth Splitting Strike", cd = 30, slot = 3 },
        ["106755459092436"] = { name = "Last Breath", cd = 9999, slot = 4 },
        -- ImperialChild
        ["113166426814229"] = { name = "Weboom", cd = 18.5, slot = 1 },
        ["116753755471636"] = { name = "Plasma Cannon", cd = 19, slot = 2 },
        ["77509627104305"] = { name = "Trinity Tear", cd = 25, slot = 3 },
        ["91353107056596"] = { name = "Twin Burst", cd = 21.3, slot = 4 },
        -- ZombieMan
        ["121535378064818"] = { name = "Grave Maker", cd = 16.5, slot = 1 },
        ["124962465789551"] = { name = "Blast Breaker", cd = 22, slot = 2 },
        ["113371045983638"] = { name = "Point Blank", cd = 18, slot = 3 },
        ["118270485922095"] = { name = "Crossfire", cd = 21, slot = 4 },
        ["134645998521492"] = { name = "Sky High", cd = 16, slot = 1 },
        ["84858123728901"] = { name = "Stay Put", cd = 18, slot = 2 },
        ["73208649774954"] = { name = "Devastation", cd = 27, slot = 3 },
        ["128099810023517"] = { name = "Phantom Frenzy", cd = 17.5, slot = 1 },
        ["118099168942255"] = { name = "High Caliber", cd = 20, slot = 2 },
        ["115734000125323"] = { name = "Intervention", cd = 17, slot = 1 },
        ["71181015443030"] = { name = "Nuclear Fission", cd = 120 },
    }

    local isAiming = false
    local BlockM1Until = 0
    local currentTarget = nil
    local running = true
    local mainConnection = nil
    local botTarget = nil
    local botCooldown = 0
    local AllConnections = {}

    local GlobalStates = {}
    local Highlights = {}

    -- FOV Круг
    local fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 2
    fovCircle.Transparency = 1
    fovCircle.Filled = false
    fovCircle.Visible = false
    fovCircle.Color = Color3.fromRGB(255, 255, 255)

    local ultTimerLine = Drawing.new("Line")
    ultTimerLine.Thickness = 6
    ultTimerLine.Visible = false

    local sniperTimerLine = Drawing.new("Line")
    sniperTimerLine.Thickness = 6
    sniperTimerLine.Visible = false

    -- ============================================================
    -- 2D ОКНО ВИДЖЕТОВ
    -- ============================================================
    local TargetPlayer = nil
    local LastHealthCheck = {}
    local LastAttackTime = 0

    local WidgetGui = Instance.new("ScreenGui")
    WidgetGui.Name = "WidgetGui"
    WidgetGui.ResetOnSpawn = false
    WidgetGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    WidgetGui.Enabled = false

    local WidgetFrame = Instance.new("Frame")
    WidgetFrame.Size = UDim2.new(0, 180, 0, 0)
    WidgetFrame.AutomaticSize = Enum.AutomaticSize.Y
    WidgetFrame.Position = UDim2.new(0, 20, 0.4, 0)
    WidgetFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    WidgetFrame.BorderSizePixel = 0
    WidgetFrame.Parent = WidgetGui
    Instance.new("UICorner", WidgetFrame).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", WidgetFrame)
    stroke.Color = Color3.fromRGB(50, 50, 50)
    stroke.Thickness = 1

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

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 2)
    divider.Position = UDim2.new(0, 0, 0, 35)
    divider.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    divider.BorderSizePixel = 0
    divider.Parent = WidgetFrame

    local WidgetText = Instance.new("TextLabel")
    WidgetText.Size = UDim2.new(1, -20, 0, 0)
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

    local padding = Instance.new("Frame")
    padding.Size = UDim2.new(1, 0, 0, 8)
    padding.Position = UDim2.new(0, 0, 1, 0)
    padding.BackgroundTransparency = 1
    padding.Parent = WidgetFrame

    -- Перетаскивание окна виджетов
    local dragging = false
    local dragStart = nil
    local startPos = nil
    local dragConnection = nil

    WidgetFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = WidgetFrame.Position
            if dragConnection then dragConnection:Disconnect() end
            dragConnection = UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local delta = input.Position - dragStart
                    local newX = startPos.X.Offset + delta.X
                    local newY = startPos.Y.Offset + delta.Y
                    WidgetFrame.Position = UDim2.new(0, newX, 0, newY)
                    if Options.WidgetPosX then Options.WidgetPosX:SetValue(math.clamp(newX, 0, 2000)) end
                    if Options.WidgetPosY then Options.WidgetPosY:SetValue(math.clamp(newY, 0, 2000)) end
                end
            end)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            if dragConnection then
                dragConnection:Disconnect()
                dragConnection = nil
            end
        end
    end)

    -- ============================================================
    -- ОКНО СПИСКА БИНДОВ
    -- ============================================================
    local BindGui = Instance.new("ScreenGui")
    BindGui.Name = "BindGui"
    BindGui.ResetOnSpawn = false
    BindGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    BindGui.Enabled = true

    local BindListFrame = Instance.new("Frame")
    BindListFrame.Size = UDim2.new(0, 180, 0, 0)
    BindListFrame.AutomaticSize = Enum.AutomaticSize.Y
    BindListFrame.Position = UDim2.new(0, 210, 0.4, 0)
    BindListFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    BindListFrame.BorderSizePixel = 0
    BindListFrame.Visible = false
    BindListFrame.Parent = BindGui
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
    BindText.Size = UDim2.new(1, -20, 0, 0)
    BindText.AutomaticSize = Enum.AutomaticSize.Y
    BindText.Position = UDim2.new(0, 0, 0, 42)
    BindText.BackgroundTransparency = 1
    BindText.TextXAlignment = Enum.TextXAlignment.Left
    BindText.TextYAlignment = Enum.TextYAlignment.Top
    BindText.Font = Enum.Font.Gotham
    BindText.TextSize = 13
    BindText.TextColor3 = Color3.fromRGB(200, 200, 210)
    BindText.RichText = true
    BindText.Text = ""
    BindText.Parent = BindListFrame

    local bindPadding = Instance.new("UIPadding")
    bindPadding.PaddingBottom = UDim.new(0, 15)
    bindPadding.PaddingLeft = UDim.new(0, 10)
    bindPadding.PaddingRight = UDim.new(0, 10)
    bindPadding.Parent = BindListFrame

    -- Перетаскивание окна биндов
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
            dragConnectionBind = UserInputService.InputChanged:Connect(function(input)
                if draggingBind and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local delta = input.Position - dragStartBind
                    local newX = startPosBind.X.Offset + delta.X
                    local newY = startPosBind.Y.Offset + delta.Y
                    BindListFrame.Position = UDim2.new(0, newX, 0, newY)
                    if Options.BindPosX then Options.BindPosX:SetValue(math.clamp(newX, 0, 2000)) end
                    if Options.BindPosY then Options.BindPosY:SetValue(math.clamp(newY, 0, 2000)) end
                end
            end)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingBind = false
            if dragConnectionBind then
                dragConnectionBind:Disconnect()
                dragConnectionBind = nil
            end
        end
    end)

    -- Применяем сохраненные позиции при старте
    task.delay(1, function()
        if Options.BindPosX and Options.BindPosY then
            BindListFrame.Position = UDim2.new(0, Options.BindPosX.Value, 0, Options.BindPosY.Value)
        end
        if Options.WidgetPosX and Options.WidgetPosY then
            WidgetFrame.Position = UDim2.new(0, Options.WidgetPosX.Value, 0, Options.WidgetPosY.Value)
        end
    end)

    -- ============================================================
    -- ОКНО ОТЛАДКИ (DEBUG)
    -- ============================================================
    local DebugGui = Instance.new("ScreenGui")
    DebugGui.Name = "DebugGui"
    DebugGui.ResetOnSpawn = false
    DebugGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    DebugGui.Enabled = true

    local DebugFrame = Instance.new("Frame")
    DebugFrame.Size = UDim2.new(0, 200, 0, 0)
    DebugFrame.AutomaticSize = Enum.AutomaticSize.Y
    DebugFrame.Position = UDim2.new(0, 210, 0.6, 0)
    DebugFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    DebugFrame.BorderSizePixel = 0
    DebugFrame.Visible = false
    DebugFrame.Parent = DebugGui
    Instance.new("UICorner", DebugFrame).CornerRadius = UDim.new(0, 6)

    local strokeDbg = Instance.new("UIStroke", DebugFrame)
    strokeDbg.Color = Color3.fromRGB(50, 50, 50)
    strokeDbg.Thickness = 1

    local DebugTitle = Instance.new("TextLabel")
    DebugTitle.Size = UDim2.new(1, -10, 0, 30)
    DebugTitle.Position = UDim2.new(0, 5, 0, 5)
    DebugTitle.BackgroundTransparency = 1
    DebugTitle.TextXAlignment = Enum.TextXAlignment.Center
    DebugTitle.Font = Enum.Font.GothamBold
    DebugTitle.TextSize = 14
    DebugTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
    DebugTitle.Text = "Отладка (Debug)"
    DebugTitle.Parent = DebugFrame

    local dividerDbg = Instance.new("Frame")
    dividerDbg.Size = UDim2.new(1, 0, 0, 2)
    dividerDbg.Position = UDim2.new(0, 0, 0, 35)
    dividerDbg.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    dividerDbg.BorderSizePixel = 0
    dividerDbg.Parent = DebugFrame

    local DebugText = Instance.new("TextLabel")
    DebugText.Size = UDim2.new(1, -20, 0, 0)
    DebugText.AutomaticSize = Enum.AutomaticSize.Y
    DebugText.Position = UDim2.new(0, 0, 0, 42)
    DebugText.BackgroundTransparency = 1
    DebugText.TextXAlignment = Enum.TextXAlignment.Left
    DebugText.TextYAlignment = Enum.TextYAlignment.Top
    DebugText.Font = Enum.Font.Gotham
    DebugText.TextSize = 13
    DebugText.TextColor3 = Color3.fromRGB(200, 200, 210)
    DebugText.RichText = true
    DebugText.Text = ""
    DebugText.Parent = DebugFrame

    local debugPadding = Instance.new("UIPadding")
    debugPadding.PaddingBottom = UDim.new(0, 15)
    debugPadding.PaddingLeft = UDim.new(0, 10)
    debugPadding.PaddingRight = UDim.new(0, 10)
    debugPadding.Parent = DebugFrame

    -- Перетаскивание окна отладки
    local draggingDbg = false
    local dragStartDbg = nil
    local startPosDbg = nil
    local dragConnectionDbg = nil

    DebugFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingDbg = true
            dragStartDbg = input.Position
            startPosDbg = DebugFrame.Position
            if dragConnectionDbg then dragConnectionDbg:Disconnect() end
            dragConnectionDbg = UserInputService.InputChanged:Connect(function(input)
                if draggingDbg and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local delta = input.Position - dragStartDbg
                    DebugFrame.Position = UDim2.new(startPosDbg.X.Scale, startPosDbg.X.Offset + delta.X, startPosDbg.Y.Scale, startPosDbg.Y.Offset + delta.Y)
                end
            end)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingDbg = false
            if dragConnectionDbg then
                dragConnectionDbg:Disconnect()
                dragConnectionDbg = nil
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
        Side = "Left",
        Name = "Visuals",
        IconName = "eye"
    })

    VisualsGroup:AddToggle("EnableESP", {
        Text = "Включить ESP",
        Default = false,
        Callback = function(state) 
            Settings.ESPEnabled = state 
        end
    })

    VisualsGroup:AddDropdown("ESPModeDropdown", {
        Text = "Режим ESP",
        Values = { "ALWAYS", "SNIPER" },
        Default = "ALWAYS",
        Callback = function(val) Settings.ESPMode = val end
    })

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

    VisualsGroup:AddLabel("Бинд Виджета"):AddKeyPicker("WidgetBind", {
        Default = "V",
        Mode = "Press",
        Text = "Бинд Виджета",
        Callback = function()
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
            if not TargetPlayer then WidgetGui.Enabled = false end
        end
    })

    VisualsGroup:AddDropdown("WidgetsList", {
        Text = "Виджеты",
        Values = { "HP", "Evade", "Death Counter", "Iframe", "Character", "Ulted", "Ultimate", "SkillCD",  "Kills", "Ping", "Streak" },
        Default = {},
        Multi = true,
        Callback = function(val) end
    })

    VisualsGroup:AddToggle("ReturnAfterDeath", {
        Text = "Возвращать после смерти",
        Default = false,
        Callback = function(state) end
    })

    VisualsGroup:AddSlider("WidgetPosX", {
        Text = "", Default = 20, Min = 0, Max = 2000, Rounding = 0, Visible = false,
        Callback = function(val) WidgetFrame.Position = UDim2.new(0, val, 0, WidgetFrame.Position.Y.Offset) end
    })

    VisualsGroup:AddSlider("WidgetPosY", {
        Text = "", Default = 500, Min = 0, Max = 2000, Rounding = 0, Visible = false,
        Callback = function(val) WidgetFrame.Position = UDim2.new(0, WidgetFrame.Position.X.Offset, 0, val) end
    })

    VisualsGroup:AddToggle("AutoTargetToggle", {
        Text = "Нынешний Статус ПВП",
        Default = false,
        Callback = function(state) Settings.AutoTargetEnabled = state end
    })

    VisualsGroup:AddToggle("ShowBindsList", {
        Text = "Список активных биндов",
        Default = false,
        Callback = function(state)
            BindListFrame.Visible = state
        end
    })

    VisualsGroup:AddSlider("BindPosX", {
        Text = "", Default = 210, Min = 0, Max = 2000, Rounding = 0, Visible = false,
        Callback = function(val) BindListFrame.Position = UDim2.new(0, val, 0, BindListFrame.Position.Y.Offset) end
    })

    VisualsGroup:AddSlider("BindPosY", {
        Text = "", Default = 500, Min = 0, Max = 2000, Rounding = 0, Visible = false,
        Callback = function(val) BindListFrame.Position = UDim2.new(0, BindListFrame.Position.X.Offset, 0, val) end
    })

    -- ============================================================
    -- КАСТОМНОЕ ВРЕМЯ (DAY NIGHT CYCLE) - VISUALS
    -- ============================================================
    VisualsGroup:AddToggle("CustomTimeToggle", {
        Text = "Кастомное время",
        Default = false,
        Callback = function(state)
            if state then
                -- 1. Проверяем, не включен ли Skybox Manager
                if Toggles.SkyboxToggle and Toggles.SkyboxToggle.Value then
                    warn("[TIME] Нельзя включить кастомное время, пока активен Skybox Manager!")
                    if Toggles.CustomTimeToggle then Toggles.CustomTimeToggle:SetValue(false) end
                    return
                end
    
                -- 2. Проверяем, включен ли Day Night Cycle
                local char = LocalPlayer.Character
                local isDayNightOn = false
                if LocalPlayer:GetAttribute("S_DayNight") == true then isDayNightOn = true 
                elseif char and char:GetAttribute("S_DayNight") == true then isDayNightOn = true end
    
                if not isDayNightOn then
                    warn("[TIME] Сначала включи Day Night Cycle в настройках TSB!")
                    if Toggles.CustomTimeToggle then Toggles.CustomTimeToggle:SetValue(false) end
                    return
                end
                
                -- Включаем, если все проверки пройдены
                TimeOverrideEnabled = true
                SavedClockTime = game:GetService("Lighting").ClockTime
            else
                TimeOverrideEnabled = false
                game:GetService("Lighting").ClockTime = SavedClockTime
            end
        end
    })

    VisualsGroup:AddSlider("CustomTimeSlider", {
        Text = "Время суток (ClockTime)",
        Default = 12,
        Min = 0,
        Max = 24,
        Rounding = 2,
        Callback = function(val)
            LastCustomTime = val
        end
    })

    -- ============================================================
    -- СКАНЕРЫ СОСТОЯНИЯ
    -- ============================================================
    task.spawn(function()
        while running do
            task.wait(0.1)
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        if not GlobalStates[player] then GlobalStates[player] = {} end
                        
                        if not GlobalStates[player].SpawnTime then
                            GlobalStates[player].SpawnTime = tick()
                        elseif tick() - GlobalStates[player].SpawnTime < 3 then
                            -- Ждем 3 секунды после спавна
                        else
                            GlobalStates[player].Health = humanoid.Health
                        end
                    end
                end
            end
        end
    end)

    -- Сканер Дез Каунтера (прямое считывание объекта)
    task.spawn(function()
        while running do
            task.wait(0.1)
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    if not GlobalStates[player] then GlobalStates[player] = {} end
                    local state = GlobalStates[player]
                    
                    local counterObj = player.Character:FindFirstChild("Counter")
                    local hasCounter = (counterObj ~= nil)
                    
                    if hasCounter and not state.IsCounter then
                        state.IsCounter = true
                    elseif not hasCounter and state.IsCounter then
                        state.IsCounter = false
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
                        state.EvadeTime = 0
                        state.OldEvade = 1
                    else
                        local justEvaded = char:GetAttribute("JustEvasived")
                        
                        if not justEvaded then
                            state.OldEvade = 1
                            state.EvadeEndTime = 0
                        else
                            if not state.OldEvade then
                                state.OldEvade = justEvaded
                                state.EvadeEndTime = 0
                            elseif state.OldEvade ~= justEvaded then
                                state.OldEvade = justEvaded
                                state.EvadeEndTime = tick() + 30
                            end
                        end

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

    -- Сканер Персонажа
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

    -- Сканер Ulted (галочка) + СБРОС КД ПРИ СМЕНЕ УЛЬТЫ
    task.spawn(function()
        while running do
            task.wait(0.1)
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    if not GlobalStates[player] then GlobalStates[player] = {} end
                    local state = GlobalStates[player]
                    
                    local isUlting = (player.Character:GetAttribute("Ulted") == true)
                    
                    -- Если состояние ульты ИЗМЕНИЛОСЬ (включилась или выключилась)
                    if state.Ulted ~= isUlting then
                        -- Сбрасываем все КД, так как скиллы поменялись
                        state.Cooldowns = {}
                        -- Можно добавить принт для дебага, чтобы видеть, что сброс работает
                    end
                    
                    -- Записываем новое состояние
                    state.Ulted = isUlting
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
                    local ultValue = player:GetAttribute("Ultimate")
                    if ultValue then
                        GlobalStates[player].Ultimate = math.floor(ultValue + 0.5)
                    else
                        GlobalStates[player].Ultimate = 0
                    end
                end
            end
        end
    end)

    -- Сканер Статистики (Kills, Ping, Streak)
    task.spawn(function()
        while running do
            task.wait(0.2) -- Читаем раз в 0.2 сек, чтобы не нагружать
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    if not GlobalStates[player] then GlobalStates[player] = {} end
                    local state = GlobalStates[player]
                    
                    -- Ищем Kills сначала в leaderstats, а если там нет — прямо в Player
                    local killsObj = player:FindFirstChild("Kills")
                    local totalKillsObj = player:FindFirstChild("Total Kills")
                    
                    local leaderstats = player:FindFirstChild("leaderstats")
                    if leaderstats then
                        if not killsObj then killsObj = leaderstats:FindFirstChild("Kills") end
                        if not totalKillsObj then totalKillsObj = leaderstats:FindFirstChild("Total Kills") end
                    end

                    -- Записываем, если нашли
                    if killsObj and killsObj:IsA("IntValue") then state.Kills = tostring(killsObj.Value) end
                    if totalKillsObj and totalKillsObj:IsA("IntValue") then state.TotalKills = tostring(totalKillsObj.Value) end

                    -- 2. Ping
                    local ping = player:GetAttribute("Ping")
                    if ping then
                        state.Ping = math.floor(ping)
                    else
                        state.Ping = 0
                    end
                    
                    -- 3. Streak (CurrentStreak)
                    if player.Character then
                        local streak = player.Character:GetAttribute("CurrentStreak")
                        -- Если nil, значит 0 (как ты и просил)
                        if streak then
                            state.Streak = math.floor(streak)
                        else
                            state.Streak = 0
                        end
                    else
                        state.Streak = 0
                    end
                end
            end
        end
    end)

    -- Сканер Авто-Цели (Auto-Target)
    task.spawn(function()
        while running do
            task.wait(0.05) -- Проверяем 20 раз в секунду
            
            if Settings.AutoTargetEnabled then
                local myChar = LocalPlayer.Character
                local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
                
                -- Если мы живы и недавно нажимали кнопку атаки (в течение 1 секунды)
                if myRoot and (tick() - LastAttackTime < 1) then
                    for _, player in ipairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            local hisRoot = player.Character:FindFirstChild("HumanoidRootPart")
                            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                            
                            if hisRoot and humanoid and humanoid.Health > 0 then
                                local dist = (myRoot.Position - hisRoot.Position).Magnitude
                                
                                -- Если он в радиусе 5 студентов
                                if dist <= Settings.AutoTargetDistance then
                                    -- Если мы еще не запомнили его ХП, запоминаем
                                    if not LastHealthCheck[player] then
                                        LastHealthCheck[player] = humanoid.Health
                                    else
                                        -- Если ХП упало => мы его ударили!
                                        if humanoid.Health < LastHealthCheck[player] - 0.1 then
                                            if TargetPlayer ~= player then
                                                TargetPlayer = player
                                            end
                                        end
                                        -- Обновляем ХП, чтобы в следующий раз сравнивать с новым значением
                                        LastHealthCheck[player] = humanoid.Health
                                    end
                                end
                            end
                        end
                    end
                else
                    -- Если мы НЕ бьем, обновляем здоровье всех врагов, чтобы к моменту удара данные были актуальными
                    for _, player in ipairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                            if humanoid then
                                LastHealthCheck[player] = humanoid.Health
                            end
                        end
                    end
                end
            end
        end
    end)

    -- Сканер Plasma Cannon (Флаг каста)
    local PlasmaCasting = {}

    task.spawn(function()
        while running do
            task.wait(0.1)
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local char = player.Character
                    
                    -- Если у него висит Freeze И он в списке кастующих, значит он кастует пушку
                    local freeze = char:FindFirstChild("Freeze")
                    
                    -- Если Freeze пропал, значит он выстрелил или прервал каст — убираем флаг
                    if not freeze then
                        PlasmaCasting[player] = nil
                    end
                end
            end
        end
    end)

    -- ============================================================
    -- ВКЛАДКА IMPERIAL CHILD
    -- ============================================================
    local ImperialGroup = Tabs.Main:AddGroupbox({
        Side = "Left",
        Name = "ImperialChild",
        IconName = "crosshair"
    })

    ImperialGroup:AddToggle("PlasmaRangeToggle", {
        Text = "Дальность Плазмы",
        Default = false,
        Callback = function(state) Settings.PlasmaEnabled = state end
    })

    -- ============================================================
    -- ВКЛАДКА MAIN (ЭМОЦИИ)
    -- ============================================================
    local MainGroup = Tabs.Main:AddGroupbox({
        Side = "Right",
        Name = "Main",
        IconName = "star"
    })

    local EmoteL_Track = nil
    local EmoteL_Connections = {}
    local SavedWalkSpeed = 16 
    local EmoteL_Active = false -- Флаг, что эмоция сейчас играет

    MainGroup:AddButton({
        Text = "L",
        DoubleClick = false,
        Func = function()
            local char = LocalPlayer.Character
            if not char then return end
            local humanoid = char:FindFirstChild("Humanoid")
            local animator = humanoid and humanoid:FindFirstChild("Animator")
            if not humanoid or not animator then return end

            -- Если эмоция уже играет, выключаем её
            if EmoteL_Active then
                EmoteL_Active = false
                if EmoteL_Track then EmoteL_Track:Stop() end
                EmoteL_Track = nil
                humanoid.WalkSpeed = SavedWalkSpeed
                
                for _, conn in pairs(EmoteL_Connections) do
                    if conn then conn:Disconnect() end
                end
                EmoteL_Connections = {}
                return
            end

            -- Запускаем эмоцию
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://18231574269"

            local ok, track = pcall(function()
                local t = animator:LoadAnimation(anim)
                t.Looped = true
                t.Priority = Enum.AnimationPriority.Action4
                t:Play()
                return t
            end)

            if ok then
                EmoteL_Active = true
                EmoteL_Track = track
                SavedWalkSpeed = humanoid.WalkSpeed 
                humanoid.WalkSpeed = 5 -- Ставим скорость 3
                

                local function StopEmote(reason)
                    EmoteL_Active = false
                    if EmoteL_Track then
                        EmoteL_Track:Stop()
                        EmoteL_Track = nil
                    end
                    
                    if humanoid then
                        humanoid.WalkSpeed = SavedWalkSpeed
                    end
                    
                    for _, conn in pairs(EmoteL_Connections) do
                        if conn then conn:Disconnect() end
                    end
                    EmoteL_Connections = {}


                end

                -- 1. УДЕРЖАНИЕ СКОРОСТИ (Каждый кадр)
                table.insert(EmoteL_Connections, game:GetService("RunService").Heartbeat:Connect(function()
                    if EmoteL_Active and humanoid and humanoid.WalkSpeed ~= 5 then
                        humanoid.WalkSpeed = 5
                    end
                end))

                -- 2. Прерывание при прыжке
                table.insert(EmoteL_Connections, humanoid.Jumping:Connect(function()
                    StopEmote("прыжок")
                end))
                
                -- 3. Прерывание при уроне (только если ХП УМЕНЬШИЛОСЬ)
                local lastHealth = humanoid.Health
                table.insert(EmoteL_Connections, humanoid.HealthChanged:Connect(function(newHealth)
                    if newHealth < lastHealth then 
                        StopEmote("урон") 
                    end
                    lastHealth = newHealth
                end))

                -- 4. Прерывание при нажатии F (Блок) или M1 (Атака)
                table.insert(EmoteL_Connections, game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
                    if gameProcessed then return end
                    
                    if input.KeyCode == Enum.KeyCode.F then
                        StopEmote("блок (F)")
                    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                        StopEmote("M1 (атака)")
                    end
                end))
            else
                warn("❌ Ошибка загрузки анимации L.")
            end
        end
    })

-- ============================================================
-- КНОПКА ЗАМЕНЫ ТЕМЫ МОНСТР ГАРОУ (ФИКС СМЕРТИ)
-- ============================================================
local MGarouThemeEnabled = false
local MGarouConnection = nil
local MGarouHealthConnection = nil
local currentGarouSound = nil
local musicUpdateConnection = nil
local isDying = false -- Флаг, что мы умерли и доигрываем финал

MainGroup:AddButton({
    Text = "Replace MGarou theme",
    DoubleClick = false,
    Func = function()
        MGarouThemeEnabled = not MGarouThemeEnabled
        
        if MGarouThemeEnabled then
            isDying = false -- Сбрасываем флаг при включении
            
            if not getcustomasset then
                warn("❌ Нет getcustomasset.")
                MGarouThemeEnabled = false
                return
            end

            local MUSIC_PATH = "C:/Lynx/Workspace/LimitBreaker.mp3"
            local success, myAssetId = pcall(function() return getcustomasset(MUSIC_PATH) end)

            if not success or not myAssetId then
                warn("❌ Не удалось загрузить файл.")
                MGarouThemeEnabled = false
                return
            end

            local function StopMusic()
                if currentGarouSound then
                    currentGarouSound:Destroy()
                    currentGarouSound = nil
                end
                if musicUpdateConnection then
                    musicUpdateConnection:Disconnect()
                    musicUpdateConnection = nil
                end
            end

            local function PlayLimitBreaker()
                StopMusic()
                isDying = false -- Сбрасываем флаг при новом запуске

                local char = LocalPlayer.Character
                if not char then return end
                local root = char:FindFirstChild("HumanoidRootPart")
                if not root then return end

                local sound = Instance.new("Sound")
                sound.Name = "LimitBreakerTheme"
                sound.SoundId = myAssetId
                sound.Volume = 1
                sound.Looped = false 
                sound.Parent = root
                sound:Play()
                
                currentGarouSound = sound

                musicUpdateConnection = game:GetService("RunService").Heartbeat:Connect(function()
                    if not currentGarouSound or not currentGarouSound.IsPlaying then return end
                    local char = LocalPlayer.Character
                    if not char then return end

                    -- Если мы умерли, НИЧЕГО НЕ ТРОГАЕМ, даем доиграть
                    if isDying then return end

                    local isUlting = char:GetAttribute("Ulted")
                    local isCosmic = char:GetAttribute("insidecosmic")
                    local timePos = currentGarouSound.TimePosition

                    -- Если ульта закончилась или мы в космике
                    if not isUlting or isCosmic then
                        if timePos < 64 then
                            currentGarouSound.TimePosition = 64
                        end
                        musicUpdateConnection:Disconnect()
                        musicUpdateConnection = nil
                        return
                    end

                    -- Лупаем Основу (8-63)
                    if timePos >= 64 then
                        currentGarouSound.TimePosition = 8
                    end
                end)
            end

            -- СМЕРТЬ-ВОТЧЕР
            local function SetupHealthWatcher(char)
                if MGarouHealthConnection then MGarouHealthConnection:Disconnect() end
                local humanoid = char:WaitForChild("Humanoid", 5)
                if not humanoid then return end

                MGarouHealthConnection = humanoid.HealthChanged:Connect(function(health)
                    if health <= 0 and not isDying then
                        isDying = true -- Ставим флаг, чтобы цикл перестал вмешиваться
                        
                        if currentGarouSound and currentGarouSound.IsPlaying then
                            if currentGarouSound.TimePosition < 64 then
                                currentGarouSound.TimePosition = 64
                            end
                        end
                    end
                end)
            end

            local function SetupCharacter(char)
                if MGarouConnection then MGarouConnection:Disconnect() end
                isDying = false 
                
                -- Слушаем изменение Ulted
                MGarouConnection = char:GetAttributeChangedSignal("Ulted"):Connect(function()
                    local isUlting = char:GetAttribute("Ulted")
                    local charType = char:GetAttribute("Character")
                    local ultName = char:GetAttribute("UltimateName")
                    local isCosmic = char:GetAttribute("insidecosmic")
                    
                    -- Если мы в космике, вырубаем
                    if isCosmic or ultName == "COSMIC FORM" then
                        StopMusic()
                        return
                    end
                    
                    if isUlting and charType == "Monster" and ultName == "LIMIT BREAKER" then
                        task.delay(3, function()
                            if char and char:GetAttribute("Ulted") == true and not char:GetAttribute("insidecosmic") and char:GetAttribute("UltimateName") == "LIMIT BREAKER" and not isDying then
                                PlayLimitBreaker()
                            end
                        end)
                    end
                end)

                -- НОВОЕ: Слушаем изменение UltimateName
                table.insert(EmoteL_Connections, char:GetAttributeChangedSignal("UltimateName"):Connect(function()
                    local ultName = char:GetAttribute("UltimateName")
                    if ultName == "COSMIC FORM" then
                        StopMusic()
                    end
                end))

                -- НОВОЕ: Слушаем изменение insidecosmic
                table.insert(EmoteL_Connections, char:GetAttributeChangedSignal("insidecosmic"):Connect(function()
                    if char:GetAttribute("insidecosmic") == true then
                        StopMusic()
                    end
                end))
                
                if char:GetAttribute("Ulted") == true and char:GetAttribute("Character") == "Monster" and char:GetAttribute("UltimateName") == "LIMIT BREAKER" and not char:GetAttribute("insidecosmic") then
                    task.delay(3, PlayLimitBreaker)
                end
                
                SetupHealthWatcher(char)
            end

            if LocalPlayer.Character then SetupCharacter(LocalPlayer.Character) end
            
            table.insert(EmoteL_Connections, LocalPlayer.CharacterAdded:Connect(function(newChar)
                if MGarouThemeEnabled then SetupCharacter(newChar) end
            end))
            
        else
            if MGarouConnection then MGarouConnection:Disconnect() end
            if MGarouHealthConnection then MGarouHealthConnection:Disconnect() end
            StopMusic()
        end
    end
})

-- ============================================================
-- ФУНКЦИЯ ПРИМЕНЕНИЯ СКАЙБОКСА (БЕЗ ТАБЛИЦЫ PATHS)
-- ============================================================
local function ApplySkybox()
    if not getcustomasset then return end
    local sky = game:GetService("Lighting"):FindFirstChild("Clear Blue Sky")
    if not sky then return end

    -- Отключаем Day Night Cycle
    if LocalPlayer.Character then LocalPlayer.Character:SetAttribute("S_DayNight", false) end
    LocalPlayer:SetAttribute("S_DayNight", false)
    task.wait(0.2)

    local function ApplyFace(faceKey, optionKey)
        -- Берем путь напрямую из поля в меню
        local path = Options[optionKey] and Options[optionKey].Value or ""
        
        if path == "" then return end
        local success, id = pcall(function() return getcustomasset(path) end)
        if success and id then
            sky["Skybox" .. faceKey] = id
        else
            warn("[SKYBOX] Ошибка загрузки: " .. path)
        end
    end

    -- Передаем ключи полей ввода, которые мы создали в меню
    ApplyFace("Up", "SkyboxUp")
    ApplyFace("Dn", "SkyboxDown")
    ApplyFace("Lf", "SkyboxLeft")
    ApplyFace("Rt", "SkyboxRight")
    ApplyFace("Ft", "SkyboxFront")
    ApplyFace("Bk", "SkyboxBack")
    
end

MainGroup:AddToggle("SkyboxToggle", {
    Text = "Skybox Manager(OFF DAY CYCLE)",
    Default = false,
    Callback = function(state)
        SkyboxEnabled = state
        local Lighting = game:GetService("Lighting")
        
        if SkyboxEnabled then
            -- Выключаем кастомное время, если оно было включено
            if Toggles.CustomTimeToggle and Toggles.CustomTimeToggle.Value then
                Toggles.CustomTimeToggle:SetValue(false)
            end

            CustomSky = Lighting:FindFirstChild("Clear Blue Sky")
            if CustomSky then
                OriginalSkyData = {
                    Up = CustomSky.SkyboxUp, Dn = CustomSky.SkyboxDn,
                    Lf = CustomSky.SkyboxLf, Rt = CustomSky.SkyboxRt,
                    Ft = CustomSky.SkyboxFt, Bk = CustomSky.SkyboxBk
                }
            else
                warn("[SKYBOX] Скайбокс не найден!")
                if Toggles.SkyboxToggle then Toggles.SkyboxToggle:SetValue(false) end
                SkyboxEnabled = false
            end
        else
            if CustomSky and OriginalSkyData then
                CustomSky.SkyboxUp = OriginalSkyData.Up
                CustomSky.SkyboxDn = OriginalSkyData.Dn
                CustomSky.SkyboxLf = OriginalSkyData.Lf
                CustomSky.SkyboxRt = OriginalSkyData.Rt
                CustomSky.SkyboxFt = OriginalSkyData.Ft
                CustomSky.SkyboxBk = OriginalSkyData.Bk
            end
        end
    end
})

-- Поля ввода (они сохранятся автоматически благодаря Obsidian)
MainGroup:AddInput("SkyboxUp", { Text = "Путь к UP", Placeholder = "C:/..." }, function(val) SkyboxPaths.Up = val end)
MainGroup:AddInput("SkyboxDown", { Text = "Путь к DOWN", Placeholder = "C:/..." }, function(val) SkyboxPaths.Down = val end)
MainGroup:AddInput("SkyboxLeft", { Text = "Путь к LEFT", Placeholder = "C:/..." }, function(val) SkyboxPaths.Left = val end)
MainGroup:AddInput("SkyboxRight", { Text = "Путь к RIGHT", Placeholder = "C:/..." }, function(val) SkyboxPaths.Right = val end)
MainGroup:AddInput("SkyboxFront", { Text = "Путь к FRONT", Placeholder = "C:/..." }, function(val) SkyboxPaths.Front = val end)
MainGroup:AddInput("SkyboxBack", { Text = "Путь к BACK", Placeholder = "C:/..." }, function(val) SkyboxPaths.Back = val end)

MainGroup:AddButton({
    Text = "Применить Скайбокс",
    DoubleClick = false,
    Func = function()
        if not SkyboxEnabled then
            warn("[SKYBOX] Сначала включи тумблер!")
            return
        end
        ApplySkybox()
    end
})

-- Кнопка УДАЛИТЬ ОБЛАКА
MainGroup:AddButton({
    Text = "Удалить облака",
    DoubleClick = false,
    Func = function()
        local terrain = workspace:FindFirstChild("Terrain")
        local removed = false

        if terrain then
            local clouds = terrain:FindFirstChild("Clouds") or terrain:FindFirstChildOfClass("Clouds")
            if clouds then
                clouds:Destroy()
                removed = true
            end
        end

        -- На случай если облака в Lighting
        local lightingClouds = game:GetService("Lighting"):FindFirstChildOfClass("Clouds")
        if lightingClouds then
            lightingClouds:Destroy()
            removed = true
        end

        if removed then
        else
            warn("[SKYBOX] Облака не найдены.")
        end
    end
})

    -- ============================================================
    -- ВКЛАДКА MAIN (ZOMBIEMAN)
    -- ============================================================
    local ZombieGroup = Tabs.Main:AddGroupbox({
        Side = "Right",
        Name = "ZombieMan",
        IconName = "zap"
    })

    ZombieGroup:AddToggle("AutoBotToggle", {
        Text = "Включить АвтоБота",
        Default = false,
        Callback = function(state)
            if state then
                Settings.SavedFOV = Settings.FOV
                if not Toggles.AimbotToggle.Value then
                    Toggles.AimbotToggle:SetValue(true)
                    isAiming = true
                end
            else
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
        Values = { "Check HP < 70", "Check Iframe", "Check Death Counter", "Check Walls" },
        Default = {},
        Multi = true,
        Callback = function(val) end
    })

    ZombieGroup:AddSlider("BotDelay", {
        Text = "Задержка выстрела (сек)",
        Default = 2, Min = 1, Max = 5, Rounding = 1,
        Callback = function(val) end
    })

    ZombieGroup:AddDivider()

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

    ZombieGroup:AddSlider("AimFOV", {
        Text = "FOV (Радиус)",
        Default = Settings.FOV, Min = 10, Max = 1000, Rounding = 0,
        Callback = function(val) Settings.FOV = val end
    })

    ZombieGroup:AddSlider("AimSpeed", {
        Text = "Скорость наведения",
        Default = Settings.AIM_SPEED, Min = 0.05, Max = 1, Rounding = 2,
        Callback = function(val) Settings.AIM_SPEED = val end
    })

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

    ZombieGroup:AddToggle("ShowUltTimer", {
        Text = "Sniper Timer",
        Default = false,
        Callback = function(val) end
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
            
            -- 1. Отключаем ВСЕ подключения, которые создал скрипт
            if AllConnections then
                for _, conn in pairs(AllConnections) do
                    pcall(function() conn:Disconnect() end)
                end
                AllConnections = {}
            end

                    -- Возвращаем время при выгрузке
                    if TimeOverrideEnabled then
                        game:GetService("Lighting").ClockTime = SavedClockTime
                    end

            if CustomSky then
                CustomSky:Destroy()
                CustomSky = nil
            end

                    -- Очистка музыки Гароу
        if musicUpdateConnection then
            musicUpdateConnection:Disconnect()
            musicUpdateConnection = nil
        end
        if currentGarouSound then
            currentGarouSound:Destroy()
            currentGarouSound = nil
        end

            if mainConnection then pcall(function() mainConnection:Disconnect() end) end
            
            -- 2. Очищаем атрибуты аниматоров (чтобы при реинжекте подключиться заново)
            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character then
                    local animator = player.Character:FindFirstChildOfClass("Animator") or (player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid:FindFirstChildOfClass("Animator"))
                    if animator then pcall(function() animator:SetAttribute("ParserConnected", nil) end) end
                    
                    local mech = player.Character:FindFirstChild("Mech")
                    if mech and mech:FindFirstChild("AnimationController") then
                        local mechAnim = mech.AnimationController:FindFirstChildOfClass("Animator")
                        if mechAnim then pcall(function() mechAnim:SetAttribute("ParserConnected", nil) end) end
                    end
                end
            end

            -- 3. Очищаем таблицы данных
            GlobalStates = {} 
            Highlights = {}

                    -- Очищаем ESP (ники и дезкаунтеры)
                    if _G.NameTexts then
                        for plr, text in pairs(_G.NameTexts) do
                            if text then text:Destroy() end
                        end
                        _G.NameTexts = {}
                    end
                    if _G.CounterTexts then
                        for plr, text in pairs(_G.CounterTexts) do
                            if text then text:Destroy() end
                        end
                        _G.CounterTexts = {}
                    end
                    if Highlights then
                        for plr, hl in pairs(Highlights) do
                            if hl then hl:Destroy() end
                        end
                        Highlights = {}
                    end

            -- 4. Удаляем интерфейсы
            if fovCircle then pcall(function() fovCircle.Visible = false; fovCircle:Remove() end) end
            if ultTimerLine then pcall(function() ultTimerLine.Visible = false; ultTimerLine:Remove() end) end
            if sniperTimerLine then pcall(function() sniperTimerLine.Visible = false; sniperTimerLine:Remove() end) end
            
            if WidgetGui then pcall(function() WidgetGui:Destroy() end) end
            if BindGui then pcall(function() BindGui:Destroy() end) end
            if DebugGui then pcall(function() DebugGui:Destroy() end) end

                    -- Удаляем линию Plasma Cannon
                    if PlasmaQuads then
                        for _, tri in ipairs(PlasmaQuads) do
                            pcall(function() tri.Visible = false; tri:Remove() end)
                        end
                        PlasmaQuads = {} -- Очищаем таблицу
                    end
            
            pcall(function() Library:Unload() end)
        end,
        Tooltip = "Полностью выгружает скрипт"
    })

    SettingsGroup:AddToggle("DebugMode", {
        Text = "Отладка (Debug)",
        Default = false,
        Callback = function(state)
            DebugFrame.Visible = state
        end
    })

    -- ============================================================
    -- КОНФИГИ
    -- ============================================================
    ThemeManager:SetLibrary(Library)
    SaveManager:SetLibrary(Library)
    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({})
    SaveManager.ConfigFlags = { Keybinds = true }
    SaveManager:SetFolder("MellstroyHub")
    SaveManager:BuildConfigSection(Tabs.Settings)
    ThemeManager:ApplyToTab(Tabs.Settings)
    SaveManager:LoadAutoloadConfig()
-- Проверяем, включен ли скайбокс в конфиге, и применяем
task.delay(2, function()
    if Toggles.SkyboxToggle and Toggles.SkyboxToggle.Value then
        ApplySkybox()
    end
end)

    -- ============================================================
    -- ESP
    -- ============================================================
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

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "PlayerText"
        billboard.Adornee = character:FindFirstChild("Head") or character
        billboard.Size = UDim2.new(0, 200, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 2.8, 0)
        billboard.AlwaysOnTop = true
        billboard.Enabled = false
        billboard.Parent = character

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.Padding = UDim.new(0, 2)
        layout.Parent = billboard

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

        local counterLabel = Instance.new("TextLabel")
        counterLabel.Name = "CounterLabel"
        counterLabel.Size = UDim2.new(1, 0, 0, 16)
        counterLabel.LayoutOrder = 2
        counterLabel.BackgroundTransparency = 1
        counterLabel.Text = "Death Counter"
        counterLabel.TextColor3 = Color3.fromRGB(255, 165, 0)
        counterLabel.Font = Enum.Font.GothamBold
        counterLabel.TextSize = 13
        counterLabel.TextStrokeTransparency = 0
        counterLabel.Visible = false
        counterLabel.Parent = billboard

        _G.CounterTexts = _G.CounterTexts or {}
        _G.CounterTexts[player] = counterLabel
        _G.NameTexts = _G.NameTexts or {}
        _G.NameTexts[player] = billboard
    end

    -- ============================================================
    -- ПАРСЕР СКИЛЛОВ
    -- ============================================================
    task.spawn(function()
        while running do
            task.wait(0.1)
            for _, player in ipairs(Players:GetPlayers()) do
                if not player.Character or not player.Character:FindFirstChild("Humanoid") or player.Character.Humanoid.Health <= 0 then
                    if GlobalStates[player] then
                        GlobalStates[player].Cooldowns = {}
                        GlobalStates[player].SkillCds = {} -- <--- ДОБАВИТЬ ЭТО
                        GlobalStates[player].SpawnTime = nil
                    end
                else
                    local char = player.Character
                    if not GlobalStates[player] then GlobalStates[player] = {} end
                    if not GlobalStates[player].Cooldowns then GlobalStates[player].Cooldowns = {} end
                    
                    if not GlobalStates[player].SpawnTime then
                        GlobalStates[player].SpawnTime = tick()
                    end
                    
                    if tick() - GlobalStates[player].SpawnTime > 1 then
                        local function setupAnimator(animator)
                            if animator and not animator:GetAttribute("ParserConnected") then
                                animator:SetAttribute("ParserConnected", true)
                                
                                local animConn = animator.AnimationPlayed:Connect(function(track)
                                    local animId = tostring(track.Animation.AnimationId)
                                    local cleanId = animId:gsub("rbxassetid://", ""):gsub("http://www.roblox.com/asset/?id=", "")

                                                                    -- --- НОВОЕ: Отслеживаем НАШИ атаки ---
                                                                    if player == LocalPlayer and SkillMap[cleanId] then
                                                                        -- Если мы юзнули скилл, запоминаем время
                                                                        LastAttackTime = tick()
                                                                    end
                                                                    -- -------------------------------------
                                    
                                    if SkillMap[cleanId] then
                                        local skillData = SkillMap[cleanId]

                                            -- Если это Plasma Cannon, ставим флаг
        if skillData.name == "Plasma Cannon" then
            PlasmaCasting[player] = true
        else
            -- Если это ЛЮБОЙ другой скилл, сбрасываем флаг (чтобы не рисовало лишнего)
            PlasmaCasting[player] = nil
        end

                                        
                                        if not GlobalStates[player] then GlobalStates[player] = {} end
                                        GlobalStates[player].LastSkill = skillData.name

                                        if skillData.cd >= 9999 then
                                            local isUlting = char:GetAttribute("Ulted") == true
                                            if not isUlting then return end 
                                        end

                                        local cdKey = skillData.name
    GlobalStates[player].Cooldowns[cdKey] = {
        endTime = tick() + skillData.cd,
        maxCd = skillData.cd,
        slot = skillData.slot -- <--- СОХРАНЯЕМ СЛОТ!
    }
                                    end
                                end)
                                table.insert(AllConnections, animConn)
                            end
                        end

                        setupAnimator(char:FindFirstChild("Animator"))
                        local humanoid = char:FindFirstChildOfClass("Humanoid")
                        if humanoid then setupAnimator(humanoid:FindFirstChild("Animator")) end
                        
                        local mech = char:FindFirstChild("Mech")
                        if mech then
                            local animController = mech:FindFirstChild("AnimationController")
                            if animController then setupAnimator(animController:FindFirstChild("Animator")) end
                        end
                    end
                end
            end
        end
    end)

    -- ============================================================
    -- ПАРСЕР PLASMA CANNON ДЛЯ СЕБЯ (LOCALPLAYER)
    -- ============================================================
    task.spawn(function()
        while running do
            task.wait(1)
            local char = LocalPlayer.Character
            if not char then continue end
            
            local humanoid = char:FindFirstChild("Humanoid")
            if not humanoid then continue end
            
            local animator = humanoid:FindFirstChild("Animator")
            if not animator or animator:GetAttribute("LocalPlasmaConnected") then continue end
            
            animator:SetAttribute("LocalPlasmaConnected", true)
            
            animator.AnimationPlayed:Connect(function(track)
                local animId = tostring(track.Animation.AnimationId)
                local cleanId = animId:gsub("rbxassetid://", ""):gsub("http://www.roblox.com/asset/?id=", "")
                
                if SkillMap[cleanId] then
                    local skillData = SkillMap[cleanId]
                    
                    -- Если ТЫ юзнул Plasma Cannon
                    if skillData.name == "Plasma Cannon" then
                        PlasmaCasting[LocalPlayer] = true
                    end
                end
            end)
        end
        task.spawn(function()
            while running do
                task.wait(0.1)
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        local char = player.Character
                        local freeze = char:FindFirstChild("Freeze")
                        
                        if not freeze then
                            PlasmaCasting[player] = nil
                        end
                    end
                end
            end
        end)
    end)



    -- ============================================================
    -- ОСНОВНОЙ ЦИКЛ ОТРИСОВКИ
    -- ============================================================
    mainConnection = RunService.RenderStepped:Connect(function()
        if not running then return end

        -- ============================================================
        -- ЛОГИКА КАСТОМНОГО ВРЕМЕНИ
        -- ============================================================
        if TimeOverrideEnabled then
            local char = LocalPlayer.Character
            local isDayNightOn = false
            if LocalPlayer:GetAttribute("S_DayNight") == true then isDayNightOn = true 
            elseif char and char:GetAttribute("S_DayNight") == true then isDayNightOn = true end
            
            if isDayNightOn then
                game:GetService("Lighting").ClockTime = LastCustomTime
            else
                -- Если игрок сам выключил DayNight, отключаем оверрайд
                TimeOverrideEnabled = false
                if Toggles.CustomTimeToggle then Toggles.CustomTimeToggle:SetValue(false) end
                game:GetService("Lighting").ClockTime = SavedClockTime
            end
        end

            -- --- НОВОЕ: Детект наших атак (M1 или зажатие) ---
            if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                LastAttackTime = tick() -- Обновляем время, пока зажата кнопка
            end
            -- ------------------------------------------------

        -- Наводка и стрельба
        if Toggles.AutoBotToggle and Toggles.AutoBotToggle.Value and botTarget then
            local torso = botTarget.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = botTarget.Character:FindFirstChildOfClass("Humanoid")
            
            if torso and humanoid and humanoid.Health > 0 then
                Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, torso.Position), Settings.AIM_SPEED)
                
                local isSniperReady = false
                if LocalPlayer.Character then
                    if LocalPlayer.Character:GetAttribute("SniperAim") ~= nil or LocalPlayer.Character:GetAttribute("Sniper Aim") ~= nil then isSniperReady = true end
                end

                if isSniperReady then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(torso.Position)
                    if onScreen then
                        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        
                        if dist < 20 then
                            if mouse1press then
                                mouse1press()
                                task.wait(0.05)
                                if mouse1release then mouse1release() end
                            end
                            
                            local delayTime = Options.BotDelay and Options.BotDelay.Value or 2
                            botCooldown = tick() + delayTime
                            botTarget = nil
                        end
                    end
                end
            else
                botTarget = nil
            end
        elseif isAiming then
            if not currentTarget or not currentTarget.Character then
                local closest, shortest = nil, Settings.FOV
                local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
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
                currentTarget = closest
            end

            if currentTarget and currentTarget.Character then
                local torso = currentTarget.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = currentTarget.Character:FindFirstChildOfClass("Humanoid")
                if torso and humanoid and humanoid.Health > 0 then
                    Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, torso.Position), Settings.AIM_SPEED)
                else
                    currentTarget = nil
                end
            end
        end

        -- ESP Отрисовка
        for player, highlight in pairs(Highlights) do
            local state = GlobalStates[player]
            local character = player.Character
            
            if character and highlight.Parent and state then
                local isSniper = false
                if LocalPlayer.Character then
                    if LocalPlayer.Character:GetAttribute("SniperAim") ~= nil or LocalPlayer.Character:GetAttribute("Sniper Aim") ~= nil then 
                        isSniper = true 
                    end
                end
                local shouldDraw = (Settings.ESPMode == "ALWAYS") or isSniper

                if Settings.ESPEnabled and shouldDraw and state.Health and state.Health > 0 then
                    highlight.Enabled = true
                    
                    if _G.NameTexts and _G.NameTexts[player] then
                        _G.NameTexts[player].Enabled = true
                    end

                    if state.IsIframe then
                        highlight.OutlineColor = Color3.fromRGB(0, 150, 255)
                        highlight.FillColor = Color3.fromRGB(0, 150, 255)
                        if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end
                    elseif state.IsCounter then
                        highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
                        highlight.FillColor = Color3.fromRGB(0, 0, 0)
                        if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = true end
                    elseif state.Health > 70 then
                        highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                        highlight.FillColor = Color3.fromRGB(255, 0, 0)
                        if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end
                    elseif state.Health <= 70 and state.Health > 15 then
                        highlight.OutlineColor = Color3.fromRGB(0, 255, 0)
                        highlight.FillColor = Color3.fromRGB(0, 255, 0)
                        if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end
                    else
                        highlight.OutlineColor = Color3.fromRGB(180, 0, 255)
                        highlight.FillColor = Color3.fromRGB(180, 0, 255)
                        if _G.CounterTexts and _G.CounterTexts[player] then _G.CounterTexts[player].Visible = false end
                    end
                else
                    highlight.Enabled = false
                    if _G.NameTexts and _G.NameTexts[player] then
                        _G.NameTexts[player].Enabled = false
                    end
                end
            end
        end

        -- Отрисовка FOV
        if Settings.ShowFOV then
            fovCircle.Visible = true
            fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            fovCircle.Radius = Settings.FOV
            
            if isAiming then
                fovCircle.Color = Settings.FOVColorOn
            else
                fovCircle.Color = Settings.FOVColorOff
            end
        else
            fovCircle.Visible = false
        end

        -- Логика 2D Виджета
        if TargetPlayer and Toggles.EnableWidgets.Value then
            local humanoid = TargetPlayer.Character and TargetPlayer.Character:FindFirstChildOfClass("Humanoid")
            local state = GlobalStates[TargetPlayer]
            
            if humanoid and humanoid.Health > 0 and state then
                WidgetGui.Enabled = true
                NameText.Text = TargetPlayer.Name
                
                local widgetTextContent = ""
                
                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["HP"] then
                    local hp = math.floor(state.Health or 0)
                    local hpColor = "#00FF00"
                    if hp <= 15 then hpColor = "#FF0000"
                    elseif hp <= 70 then hpColor = "#FFFF00" end
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">HP:</font> <font color="'..hpColor..'">'..hp..'</font>\n'
                end

                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Evade"] then
                    local evaText = "READY"
                    local evaColor = "#00FF00"
                    if state.EvadeTime and state.EvadeTime > 0 then
                        evaText = state.EvadeTime .. "s"
                        evaColor = "#FF6666"
                    end
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">EVA:</font> <font color="'..evaColor..'">'..evaText..'</font>\n'
                end

                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Death Counter"] then
                    local dcText = "OUT"
                    local dcColor = "#AAAAAA"
                    if state.IsCounter then
                        dcText = "IN"
                        dcColor = "#FF0000"
                    end
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">DC:</font> <font color="'..dcColor..'">'..dcText..'</font>\n'
                end

                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Iframe"] then
                    local iframeText = "OUT"
                    local iframeColor = "#AAAAAA"
                    if state.IsIframe then
                        iframeText = "IN"
                        iframeColor = "#00FFFF"
                    end
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">IFRAME:</font> <font color="'..iframeColor..'">'..iframeText..'</font>\n'
                end

                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Character"] then
                    local charName = state.CharacterName or "Unknown"
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">CHAR:</font> <font color="#FFFFFF">'..charName..'</font>\n'
                end

                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Ulted"] then
                    local isUlt = state.Ulted
                    local uText = isUlt and "ON" or "OFF"
                    local uColor = isUlt and "#00FF00" or "#FF6666"
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">ULT:</font> <font color="'..uColor..'">'..uText..'</font>\n'
                end

                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Ultimate"] then
                    local ultVal = state.Ultimate or 0
                    local ultColor = "#FFFFFF"
                    if ultVal >= 100 then ultColor = "#00FF00" end
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">ULT %:</font> <font color="'..ultColor..'">'..ultVal..'</font>\n'
                end

                            -- Kills и Total Kills
                            if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Kills"] then
                                local kills = state.Kills or "0"
                                local totalKills = state.TotalKills or "0"
                                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">Kills:</font> <font color="#FF5555">'..kills..'</font>  ' ..
                                                    '<font color="#AAAAAA">TKills:</font> <font color="#FF5555">'..totalKills..'</font>\n'
                            end
                
                            -- Ping
                            if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Ping"] then
                                local ping = state.Ping or 0
                                local pingColor = "#00FF00" -- Зеленый (хороший пинг)
                                if ping > 100 then pingColor = "#FFFF00" -- Желтый
                                elseif ping > 200 then pingColor = "#FF0000" end -- Красный
                                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">Ping:</font> <font color="'..pingColor..'">'..ping..'</font>\n'
                            end
                
                            -- Streak
                            if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["Streak"] then
                                local streak = state.Streak or 0
                                local streakColor = "#FFFFFF"
                                if streak >= 10 then streakColor = "#FFAA00" -- Оранжевый (огненная серия)
                                elseif streak >= 5 then streakColor = "#FFFF00" end -- Желтый
                                widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">Streak:</font> <font color="'..streakColor..'">'..streak..'</font>\n'
                            end

                if Options.WidgetsList and Options.WidgetsList.Value and Options.WidgetsList.Value["SkillCD"] then
                    local state = GlobalStates[TargetPlayer]
                    local slotTimes = { [1] = "ON", [2] = "ON", [3] = "ON", [4] = "ON" }
                    
                    if state and state.Cooldowns then
                        for skillName, data in pairs(state.Cooldowns) do
                            local timeLeft = data.endTime - tick()
                            -- Если КД активно и у нас есть сохраненный слот
                            if timeLeft > 0 and data.slot then
                                slotTimes[data.slot] = math.ceil(timeLeft) .. "s"
                            end
                        end
                    end
                    
                    local finalText = string.format("1:%s  2:%s  3:%s  4:%s", slotTimes[1], slotTimes[2], slotTimes[3], slotTimes[4])
                    widgetTextContent = widgetTextContent .. '<font color="#AAAAAA">CD:</font> <font color="#FFFFFF">'..finalText..'</font>\n'
                end

                if string.sub(widgetTextContent, -1) == "\n" then
                    widgetTextContent = string.sub(widgetTextContent, 1, -2)
                end
                WidgetText.Text = widgetTextContent
                
            else
                if Toggles.ReturnAfterDeath.Value then
                    WidgetGui.Enabled = false
                else
                    WidgetGui.Enabled = false
                    TargetPlayer = nil
                end
            end
        else
            WidgetGui.Enabled = false
        end

        -- Логика списка биндов
        if Toggles.ShowBindsList and Toggles.ShowBindsList.Value then
            local bindTextContent = ""
            
            local function cleanKey(key)
                return tostring(key):gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
            end

            local function AddBind(name, key, isActive)
                local statusText = isActive and '<font color="#00FF00">ON</font>' or '<font color="#FF6666">OFF</font>'
                bindTextContent = bindTextContent .. '<font color="#AAAAAA">' .. name .. ':</font> <font color="#FFFFFF">' .. cleanKey(key) .. '</font> - ' .. statusText .. '\n'
            end

            if Toggles.AimbotToggle and Options.AimKey then
                AddBind("Aimbot", Options.AimKey.Value, Toggles.AimbotToggle.Value)
            end

            if Toggles.AutoBotToggle and Options.AutoBotKey then
                AddBind("AutoBot", Options.AutoBotKey.Value, Toggles.AutoBotToggle.Value)
            end

            if Options.WidgetBind then
                local cleanKeyVal = cleanKey(Options.WidgetBind.Value)
                bindTextContent = bindTextContent .. '<font color="#AAAAAA">Widgets:</font> <font color="#FFFFFF">' .. cleanKeyVal .. '</font>\n'
            end

            if string.sub(bindTextContent, -1) == "\n" then
                bindTextContent = string.sub(bindTextContent, 1, -2)
            end
            bindTextContent = bindTextContent .. '\n<font color="#000000" size="4">.</font>'
            BindText.Text = bindTextContent
        end

        -- Логика окна отладки
        if Toggles.DebugMode and Toggles.DebugMode.Value then
            local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            local closest, shortest = nil, Settings.FOV
            
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local torso = player.Character:FindFirstChild("HumanoidRootPart")
                    if torso then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(torso.Position)
                        if onScreen then
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            if dist < shortest then shortest = dist; closest = player end
                        end
                    end
                end
            end

            if closest and closest.Character then
                local state = GlobalStates[closest]
                local torso = closest.Character:FindFirstChild("HumanoidRootPart")
                
                local rayOrigin = Camera.CFrame.Position
                local rayDirection = (torso.Position - rayOrigin).Unit * (torso.Position - rayOrigin).Magnitude
                local raycastParams = RaycastParams.new()
                raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, closest.Character}
                local result = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
                
                local wallText = result and '<font color="#FF0000">BLOCKED</font>' or '<font color="#00FF00">CLEAR</font>'
                
                local hpText = "?"
                local iframeText = "?"
                local counterText = "?"
                
                if state then
                    if state.Health then hpText = tostring(math.floor(state.Health)) end
                    iframeText = state.IsIframe and '<font color="#FF0000">YES</font>' or '<font color="#00FF00">NO</font>'
                    counterText = state.IsCounter and '<font color="#FF0000">YES</font>' or '<font color="#00FF00">NO</font>'
                end
                
                DebugText.Text = '<font color="#AAAAAA">Target:</font> <font color="#FFFFFF">'..closest.Name..'</font>\n' ..
                                '<font color="#AAAAAA">HP:</font> <font color="#FFFFFF">'..hpText..'</font>\n' ..
                                '<font color="#AAAAAA">Wall:</font> '..wallText..'\n' ..
                                '<font color="#AAAAAA">Iframe:</font> '..iframeText..'\n' ..
                                '<font color="#AAAAAA">Counter:</font> '..counterText
            else
                DebugText.Text = "Нет цели в прицеле"
            end
        end
    end)

    -- ============================================================
    -- АВТО-ФИКСЕР ESP
    -- ============================================================
    task.spawn(function()
        while running do
            task.wait(1)
            local liveFolder = Workspace:FindFirstChild("Live")
            if liveFolder then
                for plr, highlight in pairs(Highlights) do
                    if highlight then highlight:Destroy() end
                    if _G.CounterTexts and _G.CounterTexts[plr] then
                        if _G.CounterTexts[plr].Parent then
                            _G.CounterTexts[plr].Parent:Destroy()
                        end
                        _G.CounterTexts[plr] = nil
                    end
                end
                Highlights = {}
                
                for _, child in ipairs(liveFolder:GetChildren()) do
                    if child:IsA("Model") then
                        local plr = Players:GetPlayerFromCharacter(child)
                        if plr and plr ~= LocalPlayer then
                            CreateESP(plr, child)
                        end
                    end
                end
            end
        end
    end)

    -- ============================================================
    -- ЛОГИКА АВТОБОТА
    -- ============================================================
    task.spawn(function()
        while running do
            task.wait(0.1)
            
            if Toggles.AutoBotToggle and Toggles.AutoBotToggle.Value then
                local isSniperReady = false
                if LocalPlayer.Character then
                    if LocalPlayer.Character:GetAttribute("SniperAim") ~= nil or LocalPlayer.Character:GetAttribute("Sniper Aim") ~= nil then 
                        isSniperReady = true 
                    end
                end

                if isSniperReady then
                    Settings.FOV = 436
                    if Options.AimFOV then Options.AimFOV:SetValue(436) end
                else
                    if Settings.SavedFOV then
                        Settings.FOV = Settings.SavedFOV
                        if Options.AimFOV then Options.AimFOV:SetValue(Settings.SavedFOV) end
                    end
                end

                if tick() >= botCooldown then
                    local closest, shortest = nil, 9999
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
                                        local isValid = true

                                        if Options.ChecksList and Options.ChecksList.Value["Check HP < 70"] then
                                            if state.Health >= 70 then isValid = false end
                                        end

                                        if Options.ChecksList and Options.ChecksList.Value["Check Iframe"] then
                                            if state.IsIframe or player.Character:FindFirstChildOfClass("ForceField") then 
                                                isValid = false 
                                            end
                                        end

                                        if Options.ChecksList and Options.ChecksList.Value["Check Death Counter"] then
                                            if state.IsCounter then isValid = false end
                                        end

                                        if Options.ChecksList and Options.ChecksList.Value["Check Walls"] then
                                            local rayOrigin = Camera.CFrame.Position
                                            local rayDirection = (torso.Position - rayOrigin).Unit * (torso.Position - rayOrigin).Magnitude
                                            local raycastParams = RaycastParams.new()
                                            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                                            raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, player.Character}
                                            local result = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
                                            if result then isValid = false end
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
                    botTarget = closest
                else
                    botTarget = nil
                end
            else
                botTarget = nil
            end
        end
    end)

    -- ============================================================
    -- СКАНЕР ВРЕМЕНИ УЛЬТЫ И СНАЙПЕРКИ
    -- ============================================================
    local ultStartTime = 0
    local isUltingLocal = false

    RunService.RenderStepped:Connect(function()
        if not running then return end
        
        if Toggles.ShowUltTimer and Toggles.ShowUltTimer.Value then
            local isZombie = LocalPlayer.Character and LocalPlayer.Character:GetAttribute("Character") == "Zombie"
            local isSniperAim = LocalPlayer.Character and (LocalPlayer.Character:GetAttribute("SniperAim") ~= nil or LocalPlayer.Character:GetAttribute("Sniper Aim") ~= nil)
            
            local hasArsenal = false
            if isZombie then
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local character = LocalPlayer.Character
                
                if (backpack and backpack:FindFirstChild("Arsenal")) or (character and character:FindFirstChild("Arsenal")) then
                    hasArsenal = true
                end
            end

            if hasArsenal and not isUltingLocal then
                ultStartTime = tick()
                isUltingLocal = true
            elseif not hasArsenal then
                isUltingLocal = false
                ultStartTime = 0
            end

            local centerX = Camera.ViewportSize.X / 2
            local centerY = Camera.ViewportSize.Y / 2
            local lineX = centerX + 40
            local topY = centerY - 50
            local bottomY = centerY + 50
            local totalHeight = bottomY - topY

            if isSniperAim then
                if isUltingLocal then
                    local timeSinceStart = tick() - ultStartTime
                    if timeSinceStart <= 50 then
                        local progress = timeSinceStart / 50
                        ultTimerLine.Visible = true
                        ultTimerLine.Color = Color3.fromRGB(0, 255, 0)
                        ultTimerLine.From = Vector2.new(lineX, topY + (totalHeight * progress))
                        ultTimerLine.To = Vector2.new(lineX, bottomY)
                        sniperTimerLine.Visible = false
                    else
                        local timeInRedZone = timeSinceStart - 50
                        local progress = math.clamp(timeInRedZone / 32, 0, 1)
                        ultTimerLine.Visible = false
                        sniperTimerLine.Visible = true
                        sniperTimerLine.Color = Color3.fromRGB(255, 50, 50)
                        sniperTimerLine.From = Vector2.new(lineX, topY + (totalHeight * progress))
                        sniperTimerLine.To = Vector2.new(lineX, bottomY)
                    end
                else
                    ultTimerLine.Visible = false
                    sniperTimerLine.Visible = false
                end
            else
                ultTimerLine.Visible = false
                sniperTimerLine.Visible = false
            end
        else
            ultTimerLine.Visible = false
            sniperTimerLine.Visible = false
        end
    end)

    game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if tick() < BlockM1Until then
            -- Сбрасываем фокус мыши, чтобы игра думала, что мы кликнули в пустоту
            pcall(function()
                game:GetService("UserInputService").MouseIconEnabled = false
                task.wait(0.1)
                game:GetService("UserInputService").MouseIconEnabled = true
            end)
        end
    end)

    -- ============================================================
    -- ОТРИСОВКА ЛИНИИ PLASMA CANNON (БЕЗ ДУБЛИКАТОВ)
    -- ============================================================
    local PLASMA_LENGTH = 103.5
    local PLASMA_WIDTH = 11.5
    local PLASMA_SEGMENTS = 10
    local plasmaSegmentLength = PLASMA_LENGTH / PLASMA_SEGMENTS

    -- Если старые треугольники остались в памяти, удаляем их
    if _G.PlasmaQuads then
        for _, tri in ipairs(_G.PlasmaQuads) do
            pcall(function() tri:Remove() end)
        end
    end

    local PlasmaQuads = {}
    for i = 1, PLASMA_SEGMENTS * 2 do
        local tri = Drawing.new("Triangle")
        tri.Filled = true
        tri.Color = Color3.fromRGB(255, 0, 0)
        tri.Transparency = 0.5
        tri.Visible = false
        table.insert(PlasmaQuads, tri)
    end
    _G.PlasmaQuads = PlasmaQuads -- Сохраняем в глобалку, чтобы при перезапуске удалить

    RunService.RenderStepped:Connect(function()
            -- Если скрипт выгружен, прячем линию и выходим
            if not running then
                for _, tri in ipairs(PlasmaQuads) do 
                    pcall(function() tri.Visible = false end) 
                end
                return
            end
        
            if not Settings.PlasmaEnabled then
                for _, tri in ipairs(PlasmaQuads) do tri.Visible = false end
                return
            end
        if not Settings.PlasmaEnabled then
            for _, tri in ipairs(PlasmaQuads) do tri.Visible = false end
            return
        end

        -- Сбрасываем видимость перед отрисовкой
        for _, tri in ipairs(PlasmaQuads) do tri.Visible = false end

        -- Создаем таблицу, чтобы отслеживать, кому уже нарисовали линию в этом кадре
        local DrawnForPlayer = {}

        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character and not DrawnForPlayer[player] then
                local char = player.Character
                local humanoid = char:FindFirstChildOfClass("Humanoid")
                local hisRoot = char:FindFirstChild("HumanoidRootPart")
                local freeze = char:FindFirstChild("Freeze") 
                
                if humanoid and hisRoot and freeze then
                    local animator = humanoid:FindFirstChild("Animator")
                    local isPlasma = false
                    
                    if animator then
                        local playingTracks = animator:GetPlayingAnimationTracks()
                        for _, track in ipairs(playingTracks) do
                            local animId = tostring(track.Animation.AnimationId)
                            local cleanId = animId:gsub("rbxassetid://", ""):gsub("http://www.roblox.com/asset/?id=", "")
                            
                            if SkillMap[cleanId] and SkillMap[cleanId].name == "Plasma Cannon" then
                                isPlasma = true
                                break
                            end
                        end
                    end
                    
                    if not isPlasma and PlasmaCasting[player] then
                        isPlasma = true
                    end

                    if isPlasma then
                        PlasmaCasting[player] = true
                        DrawnForPlayer[player] = true -- Запоминаем, что ему нарисовали
                        
                        local lookVector = hisRoot.CFrame.LookVector
                        lookVector = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
                        local rightVector = lookVector:Cross(Vector3.new(0, 1, 0)).Unit
                        
                        local startPos = hisRoot.Position - Vector3.new(0, 2.5, 0)

                        for i = 1, PLASMA_SEGMENTS do
                            local offsetStart = (i - 1) * plasmaSegmentLength
                            local offsetEnd = i * plasmaSegmentLength

                            local p1 = startPos + lookVector * offsetStart - rightVector * (PLASMA_WIDTH / 2)
                            local p2 = startPos + lookVector * offsetStart + rightVector * (PLASMA_WIDTH / 2)
                            local p3 = startPos + lookVector * offsetEnd + rightVector * (PLASMA_WIDTH / 2)
                            local p4 = startPos + lookVector * offsetEnd - rightVector * (PLASMA_WIDTH / 2)

                            local v1, on1 = Camera:WorldToViewportPoint(p1)
                            local v2, on2 = Camera:WorldToViewportPoint(p2)
                            local v3, on3 = Camera:WorldToViewportPoint(p3)
                            local v4, on4 = Camera:WorldToViewportPoint(p4)

                            local tri1 = PlasmaQuads[(i - 1) * 2 + 1]
                            local tri2 = PlasmaQuads[(i - 1) * 2 + 2]

                            if on1 and on2 and on3 then
                                tri1.PointA = Vector2.new(v1.X, v1.Y)
                                tri1.PointB = Vector2.new(v2.X, v2.Y)
                                tri1.PointC = Vector2.new(v3.X, v3.Y)
                                tri1.Visible = true
                            end

                            if on1 and on3 and on4 then
                                tri2.PointA = Vector2.new(v1.X, v1.Y)
                                tri2.PointB = Vector2.new(v3.X, v3.Y)
                                tri2.PointC = Vector2.new(v4.X, v4.Y)
                                tri2.Visible = true
                            end
                        end
                    end
                else
                    -- Очищаем память, если Freeze пропал
                    if not freeze then
                        PlasmaCasting[player] = nil
                    end
                end
            end
        end
    end)

    -- ============================================================
-- ЗАЩИТА СКАЙБОКСА ОТ DAY NIGHT CYCLE
-- ============================================================
task.spawn(function()
    while task.wait(0.05) do
        if SkyboxEnabled then
            local char = LocalPlayer.Character
            local isDayNightOn = false
            
            if LocalPlayer:GetAttribute("S_DayNight") == true then isDayNightOn = true end
            if char and char:GetAttribute("S_DayNight") == true then isDayNightOn = true end

            if isDayNightOn then
                -- Мгновенно выключаем
                if char then char:SetAttribute("S_DayNight", false) end
                LocalPlayer:SetAttribute("S_DayNight", false)
                
                
                -- Перезаписываем скайбокс, чтобы не было ни малейшего мерцания
                if ApplySkybox then
                    -- Вызываем функцию применения без задержки в 0.2 сек, чтобы успеть до следующего кадра
                    local sky = game:GetService("Lighting"):FindFirstChild("Clear Blue Sky")
                    if sky then
                        local function ApplyFace(faceKey, optionKey)
                            local path = Options[optionKey] and Options[optionKey].Value or ""
                            if path == "" then return end
                            local success, id = pcall(function() return getcustomasset(path) end)
                            if success and id then sky["Skybox" .. faceKey] = id end
                        end
                        ApplyFace("Up", "SkyboxUp")
                        ApplyFace("Dn", "SkyboxDown")
                        ApplyFace("Lf", "SkyboxLeft")
                        ApplyFace("Rt", "SkyboxRight")
                        ApplyFace("Ft", "SkyboxFront")
                        ApplyFace("Bk", "SkyboxBack")
                    end
                end
            end
        end
    end
end)
