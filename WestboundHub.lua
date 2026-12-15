-- ============================================================
-- CHOCO HUB | Westbound  —  FLUENT VERSION (FULL)
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- FLUENT LIBRARY (substitui o Rayfield)
-- ============================================================
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

-- ============================================================
-- KEY SYSTEM (custom, pois Fluent não tem nativo)
-- ============================================================
local VALID_KEY = "ChocoBestScript"

local function runKeyCheck()
    local sg = Instance.new("ScreenGui")
    sg.Name = "ChocoHubKey"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() sg.Parent = game:GetService("CoreGui") end)
    if not sg.Parent then pcall(function() sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 360, 0, 210)
    frame.Position = UDim2.new(0.5, -180, 0.5, -105)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    frame.BorderSizePixel = 0
    frame.Parent = sg
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 8); fc.Parent = frame
    local fs = Instance.new("UIStroke"); fs.Color = Color3.fromRGB(0, 150, 255); fs.Thickness = 1.5; fs.Transparency = 0.3; fs.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 44); title.BackgroundTransparency = 1
    title.Text = "Choco Hub — Key"; title.TextColor3 = Color3.fromRGB(255,255,255)
    title.Font = Enum.Font.GothamBold; title.TextSize = 18; title.Parent = frame

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1,-40,0,20); sub.Position = UDim2.new(0,20,0,42)
    sub.BackgroundTransparency = 1; sub.Text = "Digite a key para continuar"
    sub.TextColor3 = Color3.fromRGB(180,180,180); sub.Font = Enum.Font.Gotham; sub.TextSize = 12; sub.Parent = frame

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1,-40,0,38); box.Position = UDim2.new(0,20,0,72)
    box.BackgroundColor3 = Color3.fromRGB(35,35,42); box.TextColor3 = Color3.fromRGB(255,255,255)
    box.PlaceholderText = "Key..."; box.PlaceholderColor3 = Color3.fromRGB(120,120,120)
    box.Text = ""; box.Font = Enum.Font.Gotham; box.TextSize = 14
    box.ClearTextOnFocus = false; box.Parent = frame
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0,6); bc.Parent = box

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,-40,0,38); btn.Position = UDim2.new(0,20,0,128)
    btn.BackgroundColor3 = Color3.fromRGB(0,150,255); btn.Text = "Entrar"
    btn.TextColor3 = Color3.fromRGB(255,255,255); btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15; btn.Parent = frame
    local btc = Instance.new("UICorner"); btc.CornerRadius = UDim.new(0,6); btc.Parent = btn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1,-40,0,20); status.Position = UDim2.new(0,20,0,175)
    status.BackgroundTransparency = 1; status.Text = ""
    status.TextColor3 = Color3.fromRGB(255,80,80); status.Font = Enum.Font.Gotham; status.TextSize = 12; status.Parent = frame

    local entered = false
    local function tryKey()
        if box.Text == VALID_KEY then
            entered = true
            sg:Destroy()
        else
            status.Text = "Key incorreta!"
            box.Text = ""
        end
    end
    btn.MouseButton1Click:Connect(tryKey)
    box.FocusLost:Connect(function(enter) if enter then tryKey() end end)

    repeat task.wait() until entered
    task.wait(0.15)
end
runKeyCheck()

-- ============================================================
-- CONFIG
-- ============================================================
local Config = {
    AimbotPlayers = false, AimbotAnimals = false,
    AimMode = "Auto-Lock", TargetPart = "Head",
    FOV = 350, MaxDistance = 300, Smoothness = 1,
    TeamCheck = true, MyTeam = "Auto",
    AimbotSpecificAnimal = "All",
    Wallbang = false, JoinLeaveNotify = false,

    ESPPlayers = false, ESPAnimals = false, ESPHorses = false, ESPChests = false,
    ESPSpecificAnimal = "All", ESPMaxDistance = 1200,
    ESPColorCowboy = Color3.fromRGB(0,150,255),
    ESPColorOutlaw = Color3.fromRGB(255,50,50),
    ESPColorNeutral = Color3.fromRGB(0,255,120),
    ESPColorAnimal = Color3.fromRGB(255,165,0),
    ESPColorLegendary = Color3.fromRGB(255,215,0),
    ESPColorHorse = Color3.fromRGB(200,100,255),
    ESPColorChest = Color3.fromRGB(255,255,0),

    SpeedEnabled = false, SpeedValue = 60,
    JumpEnabled = false, JumpValue = 120,
    FlyEnabled = false, FlySpeed = 80, Noclip = false,

    AntiFallAll = false, AntiInput = false, AntiInputMaxDistance = 50,
    TeleportSpeed = 350, GotoTarget = nil,
    ForceDay = false, ForceNight = false,
    CameraFOV = 70, AnimalTPRarity = "Legendary",
}

local State = {
    AimHeld = false, LockedTarget = nil, FOVCircle = nil,
    ESPCache = {}, WalkFlinging = false,
    Fullbright = false, Xray = false,
    DayNightConnection = nil, FullbrightConnection = nil,
    XrayPlayerHighlights = {}, Teleporting = false,
    LastSafePosition = nil, SpawnGraceUntil = 0,
    ManualReset = false, HorseMounted = false, FallbackMounted = false,
    FlyBodyVelocity = nil, FlyBodyGyro = nil, FlyConnection = nil,
    OriginalFallenDestroyHeight = Workspace.FallenPartsDestroyHeight,
    RaycastHookInstalled = false,
    NotifyGui = nil, NotifyContainer = nil,
}

-- ============================================================
-- BASIC HELPERS
-- ============================================================
local function isAlive(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health > 0 end
    return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart ~= nil
end

local function getRoot(model)
    if not model then return nil end
    return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
end

local function isNearSeat(char)
    local root = getRoot(char); if not root then return false end
    local myPos = root.Position
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("VehicleSeat") or obj:IsA("Seat") then
            if (myPos - obj.Position).Magnitude < 15 then return true end
        end
    end
    return false
end

local function isSeated(hum)
    if not hum then return false end
    if hum.SeatPart then return true end
    return hum:GetState() == Enum.HumanoidStateType.Seated
end

-- ============================================================
-- TEAM DETECTION
-- ============================================================
local function getRawTeamName(plr)
    if not plr then return nil end
    if plr.Team then return plr.Team.Name end
    for _, key in ipairs({"Team","team","Side","side","TeamName","teamName","Faction","faction"}) do
        local v = plr:GetAttribute(key); if v then return tostring(v) end
    end
    local char = plr.Character
    if char then
        for _, key in ipairs({"Team","team","Side","side","TeamName","teamName","Faction","faction"}) do
            local v = char:GetAttribute(key); if v then return tostring(v) end
        end
        for _, name in ipairs({"Team","TeamName","Side","Faction"}) do
            local obj = char:FindFirstChild(name, true)
            if obj and obj:IsA("ValueBase") then return tostring(obj.Value) end
        end
    end
    for _, name in ipairs({"Team","TeamName","Side","Faction"}) do
        local obj = plr:FindFirstChild(name, true)
        if obj and obj:IsA("ValueBase") then return tostring(obj.Value) end
    end
    if char then
        local parent = char.Parent
        if parent and parent ~= Workspace then
            local pn = parent.Name:lower()
            if pn:find("cowboy") or pn:find("outlaw") or pn:find("civilian") then return parent.Name end
        end
    end
    return nil
end

local function getTeamType(plr)
    local name = getRawTeamName(plr); if not name then return "Neutral" end
    local n = name:lower()
    if n:find("civilian") or n:find("civil") or n:find("neutro") or n:find("neutral") then return "Neutral" end
    if n:find("outlaw") or n:find("outlaws") or n:find("bandido") or n:find("criminal") or n:find("gang") then return "Outlaw" end
    if n:find("cowboy") or n:find("cowboys") or n:find("xerife") or n:find("sheriff") or n:find("lawman") or n:find("lawmen") then return "Cowboy" end
    return "Neutral"
end

-- ============================================================
-- ANIMAL NAME
-- ============================================================
local function isAnimalName(name)
    if not name then return false end
    local n = name:lower()
    if n:find("wolf") or n:find("lobo") or n:find("coyote") or n:find("coiote") then return true end
    if n:find("bison") or n:find("bisão") or n:find("bear") or n:find("urso") then return true end
    if n:find("deer") or n:find("cervo") or n:find("fox") or n:find("raposa") then return true end
    if n:find("moose") or n:find("alce") or n:find("boar") or n:find("javali") then return true end
    if n:find("rabbit") or n:find("coelho") then return true end
    if n:find("legendary") or n:find("lendario") or n:find("rare") or n:find("raro") then return true end
    return false
end

-- ============================================================
-- NOTIFY GUI (entrada/saida)
-- ============================================================
local function getTeamColor(teamType)
    if teamType == "Cowboy" then return Color3.fromRGB(0,150,255) end
    if teamType == "Outlaw" then return Color3.fromRGB(255,60,60) end
    return Color3.fromRGB(170,170,170)
end

local function ensureNotifyGui()
    if State.NotifyGui and State.NotifyGui.Parent then return end
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "ChocoHubNotifications"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.IgnoreGuiInset = true
    pcall(function() sg.Parent = parent end)
    if not sg.Parent then pcall(function() sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end

    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(0,320,1,-40)
    container.Position = UDim2.new(1,-20,0,20)
    container.AnchorPoint = Vector2.new(1,0)
    container.BackgroundTransparency = 1
    container.Parent = sg

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0,8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container

    State.NotifyGui = sg
    State.NotifyContainer = container
end

local function showJoinLeaveToast(plr, action)
    if not Config.JoinLeaveNotify then return end
    ensureNotifyGui()
    if not State.NotifyContainer then return end

    local teamType = getTeamType(plr)
    local teamColor = getTeamColor(teamType)
    local isJoin = (action == "Entrou")
    local accent = isJoin and Color3.fromRGB(80,220,130) or Color3.fromRGB(255,80,80)

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0,300,0,64)
    card.Position = UDim2.new(0,340,0,0)
    card.BackgroundColor3 = Color3.fromRGB(22,22,26)
    card.BackgroundTransparency = 0.08
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = State.NotifyContainer

    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0,8); corner.Parent = card
    local stroke = Instance.new("UIStroke"); stroke.Color = teamColor; stroke.Thickness = 1.5; stroke.Transparency = 0.25; stroke.Parent = card
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(0,5,1,0); bar.BackgroundColor3 = teamColor; bar.BorderSizePixel = 0; bar.Parent = card

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,-20,0,24); title.Position = UDim2.new(0,14,0,6)
    title.BackgroundTransparency = 1; title.Text = "Jogador "..action
    title.TextColor3 = accent; title.Font = Enum.Font.GothamBold; title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = card

    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1,-20,0,24); body.Position = UDim2.new(0,14,0,30)
    body.BackgroundTransparency = 1
    body.Text = plr.DisplayName.." (@"..plr.Name..") - "..teamType
    body.TextColor3 = Color3.fromRGB(235,235,235); body.Font = Enum.Font.Gotham; body.TextSize = 13
    body.TextXAlignment = Enum.TextXAlignment.Left; body.TextTruncate = Enum.TextTruncate.AtEnd; body.Parent = card

    local tweenIn = TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0,0,0,0)
    })
    tweenIn:Play()

    task.delay(4.5, function()
        if not card.Parent then return end
        local tweenOut = TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0,340,0,0), BackgroundTransparency = 1
        })
        tweenOut:Play()
        task.delay(0.35, function() if card.Parent then card:Destroy() end end)
    end)
