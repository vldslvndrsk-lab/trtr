local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
local RunService = game:GetService("RunService")

-- Очищення старих інтерфейсів
local oldGui = PlayerGui:FindFirstChild("RealFarmUI")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RealFarmUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

----------------------------------------------------------------
-- КНОПКА МЕНЮ
----------------------------------------------------------------
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0.05, 0, 0.25, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
ToggleBtn.Text = "MENU"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.SourceSansBold
ToggleBtn.TextSize = 14
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = ScreenGui

Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

----------------------------------------------------------------
-- ГОЛОВНА ПАНЕЛЬ (БЕЗ ФЕЙКІВ)
----------------------------------------------------------------
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 240, 0, 260)
Frame.Position = UDim2.new(0.5, -120, 0.5, -130)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.Visible = false
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Title.Text = "REAL FARM SYSTEM"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.Parent = Frame

local PlayerInput = Instance.new("TextBox")
PlayerInput.Size = UDim2.new(0.9, 0, 0, 35)
PlayerInput.Position = UDim2.new(0.05, 0, 0.2, 0)
PlayerInput.PlaceholderText = "Нікнейм друга..."
PlayerInput.Text = ""
PlayerInput.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
PlayerInput.TextColor3 = Color3.fromRGB(255, 255, 255)
PlayerInput.Parent = Frame

Instance.new("UICorner", PlayerInput).CornerRadius = UDim.new(0, 8)

-- Кнопка посадки
local SeatBtn = Instance.new("TextButton")
SeatBtn.Size = UDim2.new(0.9, 0, 0, 40)
SeatBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
SeatBtn.Text = "🎁 Посадити друга на платформу"
SeatBtn.BackgroundColor3 = Color3.fromRGB(230, 125, 0)
SeatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SeatBtn.Font = Enum.Font.SourceSansBold
SeatBtn.TextSize = 14
SeatBtn.Parent = Frame

Instance.new("UICorner", SeatBtn).CornerRadius = UDim.new(0, 8)

-- Кнопка реального збору
local RealFarmBtn = Instance.new("TextButton")
RealFarmBtn.Size = UDim2.new(0.9, 0, 0, 40)
RealFarmBtn.Position = UDim2.new(0.05, 0, 0.6, 0)
RealFarmBtn.Text = "⚡ Запустити збір монет"
RealFarmBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
RealFarmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RealFarmBtn.Font = Enum.Font.SourceSansBold
RealFarmBtn.TextSize = 14
RealFarmBtn.Parent = Frame

Instance.new("UICorner", RealFarmBtn).CornerRadius = UDim.new(0, 8)

-- Кнопка видалення платформи
local DelBtn = Instance.new("TextButton")
DelBtn.Size = UDim2.new(0.9, 0, 0, 30)
DelBtn.Position = UDim2.new(0.05, 0, 0.8, 0)
DelBtn.Text = "Прибрати платформу"
DelBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
DelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DelBtn.Font = Enum.Font.SourceSansBold
DelBtn.TextSize = 12
DelBtn.Parent = Frame

Instance.new("UICorner", DelBtn).CornerRadius = UDim.new(0, 8)

----------------------------------------------------------------
-- ЛОГІКА
----------------------------------------------------------------
local platform = nil
local platformSeat = nil
local targetFriend = nil
local isFarming = false

ToggleBtn.MouseButton1Click:Connect(function()
    Frame.Visible = not Frame.Visible
end)

local function getPlayer(name)
    if name == "" then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if string.sub(string.lower(p.Name), 1, string.len(name)) == string.lower(name) then 
            return p 
        end
    end
    return nil
end

-- Створення платформи з сидінням
SeatBtn.MouseButton1Click:Connect(function()
    local found = getPlayer(PlayerInput.Text)
    if not found then
        PlayerInput.Text = "Друга не знайдено!"
        task.wait(1)
        PlayerInput.Text = ""
        return
    end
    
    targetFriend = found
    local friendChar = targetFriend.Character
    local friendRoot = friendChar and friendChar:FindFirstChild("HumanoidRootPart")
    
    if not friendRoot then return end
    
    if platform then platform:Destroy() end
    
    -- Створюємо фізичний об'єкт, яким ми володіємо
    platform = Instance.new("Part")
    platform.Size = Vector3.new(6, 0.5, 6)
    platform.CFrame = friendRoot.CFrame * CFrame.new(0, -3.2, 0)
    platform.Anchored = true
    platform.BrickColor = BrickColor.new("Bright yellow")
    platform.Parent = workspace
    
    platformSeat = Instance.new("Seat", platform)
    platformSeat.Size = Vector3.new(2, 0.5, 2)
    platformSeat.CFrame = platform.CFrame * CFrame.new(0, 0.5, 0)
    
    -- Телепортуємо платформу під друга кілька разів, щоб він точно зафіксувався на сидінні
    task.spawn(function()
        for i = 1, 15 do
            if platformSeat.Occupant then break end
            if friendRoot then
                platform.CFrame = friendRoot.CFrame * CFrame.new(0, -1, 0)
            end
            task.wait(0.1)
        end
    end)
    
    Frame.Visible = false
end)

-- Реальний фізичний автофарм
RealFarmBtn.MouseButton1Click:Connect(function()
    if not platform or not platformSeat or not platformSeat.Occupant then
        PlayerInput.Text = "Друг спочатку має сісти!"
        task.wait(1.5)
        PlayerInput.Text = ""
        return
    end
    
    isFarming = not isFarming
    if isFarming then
        RealFarmBtn.Text = "🛑 Зупинити збір"
        RealFarmBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        
        task.spawn(function()
            while isFarming do
                task.wait(0.4)
                
                -- Перевіряємо, чи друг все ще сидить на нашій платформі
                if platform and platformSeat and platformSeat.Occupant then
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if not isFarming then break end
                        
                        -- Шукаємо реальні монети у грі за наявністю тригера дотику (TouchTransmitter)
                        if obj:IsA("TouchTransmitter") and (obj.Parent.Name:lower():find("coin") or obj.Parent.Name:lower():find("money")) then
                            local oldCF = platform.CFrame
                            -- Переміщуємо платформу з другом прямо на монету
                            platform.CFrame = obj.Parent.CFrame
                            task.wait(0.25) -- Час на відпрацювання фізичного дотику сервером
                            platform.CFrame = oldCF
                        end
                    end
                else
                    isFarming = false
                    RealFarmBtn.Text = "⚡ Запустити збір монет"
                    RealFarmBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
                    break
                end
            end
        end)
    else
        RealFarmBtn.Text = "⚡ Запустити збір монет"
        RealFarmBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
    end
end)

DelBtn.MouseButton1Click:Connect(function()
    if platform then platform:Destroy() end
    isFarming = false
    RealFarmBtn.Text = "⚡ Запустити збір монет"
    RealFarmBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
end)
