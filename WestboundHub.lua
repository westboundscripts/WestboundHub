-- ============================================================
-- CHOCO HUB | Westbound — OBSIDIAN VERSION (FULL + FIX v10)
-- + Noclip otimizado
-- + Fly parado nao morre (jitter)
-- + Anti-267 reforcado (NetworkClient + Kick + Disconnect)
-- + Best Best Best Anti-Kick (tudo + Anti Input 1000)
-- + RightShift fecha o script e bloqueia Ctrl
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
-- OBSIDIAN UI LIBRARY
-- ============================================================
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

-- ============================================================
-- KEY SYSTEM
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
        if box.Text == VALID_KEY then entered = true; sg:Destroy()
        else status.Text = "Key incorreta!"; box.Text = "" end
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
    FOV = 350, MaxDistance = 500, Smoothness = 1,
    TeamCheck = true, MyTeam = "All",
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
    AntiFallAll = false, AntiInput = false, AntiInputMaxDistance = 1000,
    TeleportSpeed = 350, GotoTarget = nil,
    ForceDay = false, ForceNight = false,
    CameraFOV = 70, AnimalTPRarity = "Legendary",
    DesyncEnabled = false,
}

local State = {
    ScriptClosed = false,
    AimHeld = false, LockedTarget = nil, FOVCircle = nil,
    ESPCache = {}, WalkFlinging = false,
    Fullbright = false, Xray = false,
    DayNightConnection = nil, FullbrightConnection = nil,
    XrayPlayerHighlights = {}, Teleporting = false,
    LastSafePosition = nil, SpawnGraceUntil = 0,
    ManualReset = false, HorseMounted = false, FallbackMounted = false,
    FlyBodyVelocity = nil, FlyBodyGyro = nil, FlyConnection = nil,
    FlyGroundPart = nil, FlyDeathShieldConn = nil,
    OriginalFallenDestroyHeight = Workspace.FallenPartsDestroyHeight,
    NamecallHooked = false, WallbangInstalled = false,
    NotifyGui = nil, NotifyContainer = nil,
    DebugCaptureUntil = 0,
    -- Desync states
    DesyncConnection = nil,
    DesyncGhost = nil,
    DesyncServerCFrame = nil,
    DesyncVelY = 0,
    DesyncGrounded = false,
    DesyncOriginalMaxHealth = 100,
    DesyncHipOffset = nil,
    -- Noclip otimizado
    CharacterParts = {},
    OriginalCanCollide = {},
    NoclipApplied = false,
    -- Anti 267
    OldAnti267Namecall = nil,
    Anti267Hooked = false,
}

local safeTeleport
local stopTeleport
local safeGoto
local startDesync
local stopDesync
local destroyDesyncGhost
local installNamecallHook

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

local function isSeated(hum)
    if not hum then return false end
    if hum.SeatPart then return true end
    return hum:GetState() == Enum.HumanoidStateType.Seated
end

local function ensureCameraOnHumanoid(hum)
    if not hum then return end
    local cam = Workspace.CurrentCamera
    if cam and cam.CameraSubject ~= hum then
        pcall(function() cam.CameraSubject = hum end)
    end
end

-- ============================================================
-- NOCLIP OTIMIZADO (v10)
-- ============================================================
local function collectCharacterParts(char)
    State.CharacterParts = {}
    State.OriginalCanCollide = {}
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            table.insert(State.CharacterParts, d)
            State.OriginalCanCollide[d] = d.CanCollide
        end
    end
end

local function addCharacterPart(d)
    if d:IsA("BasePart") then
        table.insert(State.CharacterParts, d)
        State.OriginalCanCollide[d] = d.CanCollide
        if State.NoclipApplied then
            d.CanCollide = false
        end
    end
end

local function applyNoclipToCharacter(enabled)
    for _, part in ipairs(State.CharacterParts) do
        if part and part.Parent then
            if enabled then
                part.CanCollide = false
            else
                local orig = State.OriginalCanCollide[part]
                part.CanCollide = (orig == nil) and true or orig
            end
        end
    end
end

-- ============================================================
-- TEAM DETECTION
-- ============================================================
local function getRawTeamName(plr)
    if not plr then return nil end
    if plr.Team then return plr.Team.Name end
    for _, key in ipairs({"Team","team","Side","side","TeamName","teamName","Faction","faction","Role","role","Job","job"}) do
        local v = plr:GetAttribute(key); if v then return tostring(v) end
    end
    local char = plr.Character
    if char then
        for _, key in ipairs({"Team","team","Side","side","TeamName","teamName","Faction","faction","Role","role"}) do
            local v = char:GetAttribute(key); if v then return tostring(v) end
        end
        for _, name in ipairs({"Team","TeamName","Side","Faction","TeamValue"}) do
            local obj = char:FindFirstChild(name, true)
            if obj and obj:IsA("ValueBase") then return tostring(obj.Value) end
        end
    end
    for _, name in ipairs({"Team","TeamName","Side","Faction","TeamValue"}) do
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
-- ANIMAL FILTER
-- ============================================================
local function isAnimalName(name)
    if not name then return false end
    local n = name:lower()
    if n:find("wolf") or n:find("lobo") or n:find("coyote") or n:find("coiote") then return true end
    if n:find("bison") or n:find("bisão") or n:find("bear") or n:find("urso") then return true end
    if n:find("deer") or n:find("cervo") or n:find("fox") or n:find("raposa") then return true end
    if n:find("moose") or n:find("alce") or n:find("boar") or n:find("javali") then return true end
    if n:find("rabbit") or n:find("coelho") then return true end
    if n:find("legendary") or n:find("lendario") or n:find("lendário") or n:find("rare") or n:find("raro") then return true end
    return false
end

local function matchesAnimalFilter(name, filter)
    if not filter or filter == "All" then return true end
    local n = name:lower()
    local f = filter:lower()
    if f == "legendary" or f == "lendario" or f == "lendário" then
        return (n:find("legendary") ~= nil) or (n:find("lendario") ~= nil) or (n:find("lendário") ~= nil)
    end
    if f == "rare" or f == "raro" then
        return (n:find("rare") ~= nil) or (n:find("raro") ~= nil)
    end
    return n:find(f) ~= nil
end

-- ============================================================
-- NOTIFY GUI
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
    local tweenIn = TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0,0,0,0)})
    tweenIn:Play()
    task.delay(4.5, function()
        if not card.Parent then return end
        local tweenOut = TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0,340,0,0), BackgroundTransparency = 1})
        tweenOut:Play()
        task.delay(0.35, function() if card.Parent then card:Destroy() end end)
    end)
end

Players.PlayerAdded:Connect(function(plr)
    if State.ScriptClosed then return end
    if plr == LocalPlayer then return end
    task.delay(1, function() if Config.JoinLeaveNotify then showJoinLeaveToast(plr, "Entrou") end end)
end)
Players.PlayerRemoving:Connect(function(plr)
    if State.ScriptClosed then return end
    if plr == LocalPlayer then return end
    if Config.JoinLeaveNotify then showJoinLeaveToast(plr, "Saiu") end
end)

-- ============================================================
-- HORSE SYSTEM
-- ============================================================
local function isHorseModel(obj)
    if not obj or not obj:IsA("Model") then return false end
    local n = obj.Name:lower()
    if n:find("horse") or n:find("cavalo") or n:find("pony") or n:find("steed") or n:find("mare") or n:find("stallion") or n:find("mustang") or n:find("appaloosa") or n:find("palomino") or n:find("clydesdale") or n:find("buckskin") or n:find("andalusian") or n:find("friesian") or n:find("paint") then
        return true
    end
    local horseNames = {"standardbred","shetland","morgan","tennessee","kentucky","quarterhorse","draft","thoroughbred","arabian","skeleton","nightmare","spectral","reindeer"}
    for _, hn in ipairs(horseNames) do if n:find(hn) then return true end end
    if obj:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(obj) then
        if obj:FindFirstChild("Saddle", true) or obj:FindFirstChildWhichIsA("Seat") or obj:FindFirstChildWhichIsA("VehicleSeat") then
            return true
        end
    end
    return false
end

local function isOwnedByLocal(horse)
    if not horse or not horse.Parent then return false end
    for _, attr in ipairs({"Owner","OwnerId","OwnerName","Player","PlayerId","HorseOwner","OwnerUserId","OwnerPlayer","UserId","Creator","CreatorId"}) do
        local v = horse:GetAttribute(attr)
        if v then
            if tostring(v) == tostring(LocalPlayer.UserId) then return true end
            if tostring(v) == LocalPlayer.Name then return true end
        end
    end
    for _, name in ipairs({"Owner","OwnerId","OwnerName","Player","HorseOwner","OwnerUserId","UserId"}) do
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
            local ownerAttr = p:GetAttribute("Owner") or p:GetAttribute("OwnerId") or p:GetAttribute("Player")
            if ownerAttr and (tostring(ownerAttr) == tostring(LocalPlayer.UserId) or tostring(ownerAttr) == LocalPlayer.Name) then return true end
        end
        p = p.Parent
    end
    return false
end

local function findAllHorses()
    local horses = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and isHorseModel(obj) and isAlive(obj) then table.insert(horses, obj) end
    end
    return horses
end

local function findNearestHorse(maxDist)
    local char = LocalPlayer.Character; if not char then return nil end
    local myRoot = getRoot(char); if not myRoot then return nil end
    local best, bestDist = nil, maxDist or math.huge
    for _, h in ipairs(findAllHorses()) do
        local r = getRoot(h)
        if r then
            local d = (myRoot.Position - r.Position).Magnitude
            if d < bestDist then best = h; bestDist = d end
        end
    end
    return best, bestDist