end

Players.PlayerAdded:Connect(function(plr)
    if plr == LocalPlayer then return end
    task.delay(1, function()
        if Config.JoinLeaveNotify then showJoinLeaveToast(plr, "Entrou") end
    end)
end)
Players.PlayerRemoving:Connect(function(plr)
    if plr == LocalPlayer then return end
    if Config.JoinLeaveNotify then showJoinLeaveToast(plr, "Saiu") end
end)

-- ============================================================
-- HORSE SYSTEM
-- ============================================================
local function isHorseModel(obj)
    if not obj or not obj:IsA("Model") then return false end
    local n = obj.Name:lower()
    if n:find("horse") or n:find("cavalo") or n:find("pony") or n:find("steed") or n:find("mare") or n:find("stallion") then return true end
    local horseNames = {"standardbred","shetland","morgan","tennessee","kentucky","quarterhorse","draft","thoroughbred","arabian","skeleton","nightmare","spectral","reindeer"}
    for _, hn in ipairs(horseNames) do if n:find(hn) then return true end end
    if obj:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(obj) then
        if obj:FindFirstChild("Saddle") or obj:FindFirstChild("Seat") or obj:FindFirstChild("Ride") then return true end
    end
    return false
end

local function isOwnedByLocal(horse)
    if not horse or not horse.Parent then return false end
    for _, attr in ipairs({"Owner","OwnerId","OwnerName","Player","PlayerId","HorseOwner"}) do
        local v = horse:GetAttribute(attr)
        if v then
            if tostring(v) == tostring(LocalPlayer.UserId) then return true end
            if tostring(v) == LocalPlayer.Name then return true end
        end
    end
    for _, name in ipairs({"Owner","OwnerId","OwnerName","Player","HorseOwner"}) do
        local obj = horse:FindFirstChild(name, true)
        if obj and obj:IsA("ValueBase") then
            if tostring(obj.Value) == tostring(LocalPlayer.UserId) then return true end
            if tostring(obj.Value) == LocalPlayer.Name then return true end
        end
    end
    local p = horse.Parent
    while p and p ~= Workspace do
        if p.Name == LocalPlayer.Name then return true end
        if p:IsA("Model") then
            local ownerAttr = p:GetAttribute("Owner")
            if ownerAttr and tostring(ownerAttr) == tostring(LocalPlayer.UserId) then return true end
        end
        p = p.Parent
    end
    return false
end

local function hasOwner(horse)
    for _, attr in ipairs({"Owner","OwnerId","OwnerName","Player","PlayerId"}) do
        local v = horse:GetAttribute(attr)
        if v and v ~= "" and v ~= 0 then return true end
    end
    for _, name in ipairs({"Owner","OwnerId","OwnerName","Player"}) do
        local obj = horse:FindFirstChild(name, true)
        if obj and obj:IsA("ValueBase") then
            local v = obj.Value
            if v and v ~= "" and v ~= 0 then return true end
        end
    end
    return false
end

local function getHorseSeat(horse)
    if not horse then return nil end
    for _, obj in ipairs(horse:GetDescendants()) do
        if obj:IsA("VehicleSeat") or obj:IsA("Seat") then
            local n = obj.Name:lower()
            if n:find("driver") or n:find("motorista") or n:find("front") or n:find("main")
               or n:find("rider") or n:find("pilot") or n:find("control") or n:find("drive") then
                return obj
            end
        end
    end
    for _, obj in ipairs(horse:GetDescendants()) do
        if obj:IsA("VehicleSeat") then return obj end
    end
    local head = horse:FindFirstChild("Head") or horse:FindFirstChild("Front") or horse:FindFirstChild("HeadPart")
    if head and head:IsA("BasePart") then
        local closestSeat, closestDist = nil, math.huge
        for _, obj in ipairs(horse:GetDescendants()) do
            if obj:IsA("Seat") then
                local d = (obj.Position - head.Position).Magnitude
                if d < closestDist then closestSeat = obj; closestDist = d end
            end
        end
        if closestSeat then return closestSeat end
    end
    local seats = {}
    for _, obj in ipairs(horse:GetDescendants()) do
        if obj:IsA("Seat") then table.insert(seats, obj) end
    end
    if #seats > 1 then
        table.sort(seats, function(a,b) return a.Position.Y > b.Position.Y end)
        return seats[1]
    end
    if #seats == 1 then return seats[1] end
    return nil
end

local function findAllHorses()
    local horses = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and isHorseModel(obj) and isAlive(obj) then table.insert(horses, obj) end
    end
    return horses
end

local function findHorseTemplate()
    local containers = { game:GetService("ReplicatedStorage"), game:GetService("ServerStorage") }
    for _, container in ipairs(containers) do
        pcall(function()
            for _, obj in ipairs(container:GetDescendants()) do
                if obj:IsA("Model") and isHorseModel(obj) then return obj end
            end
        end)
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and isHorseModel(obj) and isAlive(obj) then return obj end
    end
    return nil
end

local function spawnHorseNearPlayer()
    local template = findHorseTemplate(); if not template then return nil end
    local char = LocalPlayer.Character; if not char then return nil end
    local myRoot = getRoot(char); if not myRoot then return nil end
    local clone; pcall(function() clone = template:Clone() end)
    if not clone then return nil end
    clone.Name = "Horse_"..LocalPlayer.Name
    pcall(function()
        clone:SetAttribute("Owner", LocalPlayer.UserId)
        clone:SetAttribute("OwnerName", LocalPlayer.Name)
    end)
    local spawnCF = myRoot.CFrame * CFrame.new(0,0,-6)
    pcall(function()
        local hrp = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
        if hrp then hrp.CFrame = spawnCF end
    end)
    pcall(function() clone.Parent = Workspace end)
    return clone
end

