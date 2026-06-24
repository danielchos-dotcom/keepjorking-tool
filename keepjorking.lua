lua
--[[
  EZYA JerkOff Tool v2.0 – для R15
  - Адаптивная анимация с отменой
  - GUI с настройкой скорости и кнопкой удаления
  - Сохранение при респавне
  - Без дублирования окон
]]

local player = game.Players.LocalPlayer
local guiName = "EZYA_JerkOff_GUI"

-- Удаляем старый GUI, если есть
local oldGui = player:FindFirstChild("PlayerGui"):FindFirstChild(guiName)
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = guiName
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 150)
frame.Position = UDim2.new(0.5, -120, 0.5, -75)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BackgroundTransparency = 0.2
frame.Draggable = true
frame.Active = true
frame.Parent = gui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 25)
title.Text = "JerkOff Control"
title.TextColor3 = Color3.new(1, 0.8, 0.2)
title.BackgroundTransparency = 1
title.Font = Enum.Font.SourceSansBold
title.TextSize = 18
title.Parent = frame

-- Кнопка выдачи
local giveBtn = Instance.new("TextButton")
giveBtn.Size = UDim2.new(0, 180, 0, 35)
giveBtn.Position = UDim2.new(0.5, -90, 0.5, -15)
giveBtn.Text = "Выдать JerkOff"
giveBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
giveBtn.TextColor3 = Color3.new(1,1,1)
giveBtn.Font = Enum.Font.SourceSansBold
giveBtn.TextSize = 16
giveBtn.Parent = frame

-- Кнопка удаления
local removeBtn = Instance.new("TextButton")
removeBtn.Size = UDim2.new(0, 100, 0, 25)
removeBtn.Position = UDim2.new(0.5, -50, 1, -30)
removeBtn.Text = "Удалить"
removeBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
removeBtn.TextColor3 = Color3.new(1,1,1)
removeBtn.Font = Enum.Font.SourceSans
removeBtn.TextSize = 14
removeBtn.Parent = frame

-- Слайдер скорости
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 80, 0, 20)
speedLabel.Position = UDim2.new(0, 5, 1, -55)
speedLabel.Text = "Скорость:"
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.BackgroundTransparency = 1
speedLabel.Font = Enum.Font.SourceSans
speedLabel.TextSize = 14
speedLabel.Parent = frame

local speedSlider = Instance.new("TextBox")
speedSlider.Size = UDim2.new(0, 60, 0, 20)
speedSlider.Position = UDim2.new(0, 90, 1, -55)
speedSlider.Text = "0.15"
speedSlider.TextColor3 = Color3.new(1,1,1)
speedSlider.BackgroundColor3 = Color3.fromRGB(60,60,60)
speedSlider.Font = Enum.Font.SourceSans
speedSlider.TextSize = 14
speedSlider.Parent = frame

-- Переменные анимации
local currentAnimation = nil  -- таблица с методами остановки
local animationSpeed = 0.15

-- Функция создания анимации (возвращает таблицу {stop, isRunning})
local function createJerkAnimation(character, speed)
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return nil end

    local upperTorso = character:FindFirstChild("UpperTorso")
    local rUpperArm = character:FindFirstChild("RightUpperArm")
    local rLowerArm = character:FindFirstChild("RightLowerArm")
    local lUpperArm = character:FindFirstChild("LeftUpperArm")
    local lLowerArm = character:FindFirstChild("LeftLowerArm")
    if not (upperTorso and rUpperArm and rLowerArm) then return nil end

    -- Поиск Motor6D по двум частям
    local function findMotor(part0, part1)
        for _, m in pairs(part0:GetChildren()) do
            if m:IsA("Motor6D") and m.Part0 == part0 and m.Part1 == part1 then
                return m
            end
        end
        return nil
    end

    local rShoulder = findMotor(upperTorso, rUpperArm)
    local rElbow = findMotor(rUpperArm, rLowerArm)
    local lShoulder = lUpperArm and findMotor(upperTorso, lUpperArm)
    local lElbow = lLowerArm and findMotor(lUpperArm, lLowerArm)
    if not (rShoulder and rElbow) then return nil end

    -- Сохраняем исходные трансформы
    local origRSh = rShoulder.Transform
    local origREl = rElbow.Transform
    local origLSh = lShoulder and lShoulder.Transform
    local origLEl = lElbow and lElbow.Transform

    local tweenService = game:GetService("TweenService")
    local running = true
    local tweens = {} -- для отмены

    -- Функция остановки с возвратом
    local function stop(returnToOrig)
        running = false
        for _, t in pairs(tweens) do
            pcall(function() t:Cancel() end)
        end
        tweens = {}
        if returnToOrig ~= false then
            local function setMotor(motor, transform)
                if motor then
                    local tw = tweenService:Create(motor, TweenInfo.new(0.2), {Transform = transform})
                    tw:Play()
                    table.insert(tweens, tw)
                end
            end
            setMotor(rShoulder, origRSh)
            setMotor(rElbow, origREl)
            setMotor(lShoulder, origLSh)
            setMotor(lElbow, origLEl)
        end
    end

    -- Основной цикл анимации
    spawn(function()
        local dir = 1
        while running do
            local angleSh = math.rad(25 * dir)
            local angleEl = math.rad(55 * dir)

            local newRSh = origRSh * CFrame.Angles(0, 0, angleSh)
            local newREl = origREl * CFrame.Angles(0, 0, angleEl)

            local tw1 = tweenService:Create(rShoulder, TweenInfo.new(speed), {Transform = newRSh})
            local tw2 = tweenService:Create(rElbow, TweenInfo.new(speed), {Transform = newREl})
            tw1:Play(); tw2:Play()
            table.insert(tweens, tw1); table.insert(tweens, tw2)

            if lShoulder and lElbow and origLSh and origLEl then
                local newLSh = origLSh * CFrame.Angles(0, 0, -angleSh)
                local newLEl = origLEl * CFrame.Angles(0, 0, -angleEl)
                local tw3 = tweenService:Create(lShoulder, TweenInfo.new(speed), {Transform = newLSh})
                local tw4 = tweenService:Create(lElbow, TweenInfo.new(speed), {Transform = newLEl})
                tw3:Play(); tw4:Play()
                table.insert(tweens, tw3); table.insert(tweens, tw4)
            end

            wait(speed)
            dir = dir * -1
        end
        -- По завершению цикла возврат (если не был вызван stop с false)
        if running == false then
            -- уже вызван stop, но чтобы избежать двойного возврата, проверяем флаг
        end
    end)

    return {
        stop = stop,
        isRunning = function() return running end
    }