end

local function teleportToMyHorse()
    if State.ScriptClosed then return end
    local all = findAllHorses()
    local myHorse = nil
    for _, h in ipairs(all) do
        if isOwnedByLocal(h) then myHorse = h; break end
    end
    if not myHorse then
        local nearest, dist = findNearestHorse(200)
        if nearest then
            myHorse = nearest
            Library:Notify("Dono nao detectado — usando cavalo mais proximo ("..math.floor(dist).."m)", 4)
        else
            Library:Notify("Nenhum cavalo encontrado!", 4)
            return
        end
    end
    local char = LocalPlayer.Character
    if not char then Library:Notify("Personagem nao encontrado!", 3); return end
    local root = getRoot(char)
    if not root then Library:Notify("Root nao encontrado!", 3); return end
    local horseRoot = getRoot(myHorse)
    if not horseRoot then Library:Notify("Cavalo sem Root!", 3); return end
    local targetCF = horseRoot.CFrame + Vector3.new(0, 4, 0)
    local started = safeTeleport(targetCF, Config.TeleportSpeed, function()
        if myHorse and myHorse.Parent then
            local hr = getRoot(myHorse)
            if hr then return hr.CFrame + Vector3.new(0, 4, 0) end
        end
        return nil
    end)
    if started then
        Library:Notify("Teleportando para o seu cavalo...", 3)
    else
        Library:Notify("Falha ao teleportar pro cavalo!", 4)
    end
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if State.ScriptClosed then return end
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
end)

task.spawn(function()
    while not State.ScriptClosed do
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
local HardProtect = {Enabled = false, HooksInstalled = false, OldTakeDamage = nil, OldChangeState = nil, OldBreakJoints = nil, OldNewIndex = nil, Connections = {}}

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
        if State.ScriptClosed then return end
        if State.ManualReset then return end
        if Config.AntiFallAll or Config.FlyEnabled or State.Teleporting or Config.DesyncEnabled then
            pcall(function()
                if hum and hum.Parent then
                    hum.MaxHealth = 1e9; hum.Health = hum.MaxHealth
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                    ensureCameraOnHumanoid(hum)
                end
            end)
        end
    end)
    table.insert(HardProtect.Connections, diedConn)

    local healthConn = hum.HealthChanged:Connect(function(health)
        if State.ScriptClosed then return end
        if State.ManualReset then return end
        if (Config.AntiFallAll or Config.FlyEnabled or State.Teleporting or Config.DesyncEnabled) and health < hum.MaxHealth then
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
                if State.ScriptClosed then return end
                if HardProtect.Enabled and isLocalHumanoid(self) and not State.ManualReset then return end
                return HardProtect.OldTakeDamage(self, amount)
            end))
        end
        if hookfunction and hum.ChangeState then
            HardProtect.OldChangeState = hum.ChangeState
            hookfunction(hum.ChangeState, newcclosure(function(self, state)
                if State.ScriptClosed then return end
                if HardProtect.Enabled and isLocalHumanoid(self) and not State.ManualReset then
                    if state == Enum.HumanoidStateType.Dead
                       or state == Enum.HumanoidStateType.FallingDown
                       or state == Enum.HumanoidStateType.Ragdoll
                       or state == Enum.HumanoidStateType.PlatformStanding
                       or ((Config.FlyEnabled or Config.DesyncEnabled) and (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Physics)) then
                        return
                    end
                end
                return HardProtect.OldChangeState(self, state)
            end))
        end
        if hookfunction and char.BreakJoints then
            HardProtect.OldBreakJoints = char.BreakJoints
            hookfunction(char.BreakJoints, newcclosure(function(self, ...)
                if State.ScriptClosed then return end
                if HardProtect.Enabled and self == LocalPlayer.Character and not checkcaller() and not State.ManualReset then return end
                return HardProtect.OldBreakJoints(self, ...)
            end))
        end
        local mt = getrawmetatable(game)
        if mt and not HardProtect.OldNewIndex then
            setreadonly(mt, false)
            HardProtect.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if State.ScriptClosed then return end
                if State.ManualReset then return HardProtect.OldNewIndex(self, key, value) end
                if (HardProtect.Enabled or Config.AntiFallAll or Config.FlyEnabled or State.Teleporting or Config.DesyncEnabled)
                   and key == "Health" and self:IsA("Humanoid")
                   and isLocalHumanoid(self) and not checkcaller() then
                    if typeof(value) == "number" and value <= 0 then
                        return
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
-- WALLBANG + DESYNC DAMAGE SPOOF + CAPTURE
-- ============================================================
local WallbangReentrant = false

local function buildWallbangTargets()
    local list = {}
    local seen = {}
    local function add(m)
        if m and m.Parent and not seen[m] then
            seen[m] = true
            table.insert(list, m)
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character ~= State.DesyncGhost then
            add(p.Character)
        end
    end
    local animals = Workspace:FindFirstChild("Animals")
    if animals then add(animals) end
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character and obj ~= State.DesyncGhost then
            if obj:FindFirstChildOfClass("Humanoid") or obj:FindFirstChild("HumanoidRootPart") then
                add(obj)
            end
        end
    end
    return list
end