local function tryProximityPromptMount(horse, hum, seat)
    local prompts = {}
    for _, obj in ipairs(horse:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then table.insert(prompts, obj) end
    end
    if #prompts == 0 then return false end
    for _, prompt in ipairs(prompts) do
        if prompt.Enabled then
            local holdTime = math.max(prompt.HoldDuration or 0, 0.05)
            pcall(function() prompt:InputHoldBegin() end)
            task.wait(holdTime + 0.1)
            pcall(function() prompt:InputHoldEnd() end)
            task.wait(0.5)
            if hum.SeatPart == seat then return true end
            if hum.SeatPart and hum.SeatPart:IsDescendantOf(horse) then return true end
        end
    end
    return false
end

local function tryRemoteMount(horse, hum, seat)
    local RS = game:GetService("ReplicatedStorage")
    local patterns = {"mount","ride","saddle","horse","cavalo","montar","sit","equip"}
    local candidates = {}
    for _, obj in ipairs(RS:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            local n = obj.Name:lower()
            for _, p in ipairs(patterns) do
                if n:find(p) then table.insert(candidates, obj); break end
            end
        end
    end
    for _, remote in ipairs(candidates) do
        pcall(function()
            if remote:IsA("RemoteEvent") then remote:FireServer(horse)
            else remote:InvokeServer(horse) end
        end)
        task.wait(0.3)
        if hum.SeatPart == seat then return true, remote.Name end
        if hum.SeatPart and hum.SeatPart:IsDescendantOf(horse) then return true, remote.Name end
    end
    return false
end

local function mountOnHorse(horse)
    if not horse then return false, "Cavalo invalido" end
    local char = LocalPlayer.Character; if not char then return false, "Personagem nao encontrado" end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local myRoot = getRoot(char)
    if not hum or not myRoot then return false, "Humanoid/Root nao encontrado" end

    local seat = getHorseSeat(horse); if not seat then return false, "Cavalo sem Seat" end

    pcall(function() myRoot.CFrame = seat.CFrame + Vector3.new(0,3,2) end)
    task.wait(0.15)

    if tryProximityPromptMount(horse, hum, seat) then
        State.HorseMounted = true; State.FallbackMounted = false
        return true, "Montado via Prompt ("..seat.Name..")"
    end

    local remoteOk, remoteName = tryRemoteMount(horse, hum, seat)
    if remoteOk then
        State.HorseMounted = true; State.FallbackMounted = false
        return true, "Montado via Remote ("..remoteName..")"
    end

    pcall(function() seat:Sit(hum) end)
    task.wait(0.3)
    if hum.SeatPart == seat then
        State.HorseMounted = true; State.FallbackMounted = true
        return true, "Montado via Fallback - use F para desmontar"
    end
    return false, "Todos os metodos falharam"
end

local function mountMyHorse()
    local all = findAllHorses()
    local owned = nil
    for _, h in ipairs(all) do if isOwnedByLocal(h) then owned = h; break end end
    if owned then
        local ok, msg = mountOnHorse(owned)
        if ok then return true, "SEU cavalo: "..msg end
    end
    local wild = nil
    for _, h in ipairs(all) do if not hasOwner(h) then wild = h; break end end
    if wild then
        local ok, msg = mountOnHorse(wild)
        if ok then return true, "Cavalo selvagem: "..msg end
    end
    local spawned = spawnHorseNearPlayer()
    if spawned then
        task.wait(0.3)
        local ok, msg = mountOnHorse(spawned)
        if ok then return true, "Cavalo spawnado: "..msg end
        return false, "Spawnado mas nao montou: "..msg
    end
    return false, "Nenhum cavalo encontrado"
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.SeatPart then
                pcall(function() hum.Sit = false end)
                State.HorseMounted = false
                State.FallbackMounted = false
            end
        end
    end
    if input.KeyCode == Enum.KeyCode.Space and State.FallbackMounted then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.SeatPart then
                local seat = hum.SeatPart
                task.defer(function()
                    task.wait(0.05)
                    if hum and hum.Health > 0 and seat and seat.Parent and hum.SeatPart == nil then
                        pcall(function() seat:Sit(hum) end)
                    end
                end)
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and not hum.SeatPart and State.HorseMounted then
                State.HorseMounted = false
                State.FallbackMounted = false
            end
        end
    end
end)

-- ============================================================
-- HARD PROTECTION
-- ============================================================
local HardProtect = {
    Enabled = false, HooksInstalled = false,
    OldTakeDamage = nil, OldChangeState = nil, OldBreakJoints = nil,
    OldNewIndex = nil, Connections = {},
}

local function getLocalHumanoid()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function isLocalHumanoid(hum)
    local localHum = getLocalHumanoid()
    return localHum ~= nil and hum == localHum
end

local function hookDeathAndHealth(hum)
    if not hum then return end
    local diedConn = hum.Died:Connect(function()
        if State.ManualReset then return end
        if Config.AntiFallAll or Config.FlyEnabled or State.Teleporting then
            pcall(function()
                if hum and hum.Parent then
                    hum.MaxHealth = 1e9
                    hum.Health = hum.MaxHealth
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end
            end)
        end
    end)
    table.insert(HardProtect.Connections, diedConn)

    local healthConn = hum.HealthChanged:Connect(function(health)
        if State.ManualReset then return end
        if (Config.AntiFallAll or Config.FlyEnabled or State.Teleporting)
           and health < hum.MaxHealth then
            pcall(function()
                if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
                hum.Health = hum.MaxHealth
            end)
        end
    end)
    table.insert(HardProtect.Connections, healthConn)
end

local function installHardProtection()
    if HardProtect.HooksInstalled then return end
    local hum = getLocalHumanoid()
    local char = LocalPlayer.Character
    if not hum or not char then return end

    pcall(function()
        if hookfunction and hum.TakeDamage then
            HardProtect.OldTakeDamage = hum.TakeDamage
            hookfunction(hum.TakeDamage, newcclosure(function(self, amount)
                if HardProtect.Enabled and isLocalHumanoid(self) and not State.ManualReset then return end
                return HardProtect.OldTakeDamage(self, amount)
            end))
        end

        if hookfunction and hum.ChangeState then
            HardProtect.OldChangeState = hum.ChangeState
            hookfunction(hum.ChangeState, newcclosure(function(self, state)
                if HardProtect.Enabled and isLocalHumanoid(self) and not State.ManualReset then
                    if state == Enum.HumanoidStateType.Dead
                       or state == Enum.HumanoidStateType.FallingDown
                       or state == Enum.HumanoidStateType.Ragdoll
                       or state == Enum.HumanoidStateType.PlatformStanding
                       or (Config.FlyEnabled and (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Physics)) then
                        return
                    end
                end
                return HardProtect.OldChangeState(self, state)
            end))
        end

        if hookfunction and char.BreakJoints then
            HardProtect.OldBreakJoints = char.BreakJoints
            hookfunction(char.BreakJoints, newcclosure(function(self, ...)
                if HardProtect.Enabled and self == LocalPlayer.Character and not checkcaller() and not State.ManualReset then return end
                return HardProtect.OldBreakJoints(self, ...)
            end))
        end

        local mt = getrawmetatable(game)
        if mt and not HardProtect.OldNewIndex then
            setreadonly(mt, false)
            HardProtect.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if State.ManualReset then return HardProtect.OldNewIndex(self, key, value) end
                if (HardProtect.Enabled or Config.AntiFallAll or Config.FlyEnabled or State.Teleporting)
                   and key == "Health" and self:IsA("Humanoid")
                   and isLocalHumanoid(self) and not checkcaller() then
                    if typeof(value) == "number" and value <= 0 then
                        return HardProtect.OldNewIndex(self, key, value)
                    end
                    if typeof(value) == "number" and value < self.MaxHealth then return end
                end
                return HardProtect.OldNewIndex(self, key, value)
            end)
            setreadonly(mt, true)
        end

        HardProtect.HooksInstalled = true
        hookDeathAndHealth(hum)
    end)
end

local function setHardProtection(state)
    HardProtect.Enabled = state
    if state then
        installHardProtection()
        local hum = getLocalHumanoid()
        if hum then
            hum.BreakJointsOnDeath = false
            hum.RequiresNeck = false
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        end
    end
end

-- ============================================================
-- WALLBANG
-- ============================================================
local function buildWallbangIncludeList()
    local list = {}
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then table.insert(list, terrain) end
    local animals = Workspace:FindFirstChild("Animals")
    if animals then table.insert(list, animals) end
    if LocalPlayer.Character then table.insert(list, LocalPlayer.Character) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then table.insert(list, p.Character) end
    end
    return list
end

local function installWallbangRaycastHook()
    if State.RaycastHookInstalled then return end
    State.RaycastHookInstalled = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or not mt.__namecall then return end
        setreadonly(mt, false)
        local oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if not checkcaller() and Config.Wallbang and method == "Raycast" then
                local args = {...}
                local params = args[3]
                if typeof(params) == "RaycastParams" then
                    local newParams = RaycastParams.new()
                    newParams.FilterType = Enum.RaycastFilterType.Include
                    newParams.FilterDescendantsInstances = buildWallbangIncludeList()
                    newParams.IgnoreWater = params.IgnoreWater
                    newParams.RespectCanCollide = false
                    args[3] = newParams
                    return oldNamecall(self, table.unpack(args))
                end
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
end

local function setWallbang(state)
    Config.Wallbang = state
    if state then
        installWallbangRaycastHook()
        Fluent:Notify({Title = "Wallbang", Content = "Tiros atravessam paredes (modo otimizado).", Duration = 3})
    end
end

-- ============================================================
-- FLY PROTECTION / ANTI FALL
-- ============================================================
local function enforceFlyProtection()
    if not Config.FlyEnabled then return end
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end

    if not HardProtect.Enabled or not HardProtect.HooksInstalled then setHardProtection(true) end

    pcall(function() Workspace.FallenPartsDestroyHeight = -math.huge end)
    pcall(function()
        if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
        if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
    end)
    pcall(function()
        hum.BreakJointsOnDeath = false
        hum.RequiresNeck = false
    end)
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
    end)

    if hum.PlatformStand then pcall(function() hum.PlatformStand = false end) end

    pcall(function()
        local s = hum:GetState()
        if s == Enum.HumanoidStateType.Dead or s == Enum.HumanoidStateType.Freefall
           or s == Enum.HumanoidStateType.Physics or s == Enum.HumanoidStateType.FallingDown
           or s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.PlatformStanding then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)

    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root.Anchored then pcall(function() root.Anchored = false end) end
end

local function enforceFallProtection()
    if not Config.AntiFallAll then return end
    if State.ManualReset then return end
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end

    if not HardProtect.HooksInstalled then installHardProtection() end

    pcall(function()
        if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
        if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
    end)
    pcall(function()
        hum.BreakJointsOnDeath = false
        hum.RequiresNeck = false
    end)
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
    end)
    pcall(function()
        local s = hum:GetState()
        if s == Enum.HumanoidStateType.Dead then hum:ChangeState(Enum.HumanoidStateType.Running) end
    end)

    if hum.PlatformStand and not State.Teleporting then pcall(function() hum.PlatformStand = false end) end

    if hum.Sit and not hum.SeatPart and hum:GetState() ~= Enum.HumanoidStateType.Seated then
        pcall(function() hum.Sit = false end)
    end

    pcall(function()
        local s = hum:GetState()
        if s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll
           or s == Enum.HumanoidStateType.PlatformStanding then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)

    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root.Anchored then pcall(function() root.Anchored = false end) end
    if root and not State.Teleporting and not isSeated(hum) and not Config.FlyEnabled then
        local v = root.Velocity
        if v.Y < -50 then root.Velocity = Vector3.new(v.X, -50, v.Z) end
    end