end

-- Функция выдачи инструмента
local function giveTool()
    local backpack = player:WaitForChild("Backpack")
    -- Проверяем, есть ли уже
    for _, item in pairs(backpack:GetChildren()) do
        if item.Name == "JerkOff" then return end
    end

    local tool = Instance.new("Tool")
    tool.Name = "JerkOff"
    tool.RequiresHandle = false
    tool.CanBeDropped = false
    tool.Parent = backpack

    -- События
    local function onEquipped()
        local char = player.Character
        if not char then return end
        -- Останавливаем предыдущую анимацию
        if currentAnimation then
            currentAnimation.stop(true)
            currentAnimation = nil
        end
        local speed = tonumber(speedSlider.Text) or 0.15
        if speed < 0.05 then speed = 0.05 end
        if speed > 0.5 then speed = 0.5 end
        animationSpeed = speed
        currentAnimation = createJerkAnimation(char, speed)
        if not currentAnimation then
            -- если не удалось создать (R6 или что-то), просто ничего
        end
    end

    local function onUnequipped()
        if currentAnimation then
            currentAnimation.stop(true)
            currentAnimation = nil
        end
    end

    tool.Equipped:Connect(onEquipped)
    tool.Unequipped:Connect(onUnequipped)

    -- Запоминаем, что инструмент выдан
    player:SetAttribute("HasJerkOff", true)
end

-- Кнопки
giveBtn.MouseButton1Click:Connect(giveTool)

removeBtn.MouseButton1Click:Connect(function()
    local backpack = player:WaitForChild("Backpack")
    for _, item in pairs(backpack:GetChildren()) do
        if item.Name == "JerkOff" then
            -- Останавливаем анимацию
            if currentAnimation then
                currentAnimation.stop(true)
                currentAnimation = nil
            end
            item:Destroy()
            player:SetAttribute("HasJerkOff", false)
            break
        end
    end
end)

-- Обновление скорости при вводе
speedSlider.FocusLost:Connect(function()
    local val = tonumber(speedSlider.Text)
    if val then
        if val < 0.05 then val = 0.05 end
        if val > 0.5 then val = 0.5 end
        speedSlider.Text = tostring(val)
        animationSpeed = val
        -- Если анимация работает, перезапускаем с новой скоростью
        if currentAnimation and currentAnimation.isRunning() then
            currentAnimation.stop(false) -- останавливаем без возврата
            currentAnimation = nil
            -- перезапускаем с новой скоростью через экипировку (имитируем)
            local char = player.Character
            if char then
                local speed = tonumber(speedSlider.Text) or 0.15
                animationSpeed = speed
                currentAnimation = createJerkAnimation(char, speed)
            end
        end
    else
        speedSlider.Text = tostring(animationSpeed)
    end
end)

-- Восстановление при респавне
player.CharacterAdded:Connect(function(char)
    wait(0.5) -- ждём загрузки частей
    if player:GetAttribute("HasJerkOff") then
        local backpack = player:WaitForChild("Backpack")
        local has = false
        for _, item in pairs(backpack:GetChildren()) do
            if item.Name == "JerkOff" then has = true; break end
        end
        if not has then
            giveTool()
        else
            -- Если инструмент уже есть, но анимация не запущена – ничего
        end
    end
end)

-- Если уже был выдан до респавна – выдаём сразу при запуске скрипта
wait(1)
if player:GetAttribute("HasJerkOff") then
    local backpack = player:WaitForChild("Backpack")
    local has = false
    for _, item in pairs(backpack:GetChildren()) do
        if item.Name == "JerkOff" then has = true; break end
    end
    if not has then
        giveTool()
    end
end