local function debugPrintArgs(prefix, method, self, ...)
    if tick() >= State.DebugCaptureUntil then return end
    local args = {...}
    print(prefix .. " method=" .. tostring(method) .. " self=" .. tostring(self) .. " nargs=" .. #args)
    for i, arg in ipairs(args) do
        local desc = typeof(arg)
        if typeof(arg) == "Instance" then
            desc = desc .. " -> " .. arg:GetFullName()
        elseif typeof(arg) == "table" then
            desc = desc .. " {"
            local kc = 0
            for k, v in pairs(arg) do
                if kc < 12 then
                    if typeof(v) == "Instance" then
                        desc = desc .. tostring(k) .. "=" .. v:GetFullName() .. " "
                    else
                        desc = desc .. tostring(k) .. "=" .. tostring(v) .. " "
                    end
                    kc = kc + 1
                end
            end
            desc = desc .. "}"
        elseif typeof(arg) == "Vector3" then
            desc = desc .. " = (" .. tostring(math.floor(arg.X)) .. "," .. tostring(math.floor(arg.Y)) .. "," .. tostring(math.floor(arg.Z)) .. ")"
        elseif typeof(arg) == "CFrame" then
            desc = desc .. " = (" .. tostring(math.floor(arg.Position.X)) .. "," .. tostring(math.floor(arg.Position.Y)) .. "," .. tostring(math.floor(arg.Position.Z)) .. ")"
        elseif typeof(arg) == "Ray" then
            desc = desc .. " = Origin(" .. tostring(math.floor(arg.Origin.X)) .. "," .. tostring(math.floor(arg.Origin.Y)) .. "," .. tostring(math.floor(arg.Origin.Z)) .. ") Dir(" .. tostring(math.floor(arg.Direction.X)) .. "," .. tostring(math.floor(arg.Direction.Y)) .. "," .. tostring(math.floor(arg.Direction.Z)) .. ")"
        else
            desc = desc .. " = " .. tostring(arg)
        end
        print("   [" .. i .. "] " .. desc)
    end
end

local function performWallbangRay(ray)
    if typeof(ray) ~= "Ray" then return nil end
    local dir = ray.Direction
    if dir.Magnitude <= 0.001 then return nil end
    local unitDir = dir.Unit
    if unitDir.Y < -0.8 then return nil end
    local targets = buildWallbangTargets()
    if #targets == 0 then return nil end
    local maxRange = math.max(dir.Magnitude, 500)
    local extendedDir = unitDir * maxRange
    local newParams = RaycastParams.new()
    newParams.FilterType = Enum.RaycastFilterType.Include
    newParams.FilterDescendantsInstances = targets
    newParams.IgnoreWater = true
    newParams.RespectCanCollide = false
    WallbangReentrant = true
    local result = Workspace:Raycast(ray.Origin, extendedDir, newParams)
    WallbangReentrant = false
    if result and result.Instance then
        if result.Instance:IsDescendantOf(LocalPlayer.Character) then return nil end
        if State.DesyncGhost and result.Instance:IsDescendantOf(State.DesyncGhost) then return nil end
        return result
    end
    return nil
end

local function isDesyncDamageRemote(remote)
    local name = tostring(remote):lower()
    if name:find("equip") or name:find("unequip") or name:find("reload") or name:find("aim") or name:find("zoom") or name:find("holster") or name:find("draw") or name:find("select") or name:find("inspect") then
        return false
    end
    local patterns = {"gunhit","damage","hurt","takehit","registerhit","dealdamage","hitreg","shoot","bullet","projectile","fireweapon","gunfire","weaponhit","applydamage","takendamage","hit"}
    for _, pat in ipairs(patterns) do
        if name:find(pat) then return true end
    end
    local parent = remote.Parent
    if parent then
        local pn = parent.Name:lower()
        if parent:IsA("Tool") or pn:find("gun") or pn:find("weapon") or pn:find("pistol") or pn:find("rifle") or pn:find("revolver") or pn:find("shotgun") then
            if name:find("hit") or name:find("damage") or name:find("shoot") or name:find("fire") or name:find("bullet") then
                return true
            end
        end
    end
    return false
end

local function spoofDesyncArgs(args)
    local ghostCF = State.DesyncServerCFrame
    if not ghostCF then return nil end
    local ghostPos = ghostCF.Position
    local targetPart = nil
    for _, arg in ipairs(args) do
        if typeof(arg) == "Instance" and arg:IsA("BasePart") then
            local model = arg:FindFirstAncestorOfClass("Model")
            if model and model ~= LocalPlayer.Character and model ~= State.DesyncGhost then
                if model:FindFirstChildOfClass("Humanoid") then
                    targetPart = arg
                    break
                end
            end
        end
    end
    local changed = false
    local newArgs = {}
    for i, arg in ipairs(args) do
        local newArg = arg
        local t = typeof(arg)
        if t == "Vector3" then
            if arg.Magnitude > 5 then
                newArg = ghostPos + Vector3.new(0, 1, 0)
                changed = true
            elseif targetPart and arg.Magnitude > 0.001 then
                local dir = (targetPart.Position - ghostPos)
                if dir.Magnitude > 0.001 then
                    newArg = dir.Unit * math.max(arg.Magnitude, 1)
                    changed = true
                end
            end
        elseif t == "Ray" then
            local dir = arg.Direction
            if targetPart then
                local d = targetPart.Position - ghostPos
                if d.Magnitude > 0.001 then
                    dir = d.Unit * math.max(arg.Direction.Magnitude, 500)
                end
            end
            newArg = Ray.new(ghostPos, dir)
            changed = true
        elseif t == "CFrame" then
            newArg = CFrame.new(ghostPos) * (arg - arg.Position)
            changed = true
        elseif t == "table" then
            local copied = false
            local newTable = {}
            for k, v in pairs(arg) do
                local nv = v
                local vt = typeof(v)
                if vt == "Vector3" and v.Magnitude > 5 then
                    nv = ghostPos + Vector3.new(0, 1, 0)
                    copied = true
                elseif vt == "CFrame" then
                    nv = CFrame.new(ghostPos) * (v - v.Position)
                    copied = true
                elseif vt == "Ray" then
                    local d = v.Direction
                    if targetPart then
                        local dd = targetPart.Position - ghostPos
                        if dd.Magnitude > 0.001 then d = dd.Unit * math.max(v.Direction.Magnitude, 500) end
                    end
                    nv = Ray.new(ghostPos, d)
                    copied = true
                end
                newTable[k] = nv
            end
            if copied then
                newArg = newTable
                changed = true
            end
        end
        newArgs[i] = newArg
    end
    if changed then return newArgs end
    return nil
end

installNamecallHook = function()
    if State.NamecallHooked then return end
    State.NamecallHooked = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or not mt.__namecall then return end
        setreadonly(mt, false)
        local oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if State.ScriptClosed then return oldNamecall(self, ...) end
            if WallbangReentrant or checkcaller() then
                return oldNamecall(self, ...)
            end
            local method = getnamecallmethod()
            if tick() < State.DebugCaptureUntil then
                if method == "Raycast" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" or method == "Spherecast" or method == "Blockcast" or method == "FireServer" or method == "InvokeServer" then
                    debugPrintArgs("[CAPTURE]", method, self, ...)
                end
            end
            if Config.Wallbang then
                if method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "FindPartOnRayWithWhitelist" then
                    local args = {...}
                    local ray = args[1]
                    local wallHit = performWallbangRay(ray)
                    if wallHit then
                        return wallHit.Instance, wallHit.Position, wallHit.Normal, wallHit.Material
                    end
                    return oldNamecall(self, ...)
                end
                if method == "Raycast" then
                    local args = {...}
                    local origin, direction = args[1], args[2]
                    if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" and direction.Magnitude > 0.001 then
                        local unitDir = direction.Unit
                        if unitDir.Y >= -0.8 then
                            local targets = buildWallbangTargets()
                            if #targets > 0 then
                                local maxRange = math.max(direction.Magnitude, 500)
                                local newParams = RaycastParams.new()
                                newParams.FilterType = Enum.RaycastFilterType.Include
                                newParams.FilterDescendantsInstances = targets
                                newParams.IgnoreWater = true
                                newParams.RespectCanCollide = false
                                WallbangReentrant = true
                                local result = Workspace:Raycast(origin, unitDir * maxRange, newParams)
                                WallbangReentrant = false
                                if result and result.Instance
                                   and not result.Instance:IsDescendantOf(LocalPlayer.Character)
                                   and not (State.DesyncGhost and result.Instance:IsDescendantOf(State.DesyncGhost)) then
                                    return result
                                end
                            end
                        end
                    end
                    return oldNamecall(self, ...)
                end
            end
            if Config.DesyncEnabled and (method == "FireServer" or method == "InvokeServer") then
                if isDesyncDamageRemote(self) then
                    local args = {...}
                    local newArgs = spoofDesyncArgs(args)
                    if newArgs then
                        return oldNamecall(self, table.unpack(newArgs))
                    end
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
        installNamecallHook()
        Library:Notify("Wallbang v6 ativado — Raycast/FindPartOnRayWithIgnoreList com fallback seguro.", 4)
    else
        Library:Notify("Wallbang desativado.", 2)
    end
end

-- ============================================================
-- ANTI FALL
-- ============================================================
local function enforceFallProtection()
    if State.ScriptClosed then return end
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
    if hum.Sit and not hum.SeatPart and hum:GetState() ~= Enum.HumanoidStateType.Seated then pcall(function() hum.Sit = false end) end
    pcall(function()
        local s = hum:GetState()
        if s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.PlatformStanding then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end)
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root.Anchored and not Config.DesyncEnabled then
        pcall(function() root.Anchored = false end)
    end
    if root and not State.Teleporting and not isSeated(hum) and not Config.FlyEnabled and not Config.DesyncEnabled then
        local v = root.Velocity
        if v.Y < -50 then root.Velocity = Vector3.new(v.X, -50, v.Z) end
    end
end

-- ============================================================
-- FLY AGRESSIVO (v10 — jitter quando parado)
-- ============================================================
local FlyKeys = {W=false, A=false, S=false, D=false, E=false, Shift=false, Space=false}

local function ensureFlyGround(root)
    if not root or not root.Parent then return end
    if State.FlyGroundPart and State.FlyGroundPart.Parent then
        State.FlyGroundPart.CFrame = CFrame.new(root.Position - Vector3.new(0, 3, 0))
        return
    end
    local p = Instance.new("Part")
    p.Name = "FlyGround"; p.Size = Vector3.new(10, 1, 10)
    p.Transparency = 1; p.CanCollide = false; p.Anchored = true
    p.Parent = Workspace
    State.FlyGroundPart = p
end

local function destroyFlyGround()
    if State.FlyGroundPart then
        pcall(function() State.FlyGroundPart:Destroy() end)
        State.FlyGroundPart = nil
    end
end

local function enforceFlyProtection()
    if State.ScriptClosed then return end
    if not Config.FlyEnabled then return end
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end

    ensureCameraOnHumanoid(hum)
    ensureFlyGround(root)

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
        if s == Enum.HumanoidStateType.Dead or s == Enum.HumanoidStateType.Freefall or s == Enum.HumanoidStateType.Physics or s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.PlatformStanding then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
    if root.Anchored and not Config.DesyncEnabled then
        pcall(function() root.Anchored = false end)
    end
end

local function stopFly()
    destroyFlyGround()
    if State.FlyConnection then pcall(function() State.FlyConnection:Disconnect() end); State.FlyConnection = nil end
    if State.FlyBodyVelocity then pcall(function() State.FlyBodyVelocity:Destroy() end); State.FlyBodyVelocity = nil end
    if State.FlyBodyGyro then pcall(function() State.FlyBodyGyro:Destroy() end); State.FlyBodyGyro = nil end
    pcall(function() Workspace.FallenPartsDestroyHeight = State.OriginalFallenDestroyHeight end)

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and not Config.DesyncEnabled then
            pcall(function() root.Anchored = false end)
        end
        if hum then
            ensureCameraOnHumanoid(hum)
            if not Config.DesyncEnabled and not Config.AntiFallAll then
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
end

local function startFly()
    stopFly()
    local char = LocalPlayer.Character; if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end

    ensureCameraOnHumanoid(hum)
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

    State.FlyConnection = RunService.RenderStepped:Connect(function(dt)
        if State.ScriptClosed then return end
        if not Config.FlyEnabled then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not root.Parent or not hum then return end

        ensureCameraOnHumanoid(hum)
        enforceFlyProtection()

        local cam = Workspace.CurrentCamera; if not cam then return end
        local moveDir = Vector3.zero
        if FlyKeys.W then moveDir += cam.CFrame.LookVector end
        if FlyKeys.S then moveDir -= cam.CFrame.LookVector end
        if FlyKeys.A then moveDir -= cam.CFrame.RightVector end
        if FlyKeys.D then moveDir += cam.CFrame.RightVector end
        if FlyKeys.E then moveDir += Vector3.new(0, 1, 0) end
        if FlyKeys.Shift then moveDir -= Vector3.new(0, 1, 0) end
        if FlyKeys.Space and not FlyKeys.E then moveDir += Vector3.new(0, 1, 0) end

        if Config.DesyncEnabled then
            root.Anchored = true
            local speed = Config.FlySpeed
            local step = moveDir.Magnitude > 0 and (moveDir.Unit * speed * dt) or Vector3.zero
            if step == Vector3.zero then
                local t = tick()
                step = Vector3.new(math.sin(t*7)*0.02, math.cos(t*9)*0.02, math.sin(t*11)*0.02)
            end
            local newPos = root.Position + step
            root.CFrame = CFrame.new(newPos, newPos + cam.CFrame.LookVector)
            root.Velocity = Vector3.zero
            root.AssemblyLinearVelocity = Vector3.zero
            State.LastSafePosition = newPos
        else
            if moveDir.Magnitude > 0 then
                bv.Velocity = moveDir.Unit * Config.FlySpeed
            else
                -- jitter para não parecer "parado no ar"
                local t = tick()
                bv.Velocity = Vector3.new(math.sin(t*7)*0.5, math.cos(t*9)*0.5, math.sin(t*11)*0.5)
            end
            bg.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
        end

        if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
        if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
        if hum:GetState() ~= Enum.HumanoidStateType.Running then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
        end
    end)
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if State.ScriptClosed then return end
    if input.KeyCode == Enum.KeyCode.W then FlyKeys.W = true end
    if input.KeyCode == Enum.KeyCode.A then FlyKeys.A = true end
    if input.KeyCode == Enum.KeyCode.S then FlyKeys.S = true end
    if input.KeyCode == Enum.KeyCode.D then FlyKeys.D = true end
    if input.KeyCode == Enum.KeyCode.E then FlyKeys.E = true end
    if input.KeyCode == Enum.KeyCode.Space then FlyKeys.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then FlyKeys.Shift = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then FlyKeys.W = false end
    if input.KeyCode == Enum.KeyCode.A then FlyKeys.A = false end
    if input.KeyCode == Enum.KeyCode.S then FlyKeys.S = false end
    if input.KeyCode == Enum.KeyCode.D then FlyKeys.D = false end
    if input.KeyCode == Enum.KeyCode.E then FlyKeys.E = false end
    if input.KeyCode == Enum.KeyCode.Space then FlyKeys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then FlyKeys.Shift = false end
end)