end

-- ============================================================
-- FLY
-- ============================================================
local FlyKeys = {W=false, A=false, S=false, D=false, Space=false, Shift=false}

local function stopFly()
    if State.FlyConnection then pcall(function() State.FlyConnection:Disconnect() end); State.FlyConnection = nil end
    if State.FlyBodyVelocity then pcall(function() State.FlyBodyVelocity:Destroy() end); State.FlyBodyVelocity = nil end
    if State.FlyBodyGyro then pcall(function() State.FlyBodyGyro:Destroy() end); State.FlyBodyGyro = nil end

    pcall(function() Workspace.FallenPartsDestroyHeight = State.OriginalFallenDestroyHeight end)

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
            end)
        end
    end
end

local function startFly()
    stopFly()
    local char = LocalPlayer.Character; if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end

    enforceFlyProtection()

    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlyBodyVelocity"; bv.Parent = root
    bv.MaxForce = Vector3.new(1e5,1e5,1e5); bv.Velocity = Vector3.zero

    local bg = Instance.new("BodyGyro")
    bg.Name = "FlyBodyGyro"; bg.Parent = root
    bg.MaxTorque = Vector3.new(1e5,1e5,1e5); bg.P = 10000; bg.D = 500
    bg.CFrame = root.CFrame

    State.FlyBodyVelocity = bv
    State.FlyBodyGyro = bg

    State.FlyConnection = RunService.RenderStepped:Connect(function()
        if not Config.FlyEnabled then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root or not root.Parent then return end

        enforceFlyProtection()

        local cam = Workspace.CurrentCamera; if not cam then return end
        local moveDir = Vector3.zero
        if FlyKeys.W then moveDir += cam.CFrame.LookVector end
        if FlyKeys.S then moveDir -= cam.CFrame.LookVector end
        if FlyKeys.A then moveDir -= cam.CFrame.RightVector end
        if FlyKeys.D then moveDir += cam.CFrame.RightVector end
        if FlyKeys.Space then moveDir += Vector3.new(0,1,0) end
        if FlyKeys.Shift then moveDir -= Vector3.new(0,1,0) end
        if moveDir.Magnitude > 0 then moveDir = moveDir.Unit * Config.FlySpeed end

        bv.Velocity = moveDir
        bg.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)

        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
            if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
            if hum:GetState() ~= Enum.HumanoidStateType.Running then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
            end
        end
    end)
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.W then FlyKeys.W = true end
    if input.KeyCode == Enum.KeyCode.A then FlyKeys.A = true end
    if input.KeyCode == Enum.KeyCode.S then FlyKeys.S = true end
    if input.KeyCode == Enum.KeyCode.D then FlyKeys.D = true end
    if input.KeyCode == Enum.KeyCode.Space then FlyKeys.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then FlyKeys.Shift = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then FlyKeys.W = false end
    if input.KeyCode == Enum.KeyCode.A then FlyKeys.A = false end
    if input.KeyCode == Enum.KeyCode.S then FlyKeys.S = false end
    if input.KeyCode == Enum.KeyCode.D then FlyKeys.D = false end
    if input.KeyCode == Enum.KeyCode.Space then FlyKeys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then FlyKeys.Shift = false end
end)

-- ============================================================
-- ANTI 267 / ANTI-KICK
-- ============================================================
local function installAnti267Hooks()
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or not mt.__namecall then return end
        setreadonly(mt, false)
        local oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if not checkcaller() then
                if method == "Kick" then return nil end
                if method == "FireServer" or method == "InvokeServer" then
                    local name = tostring(self):lower()
                    if name:find("kick") or name:find("ban") or name:find("anticheat")
                       or name:find("detect") or name:find("flag") then return nil end
                end
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
end

local Hooks = {}
local function toggleBestAntiKick(state)
    pcall(function()
        if hookfunction then
            if state then
                if not Hooks.OldShutdown then Hooks.OldShutdown = game.Shutdown end
                hookfunction(game.Shutdown, newcclosure(function(...) return nil end))
                if not Hooks.OldClearAll then Hooks.OldClearAll = Players.ClearAllChildren end
                hookfunction(Players.ClearAllChildren, newcclosure(function(...) return nil end))
            elseif Hooks.OldShutdown then
                hookfunction(game.Shutdown, Hooks.OldShutdown)
                if Hooks.OldClearAll then hookfunction(Players.ClearAllChildren, Hooks.OldClearAll) end
            end
        end
    end)
end

local function setBestBestAntiKick(state)
    toggleBestAntiKick(state)
    if state then installAnti267Hooks() end
end

-- ============================================================
-- ANTI INPUT
-- ============================================================
local AntiInput = {
    Enabled = false, OldNewIndex = nil, OldPivotTo = nil,
    OldSetPrimaryPartCFrame = nil, Hooked = false,
}

local function installAntiInputHooks()
    if AntiInput.Hooked then return end

    pcall(function()
        local mt = getrawmetatable(game)
        if mt and not AntiInput.OldNewIndex then
            setreadonly(mt, false)
            AntiInput.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if AntiInput.Enabled and not checkcaller() then
                    if key == "CFrame" and self:IsA("BasePart")
                       and self.Name == "HumanoidRootPart"
                       and self.Parent == LocalPlayer.Character then
                        if State.ManualReset or State.Teleporting then
                            return AntiInput.OldNewIndex(self, key, value)
                        end
                        local hum = self.Parent:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health <= 0 then
                            return AntiInput.OldNewIndex(self, key, value)
                        end
                        if typeof(value) == "CFrame" then
                            local dist = (value.Position - self.Position).Magnitude
                            if dist > Config.AntiInputMaxDistance then return end
                        end
                    end
                end
                return AntiInput.OldNewIndex(self, key, value)
            end)
            setreadonly(mt, true)
        end
    end)

    pcall(function()
        local char = LocalPlayer.Character
        if hookfunction and char and char.PivotTo then
            AntiInput.OldPivotTo = char.PivotTo
            hookfunction(char.PivotTo, newcclosure(function(self, cframe)
                if AntiInput.Enabled and self == LocalPlayer.Character and not checkcaller() then
                    if State.ManualReset or State.Teleporting then return AntiInput.OldPivotTo(self, cframe) end
                    local hum = self:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health <= 0 then return AntiInput.OldPivotTo(self, cframe) end
                    local root = getRoot(self)
                    if root and typeof(cframe) == "CFrame" then
                        local dist = (cframe.Position - root.Position).Magnitude
                        if dist > Config.AntiInputMaxDistance then return end
                    end
                end
                return AntiInput.OldPivotTo(self, cframe)
            end))
        end
    end)

    pcall(function()
        local char = LocalPlayer.Character
        if hookfunction and char and char.SetPrimaryPartCFrame then
            AntiInput.OldSetPrimaryPartCFrame = char.SetPrimaryPartCFrame
            hookfunction(char.SetPrimaryPartCFrame, newcclosure(function(self, cframe)
                if AntiInput.Enabled and self == LocalPlayer.Character and not checkcaller() then
                    if State.ManualReset or State.Teleporting then return AntiInput.OldSetPrimaryPartCFrame(self, cframe) end
                    local hum = self:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health <= 0 then return AntiInput.OldSetPrimaryPartCFrame(self, cframe) end
                    local root = getRoot(self)
                    if root and typeof(cframe) == "CFrame" then
                        local dist = (cframe.Position - root.Position).Magnitude
                        if dist > Config.AntiInputMaxDistance then return end
                    end
                end
                return AntiInput.OldSetPrimaryPartCFrame(self, cframe)
            end))
        end
    end)

    AntiInput.Hooked = true
end

local function setAntiInput(state)
    AntiInput.Enabled = state
    if state then
        installAntiInputHooks()
        local char = LocalPlayer.Character
        if char then
            local root = getRoot(char)
            if root then State.LastSafePosition = root.Position end
        end
    else
        State.LastSafePosition = nil
    end
end

RunService.Heartbeat:Connect(function()
    if not AntiInput.Enabled then return end
    local char = LocalPlayer.Character; if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root or not root.Parent then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return end

    if tick() < State.SpawnGraceUntil then State.LastSafePosition = root.Position; return end
    if State.Teleporting or State.ManualReset then State.LastSafePosition = root.Position; return end

    if State.LastSafePosition then
        local currentPos = root.Position
        local distance = (currentPos - State.LastSafePosition).Magnitude
        if distance > (Config.AntiInputMaxDistance * 1.5) then
            pcall(function() root.CFrame = CFrame.new(State.LastSafePosition) end)
            return
        end
    end
    State.LastSafePosition = root.Position
end)

-- ============================================================
-- GOTO INSTANTANEO
-- ============================================================
local function instantGoto(targetRoot)
    if not targetRoot or not targetRoot.Parent then return false, "Alvo invalido" end
    local char = LocalPlayer.Character; if not char then return false, "Personagem nao encontrado" end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false, "Root/Humanoid nao encontrado" end

    local wasAntiFall = Config.AntiFallAll
    Config.AntiFallAll = true
    State.Teleporting = true
    State.SpawnGraceUntil = tick() + 4

    if not HardProtect.Enabled then setHardProtection(true) end

    pcall(function()
        hum.MaxHealth = 1e9
        hum.Health = 1e9
        hum.BreakJointsOnDeath = false
        hum.RequiresNeck = false
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
    end)

    local targetPos = targetRoot.Position + Vector3.new(0,10,0)
    root.CFrame = CFrame.new(targetPos, root.CFrame.LookVector)
    root.Velocity = Vector3.new(0,0,0)
    State.LastSafePosition = targetPos

    task.delay(0.5, function() State.Teleporting = false end)
    task.delay(15, function() if not wasAntiFall then Config.AntiFallAll = false end end)

    return true, "Goto instantaneo (+10 studs no ar)"
