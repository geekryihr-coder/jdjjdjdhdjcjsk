-- [[ DELTAUSER ULTIMATE INJECTOR V6: TABBED EDITION ]] --
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- Таблицы состояний и потоков
local states = { Fruit = false, Chest = false, Clicker = false, Stats = false, AutoStore = false }
local threads = { Fruit = nil, Chest = nil, Clicker = nil, Stats = nil }

-- Удаление старой сессии
local function cleanup()
    local old = CoreGui:FindFirstChild("DeltaUltimateV6") or (LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("DeltaUltimateV6"))
    if old then old:Destroy() end
    for _, t in pairs(threads) do if t then pcall(function() task.cancel(t) end) end end
end
cleanup()
task.wait(0.05)

-- Инициализация ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaUltimateV6"
ScreenGui.ResetOnSpawn = false
if not pcall(function() ScreenGui.Parent = CoreGui end) then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- ====================================================================
-- ИНТЕРФЕЙС И ВКЛАДКИ (НАДЁЖНАЯ СБОРКА)
-- ====================================================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 260)
MainFrame.Position = UDim2.new(0.5, -210, 0.4, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 13, 16)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Thickness = 1.2
MainStroke.Color = Color3.fromRGB(0, 160, 255)

-- Левая панель (Навигация)
local LeftPanel = Instance.new("Frame")
LeftPanel.Size = UDim2.new(0, 110, 1, 0)
LeftPanel.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
LeftPanel.BorderSizePixel = 0
LeftPanel.Parent = MainFrame
Instance.new("UICorner", LeftPanel).CornerRadius = UDim.new(0, 8)

-- Заголовок (Лого)
local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, 0, 0, 40)
Logo.BackgroundTransparency = 1
Logo.Text = "DELTA v6"
Logo.TextColor3 = Color3.fromRGB(0, 180, 255)
Logo.TextSize = 14
Logo.Font = Enum.Font.GothamBold
Logo.Parent = LeftPanel

-- Контейнер для правого контента
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -120, 1, -40)
ContentFrame.Position = UDim2.new(0, 115, 0, 5)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- Хранилище страниц
local Pages = {}
local function createPage(name)
    local Page = Instance.new("Frame")
    Page.Name = name .. "Page"
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.Visible = false
    Page.Parent = ContentFrame
    Pages[name] = Page
    return Page
end

local MainPage = createPage("Главная")
local FarmPage = createPage("Авто-Фарм")
local StatsPage = createPage("Разное")
Pages["Главная"].Visible = true -- Стартовая страница

-- Статус-бар
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -125, 0, 25)
StatusLabel.Position = UDim2.new(0, 115, 1, -30)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Статус: Система активна"
StatusLabel.TextColor3 = Color3.fromRGB(140, 145, 155)
StatusLabel.TextSize = 11
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

-- Кнопки Окна (X / —)
local CloseBtn = Instance.new("TextButton", MainFrame)
CloseBtn.Size = UDim2.new(0, 25, 0, 25)
CloseBtn.Position = UDim2.new(1, -30, 0, 8)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 75, 75)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold

local MinimizeBtn = Instance.new("TextButton", MainFrame)
MinimizeBtn.Size = UDim2.new(0, 25, 0, 25)
MinimizeBtn.Position = UDim2.new(1, -55, 0, 8)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
MinimizeBtn.TextSize = 13
MinimizeBtn.Font = Enum.Font.GothamBold

local MinimizedIcon = Instance.new("TextButton", ScreenGui)
MinimizedIcon.Size = UDim2.new(0, 44, 0, 44)
MinimizedIcon.Position = UDim2.new(0, 15, 0.5, -22)
MinimizedIcon.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
MinimizedIcon.Text = "Δ"
MinimizedIcon.TextColor3 = Color3.fromRGB(0, 160, 255)
MinimizedIcon.TextSize = 18
MinimizedIcon.Font = Enum.Font.GothamBold
MinimizedIcon.Visible = false
MinimizedIcon.Draggable = true
Instance.new("UICorner", MinimizedIcon).CornerRadius = UDim.new(1, 0)
local IconStroke = Instance.new("UIStroke", MinimizedIcon)
IconStroke.Thickness = 1.2
IconStroke.Color = Color3.fromRGB(0, 160, 255)

MinimizeBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false MinimizedIcon.Visible = true end)
MinimizedIcon.MouseButton1Click:Connect(function() MinimizedIcon.Visible = false MainFrame.Visible = true end)
CloseBtn.MouseButton1Click:Connect(function() cleanup() ScreenGui:Destroy() end)