-- ============================================================
-- DESYNC + GHOST + ANTI-MORTE + DANO + ANTI-FALL (v9)
-- ============================================================
destroyDesyncGhost = function()
    if State.DesyncGhost then
        pcall(function() State.DesyncGhost:Destroy() end)
        State.DesyncGhost = nil
    end
end

local function createDesyncGhost(serverCF)
    destroyDesyncGhost()
    local char = LocalPlayer.Character
    if not char then return end
    local ok, ghost = pcall(function()
        local oldArch = char.Archivable
        char.Archivable = true
        local clone = char:Clone()
        char.Archivable = oldArch
        if not clone then return nil end

        clone.Name = "DesyncGhost"

        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Humanoid") or d:IsA("Tool") or d:IsA("Highlight") or d:IsA("BillboardGui") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored = true
                d.CanCollide = false
                d.CanQuery = false
                d.Massless = true
                d.Transparency = 0.55
            end
        end

        local root = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChildWhichIsA("BasePart")
        if root then clone.PrimaryPart = root end

        local hl = Instance.new("Highlight")
        hl.Name = "DesyncGhostHighlight"
        hl.FillColor = Color3.fromRGB(0, 170, 255)
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0.1
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = clone

        if root then
            local bg = Instance.new("BillboardGui")
            bg.Size = UDim2.new(0, 180, 0, 36)
            bg.StudsOffset = Vector3.new(0, 3.2, 0)
            bg.AlwaysOnTop = true
            bg.Parent = root
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = "GHOST (SERVIDOR)"
            lbl.TextColor3 = Color3.fromRGB(0, 200, 255)
            lbl.TextStrokeTransparency = 0.2
            lbl.TextStrokeColor3 = Color3.new(0,0,0)
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 12
            lbl.Parent = bg
        end

        clone.Parent = Workspace
        if clone.PivotTo then
            clone:PivotTo(serverCF)
        elseif root then
            root.CFrame = serverCF
        end
        return clone
    end)
    if ok and ghost then
        State.DesyncGhost = ghost
    end
end

local function enforceDesyncProtection(char, root, hum)
    if State.ScriptClosed then return end
    if not char or not root or not hum then return end
    if State.ManualReset then return end

    ensureCameraOnHumanoid(hum)
    setHardProtection(true)

    pcall(function()
        if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
        if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
        hum.BreakJointsOnDeath = false
        hum.RequiresNeck = false
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
        if hum.PlatformStand then hum.PlatformStand = false end
        local s = hum:GetState()
        if s ~= Enum.HumanoidStateType.Running then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)

    if not State.Teleporting and not State.ManualReset then
        if not root.Anchored then root.Anchored = true end
        root.Velocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
    end
end

local function computeDesyncHipOffset(char, root, hum)
    if State.DesyncHipOffset then return State.DesyncHipOffset end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    params.RespectCanCollide = false
    local hit = Workspace:Raycast(root.Position + Vector3.new(0, 5, 0), Vector3.new(0, -500, 0), params)
    if hit then
        local off = root.Position.Y - hit.Position.Y
        if off > 0.5 and off < 15 then
            State.DesyncHipOffset = off
            return off
        end
    end
    local off = (root.Size.Y * 0.5) + (hum.HipHeight or 2)
    if off < 2 then off = 3 end
    State.DesyncHipOffset = off
    return off
end

startDesync = function()
    if State.ScriptClosed then return end
    if Config.DesyncEnabled then return end
    local char = LocalPlayer.Character
    if not char then Library:Notify("Desync: personagem nao encontrado!", 3); Config.DesyncEnabled = false; return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then Library:Notify("Desync: Root/Humanoid nao encontrado!", 3); Config.DesyncEnabled = false; return end

    Config.DesyncEnabled = true
    State.DesyncServerCFrame = root.CFrame
    State.DesyncVelY = 0
    State.DesyncGrounded = false
    State.DesyncOriginalMaxHealth = (hum.MaxHealth < 1e8) and hum.MaxHealth or 100
    State.DesyncHipOffset = nil
    computeDesyncHipOffset(char, root, hum)

    installNamecallHook()
    setHardProtection(true)
    ensureCameraOnHumanoid(hum)

    root.Anchored = true
    root.Velocity = Vector3.zero
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    State.LastSafePosition = root.Position

    enforceDesyncProtection(char, root, hum)
    createDesyncGhost(State.DesyncServerCFrame)

    if State.DesyncConnection then
        pcall(function() State.DesyncConnection:Disconnect() end)
        State.DesyncConnection = nil
    end

    State.DesyncConnection = RunService.RenderStepped:Connect(function(dt)
        if State.ScriptClosed then return end
        if not Config.DesyncEnabled then return end
        if State.ManualReset then return end

        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end

        enforceDesyncProtection(char, root, hum)

        if State.Teleporting then return end
        if Config.FlyEnabled then return end

        local cam = Workspace.CurrentCamera
        if not cam then return end

        local moveDir = Vector3.zero
        if UserInputService:GetFocusedTextBox() == nil then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
        end
        moveDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit * (Config.SpeedEnabled and Config.SpeedValue or 16)
        end

        local jumpHeld = UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E)
        if State.DesyncGrounded and jumpHeld then
            State.DesyncVelY = math.clamp((Config.JumpEnabled and Config.JumpValue or 50) * 0.7, 35, 120)
            State.DesyncGrounded = false
        else
            local gravity = 196.2
            State.DesyncVelY = State.DesyncVelY - gravity * dt
            if State.DesyncVelY < -150 then State.DesyncVelY = -150 end
        end

        local currentPos = root.Position
        local newPos = currentPos + moveDir * dt + Vector3.new(0, State.DesyncVelY * dt, 0)

        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local excludeList = { char }
        if State.DesyncGhost then table.insert(excludeList, State.DesyncGhost) end
        rayParams.FilterDescendantsInstances = excludeList
        rayParams.RespectCanCollide = false

        local rayOrigin = newPos + Vector3.new(0, 10, 0)
        local rayRes = Workspace:Raycast(rayOrigin, Vector3.new(0, -500, 0), rayParams)
        local hipOffset = State.DesyncHipOffset or computeDesyncHipOffset(char, root, hum)

        if rayRes then
            local floorY = rayRes.Position.Y + hipOffset
            if newPos.Y <= floorY then
                newPos = Vector3.new(newPos.X, floorY, newPos.Z)
                State.DesyncVelY = 0
                State.DesyncGrounded = true
            elseif (newPos.Y - floorY) < 8 and State.DesyncVelY <= 0 then
                newPos = Vector3.new(newPos.X, floorY, newPos.Z)
                State.DesyncVelY = 0
                State.DesyncGrounded = true
            else
                State.DesyncGrounded = false
            end
        else
            State.DesyncGrounded = false
            local minY = (State.DesyncServerCFrame and State.DesyncServerCFrame.Position.Y or currentPos.Y) - 80
            if newPos.Y < minY then
                newPos = Vector3.new(newPos.X, minY, newPos.Z)
                State.DesyncVelY = 0
            end
        end

        local look = cam.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        local newCF
        if flatLook.Magnitude > 0.01 then
            newCF = CFrame.lookAt(newPos, newPos + flatLook.Unit)
        else
            newCF = CFrame.new(newPos) * (root.CFrame - root.CFrame.Position)
        end
        root.CFrame = newCF
        State.LastSafePosition = newPos
    end)

    Library:Notify("Desync ativado — Ghost, anti-morte, dano spoof e anti-fall!", 5)
end