end

-- ============================================================
-- SAFE TELEPORT
-- ============================================================
local Teleport = { Active = false, Connection = nil }

local function stopTeleport()
    Teleport.Active = false
    State.Teleporting = false
    if Teleport.Connection then pcall(function() Teleport.Connection:Disconnect() end); Teleport.Connection = nil end
end

local function safeTeleport(targetCFrame, speed, trackFn)
    if not targetCFrame then return false end
    speed = speed or Config.TeleportSpeed or 350
    local char = LocalPlayer.Character; if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end

    local startPos = root.Position
    local goalPos = targetCFrame.Position
    local totalDist = (goalPos - startPos).Magnitude
    if totalDist < 1 then return true end

    local effectiveSpeed = speed
    if totalDist > 200 then effectiveSpeed = math.min(speed * 2, 900) end
    if totalDist > 500 then effectiveSpeed = math.min(speed * 3, 1400) end
    if totalDist > 1000 then effectiveSpeed = math.min(speed * 4, 2000) end
    if totalDist > 3000 then effectiveSpeed = math.min(speed * 5, 2500) end

    stopTeleport()

    local wasAntiFall = Config.AntiFallAll
    Config.AntiFallAll = true
    State.Teleporting = true
    Teleport.Active = true

    if not HardProtect.Enabled then setHardProtection(true) end

    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end)

    local elapsed = 0
    local duration = math.max(totalDist / effectiveSpeed, 0.1)
    local lastHealthRestore = 0
    local lastGoalUpdate = 0

    Teleport.Connection = RunService.Heartbeat:Connect(function(dt)
        pcall(function()
            if not Teleport.Active then return end
            if not root or not root.Parent or not hum or not hum.Parent then stopTeleport(); return end

            elapsed = elapsed + dt
            if trackFn and elapsed - lastGoalUpdate > 0.05 then
                lastGoalUpdate = elapsed
                local newCF = trackFn()
                if newCF then goalPos = newCF.Position end
            end

            local currentDist = (goalPos - root.Position).Magnitude
            local remaining = math.max(duration - elapsed, 0.05)
            local adjustedSpeed = math.max(currentDist / remaining, effectiveSpeed * 0.5)
            local step = adjustedSpeed * dt

            if currentDist <= step then
                root.CFrame = CFrame.new(goalPos, root.CFrame.LookVector)
                root.Velocity = Vector3.new(0,0,0)
                State.LastSafePosition = goalPos
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
                stopTeleport()
                task.delay(30, function() if not wasAntiFall then Config.AntiFallAll = false end end)
                return
            end

            local dir = (goalPos - root.Position).Unit
            local newPos = root.Position + dir * step
            root.CFrame = CFrame.new(newPos, root.CFrame.LookVector)
            root.Velocity = Vector3.new(0,0,0)
            State.LastSafePosition = newPos

            pcall(function()
                local s = hum:GetState()
                if s == Enum.HumanoidStateType.Freefall or s == Enum.HumanoidStateType.Physics
                   or s == Enum.HumanoidStateType.Jumping then
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end
            end)

            if elapsed - lastHealthRestore > 0.1 then
                lastHealthRestore = elapsed
                pcall(function()
                    if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
                    if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
                end)
            end
        end)
    end)

    task.delay(60, function()
        if Teleport.Active then
            stopTeleport()
            if not wasAntiFall then Config.AntiFallAll = false end
        end
    end)
    return true
end

-- ============================================================
-- CHARACTER ADDED
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
    State.LastSafePosition = nil
    State.Teleporting = false
    State.ManualReset = false
    State.SpawnGraceUntil = tick() + 2.5

    task.wait(0.5)

    local root = newChar:FindFirstChild("HumanoidRootPart")
    if root then State.LastSafePosition = root.Position end

    HardProtect.HooksInstalled = false
    HardProtect.OldTakeDamage = nil
    HardProtect.OldChangeState = nil
    HardProtect.OldBreakJoints = nil
    for _, c in ipairs(HardProtect.Connections) do pcall(function() c:Disconnect() end) end
    HardProtect.Connections = {}

    if HardProtect.Enabled or Config.AntiFallAll or Config.FlyEnabled then
        setHardProtection(true)
    end

    AntiInput.Hooked = false
    if AntiInput.Enabled then installAntiInputHooks() end

    if Config.AntiFallAll then
        local hum = newChar:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.MaxHealth = 1e9; hum.Health = 1e9
                hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
            end)
        end
    end

    if Config.FlyEnabled then
        task.wait(0.2)
        setHardProtection(true)
        enforceFlyProtection()
        startFly()
    end
end)

-- ============================================================
-- AIMBOT
-- ============================================================
local function updateAimbot()
    if not Config.AimbotPlayers and not Config.AimbotAnimals then
        State.LockedTarget = nil; return
    end
    local isAiming = (Config.AimMode == "Auto-Lock") or (Config.AimMode == "Hold" and State.AimHeld)
    if not isAiming then State.LockedTarget = nil; return end

    Camera = Workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not char or not Camera then State.LockedTarget = nil; return end
    local myRoot = getRoot(char)
    if not myRoot then State.LockedTarget = nil; return end

    local localTeam = getTeamType(LocalPlayer)
    local bestModel, bestRoot, bestDist = nil, nil, Config.MaxDistance

    if Config.AimbotPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and isAlive(p.Character) then
                local teamType = getTeamType(p)
                local skip = false
                if teamType == "Neutral" then skip = true end

                if not skip then
                    if Config.MyTeam == "Cowboy" then
                        if teamType ~= "Cowboy" then skip = true end
                    elseif Config.MyTeam == "Outlaw" then
                        if teamType ~= "Outlaw" then skip = true end
                    else
                        if Config.TeamCheck and localTeam ~= "Neutral" and teamType == localTeam then
                            skip = true
                        end
                    end
                end

                if not skip then
                    local r = getRoot(p.Character)
                    if r then
                        local d = (myRoot.Position - r.Position).Magnitude
                        if d < bestDist then
                            bestDist = d; bestModel = p.Character; bestRoot = r
                        end
                    end
                end
            end
        end
    end

    if Config.AimbotAnimals then
        local function checkAnimal(a)
            if not isAlive(a) then return end
            if not isAnimalName(a.Name) then return end
            if Config.AimbotSpecificAnimal ~= "All" and not string.find(a.Name, Config.AimbotSpecificAnimal) then return end
            local r = getRoot(a); if not r then return end
            local d = (myRoot.Position - r.Position).Magnitude
            if d < bestDist then bestDist = d; bestModel = a; bestRoot = r end
        end

        local animalsFolder = Workspace:FindFirstChild("Animals")
        if animalsFolder then
            for _, a in ipairs(animalsFolder:GetDescendants()) do
                if a:IsA("Model") then pcall(checkAnimal, a) end
            end
        end
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= char and Players:GetPlayerFromCharacter(obj) == nil then
                pcall(checkAnimal, obj)
            end
        end
    end

    State.LockedTarget = bestModel

    if bestModel and bestRoot then
        local targetPart = bestModel:FindFirstChild(Config.TargetPart) or bestRoot
        if targetPart and Camera then
            local desired = CFrame.new(Camera.CFrame.Position, targetPart.Position)
            if Config.Smoothness >= 0.99 then
                Camera.CFrame = desired
            else
                Camera.CFrame = Camera.CFrame:Lerp(desired, Config.Smoothness)
            end
        end
    end
end

-- ============================================================
-- ESP
-- ============================================================
local translations = {
    Wolf="Lobo", Coyote="Coiote", Bison="Bisao", Bear="Urso", GrizzlyBear="Urso Pardo",
    BlackBear="Urso Negro", Deer="Cervo", Fox="Raposa", Moose="Alce", Boar="Javali",
    Rabbit="Coelho", Horse="Cavalo"
}

local function formatAnimalName(name)
    local isLeg = string.find(name, "Legendary") or string.find(name, "Lendario") or string.find(name, "Lendário")
    local base = string.gsub(name, "Legendary", ""):gsub("Lendario", ""):gsub("Lendário", ""):gsub("Rare", "")
    local display = translations[base] or base
    if isLeg then return "LENDARIO " .. display
    elseif string.find(name, "Rare") then return "[Raro] " .. display
    else return "[Comum] " .. display end
end

local function clearAllESP()
    for key, data in pairs(State.ESPCache) do
        if data.HL and data.HL.Parent then data.HL:Destroy() end
        if data.GUI and data.GUI.Parent then data.GUI:Destroy() end
        State.ESPCache[key] = nil
    end
end

local function updateESPForModel(model, text, color, activeKeys)
    local root = getRoot(model); if not root then return end
    local key = model:GetDebugId()
    activeKeys[key] = true

    if not State.ESPCache[key] then
        local hl = Instance.new("Highlight")
        hl.FillColor = color; hl.OutlineColor = color
        hl.FillTransparency = 0.65; hl.OutlineTransparency = 0.1
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = model

        local bg = Instance.new("BillboardGui")
        bg.Size = UDim2.new(0,220,0,50)
        bg.StudsOffset = Vector3.new(0,3.2,0)
        bg.AlwaysOnTop = true; bg.Parent = model

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1,0,1,0); txt.BackgroundTransparency = 1
        txt.TextColor3 = color; txt.TextStrokeTransparency = 0.3
        txt.TextStrokeColor3 = Color3.new(0,0,0)
        txt.Font = Enum.Font.GothamBold; txt.TextSize = 14
        txt.Text = text; txt.Parent = bg

        State.ESPCache[key] = { HL = hl, GUI = bg, Text = txt }
    else
        State.ESPCache[key].Text.Text = text
        State.ESPCache[key].HL.FillColor = color
        State.ESPCache[key].HL.OutlineColor = color
        State.ESPCache[key].Text.TextColor3 = color
    end