-- Логика переключения вкладок
local tabY = 45
local function addTabButton(name)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -10, 0, 30)
    Btn.Position = UDim2.new(0, 5, 0, tabY)
    Btn.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
    Btn.Text = name
    Btn.TextColor3 = Color3.fromRGB(160, 165, 175)
    Btn.TextSize = 11
    Btn.Font = Enum.Font.GothamSemibold
    Btn.Parent = LeftPanel
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)
    tabY = tabY + 35

    Btn.MouseButton1Click:Connect(function()
        for pageName, pageFrame in pairs(Pages) do
            pageFrame.Visible = (pageName == name)
        end
        for _, child in ipairs(LeftPanel:GetChildren()) do
            if child:IsA("TextButton") then child.TextColor3 = Color3.fromRGB(160, 165, 175) end
        end
        Btn.TextColor3 = Color3.fromRGB(0, 180, 255)
    end)
end

addTabButton("Главная")
addTabButton("Авто-Фарм")
addTabButton("Разное")

-- ====================================================================
-- КОНСТРУКТОРЫ КОМПОНЕНТОВ ДЛЯ ВКЛАДОК
-- ====================================================================
local function addToggle(parent, text, y, stateKey, callback)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0, 180, 0, 25)
    Label.Position = UDim2.new(0, 5, 0, y)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(210, 215, 225)
    Label.TextSize = 12
    Label.Font = Enum.Font.GothamSemibold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = parent

    local Switch = Instance.new("TextButton")
    Switch.Size = UDim2.new(0, 42, 0, 20)
    Switch.Position = UDim2.new(1, -50, 0, y + 2)
    Switch.BackgroundColor3 = Color3.fromRGB(32, 33, 40)
    Switch.Text = ""
    Switch.AutoButtonColor = false
    Switch.Parent = parent
    Instance.new("UICorner", Switch).CornerRadius = UDim.new(1, 0)

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0, 14, 0, 14)
    Dot.Position = UDim2.new(0, 3, 0.5, -7)
    Dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Dot.BorderSizePixel = 0
    Dot.Parent = Switch
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    Switch.MouseButton1Click:Connect(function()
        states[stateKey] = not states[stateKey]
        if states[stateKey] then
            TweenService:Create(Dot, TweenInfo.new(0.1), {Position = UDim2.new(1, -17, 0.5, -7)}):Play()
            TweenService:Create(Switch, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(0, 160, 255)}):Play()
        else
            TweenService:Create(Dot, TweenInfo.new(0.1), {Position = UDim2.new(0, 3, 0.5, -7)}):Play()
            TweenService:Create(Switch, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(32, 33, 40)}):Play()
        end
        callback(states[stateKey])
    end)
end

local function addButton(parent, text, y, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -10, 0, 30)
    Btn.Position = UDim2.new(0, 5, 0, y)
    Btn.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 12
    Btn.Font = Enum.Font.GothamBold
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)
    Btn.MouseButton1Click:Connect(callback)
end

-- ====================================================================
-- ИСПРАВЛЕННЫЕ РАБОЧИЕ СКРИПТОВЫЕ ДВИЖКИ
-- ====================================================================

-- Нативный вызов сетевых команд игры Blox Fruits
local function getCommF()
    return ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
end

-- 1. Высокопроизводительный сбор фруктов
local function searchFruits()
    for _, item in ipairs(Workspace:GetChildren()) do
        if item.Name:lower():find("fruit") and not (item:FindFirstAncestorOfClass("Player") or item:FindFirstAncestorOfClass("Character")) then
            local p = item:FindFirstChild("Handle") or item:FindFirstChildOfClass("BasePart")
            if p then return item, p end
        end
    end
    return nil, nil
end

-- 2. Сбор сундуков БЕЗ GetDescendants (Сканирование верхнего уровня островов)
local function getFastChests()
    local list = {}
    -- Оптимизировано: сундуки лежат в Workspace напрямую или в папках локаций
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("BasePart") and v.Name:lower():find("chest") then
            table.insert(list, v)
        elseif v:IsA("Folder") or v:IsA("Model") then
            for _, sub in ipairs(v:GetChildren()) do
                if sub:IsA("BasePart") and sub.Name:lower():find("chest") then
                    table.insert(list, sub)
                end
            end
        end
    end
    return list
end

-- Складирование фрукта в инвентарь (ФУНКЦИЯ ОТ СЕБЯ)
local function storeHeldFruit()
    local char = LocalPlayer.Character
    if char then
        local fruitTool = char:FindFirstChildOfClass("Tool")
        if fruitTool and fruitTool.Name:lower():find("fruit") then
            local remote = getCommF()
            if remote then
                remote:InvokeServer("StoreFruit", fruitTool.Name)
                StatusLabel.Text = "Фрукт автоматически спрятан на склад!"
                StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
            end
        end
    end