stopDesync = function()
    if State.ScriptClosed then return end
    if not Config.DesyncEnabled and not State.DesyncConnection and not State.DesyncGhost then return end
    Config.DesyncEnabled = false

    if State.DesyncConnection then
        pcall(function() State.DesyncConnection:Disconnect() end)
        State.DesyncConnection = nil
    end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if root and State.DesyncServerCFrame then
        pcall(function()
            root.CFrame = State.DesyncServerCFrame
            root.Velocity = Vector3.zero
            root.AssemblyLinearVelocity = Vector3.zero
        end)
    end

    destroyDesyncGhost()
    State.DesyncServerCFrame = nil
    State.DesyncVelY = 0
    State.DesyncGrounded = false
    State.DesyncHipOffset = nil

    if root then
        pcall(function()
            root.Anchored = false
            root.Velocity = Vector3.zero
            root.AssemblyLinearVelocity = Vector3.zero
        end)
        State.LastSafePosition = root.Position
    end
    if hum then
        ensureCameraOnHumanoid(hum)
        local origMax = State.DesyncOriginalMaxHealth or 100
        if origMax >= 1e8 or origMax <= 0 then origMax = 100 end
        task.delay(2.5, function()
            if State.ScriptClosed then return end
            if not Config.DesyncEnabled and not Config.FlyEnabled and not Config.AntiFallAll then
                local c = LocalPlayer.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h and h.Parent then
                    pcall(function()
                        h.MaxHealth = origMax
                        if h.Health > origMax then h.Health = origMax end
                        h.BreakJointsOnDeath = true
                        h.RequiresNeck = true
                        h:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                        h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                        h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                        h:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
                        h:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
                        h:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                        h:ChangeState(Enum.HumanoidStateType.Running)
                    end)
                    HardProtect.Enabled = false
                end
            end
        end)
    end
    Library:Notify("Desync desativado — posicao sincronizada com servidor, sem morte.", 3)
end