end

local function updateESP()
    Camera = Workspace.CurrentCamera
    local myRoot = getRoot(LocalPlayer.Character); if not myRoot then return end
    local activeKeys = {}

    if Config.ESPPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and isAlive(p.Character) then
                local root = getRoot(p.Character)
                if root then
                    local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                    if dist <= Config.ESPMaxDistance then
                        local teamName = "Civilian"
                        local color = Config.ESPColorNeutral
                        local teamType = getTeamType(p)
                        if teamType == "Cowboy" then color = Config.ESPColorCowboy; teamName = "Cowboy"
                        elseif teamType == "Outlaw" then color = Config.ESPColorOutlaw; teamName = "Outlaw" end
                        updateESPForModel(p.Character, string.format("%s\n[%s] - %dm", p.Name, teamName, dist), color, activeKeys)
                    end
                end
            end
        end
    end

    if Config.ESPAnimals then
        local function processAnimal(a)
            if not isAlive(a) then return end
            if Config.ESPSpecificAnimal ~= "All" and not string.find(a.Name, Config.ESPSpecificAnimal) then return end
            local root = getRoot(a); if not root then return end
            local dist = math.floor((myRoot.Position - root.Position).Magnitude)
            if dist <= Config.ESPMaxDistance then
                local isLeg = string.find(a.Name, "Legendary") or string.find(a.Name, "Lendario")
                local color = isLeg and Config.ESPColorLegendary or Config.ESPColorAnimal
                updateESPForModel(a, formatAnimalName(a.Name).." ("..dist.."m)", color, activeKeys)
            end
        end

        local animalsFolder = Workspace:FindFirstChild("Animals")
        if animalsFolder then
            for _, a in ipairs(animalsFolder:GetDescendants()) do
                if a:IsA("Model") then processAnimal(a) end
            end
        end
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                local n = obj.Name
                if string.find(n, "Wolf") or string.find(n, "Coyote") or string.find(n, "Bison") or
                   string.find(n, "Bear") or string.find(n, "Deer") or string.find(n, "Fox") or
                   string.find(n, "Moose") or string.find(n, "Boar") or string.find(n, "Rabbit") or
                   string.find(n, "Legendary") or string.find(n, "Rare") then
                    processAnimal(obj)
                end
            end
        end
    end

    if Config.ESPHorses then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if isHorseModel(obj) and isAlive(obj) then
                local root = getRoot(obj)
                if root then
                    local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                    if dist <= Config.ESPMaxDistance then
                        updateESPForModel(obj, "Cavalo ("..dist.."m)", Config.ESPColorHorse, activeKeys)
                    end
                end
            end
        end
    end

    if Config.ESPChests then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart")) and not obj:IsDescendantOf(LocalPlayer.Character) then
                local n = obj.Name:lower()
                if n:find("chest") or n:find("crate") or n:find("baú") or n:find("bau") or n:find("loot") or n:find("box") or n:find("supply") then
                    local root = getRoot(obj) or (obj:IsA("BasePart") and obj)
                    if root and root.Position then
                        local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                        if dist <= Config.ESPMaxDistance then
                            updateESPForModel(obj, "BAU ("..dist.."m)", Config.ESPColorChest, activeKeys)
                        end
                    end
                end
            end
        end
    end

    for key, data in pairs(State.ESPCache) do
        if not activeKeys[key] then
            if data.HL and data.HL.Parent then data.HL:Destroy() end
            if data.GUI and data.GUI.Parent then data.GUI:Destroy() end
            State.ESPCache[key] = nil
        end
    end
end

-- ============================================================
-- TP ANIMAL
-- ============================================================
local function getAnimalRarity(name)
    name = name:lower()
    if name:find("legendary") or name:find("lendario") or name:find("lendário") then return "Legendary"
    elseif name:find("rare") or name:find("raro") then return "Rare"
    else return "Comum" end
end

local function teleportToNearestAnimalByRarity(rarity)
    local ok, err = pcall(function()
        local char = LocalPlayer.Character
        if not char then Fluent:Notify({Title="TP Animal", Content="Personagem nao encontrado!", Duration=3}); return end
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if not myRoot then Fluent:Notify({Title="TP Animal", Content="Root nao encontrado!", Duration=3}); return end

        local closest, shortest = nil, math.huge
        local checkedCount, animalCount = 0, 0

        local function checkAnimal(model)
            if not model or not model.Parent then return end
            checkedCount = checkedCount + 1
            local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if not root or not root.Parent then return end
            if not isAnimalName(model.Name) then return end
            animalCount = animalCount + 1
            if rarity ~= "All" and getAnimalRarity(model.Name) ~= rarity then return end
            local dist = (myRoot.Position - root.Position).Magnitude
            if dist < shortest then shortest = dist; closest = root end
        end

        local animalsFolder = Workspace:FindFirstChild("Animals")
        if animalsFolder then
            for _, a in ipairs(animalsFolder:GetDescendants()) do
                if a:IsA("Model") then pcall(checkAnimal, a) end
            end
        end
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character then pcall(checkAnimal, obj) end
        end
        if not closest then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and obj ~= LocalPlayer.Character then pcall(checkAnimal, obj) end
            end
        end

        if closest and closest.Parent then
            safeTeleport(closest.CFrame + Vector3.new(0,5,0), Config.TeleportSpeed, function()
                if closest and closest.Parent then return closest.CFrame + Vector3.new(0,5,0) end
                return nil
            end)
            Fluent:Notify({Title="TP Animal", Content="Teleportando... ("..math.floor(shortest).."m) - "..animalCount.." animais", Duration=4})
        else
            Fluent:Notify({Title="TP Animal", Content="Nenhum animal encontrado (checados: "..checkedCount..")", Duration=4})
        end
    end)
    if not ok then Fluent:Notify({Title="TP Animal ERRO", Content=tostring(err):sub(1,100), Duration=6}) end
end

-- ============================================================
-- WALKFLING
-- ============================================================
local function startWalkFling()
    State.WalkFlinging = false
    task.wait()
    State.WalkFlinging = true
    Config.Noclip = true
    task.spawn(function()
        while State.WalkFlinging do
            RunService.Heartbeat:Wait()
            local char = LocalPlayer.Character
            local root = getRoot(char)
            if not (char and root) then continue end
            local vel = root.Velocity
            root.Velocity = vel * 10000 + Vector3.new(0,10000,0)
            RunService.RenderStepped:Wait()
            if char and root and root.Parent then root.Velocity = vel end
            RunService.Stepped:Wait()
            if char and root and root.Parent then root.Velocity = vel + Vector3.new(0,0.1,0) end
        end
    end)
end

local function stopWalkFling()
    State.WalkFlinging = false
    Config.Noclip = false
end

-- ============================================================
-- DAY / NIGHT + FULLBRIGHT
-- ============================================================
local function setForceTime(mode)
    if State.DayNightConnection then State.DayNightConnection:Disconnect(); State.DayNightConnection = nil end
    Config.ForceDay = (mode == "day")
    Config.ForceNight = (mode == "night")
    if mode == "day" then
        State.DayNightConnection = RunService.RenderStepped:Connect(function() Lighting.ClockTime = 14 end)
    elseif mode == "night" then
        State.DayNightConnection = RunService.RenderStepped:Connect(function() Lighting.ClockTime = 0 end)
    end
end

local function setFullbright(state)
    if State.FullbrightConnection then State.FullbrightConnection:Disconnect(); State.FullbrightConnection = nil end
    State.Fullbright = state
    if state then
        State.FullbrightConnection = RunService.RenderStepped:Connect(function()
            Lighting.Brightness = 3
            Lighting.Ambient = Color3.fromRGB(180,180,180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180)
            Lighting.FogEnd = 1000000
            Lighting.FogStart = 0
            Lighting.GlobalShadows = false
            Lighting.ClockTime = 14
        end)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70,70,70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
        Lighting.FogEnd = 1000
        Lighting.GlobalShadows = true
    end
end

-- ============================================================
-- XRAY
-- ============================================================
local function clearXrayPlayerHighlights()
    for _, hl in pairs(State.XrayPlayerHighlights) do
        if hl and hl.Parent then hl:Destroy() end
    end
    State.XrayPlayerHighlights = {}
end

local function setXray(state)
    State.Xray = state
    for _, part in ipairs(Workspace:GetDescendants()) do
        if part:IsA("BasePart") and not part.Parent:FindFirstChildOfClass("Humanoid") then
            part.LocalTransparencyModifier = state and 0.75 or 0
        end
    end
    clearXrayPlayerHighlights()
    if state then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(255,40,40)
                hl.OutlineColor = Color3.fromRGB(255,0,0)
                hl.FillTransparency = 0.55; hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = plr.Character
                State.XrayPlayerHighlights[plr] = hl
            end
        end
    end
end

Players.PlayerAdded:Connect(function(plr)
    if State.Xray then
        plr.CharacterAdded:Connect(function(char)
            task.wait(0.5)
            if State.Xray and char then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(255,40,40)
                hl.OutlineColor = Color3.fromRGB(255,0,0)
                hl.FillTransparency = 0.55; hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = char
                State.XrayPlayerHighlights[plr] = hl
            end
        end)
    end
end)