end

-- ====================================================================
-- НАПОЛНЕНИЕ ВКЛАДОК И СВЯЗЫВАНИЕ ПОТОКОВ
-- ====================================================================

-- Вкладка 1: ГлавнаяИнформация
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, 0, 1, -40)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "Добро пожаловать в DeltaUser Core v6\n\nВсе функции оптимизированы.\nИспользуйте боковые вкладки\nдля включения чит-модулей."
InfoLabel.TextColor3 = Color3.fromRGB(180, 185, 195)
InfoLabel.TextSize = 12
InfoLabel.Font = Enum.Font.GothamSemibold
InfoLabel.Parent = MainPage

-- Вкладка 2: Авто-Фарм
addToggle(FarmPage, "Авто-ТП к Фруктам", 15, "Fruit", function(active)
    if active then
        threads.Fruit = task.spawn(function()
            while states.Fruit do
                local fruit, part = searchFruits()
                if fruit and part then
                    StatusLabel.Text = "Летим к: " .. fruit.Name
                    StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
                    local char = LocalPlayer.Character
                    if char and char:FindFirstChild("HumanoidRootPart") then
                        char.HumanoidRootPart.Velocity = Vector3.new(0,0,0)
                        char.HumanoidRootPart.CFrame = part.CFrame * CFrame.new(0, 2.2, 0)
                    end
                    task.wait(1)
                    if states.AutoStore then storeHeldFruit() end
                    task.wait(1)
                else
                    StatusLabel.Text = "Поиск фруктов на карте..."
                    StatusLabel.TextColor3 = Color3.fromRGB(0, 160, 255)
                end
                task.wait(0.8)
            end
        end)
    else
        if threads.Fruit then task.cancel(threads.Fruit) threads.Fruit = nil end
    end
end)

addToggle(FarmPage, "Авто-Сбор Сундуков", 50, "Chest", function(active)
    if active then
        threads.Chest = task.spawn(function()
            local cache = {}
            while states.Chest do
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then task.wait(0.5) continue end

                local target, targetIdx = nil, nil
                local dist = math.huge

                for i, c in ipairs(cache) do
                    if c and c.Parent then
                        local m = (c.Position - hrp.Position).Magnitude
                        if m < dist then dist = m; target = c; targetIdx = i end
                    else table.remove(cache, i) end
                end

                if target then
                    StatusLabel.Text = "Сбор: " .. target.Name
                    StatusLabel.TextColor3 = Color3.fromRGB(255, 180, 0)
                    hrp.Velocity = Vector3.new(0,0,0)
                    hrp.CFrame = target.CFrame
                    
                    if firetouchinterest then
                        firetouchinterest(target, hrp, 0) task.wait(0.01) firetouchinterest(target, hrp, 1)
                    end
                    table.remove(cache, targetIdx)
                    task.wait(0.3)
                else
                    StatusLabel.Text = "Поиск активных сундуков..."
                    StatusLabel.TextColor3 = Color3.fromRGB(0, 160, 255)
                    cache = getFastChests()
                    if #cache == 0 then task.wait(4) end
                end
                task.wait(0.05)
            end
        end)
    else
        if threads.Chest then task.cancel(threads.Chest) threads.Chest = nil end
    end
end)

addToggle(FarmPage, "Авто-Кликер (Атака)", 85, "Clicker", function(active)
    if active then
        threads.Clicker = task.spawn(function()
            while states.Clicker do
                VirtualUser:CaptureController()
                VirtualUser:Button1Down(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
                local char = LocalPlayer.Character
                if char then
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then tool:Activate() end
                end
                task.wait(0.1)
            end
        end)
    else
        if threads.Clicker then task.cancel(threads.Clicker) threads.Clicker = nil end
    end
end)

-- Вкладка 3: Разное
addToggle(StatsPage, "Складывать фрукты (Фича)", 15, "AutoStore", function(active)
    states.AutoStore = active
end)

addToggle(StatsPage, "Авто-Статы (В Ближний бой)", 50, "Stats", function(active)
    if active then
        threads.Stats = task.spawn(function()
            while states.Stats do
                local remote = getCommF()
                if remote then remote:InvokeServer("AddPoint", "Melee", 1) end
                task.wait(0.4)
            end
        end)
    else
        if threads.Stats then task.cancel(threads.Stats) threads.Stats = nil end
    end
end)

addButton(StatsPage, "Сменить сервер (Server Hop)", 100, function()
    StatusLabel.Text = "Подключение к новому серверу..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 0)
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    if ok and res and res.data then
        for _, s in ipairs(res.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer) end)
                break
            end
        end
    end
end)
