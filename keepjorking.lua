lua
-- EZYA JerkOff Tool (без GUI) - автоматически выдается при запуске и при респавне

local player = game.Players.LocalPlayer
local toolName = "JerkOff"
local attributeKey = "HasJerkOff"

-- Функция создания анимации
local function createJerkAnimation(character, speed)
    -- speed по умолчанию 0.15
    speed = speed or 0.15
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return nil end

    local upperTorso = character:FindFirstChild("UpperTorso")
    local rUpperArm = character:FindFirstChild("RightUpperArm")
    local rLowerArm = character:FindFirstChild("RightLowerArm")
    local lUpperArm = character:FindFirstChild("LeftUpperArm")
    local lLowerArm = character:FindFirstChild("LeftLowerArm")
    if not (upperTorso and rUpperArm and rLowerArm) then return nil end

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

    local origRSh = rShoulder.Transform
    local origREl = rElbow.Transform
    local origLSh = lShoulder and lShoulder.Transform
    local origLEl = lElbow and lElbow.Transform

    local tweenService = game:GetService("TweenService")
    local running = true
    local tweens = {}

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
    end)

    return {
        stop = stop,
        isRunning = function() return running end
    }
end

local currentAnimation = nil

-- Функция выдачи инструмента
local function giveTool()
    local backpack = player:WaitForChild("Backpack")
    -- Проверяем, есть ли уже
    for _, item in pairs(backpack:GetChildren()) do
        if item.Name == toolName then return end
    end

    local tool = Instance.new("Tool")
    tool.Name = toolName
    tool.RequiresHandle = false
    tool.CanBeDropped = false
    tool.Parent = backpack

    local function onEquipped()
        local char = player.Character
        if not char then return end
        -- Останавливаем предыдущую анимацию
        if currentAnimation then
            currentAnimation.stop(true)
            currentAnimation = nil
        end
        -- Создаём новую анимацию со скоростью 0.15
        currentAnimation = createJerkAnimation(char, 0.15)
        if not currentAnimation then
            -- если не удалось создать (R6 или что-то)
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

    -- Устанавливаем атрибут, что инструмент выдан
    player:SetAttribute(attributeKey, true)
end

-- Выдаём сразу при запуске
giveTool()

-- Восстановление при респавне
player.CharacterAdded:Connect(function(char)
    wait(0.5) -- ждём загрузки
    if player:GetAttribute(attributeKey) then
        local backpack = player:WaitForChild("Backpack")
        local has = false
        for _, item in pairs(backpack:GetChildren()) do
            if item.Name == toolName then has = true; break end
        end
        if not has then
            giveTool()
        end
    end
end)

-- Также при респавне, если инструмент уже есть, но анимация не запущена автоматически, ничего не делаем, так как будет экипировка вручную