-- ============================================================
-- LOOPS PRINCIPAIS
-- ============================================================
RunService.Stepped:Connect(function()
    pcall(function()
        enforceFallProtection()
        if Config.FlyEnabled then enforceFlyProtection() end
    end)
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
        Camera = Workspace.CurrentCamera
        if Camera and Config.CameraFOV then Camera.FieldOfView = Config.CameraFOV end
        if State.FOVCircle and Camera then
            State.FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            State.FOVCircle.Radius = Config.FOV
            State.FOVCircle.Visible = Config.AimbotPlayers or Config.AimbotAnimals
        end
        updateAimbot()
        updateESP()
        enforceFallProtection()
        if Config.FlyEnabled then enforceFlyProtection() end
    end)
end)

RunService.Heartbeat:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character; if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = getRoot(char)

        if hum and Config.SpeedEnabled then hum.WalkSpeed = Config.SpeedValue end
        if hum and Config.JumpEnabled then hum.UseJumpPower = true; hum.JumpPower = Config.JumpValue end

        if Config.Noclip or State.WalkFlinging then
            if not isNearSeat(char) then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            else
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.CanCollide = true end
                end
            end
        end

        enforceFallProtection()
        if Config.FlyEnabled then enforceFlyProtection() end
    end)
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.E then State.AimHeld = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.E then State.AimHeld = false end
end)

-- ============================================================
-- JANELA FLUENT
-- ============================================================
local Window = Fluent:CreateWindow({
    Title = "Choco Hub",
    SubTitle = "Westbound",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tabs = {
    Combat    = Window:AddTab({ Title = "Combat",    Icon = "swords" }),
    ESP       = Window:AddTab({ Title = "ESP",       Icon = "eye" }),
    Player    = Window:AddTab({ Title = "Player",    Icon = "user" }),
    Client    = Window:AddTab({ Title = "Client",    Icon = "settings" }),
    Commands  = Window:AddTab({ Title = "Comandos",  Icon = "terminal" }),
    AntiKicks = Window:AddTab({ Title = "Anti Kicks", Icon = "shield" }),
}
Window:SelectTab(1)

-- ============================================================
-- ABA COMBAT
-- ============================================================
local CombatTab = Tabs.Combat
CombatTab:AddSection({ Title = "Aimbot" })

CombatTab:AddToggle("AimbotPlayers", {
    Title = "Aimbot Jogadores", Default = false,
    Callback = function(v) Config.AimbotPlayers = v end
})
CombatTab:AddToggle("AimbotAnimals", {
    Title = "Aimbot Animais", Default = false,
    Callback = function(v) Config.AimbotAnimals = v end
})
CombatTab:AddToggle("TeamCheck", {
    Title = "Team Check", Default = true,
    Callback = function(v) Config.TeamCheck = v end
})
CombatTab:AddDropdown("MyTeam", {
    Title = "Meu Time (Alvo)",
    Values = { "Auto", "Cowboy", "Outlaw" },
    Default = 1, Multi = false,
    Callback = function(v) Config.MyTeam = v end
})
CombatTab:AddDropdown("AimbotAnimalFilter", {
    Title = "Filtro Animal",
    Values = { "All","Legendary","Rare","Wolf","Coyote","Bison","Bear","GrizzlyBear","BlackBear","Deer","Fox","Moose","Boar","Rabbit" },
    Default = 1, Multi = false,
    Callback = function(v) Config.AimbotSpecificAnimal = v end
})
CombatTab:AddDropdown("AimMode", {
    Title = "Modo de Mira",
    Values = { "Auto-Lock", "Hold" },
    Default = 1, Multi = false,
    Callback = function(v) Config.AimMode = v end
})
CombatTab:AddSlider("AimbotFOV", {
    Title = "FOV", Default = 350, Min = 20, Max = 800, Rounding = 0,
    Callback = function(v) Config.FOV = v end
})
CombatTab:AddSlider("AimbotSmooth", {
    Title = "Suavizacao", Default = 1, Min = 0.05, Max = 1, Rounding = 2,
    Callback = function(v) Config.Smoothness = v end
})
CombatTab:AddSlider("AimbotDistance", {
    Title = "Distancia Max", Default = 300, Min = 50, Max = 2000, Rounding = 0,
    Callback = function(v) Config.MaxDistance = v end
})

CombatTab:AddSection({ Title = "Wallbang" })
CombatTab:AddToggle("Wallbang", {
    Title = "Atirar Atraves das Paredes", Default = false,
    Callback = function(v) setWallbang(v) end
})

-- ============================================================
-- ABA ESP
-- ============================================================
local ESPTab = Tabs.ESP
ESPTab:AddSection({ Title = "Entidades" })

ESPTab:AddDropdown("ESPAnimalFilter", {
    Title = "Filtro Animal",
    Values = { "All","Legendary","Rare","Wolf","Coyote","Bison","Bear","GrizzlyBear","BlackBear","Deer","Fox","Moose","Boar","Rabbit" },
    Default = 1, Multi = false,
    Callback = function(v) Config.ESPSpecificAnimal = v end
})
ESPTab:AddToggle("ESPAnimals", {
    Title = "ESP Animais", Default = false,
    Callback = function(v)
        Config.ESPAnimals = v
        if not v then task.defer(updateESP) end
    end
})
ESPTab:AddToggle("ESPHorses", {
    Title = "ESP Cavalos", Default = false,
    Callback = function(v) Config.ESPHorses = v end
})
ESPTab:AddToggle("ESPChests", {
    Title = "ESP Baus", Default = false,
    Callback = function(v) Config.ESPChests = v end
})
ESPTab:AddToggle("ESPPlayers", {
    Title = "ESP Jogadores", Default = false,
    Callback = function(v) Config.ESPPlayers = v end
})
ESPTab:AddSlider("ESPMaxDistance", {
    Title = "Distancia Max ESP", Default = 1200, Min = 100, Max = 5000, Rounding = 0,
    Callback = function(v) Config.ESPMaxDistance = v end
})
ESPTab:AddButton({
    Title = "Limpar ESP", Description = "Remove todos os highlights/billboards",
    Callback = function()
        clearAllESP()
        Fluent:Notify({ Title = "ESP", Content = "Cache limpo!", Duration = 3 })
    end
})

-- ============================================================
-- ABA PLAYER
-- ============================================================
local PlayerTab = Tabs.Player
PlayerTab:AddSection({ Title = "Movimento" })

PlayerTab:AddToggle("SpeedHack", {
    Title = "Speed Hack", Default = false,
    Callback = function(v) Config.SpeedEnabled = v end
})
PlayerTab:AddSlider("SpeedValue", {
    Title = "Velocidade", Default = 60, Min = 16, Max = 60, Rounding = 0,
    Callback = function(v) Config.SpeedValue = v end
})
PlayerTab:AddToggle("JumpPower", {
    Title = "Jump Power", Default = false,
    Callback = function(v) Config.JumpEnabled = v end
})
PlayerTab:AddSlider("JumpValue", {
    Title = "Altura do Pulo", Default = 120, Min = 50, Max = 500, Rounding = 0,
    Callback = function(v) Config.JumpValue = v end
})
PlayerTab:AddToggle("Fly", {
    Title = "Fly", Default = false,
    Callback = function(v)
        Config.FlyEnabled = v
        if v then
            setHardProtection(true)
            enforceFlyProtection()
            startFly()
            Fluent:Notify({ Title = "Fly", Content = "Protecao agressiva ativada! Imortal no Fly.", Duration = 4 })
        else
            stopFly()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                    hum.Health = hum.MaxHealth
                end
            end
        end
    end
})
PlayerTab:AddSlider("FlySpeed", {
    Title = "Velocidade do Fly", Default = 80, Min = 20, Max = 300, Rounding = 0,
    Callback = function(v) Config.FlySpeed = v end
})
PlayerTab:AddToggle("Noclip", {
    Title = "Noclip", Default = false,
    Callback = function(v) Config.Noclip = v end
})
PlayerTab:AddToggle("AntiFall", {
    Title = "Anti Fall", Default = false,
    Callback = function(v)
        Config.AntiFallAll = v
        if v then
            setHardProtection(true)
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.MaxHealth = 1e9; hum.Health = 1e9
                    hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                    hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
                end
            end
            Fluent:Notify({ Title = "Anti Fall", Content = "Ativado!", Duration = 3 })
        end
    end
})

PlayerTab:AddSection({ Title = "Cavalo" })
PlayerTab:AddButton({
    Title = "Montar no Meu Cavalo",
    Callback = function()
        local ok, msg = mountMyHorse()
        Fluent:Notify({ Title = "Cavalo", Content = msg, Duration = 6 })
    end
})
PlayerTab:AddButton({
    Title = "Desmontar",
    Callback = function()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.Sit = false
                State.HorseMounted = false
                State.FallbackMounted = false
                Fluent:Notify({ Title = "Cavalo", Content = "Desmontado!", Duration = 3 })
            end
        end
    end
})

PlayerTab:AddSection({ Title = "TP Animal" })
PlayerTab:AddDropdown("TPRarity", {
    Title = "Raridade",
    Values = { "All", "Legendary", "Rare", "Comum" },
    Default = 1, Multi = false,
    Callback = function(v) Config.AnimalTPRarity = v end
})
PlayerTab:AddButton({
    Title = "TP Animal",
    Callback = function() teleportToNearestAnimalByRarity(Config.AnimalTPRarity) end
})
PlayerTab:AddSlider("TPSpeed", {
    Title = "Velocidade do TP", Default = 350, Min = 100, Max = 800, Rounding = 0,
    Callback = function(v) Config.TeleportSpeed = v end
})
PlayerTab:AddButton({
    Title = "Parar TP",
    Callback = function()
        stopTeleport()
        Fluent:Notify({ Title = "TP", Content = "Parado!", Duration = 2 })
    end
})

-- ============================================================
-- ABA CLIENT
-- ============================================================
local ClientTab = Tabs.Client
ClientTab:AddSection({ Title = "Notificacoes" })

ClientTab:AddToggle("JoinLeaveNotify", {
    Title = "Notificacoes de Entrada/Saida", Default = false,
    Callback = function(v)
        Config.JoinLeaveNotify = v
        if v then
            ensureNotifyGui()
            Fluent:Notify({ Title = "Notificacoes", Content = "Mostrando jogadores que entram e saem.", Duration = 3 })
        end
    end
})

ClientTab:AddSection({ Title = "Tempo" })
ClientTab:AddToggle("ForceDay", {
    Title = "Day Time", Default = false,
    Callback = function(v) setForceTime(v and "day" or nil) end
})
ClientTab:AddToggle("ForceNight", {
    Title = "Night Time", Default = false,
    Callback = function(v) setForceTime(v and "night" or nil) end
})

ClientTab:AddSection({ Title = "Visual" })
ClientTab:AddSlider("CameraFOV", {
    Title = "FOV Camera", Default = 70, Min = 40, Max = 120, Rounding = 0,
    Callback = function(v)
        Config.CameraFOV = v
        if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = v end
    end
})
ClientTab:AddToggle("Fullbright", {
    Title = "Fullbright", Default = false,
    Callback = function(v) setFullbright(v) end
})
ClientTab:AddToggle("Xray", {
    Title = "Xray", Default = false,
    Callback = function(v) setXray(v) end
})
ClientTab:AddButton({
    Title = "Remove Fog",
    Callback = function()
        Lighting.FogEnd = 1000000
        Lighting.FogStart = 0
    end
})
ClientTab:AddButton({
    Title = "No Shadows",
    Callback = function() Lighting.GlobalShadows = false end
})

ClientTab:AddSection({ Title = "Performance" })
ClientTab:AddButton({
    Title = "FPS Boost",
    Callback = function()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
               or v:IsA("Smoke") or v:IsA("Fire") then
                v.Enabled = false
            end
            if v:IsA("Texture") or v:IsA("Decal") then v:Destroy() end
        end
        settings().Rendering.QualityLevel = 1
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1000000
        Fluent:Notify({ Title = "FPS Boost", Content = "Ativado!", Duration = 4 })
    end
})

-- ============================================================
-- ABA COMANDOS
-- ============================================================
local CmdTab = Tabs.Commands
CmdTab:AddSection({ Title = "Fling" })

CmdTab:AddToggle("WalkFling", {
    Title = "WalkFling", Default = false,
    Callback = function(v)
        if v then startWalkFling() else stopWalkFling() end
    end
})

CmdTab:AddSection({ Title = "Utilidades" })
CmdTab:AddButton({
    Title = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
})
CmdTab:AddButton({
    Title = "Server Hop",
    Callback = function()
        local ts = game:GetService("TeleportService")
        local hs = game:GetService("HttpService")
        local servers = {}
        local ok, req = pcall(function()
            return game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100")
        end)
        if not ok then return end
        local data = hs:JSONDecode(req)
        for _, v in pairs(data.data) do
            if v.playing < v.maxPlayers and v.id ~= game.JobId then
                table.insert(servers, v.id)
            end
        end
        if #servers > 0 then
            ts:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
        end
    end
})

CmdTab:AddSection({ Title = "Goto Instantaneo (+10 no ar)" })
CmdTab:AddButton({
    Title = "Goto Proximo",
    Callback = function()
        local char = LocalPlayer.Character; if not char then return end
        local myRoot = char:FindFirstChild("HumanoidRootPart"); if not myRoot then return end
        local closestPlayer, closestRoot, dist = nil, nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local r = p.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = (myRoot.Position - r.Position).Magnitude
                    if d < dist then closestPlayer = p; closestRoot = r; dist = d end
                end
            end
        end
        if closestRoot then
            local ok, msg = instantGoto(closestRoot)
            Fluent:Notify({ Title = "Goto", Content = msg.." ("..math.floor(dist).."m)", Duration = 3 })
        else
            Fluent:Notify({ Title = "Goto", Content = "Nenhum jogador proximo.", Duration = 3 })
        end
    end
})

local function getOtherPlayerList()
    local list = { "Nenhum" }
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.Name) end
    end
    return list
end

local GotoDropdown = CmdTab:AddDropdown("GotoTarget", {
    Title = "Jogador",
    Values = getOtherPlayerList(),
    Default = 1, Multi = false,
    Callback = function(v)
        if v and v ~= "Nenhum" then Config.GotoTarget = v else Config.GotoTarget = nil end
    end
})

Players.PlayerAdded:Connect(function()
    task.wait(0.3)
    pcall(function()
        if GotoDropdown and GotoDropdown.SetValues then
            GotoDropdown:SetValues(getOtherPlayerList())
        end
    end)
end)

Players.PlayerRemoving:Connect(function(leaving)
    task.wait(0.3)
    pcall(function()
        if GotoDropdown and GotoDropdown.SetValues then
            GotoDropdown:SetValues(getOtherPlayerList())
        end
    end)
    if Config.GotoTarget == leaving.Name then Config.GotoTarget = nil end
end)

CmdTab:AddButton({
    Title = "Atualizar Lista",
    Callback = function()
        pcall(function()
            if GotoDropdown and GotoDropdown.SetValues then
                GotoDropdown:SetValues(getOtherPlayerList())
            end
        end)
        Fluent:Notify({ Title = "Goto", Content = "Lista atualizada!", Duration = 2 })
    end
})

CmdTab:AddButton({
    Title = "Goto Selecionado",
    Callback = function()
        local targetName = Config.GotoTarget
        if not targetName then
            Fluent:Notify({ Title = "Goto", Content = "Selecione um jogador!", Duration = 3 }); return
        end
        local plr = Players:FindFirstChild(targetName)
        if plr and plr.Character then
            local r = plr.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local ok, msg = instantGoto(r)
                Fluent:Notify({ Title = "Goto", Content = msg.." -> "..targetName, Duration = 3 })
            else
                Fluent:Notify({ Title = "Goto", Content = "Alvo sem root!", Duration = 3 })
            end
        else
            Fluent:Notify({ Title = "Goto", Content = "Jogador nao encontrado!", Duration = 3 })
        end
    end
})

CmdTab:AddButton({
    Title = "Parar TP",
    Callback = function()
        stopTeleport()
        Fluent:Notify({ Title = "TP", Content = "Parado!", Duration = 2 })
    end
})

CmdTab:AddSection({ Title = "Extras" })
CmdTab:AddButton({
    Title = "Reset Character",
    Callback = function()
        State.ManualReset = true
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum.Health = 0 end) end
            if not hum or hum.Health > 0 then pcall(function() char:BreakJoints() end) end
        end
        Fluent:Notify({ Title = "Reset", Content = "Reset ativado.", Duration = 3 })
        task.delay(5, function() State.ManualReset = false end)
    end
})
CmdTab:AddButton({
    Title = "Infinite Jump",
    Callback = function()
        UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        Fluent:Notify({ Title = "Infinite Jump", Content = "Ativado!", Duration = 4 })
    end
})
CmdTab:AddButton({
    Title = "Copy JobId",
    Callback = function()
        if setclipboard then setclipboard(game.JobId) end
        Fluent:Notify({ Title = "JobId", Content = "Copiado!", Duration = 3 })
    end
})
CmdTab:AddButton({
    Title = "Copy PlaceId",
    Callback = function()
        if setclipboard then setclipboard(tostring(game.PlaceId)) end
        Fluent:Notify({ Title = "PlaceId", Content = "Copiado!", Duration = 3 })
    end
})