-- ============================================================
-- ANTI 267 / ANTI-KICK (v10 reforçado)
-- ============================================================
local function installAnti267Hooks()
    if State.Anti267Hooked then return end
    State.Anti267Hooked = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or not mt.__namecall then return end
        setreadonly(mt, false)
        local oldNamecall = mt.__namecall
        State.OldAnti267Namecall = oldNamecall
        mt.__namecall = newcclosure(function(self, ...)
            if State.ScriptClosed then return oldNamecall(self, ...) end
            local method = getnamecallmethod()
            if not checkcaller() then
                if method == "Kick" then return nil end
                if method == "Disconnect" then return nil end
                if method == "FireServer" or method == "InvokeServer" then
                    local name = tostring(self):lower()
                    local patterns = {"kick","ban","anticheat","detect","flag","267","exploit","cheat","hack","violation","kicked","disconnect","remove"}
                    for _, pat in ipairs(patterns) do
                        if name:find(pat) then return nil end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
    pcall(function()
        local nc = game:GetService("NetworkClient")
        if hookfunction and nc and nc.Disconnect then
            hookfunction(nc.Disconnect, function() end)
        end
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

local function setBestBestBestAntiKick(state)
    if state then
        -- Ligar tudo
        toggleBestAntiKick(true)
        setBestBestAntiKick(true)
        Config.AntiInput = true
        setAntiInput(true)
        -- Atualizar visuais
        pcall(function()
            if Library.Options then
                if Library.Options.BestAntiKick then pcall(function() Library.Options.BestAntiKick:SetValue(true) end) end
                if Library.Options.BestBestAntiKick then pcall(function() Library.Options.BestBestAntiKick:SetValue(true) end) end
                if Library.Options.AntiInput then pcall(function() Library.Options.AntiInput:SetValue(true) end) end
            end
        end)
        Library:Notify("Best Best Best Anti-Kick ativado — Anti Input 1000 + os 2 anti-kicks!", 4)
    else
        toggleBestAntiKick(false)
        -- setBestBestAntiKick(false) basicamente desliga o toggleBestAntiKick
        Config.AntiInput = false
        setAntiInput(false)
        pcall(function()
            if Library.Options then
                if Library.Options.BestAntiKick then pcall(function() Library.Options.BestAntiKick:SetValue(false) end) end
                if Library.Options.BestBestAntiKick then pcall(function() Library.Options.BestBestAntiKick:SetValue(false) end) end
                if Library.Options.AntiInput then pcall(function() Library.Options.AntiInput:SetValue(false) end) end
            end
        end)
        Library:Notify("Best Best Best Anti-Kick desativado.", 3)
    end
end

-- ============================================================
-- ANTI INPUT (fixo em 1000)
-- ============================================================
local AntiInput = {Enabled = false, OldNewIndex = nil, OldPivotTo = nil, OldSetPrimaryPartCFrame = nil, Hooked = false}

local function installAntiInputHooks()
    if AntiInput.Hooked then return end
    pcall(function()
        local mt = getrawmetatable(game)
        if mt and not AntiInput.OldNewIndex then
            setreadonly(mt, false)
            AntiInput.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if State.ScriptClosed then return end
                if AntiInput.Enabled and not checkcaller() then
                    if key == "CFrame" and self:IsA("BasePart") and self.Name == "HumanoidRootPart" and self.Parent == LocalPlayer.Character then
                        if State.ManualReset or State.Teleporting or Config.FlyEnabled or Config.DesyncEnabled then
                            return AntiInput.OldNewIndex(self, key, value)
                        end
                        local hum = self.Parent:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health <= 0 then return AntiInput.OldNewIndex(self, key, value) end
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
    else State.LastSafePosition = nil end
end

RunService.Heartbeat:Connect(function()
    if State.ScriptClosed then return end
    if not AntiInput.Enabled then return end
    if Config.FlyEnabled or Config.DesyncEnabled then return end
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
-- SAFE TELEPORT
-- ============================================================
local Teleport = {Active = false, Connection = nil}

stopTeleport = function()
    Teleport.Active = false
    State.Teleporting = false
    if Teleport.Connection then pcall(function() Teleport.Connection:Disconnect() end); Teleport.Connection = nil end
end

safeTeleport = function(targetCFrame, speed, trackFn)
    if State.ScriptClosed then return false end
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
        if State.ScriptClosed then return end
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
                local cf = CFrame.new(goalPos, root.CFrame.LookVector)
                root.CFrame = cf
                root.Velocity = Vector3.zero
                root.AssemblyLinearVelocity = Vector3.zero
                pcall(function() char:PivotTo(cf) end)
                State.LastSafePosition = goalPos
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
                stopTeleport()
                task.delay(30, function() if not wasAntiFall then Config.AntiFallAll = false end end)
                return
            end
            local dir = (goalPos - root.Position).Unit
            local newPos = root.Position + dir * step
            local cf = CFrame.new(newPos, root.CFrame.LookVector)
            root.CFrame = cf
            root.Velocity = Vector3.zero
            root.AssemblyLinearVelocity = Vector3.zero
            pcall(function() char:PivotTo(cf) end)
            State.LastSafePosition = newPos
            pcall(function()
                local s = hum:GetState()
                if s == Enum.HumanoidStateType.Freefall or s == Enum.HumanoidStateType.Physics or s == Enum.HumanoidStateType.Jumping then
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
-- SAFE GOTO
-- ============================================================
safeGoto = function(targetRoot)
    if State.ScriptClosed then return false, "Script fechado" end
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
        hum.MaxHealth = 1e9; hum.Health = 1e9
        hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
    end)

    local targetCF = targetRoot.CFrame + Vector3.new(0, 10, 0)
    safeTeleport(targetCF, Config.TeleportSpeed, function()
        if targetRoot and targetRoot.Parent then return targetRoot.CFrame + Vector3.new(0, 10, 0) end
        return nil
    end)

    task.delay(0.5, function() State.Teleporting = false end)
    task.delay(15, function() if not wasAntiFall then Config.AntiFallAll = false end end)
    return true, "Goto suave (teleporte suave)"
end

-- ============================================================
-- CHARACTER ADDED
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
    if State.ScriptClosed then return end
    if State.DesyncConnection then pcall(function() State.DesyncConnection:Disconnect() end); State.DesyncConnection = nil end
    destroyDesyncGhost()
    State.DesyncServerCFrame = nil
    State.DesyncHipOffset = nil

    State.LastSafePosition = nil
    State.Teleporting = false
    State.ManualReset = false
    State.SpawnGraceUntil = tick() + 2.5
    destroyFlyGround()
    collectCharacterParts(newChar)
    newChar.DescendantAdded:Connect(addCharacterPart)

    task.wait(0.5)
    local root = newChar:FindFirstChild("HumanoidRootPart")
    local hum = newChar:FindFirstChildOfClass("Humanoid")
    if root then State.LastSafePosition = root.Position end
    if hum then ensureCameraOnHumanoid(hum) end

    HardProtect.HooksInstalled = false
    HardProtect.OldTakeDamage = nil
    HardProtect.OldChangeState = nil
    HardProtect.OldBreakJoints = nil
    for _, c in ipairs(HardProtect.Connections) do pcall(function() c:Disconnect() end) end
    HardProtect.Connections = {}
    if HardProtect.Enabled or Config.AntiFallAll or Config.FlyEnabled or Config.DesyncEnabled then
        setHardProtection(true)
    end
    AntiInput.Hooked = false
    if AntiInput.Enabled then installAntiInputHooks() end
    if Config.AntiFallAll then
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
    if Config.DesyncEnabled then
        task.wait(0.5)
        startDesync()
    end
end)

-- ============================================================
-- AIMBOT (Alvo: All / Cowboy / Outlaw — nunca próprio time nem Civilian)
-- ============================================================
local function updateAimbot()
    if State.ScriptClosed then return end
    if not Config.AimbotPlayers and not Config.AimbotAnimals then State.LockedTarget = nil; return end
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

                if teamType == "Neutral" then
                    skip = true
                end

                if not skip and localTeam ~= "Neutral" and teamType == localTeam then
                    skip = true
                end

                if not skip then
                    local sel = Config.MyTeam
                    if sel == "All" then
                        skip = false
                    elseif sel == "Cowboy" then
                        if teamType ~= "Cowboy" then skip = true end
                    elseif sel == "Outlaw" then
                        if teamType ~= "Outlaw" then skip = true end
                    end
                end

                if not skip then
                    local r = getRoot(p.Character)
                    if r then
                        local d = (myRoot.Position - r.Position).Magnitude
                        if d < bestDist then bestDist = d; bestModel = p.Character; bestRoot = r end
                    end
                end
            end
        end
    end

    if Config.AimbotAnimals then
        local function checkAnimal(a)
            if not isAlive(a) then return end
            if a == State.DesyncGhost then return end
            if not isAnimalName(a.Name) then return end
            if not matchesAnimalFilter(a.Name, Config.AimbotSpecificAnimal) then return end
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
            if obj:IsA("Model") and obj ~= char and obj ~= State.DesyncGhost and Players:GetPlayerFromCharacter(obj) == nil then pcall(checkAnimal, obj) end
        end
        if not bestModel then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and obj ~= char and obj ~= State.DesyncGhost and Players:GetPlayerFromCharacter(obj) == nil then pcall(checkAnimal, obj) end
            end
        end
    end

    State.LockedTarget = bestModel
    if bestModel and bestRoot then
        local targetPart = bestModel:FindFirstChild(Config.TargetPart) or bestRoot
        if targetPart and Camera then
            local desired = CFrame.new(Camera.CFrame.Position, targetPart.Position)
            if Config.Smoothness >= 0.99 then Camera.CFrame = desired
            else Camera.CFrame = Camera.CFrame:Lerp(desired, Config.Smoothness) end
        end
    end
end

-- ============================================================
-- ESP
-- ============================================================
local translations = {Wolf="Lobo", Coyote="Coiote", Bison="Bisao", Bear="Urso", GrizzlyBear="Urso Pardo", BlackBear="Urso Negro", Deer="Cervo", Fox="Raposa", Moose="Alce", Boar="Javali", Rabbit="Coelho", Horse="Cavalo"}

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
        State.ESPCache[key] = {HL = hl, GUI = bg, Text = txt}
    else
        State.ESPCache[key].Text.Text = text
        State.ESPCache[key].HL.FillColor = color
        State.ESPCache[key].HL.OutlineColor = color
        State.ESPCache[key].Text.TextColor3 = color
    end
end

local function updateESP()
    if State.ScriptClosed then return end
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
            if not isAlive(a) or a == State.DesyncGhost then return end
            if not matchesAnimalFilter(a.Name, Config.ESPSpecificAnimal) then return end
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
            if obj:IsA("Model") and obj ~= LocalPlayer.Character and obj ~= State.DesyncGhost then
                local n = obj.Name
                if string.find(n, "Wolf") or string.find(n, "Coyote") or string.find(n, "Bison") or string.find(n, "Bear") or string.find(n, "Deer") or string.find(n, "Fox") or string.find(n, "Moose") or string.find(n, "Boar") or string.find(n, "Rabbit") or string.find(n, "Legendary") or string.find(n, "Rare") then
                    processAnimal(obj)
                end
            end
        end
    end

    if Config.ESPHorses then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if isHorseModel(obj) and isAlive(obj) and obj ~= State.DesyncGhost then
                local root = getRoot(obj)
                if root then
                    local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                    if dist <= Config.ESPMaxDistance then updateESPForModel(obj, "Cavalo ("..dist.."m)", Config.ESPColorHorse, activeKeys) end
                end
            end
        end
    end

    if Config.ESPChests then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart")) and not obj:IsDescendantOf(LocalPlayer.Character) and obj ~= State.DesyncGhost then
                local n = obj.Name:lower()
                if n:find("chest") or n:find("crate") or n:find("baú") or n:find("bau") or n:find("loot") or n:find("box") or n:find("supply") then
                    local root = getRoot(obj) or (obj:IsA("BasePart") and obj)
                    if root and root.Position then
                        local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                        if dist <= Config.ESPMaxDistance then updateESPForModel(obj, "BAU ("..dist.."m)", Config.ESPColorChest, activeKeys) end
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
    if State.ScriptClosed then return end
    local ok, err = pcall(function()
        local char = LocalPlayer.Character
        if not char then Library:Notify("TP Animal: personagem nao encontrado!", 3); return end
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if not myRoot then Library:Notify("TP Animal: root nao encontrado!", 3); return end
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
            if obj:IsA("Model") and obj ~= LocalPlayer.Character and obj ~= State.DesyncGhost then pcall(checkAnimal, obj) end
        end
        if not closest then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and obj ~= LocalPlayer.Character and obj ~= State.DesyncGhost then pcall(checkAnimal, obj) end
            end
        end
        if closest and closest.Parent then
            safeTeleport(closest.CFrame + Vector3.new(0,5,0), Config.TeleportSpeed, function()
                if closest and closest.Parent then return closest.CFrame + Vector3.new(0,5,0) end
                return nil
            end)
            Library:Notify("TP Animal: teleportando... ("..math.floor(shortest).."m) — "..animalCount.." animais", 4)
        else
            Library:Notify("TP Animal: nenhum animal encontrado (checados: "..checkedCount..")", 4)
        end
    end)
    if not ok then Library:Notify("TP Animal ERRO: "..tostring(err):sub(1,100), 6) end
end

-- ============================================================
-- WALKFLING
-- ============================================================
local function startWalkFling()
    if State.ScriptClosed then return end
    State.WalkFlinging = false
    task.wait()
    State.WalkFlinging = true
    Config.Noclip = true
    task.spawn(function()
        while State.WalkFlinging and not State.ScriptClosed do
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
    if State.ScriptClosed then return end
    if State.DayNightConnection then State.DayNightConnection:Disconnect(); State.DayNightConnection = nil end
    Config.ForceDay = (mode == "day")
    Config.ForceNight = (mode == "night")
    if mode == "day" then State.DayNightConnection = RunService.RenderStepped:Connect(function() if State.ScriptClosed then return end Lighting.ClockTime = 14 end)
    elseif mode == "night" then State.DayNightConnection = RunService.RenderStepped:Connect(function() if State.ScriptClosed then return end Lighting.ClockTime = 0 end) end
end

local function setFullbright(state)
    if State.ScriptClosed then return end
    if State.FullbrightConnection then State.FullbrightConnection:Disconnect(); State.FullbrightConnection = nil end
    State.Fullbright = state
    if state then
        State.FullbrightConnection = RunService.RenderStepped:Connect(function()
            if State.ScriptClosed then return end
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
    if State.ScriptClosed then return end
    State.Xray = state
    for _, part in ipairs(Workspace:GetDescendants()) do
        if part:IsA("BasePart") and not part.Parent:FindFirstChildOfClass("Humanoid") and part ~= State.DesyncGhost then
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
    if State.ScriptClosed then return end
    if State.Xray then
        plr.CharacterAdded:Connect(function(char)
            if State.ScriptClosed then return end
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
-- LOOPS PRINCIPAIS (v10 com ScriptClosed)
-- ============================================================
RunService.Stepped:Connect(function()
    if State.ScriptClosed then return end
    pcall(function()
        enforceFallProtection()
        if Config.FlyEnabled then enforceFlyProtection() end
    end)
end)

RunService.RenderStepped:Connect(function()
    if State.ScriptClosed then return end
    pcall(function()
        Camera = Workspace.CurrentCamera
        if Camera and Config.CameraFOV then Camera.FieldOfView = Config.CameraFOV end
        if Camera then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and (Config.FlyEnabled or Config.DesyncEnabled) and Camera.CameraSubject ~= hum then
                Camera.CameraSubject = hum
            end
        end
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
    if State.ScriptClosed then return end
    pcall(function()
        local char = LocalPlayer.Character; if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = getRoot(char)
        if hum and Config.SpeedEnabled and not Config.DesyncEnabled then hum.WalkSpeed = Config.SpeedValue end
        if hum and Config.JumpEnabled and not Config.DesyncEnabled then hum.UseJumpPower = true; hum.JumpPower = Config.JumpValue end

        -- Noclip otimizado (sem varrer Workspace nem personagem a cada frame)
        local wantNoclip = (Config.Noclip or State.WalkFlinging) and hum and not hum.SeatPart and hum:GetState() ~= Enum.HumanoidStateType.Seated
        if wantNoclip ~= State.NoclipApplied then
            State.NoclipApplied = wantNoclip
            applyNoclipToCharacter(wantNoclip)
        end

        enforceFallProtection()
        if Config.FlyEnabled then
            enforceFlyProtection()
            -- Reforço extra de vida no Heartbeat (Fly parado)
            if hum then
                if hum.MaxHealth < 1e9 then hum.MaxHealth = 1e9 end
                if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
                if hum:GetState() == Enum.HumanoidStateType.Dead then
                    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
                end
            end
        end
    end)
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if State.ScriptClosed then return end
    if input.KeyCode == Enum.KeyCode.E and not Config.FlyEnabled and not Config.DesyncEnabled then State.AimHeld = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.E then State.AimHeld = false end
end)

-- ============================================================
-- JANELA OBSIDIAN
-- ============================================================
local Window = Library:CreateWindow({
    Title = "Choco Hub",
    Footer = "Westbound",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Center = true,
    AutoShow = true,
    NotifySide = "Right",
    Resizable = true,
    ShowCustomCursor = true,
})

local Tabs = {
    Combat    = Window:AddTab("Combat", "swords"),
    ESP       = Window:AddTab("ESP", "eye"),
    Player    = Window:AddTab("Player", "user"),
    Client    = Window:AddTab("Client", "settings"),
    Commands  = Window:AddTab("Comandos", "terminal"),
    AntiKicks = Window:AddTab("Anti Kicks", "shield"),
}

-- ============================================================
-- ABA COMBAT
-- ============================================================
local CombatLeft  = Tabs.Combat:AddLeftGroupbox("Aimbot")
local CombatRight = Tabs.Combat:AddRightGroupbox("Wallbang")

CombatLeft:AddToggle("AimbotPlayers", {Text = "Aimbot Jogadores", Default = false, Callback = function(v) Config.AimbotPlayers = v end})
CombatLeft:AddToggle("AimbotAnimals", {Text = "Aimbot Animais", Default = false, Callback = function(v) Config.AimbotAnimals = v end})
CombatLeft:AddToggle("TeamCheck", {Text = "Team Check", Default = true, Callback = function(v) Config.TeamCheck = v end})
CombatLeft:AddDropdown("MyTeam", {Text = "Alvo", Values = {"All","Cowboy","Outlaw"}, Default = 1, Multi = false, Callback = function(v) Config.MyTeam = v end})
CombatLeft:AddDropdown("AimbotAnimalFilter", {Text = "Filtro Animal", Values = {"All","Legendary","Rare","Wolf","Coyote","Bison","Bear","GrizzlyBear","BlackBear","Deer","Fox","Moose","Boar","Rabbit"}, Default = 1, Multi = false, Callback = function(v) Config.AimbotSpecificAnimal = v end})
CombatLeft:AddDropdown("AimMode", {Text = "Modo de Mira", Values = {"Auto-Lock","Hold"}, Default = 1, Multi = false, Callback = function(v) Config.AimMode = v end})
CombatLeft:AddSlider("AimbotFOV", {Text = "FOV", Default = 350, Min = 20, Max = 800, Rounding = 0, Callback = function(v) Config.FOV = v end})
CombatLeft:AddSlider("AimbotSmooth", {Text = "Suavizacao", Default = 1, Min = 0.05, Max = 1, Rounding = 2, Callback = function(v) Config.Smoothness = v end})
CombatLeft:AddSlider("AimbotDistance", {Text = "Distancia Max", Default = 500, Min = 50, Max = 3000, Rounding = 0, Callback = function(v) Config.MaxDistance = v end})

CombatRight:AddToggle("Wallbang", {
    Text = "Wallbang v6 (FindPartOnRayWithIgnoreList + fallback)",
    Default = false,
    Tooltip = "Atravessa paredes para acertar inimigos. Fallback seguro para nao travar a arma.",
    Callback = function(v) setWallbang(v) end
})
CombatRight:AddButton({
    Text = "Debug: Capturar Tiro (5s)",
    Tooltip = "Ativa captura 5s no F9 (Raycast/FindPartOnRay/Remotes).",
    Func = function()
        installNamecallHook()
        State.DebugCaptureUntil = tick() + 5
        Library:Notify("Captura 5s ativada — atire e veja o F9", 5)
    end
})
CombatRight:AddButton({
    Text = "Debug: Listar Remotes de Arma",
    Tooltip = "Lista no F9 todos os remotes relacionados a armas",
    Func = function()
        print("=== REMOTES DE ARMA ===")
        local count = 0
        for _, container in ipairs({game:GetService("ReplicatedStorage"), Workspace}) do
            for _, obj in ipairs(container:GetDescendants()) do
                if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                    local n = obj.Name:lower()
                    if n:find("gun") or n:find("hit") or n:find("shoot") or n:find("bullet") or n:find("fire") or n:find("damage") or n:find("shot") or n:find("weapon") then
                        print("  " .. obj:GetFullName() .. " [" .. obj.ClassName .. "]")
                        count = count + 1
                    end
                end
            end
        end
        print("=== Total: " .. count .. " ===")
        Library:Notify("Remotes listados no F9 — " .. count .. " encontrados", 5)
    end
})

-- ============================================================
-- ABA ESP
-- ============================================================
local ESPLeft  = Tabs.ESP:AddLeftGroupbox("Entidades")
local ESPRight = Tabs.ESP:AddRightGroupbox("Config")

ESPLeft:AddDropdown("ESPAnimalFilter", {Text = "Filtro Animal", Values = {"All","Legendary","Rare","Wolf","Coyote","Bison","Bear","GrizzlyBear","BlackBear","Deer","Fox","Moose","Boar","Rabbit"}, Default = 1, Multi = false, Callback = function(v) Config.ESPSpecificAnimal = v end})
ESPLeft:AddToggle("ESPAnimals", {Text = "ESP Animais", Default = false, Callback = function(v) Config.ESPAnimals = v; if not v then task.defer(updateESP) end end})
ESPLeft:AddToggle("ESPHorses", {Text = "ESP Cavalos", Default = false, Callback = function(v) Config.ESPHorses = v end})
ESPLeft:AddToggle("ESPChests", {Text = "ESP Baus", Default = false, Callback = function(v) Config.ESPChests = v end})
ESPLeft:AddToggle("ESPPlayers", {Text = "ESP Jogadores", Default = false, Callback = function(v) Config.ESPPlayers = v end})

ESPRight:AddSlider("ESPMaxDistance", {Text = "Distancia Max ESP", Default = 1200, Min = 100, Max = 5000, Rounding = 0, Callback = function(v) Config.ESPMaxDistance = v end})
ESPRight:AddButton({Text = "Limpar ESP", Func = function() clearAllESP(); Library:Notify("ESP: cache limpo!", 3) end})

-- ============================================================
-- ABA PLAYER
-- ============================================================
local PlayerLeft  = Tabs.Player:AddLeftGroupbox("Movimento")
local PlayerRight = Tabs.Player:AddRightGroupbox("Cavalo / TP Animal")

PlayerLeft:AddToggle("SpeedHack", {Text = "Speed Hack", Default = false, Callback = function(v) Config.SpeedEnabled = v end})
PlayerLeft:AddSlider("SpeedValue", {Text = "Velocidade", Default = 60, Min = 16, Max = 60, Rounding = 0, Callback = function(v) Config.SpeedValue = v end})
PlayerLeft:AddToggle("JumpPower", {Text = "Jump Power", Default = false, Callback = function(v) Config.JumpEnabled = v end})
PlayerLeft:AddSlider("JumpValue", {Text = "Altura do Pulo", Default = 120, Min = 50, Max = 500, Rounding = 0, Callback = function(v) Config.JumpValue = v end})
PlayerLeft:AddToggle("Fly", {
    Text = "Fly AGRESSIVO [E sobe | SHIFT desce]",
    Default = false,
    Tooltip = "Protecao anti-death + jitter parado. Compativel com Desync.",
    Callback = function(v)
        Config.FlyEnabled = v
        if v then
            State.AimHeld = false
            setHardProtection(true)
            enforceFlyProtection()
            startFly()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then ensureCameraOnHumanoid(hum) end
            Library:Notify("Fly AGRESSIVO ativado — E sobe | SHIFT desce | jitter anti-deteccao", 5)
        else
            stopFly()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    ensureCameraOnHumanoid(hum)
                    if not Config.DesyncEnabled and not Config.AntiFallAll then
                        local origMax = (hum.MaxHealth < 1e8) and hum.MaxHealth or 100
                        pcall(function()
                            hum.MaxHealth = origMax
                            hum.Health = origMax
                            hum.BreakJointsOnDeath = true
                            hum.RequiresNeck = true
                            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                            hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
                            hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
                            hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                        end)
                        HardProtect.Enabled = false
                    end
                end
            end
        end
    end
})
PlayerLeft:AddSlider("FlySpeed", {Text = "Velocidade do Fly", Default = 80, Min = 20, Max = 300, Rounding = 0, Callback = function(v) Config.FlySpeed = v end})
PlayerLeft:AddToggle("Noclip", {Text = "Noclip (otimizado)", Default = false, Callback = function(v) Config.Noclip = v end})
PlayerLeft:AddToggle("AntiFall", {
    Text = "Anti Fall", Default = false,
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
            Library:Notify("Anti Fall ativado!", 3)
        end
    end
})

PlayerRight:AddButton({
    Text = "Teleportar para o Meu Cavalo",
    Tooltip = "Teleporta suavemente para o SEU cavalo (ou o mais proximo se nao detectar dono)",
    Func = function() teleportToMyHorse() end
})
PlayerRight:AddButton({Text = "Desmontar", Func = function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.Sit = false; State.HorseMounted = false; State.FallbackMounted = false; Library:Notify("Desmontado!", 3) end
    end
end})
PlayerRight:AddDropdown("TPRarity", {Text = "Raridade", Values = {"All","Legendary","Rare","Comum"}, Default = 1, Multi = false, Callback = function(v) Config.AnimalTPRarity = v end})
PlayerRight:AddButton({Text = "TP Animal", Func = function() teleportToNearestAnimalByRarity(Config.AnimalTPRarity) end})
PlayerRight:AddSlider("TPSpeed", {Text = "Velocidade do TP", Default = 350, Min = 100, Max = 800, Rounding = 0, Callback = function(v) Config.TeleportSpeed = v end})
PlayerRight:AddButton({Text = "Parar TP", Func = function() stopTeleport(); Library:Notify("TP parado!", 2) end})

-- ============================================================
-- ABA CLIENT
-- ============================================================
local ClientLeft  = Tabs.Client:AddLeftGroupbox("Notificacoes / Tempo")
local ClientRight = Tabs.Client:AddRightGroupbox("Visual / Performance")

ClientLeft:AddToggle("JoinLeaveNotify", {Text = "Notificacoes de Entrada/Saida", Default = false, Callback = function(v) Config.JoinLeaveNotify = v; if v then ensureNotifyGui(); Library:Notify("Notificacoes ativadas.", 3) end end})
ClientLeft:AddToggle("ForceDay", {Text = "Day Time", Default = false, Callback = function(v) setForceTime(v and "day" or nil) end})
ClientLeft:AddToggle("ForceNight", {Text = "Night Time", Default = false, Callback = function(v) setForceTime(v and "night" or nil) end})

ClientRight:AddSlider("CameraFOV", {Text = "FOV Camera", Default = 70, Min = 40, Max = 120, Rounding = 0, Callback = function(v) Config.CameraFOV = v; if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = v end end})
ClientRight:AddToggle("Fullbright", {Text = "Fullbright", Default = false, Callback = function(v) setFullbright(v) end})
ClientRight:AddToggle("Xray", {Text = "Xray", Default = false, Callback = function(v) setXray(v) end})
ClientRight:AddButton({Text = "Remove Fog", Func = function() Lighting.FogEnd = 1000000; Lighting.FogStart = 0 end})
ClientRight:AddButton({Text = "No Shadows", Func = function() Lighting.GlobalShadows = false end})
ClientRight:AddButton({Text = "FPS Boost", Func = function()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Smoke") or v:IsA("Fire") then v.Enabled = false end
        if v:IsA("Texture") or v:IsA("Decal") then v:Destroy() end
    end
    settings().Rendering.QualityLevel = 1
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 1000000
    Library:Notify("FPS Boost ativado!", 4)
end})

-- ============================================================
-- ABA COMANDOS
-- ============================================================
local CmdLeft  = Tabs.Commands:AddLeftGroupbox("Fling / Utilidades")
local CmdRight = Tabs.Commands:AddRightGroupbox("Goto Seguro")

CmdLeft:AddToggle("WalkFling", {Text = "WalkFling", Default = false, Callback = function(v) if v then startWalkFling() else stopWalkFling() end end})
CmdLeft:AddButton({Text = "Rejoin Server", Func = function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end})
CmdLeft:AddButton({Text = "Server Hop", Func = function()
    local ts = game:GetService("TeleportService"); local hs = game:GetService("HttpService"); local servers = {}
    local ok, req = pcall(function() return game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100") end)
    if not ok then return end
    local data = hs:JSONDecode(req)
    for _, v in pairs(data.data) do if v.playing < v.maxPlayers and v.id ~= game.JobId then table.insert(servers, v.id) end end
    if #servers > 0 then ts:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer) end
end})

CmdRight:AddButton({Text = "Goto Proximo (SUAVE)", Func = function()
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
        local ok, msg = safeGoto(closestRoot)
        Library:Notify(msg.." ("..math.floor(dist).."m)", 3)
    else Library:Notify("Nenhum jogador proximo.", 3) end
end})

local function getOtherPlayerList()
    local list = {"Nenhum"}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.Name) end
    end
    return list
end

local GotoDropdown = CmdRight:AddDropdown("GotoTarget", {Text = "Jogador", Values = getOtherPlayerList(), Default = 1, Multi = false, Callback = function(v) if v and v ~= "Nenhum" then Config.GotoTarget = v else Config.GotoTarget = nil end end})

Players.PlayerAdded:Connect(function()
    task.wait(0.3)
    pcall(function() if GotoDropdown and GotoDropdown.SetValues then GotoDropdown:SetValues(getOtherPlayerList()) end end)
end)
Players.PlayerRemoving:Connect(function(leaving)
    task.wait(0.3)
    pcall(function() if GotoDropdown and GotoDropdown.SetValues then GotoDropdown:SetValues(getOtherPlayerList()) end end)
    if Config.GotoTarget == leaving.Name then Config.GotoTarget = nil end
end)

CmdRight:AddButton({Text = "Atualizar Lista", Func = function()
    pcall(function() if GotoDropdown and GotoDropdown.SetValues then GotoDropdown:SetValues(getOtherPlayerList()) end end)
    Library:Notify("Lista atualizada!", 2)
end})
CmdRight:AddButton({Text = "Goto Selecionado (SUAVE)", Func = function()
    local targetName = Config.GotoTarget
    if not targetName then Library:Notify("Selecione um jogador!", 3); return end
    local plr = Players:FindFirstChild(targetName)
    if plr and plr.Character then
        local r = plr.Character:FindFirstChild("HumanoidRootPart")
        if r then
            local ok, msg = safeGoto(r)
            Library:Notify(msg.." -> "..targetName, 3)
        else Library:Notify("Alvo sem root!", 3) end
    else Library:Notify("Jogador nao encontrado!", 3) end
end})
CmdRight:AddButton({Text = "Parar TP", Func = function() stopTeleport(); Library:Notify("TP parado!", 2) end})

CmdLeft:AddButton({Text = "Reset Character", Func = function()
    if Config.DesyncEnabled then stopDesync() end
    State.ManualReset = true
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.Health = 0 end) end
        if not hum or hum.Health > 0 then pcall(function() char:BreakJoints() end) end
    end
    Library:Notify("Reset ativado.", 3)
    task.delay(5, function() State.ManualReset = false end)
end})
CmdLeft:AddButton({Text = "Infinite Jump", Func = function()
    UserInputService.JumpRequest:Connect(function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
    Library:Notify("Infinite Jump ativado!", 4)
end})
CmdLeft:AddButton({Text = "Copy JobId", Func = function() if setclipboard then setclipboard(game.JobId) end; Library:Notify("JobId copiado!", 3) end})
CmdLeft:AddButton({Text = "Copy PlaceId", Func = function() if setclipboard then setclipboard(tostring(game.PlaceId)) end; Library:Notify("PlaceId copiado!", 3) end})

-- ============================================================
-- ABA ANTI KICKS
-- ============================================================
local AntiLeft = Tabs.AntiKicks:AddLeftGroupbox("Anti Kicks")
local AntiRight = Tabs.AntiKicks:AddRightGroupbox("Anti Input / Desync")

AntiLeft:AddToggle("BestAntiKick", {Text = "Best Anti-Kick", Default = false, Callback = function(v) toggleBestAntiKick(v) end})
AntiLeft:AddToggle("BestBestAntiKick", {Text = "Best Best Anti-Kick", Default = false, Callback = function(v) setBestBestAntiKick(v); if v then Library:Notify("Best Best Anti-Kick ativado!", 4) end end})
AntiLeft:AddToggle("BestBestBestAntiKick", {
    Text = "Best Best Best Anti-Kick (tudo + Anti Input 1000)",
    Default = false,
    Tooltip = "Ativa Best Anti-Kick, Best Best Anti-Kick e Anti Input 1000 de uma vez.",
    Callback = function(v) setBestBestBestAntiKick(v) end
})

AntiLeft:AddToggle("Desync", {
    Text = "Desync (Cliente x Servidor + Ghost + Anti-Morte)",
    Default = false,
    Tooltip = "Trava posicao no servidor, cria Ghost, impede morte, spoof de dano e anti-fall. Sincroniza ao desligar.",
    Callback = function(v)
        if v then startDesync() else stopDesync() end
    end
})

AntiRight:AddToggle("AntiInput", {Text = "Anti Input (distancia fixa 1000)", Default = false, Callback = function(v) Config.AntiInput = v; setAntiInput(v); if v then Library:Notify("Anti Input ativado!", 4) end end})

-- ============================================================
-- FOV CIRCLE
-- ============================================================
pcall(function()
    local c = Drawing.new("Circle")
    c.Thickness = 2; c.NumSides = 60; c.Transparency = 0.6; c.Filled = false
    c.Color = Color3.fromRGB(255,255,255)
    State.FOVCircle = c
end)

-- ============================================================
-- CONFIG SAVING
-- ============================================================
SaveManager:SetLibrary(Library)
SaveManager:SetIgnoreIndexes({})
SaveManager:SetFolder("ChocoHub")
SaveManager:BuildConfigSection(Tabs.Client)
SaveManager:LoadAutoloadConfig()

ThemeManager:SetLibrary(Library)
ThemeManager:ApplyToTab(Tabs.Client)

installNamecallHook()

-- ============================================================
-- RIGHT SHIFT FECHA O SCRIPT E BLOQUEIA CTRL
-- ============================================================
local function closeScript()
    if State.ScriptClosed then return end
    State.ScriptClosed = true

    -- Parar conexões específicas
    if State.DesyncConnection then pcall(function() State.DesyncConnection:Disconnect() end) end
    if State.FlyConnection then pcall(function() State.FlyConnection:Disconnect() end) end
    if Teleport.Connection then pcall(function() Teleport.Connection:Disconnect() end) end
    if State.DayNightConnection then pcall(function() State.DayNightConnection:Disconnect() end) end
    if State.FullbrightConnection then pcall(function() State.FullbrightConnection:Disconnect() end) end

    -- Destruir notificações
    if State.NotifyGui then pcall(function() State.NotifyGui:Destroy() end) end

    -- Destruir janela Obsidian
    pcall(function()
        if Window then
            if Window.Destroy then Window:Destroy() end
            Window.Toggle = function() end
            Window.Show = function() end
            Window.Hide = function() end
        end
    end)
    pcall(function()
        if Library then
            if Library.Destroy then Library:Destroy() end
            Library.Toggle = function() end
        end
    end)
    pcall(function()
        local parent = (gethui and gethui()) or game:GetService("CoreGui")
        for _, gui in ipairs(parent:GetChildren()) do
            if gui:IsA("ScreenGui") then
                local n = gui.Name:lower()
                if n:find("obsidian") or n:find("library") or n:find("rayfield") then
                    gui:Destroy()
                end
            end
        end
    end)

    -- Destruir FOV circle
    if State.FOVCircle then pcall(function() State.FOVCircle:Remove() end) end

    -- Destruir fly ground / ghost
    destroyFlyGround()
    destroyDesyncGhost()

    -- Restaurar noclip (CanCollide)
    if State.NoclipApplied then
        State.NoclipApplied = false
        applyNoclipToCharacter(false)
    end

    -- Parar loops: flag ScriptClosed já faz isso
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        closeScript()
    end
end)