-- ============================================================
-- ABA ANTI KICKS
-- ============================================================
local AntiTab = Tabs.AntiKicks
AntiTab:AddSection({ Title = "Anti Kicks" })

AntiTab:AddToggle("BestAntiKick", {
    Title = "Best Anti-Kick", Default = false,
    Callback = function(v) toggleBestAntiKick(v) end
})
AntiTab:AddToggle("BestBestAntiKick", {
    Title = "Best Best Anti-Kick", Default = false,
    Callback = function(v)
        setBestBestAntiKick(v)
        if v then Fluent:Notify({ Title = "Best Best Anti-Kick", Content = "Ativado!", Duration = 4 }) end
    end
})

AntiTab:AddSection({ Title = "Anti Input" })
AntiTab:AddToggle("AntiInput", {
    Title = "Anti Input", Default = false,
    Callback = function(v)
        Config.AntiInput = v
        setAntiInput(v)
        if v then Fluent:Notify({ Title = "Anti Input", Content = "Modo Muralha ativado!", Duration = 4 }) end
    end
})
AntiTab:AddSlider("AntiInputDist", {
    Title = "Distancia Max", Default = 50, Min = 10, Max = 200, Rounding = 0,
    Callback = function(v) Config.AntiInputMaxDistance = v end
})

-- ============================================================
-- FOV CIRCLE (Drawing API)
-- ============================================================
pcall(function()
    local c = Drawing.new("Circle")
    c.Thickness = 2
    c.NumSides = 60
    c.Transparency = 0.6
    c.Filled = false
    c.Color = Color3.fromRGB(255,255,255)
    State.FOVCircle = c
end)
