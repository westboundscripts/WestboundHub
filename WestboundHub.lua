-- ============================================================
-- CHOCO HUB | Westbound - Fluent Version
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
-- FLUENT LIBRARY
-- ============================================================
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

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
    if not sg.Parent then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 360, 0, 200)
    frame.Position = UDim2.new(0.5, -180, 0.5, -100)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    frame.BorderSizePixel = 0
    frame.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 150, 255)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.3
    stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 44)
    title.BackgroundTransparency = 1
    title.Text = "Choco Hub — Key"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = frame

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -40, 0, 20)
    sub.Position = UDim2.new(0, 20, 0, 42)
    sub.BackgroundTransparency = 1
    sub.Text = "Digite a key para continuar"
    sub.TextColor3 = Color3.fromRGB(180, 180, 180)
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 12
    sub.Parent = frame

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -40, 0, 38)
    box.Position = UDim2.new(0, 20, 0, 72)
    box.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.PlaceholderText = "Key..."
    box.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
    box.Text = ""
    box.Font = Enum.Font.Gotham
    box.TextSize = 14
    box.ClearTextOnFocus = false
    box.Parent = frame

    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 6)
    boxCorner.Parent = box

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -40, 0, 38)
    btn.Position = UDim2.new(0, 20, 0, 128)
    btn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    btn.Text = "Entrar"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.AutoButtonColor = true
    btn.Parent = frame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -40, 0, 20)
    status.Position = UDim2.new(0, 20, 0, 172)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(255, 80, 80)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.Parent = frame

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
    AimbotPlayers = false,
    AimbotAnimals = false,
    AimMode = "Auto-Lock",
    TargetPart = "Head",
    FOV = 350,
    MaxDistance = 300,
    Smoothness = 1,
    TeamCheck = true,
    MyTeam = "Auto",
    AimbotSpecificAnimal = "All",
    Wallbang = false,
    JoinLeaveNotify = false,

    ESPPlayers = false,
    ESPAnimals = false,
    ESPHorses = false,
    ESPChests = false,
    ESPSpecificAnimal = "All",
    ESPMaxDistance = 1200,

    ESPColorCowboy = Color3.fromRGB(0, 150, 255),
    ESPColorOutlaw = Color3.fromRGB(255, 50, 50),
    ESPColorNeutral = Color3.fromRGB(0, 255, 120),
    ESPColorAnimal = Color3.fromRGB(255, 165, 0),
    ESPColorLegendary = Color3.fromRGB(255, 215, 0),
    ESPColorHorse = Color3.fromRGB(200, 100, 255),
    ESPColorChest = Color3.fromRGB(255, 255, 0),

    SpeedEnabled = false,
    SpeedValue = 60,
    JumpEnabled = false,
    JumpValue = 120,
    FlyEnabled = false,
    FlySpeed = 80,
    Noclip = false,

    AntiFallAll = false,
    AntiInput = false,
    AntiInputMaxDistance = 50,

    TeleportSpeed = 350,
    GotoTarget = nil,

    ForceDay = false,
    ForceNight = false,
    CameraFOV = 70,
    AnimalTPRarity = "Legendary",
}

local State = {
    AimHeld = false,
    LockedTarget = nil,
    FOVCircle = nil,
    ESPCache = {},
    WalkFlinging = false,
    Fullbright = false,
    Xray = false,
    DayNightConnection = nil,
    FullbrightConnection = nil,
    XrayPlayerHighlights = {},
    Teleporting = false,
    LastSafePosition = nil,
    SpawnGraceUntil = 0,
    ManualReset = false,
    HorseMounted = false,
    FallbackMounted = false,
    FlyBodyVelocity = nil,
    FlyBodyGyro = nil,
    FlyConnection = nil,
    OriginalFallenDestroyHeight = Workspace.FallenPartsDestroyHeight,
    RaycastHookInstalled = false,
    NotifyGui = nil,
    NotifyContainer = nil,
}

-- ============================================================
-- FUNCOES BASICAS (idênticas)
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
    local root = getRoot(char)
    if not root then return false end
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

-- [Todas as funções de team detection, animal, horse, hardprotect,
--  wallbang, fly, anti-input, goto, safe-teleport, anti-kick, aimbot,
--  ESP, TP animal, walkfling, day/night, xray — permanecem IGUAIS
--  ao script original. Copie-as do original.]

-- ... (colar aqui as funções: getRawTeamName, getTeamType, isAnimalName,
--      notificações, isHorseModel, mountOnHorse, HardProtect,
--      installWallbangRaycastHook, enforceFlyProtection,
--      enforceFallProtection, startFly/stopFly, installAnti267Hooks,
--      installAntiInputHooks, instantGoto, safeTeleport,
--      updateAimbot, updateESP, teleportToNearestAnimalByRarity,
--      startWalkFling/stopWalkFling, setForceTime, setFullbright,
--      setXray, clearXrayPlayerHighlights)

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
    Combat = Window:AddTab({ Title = "Combat", Icon = "swords" }),
    ESP = Window:AddTab({ Title = "ESP", Icon = "eye" }),
    Player = Window:AddTab({ Title = "Player", Icon = "user" }),
    Client = Window:AddTab({ Title = "Client", Icon = "settings" }),
    Commands = Window:AddTab({ Title = "Comandos", Icon = "terminal" }),
    AntiKicks = Window:AddTab({ Title = "Anti Kicks", Icon = "shield" }),
}

local Options = Fluent.Options
Window:SelectTab(1)

-- ============================================================
-- ABA COMBAT
-- ============================================================
local CombatTab = Tabs.Combat
CombatTab:AddSection({ Title = "Aimbot" })

CombatTab:AddToggle("AimbotPlayers", {
    Title = "Aimbot Jogadores",
    Default = false,
    Callback = function(v) Config.AimbotPlayers = v end
})
CombatTab:AddToggle("AimbotAnimals", {
    Title = "Aimbot Animais",
    Default = false,
    Callback = function(v) Config.AimbotAnimals = v end
})
CombatTab:AddToggle("TeamCheck", {
    Title = "Team Check",
    Default = true,
    Callback = function(v) Config.TeamCheck = v end
})
CombatTab:AddDropdown("MyTeam", {
    Title = "Meu Time (Alvo)",
    Values = { "Auto", "Cowboy", "Outlaw" },
    Default = 1,
    Multi = false,
    Callback = function(v) Config.MyTeam = v end
})
CombatTab:AddDropdown("AimbotAnimalFilter", {
    Title = "Filtro Animal",
    Values = { "All", "Legendary", "Rare", "Wolf", "Coyote", "Bison", "Bear", "GrizzlyBear", "BlackBear", "Deer", "Fox", "Moose", "Boar", "Rabbit" },
    Default = 1,
    Multi = false,
    Callback = function(v) Config.AimbotSpecificAnimal = v end
})
CombatTab:AddDropdown("AimMode", {
    Title = "Modo de Mira",
    Values = { "Auto-Lock", "Hold" },
    Default = 1,
    Multi = false,
    Callback = function(v) Config.AimMode = v end
})
CombatTab:AddSlider("AimbotFOV", {
    Title = "FOV",
    Value = 350,
    Min = 20,
    Max = 800,
    Rounding = 0,
    Callback = function(v) Config.FOV = v end
})
CombatTab:AddSlider("AimbotSmooth", {
    Title = "Suavizacao",
    Value = 1,
    Min = 0.05,
    Max = 1,
    Rounding = 2,
    Callback = function(v) Config.Smoothness = v end
})
CombatTab:AddSlider("AimbotDistance", {
    Title = "Distancia Max",
    Value = 300,
    Min = 50,
    Max = 2000,
    Rounding = 0,
    Callback = function(v) Config.MaxDistance = v end
})

CombatTab:AddSection({ Title = "Wallbang" })
CombatTab:AddToggle("Wallbang", {
    Title = "Atirar Atraves das Paredes",
    Default = false,
    Callback = function(v) setWallbang(v) end
})

-- ============================================================
-- ABA ESP
-- ============================================================
local ESPTab = Tabs.ESP
ESPTab:AddSection({ Title = "Entidades" })

ESPTab:AddDropdown("ESPAnimalFilter", {
    Title = "Filtro Animal",
    Values = { "All", "Legendary", "Rare", "Wolf", "Coyote", "Bison", "Bear", "GrizzlyBear", "BlackBear", "Deer", "Fox", "Moose", "Boar", "Rabbit" },
    Default = 1,
    Multi = false,
    Callback = function(v) Config.ESPSpecificAnimal = v end
})
ESPTab:AddToggle("ESPAnimals", {
    Title = "ESP Animais",
    Default = false,
    Callback = function(v)
        Config.ESPAnimals = v
        if not v then task.defer(updateESP) end
    end
})
ESPTab:AddToggle("ESPHorses", {
    Title = "ESP Cavalos",
    Default = false,
    Callback = function(v) Config.ESPHorses = v end
})
ESPTab:AddToggle("ESPChests", {
    Title = "ESP Baus",
    Default = false,
    Callback = function(v) Config.ESPChests = v end
})
ESPTab:AddToggle("ESPPlayers", {
    Title = "ESP Jogadores",
    Default = false,
    Callback = function(v) Config.ESPPlayers = v end
})
ESPTab:AddSlider("ESPMaxDistance", {
    Title = "Distancia Max ESP",
    Value = 1200,
    Min = 100,
    Max = 5000,
    Rounding = 0,
    Callback = function(v) Config.ESPMaxDistance = v end
})
ESPTab:AddButton({
    Title = "Limpar ESP",
    Description = "Remove todos os highlights/billboards",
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
    Title = "Speed Hack",
    Default = false,
    Callback = function(v) Config.SpeedEnabled = v end
})
PlayerTab:AddSlider("SpeedValue", {
    Title = "Velocidade",
    Value = 60,
    Min = 16,
    Max = 60,
    Rounding = 0,
    Callback = function(v) Config.SpeedValue = v end
})
PlayerTab:AddToggle("JumpPower", {
    Title = "Jump Power",
    Default = false,
    Callback = function(v) Config.JumpEnabled = v end
})
PlayerTab:AddSlider("JumpValue", {
    Title = "Altura do Pulo",
    Value = 120,
    Min = 50,
    Max = 500,
    Rounding = 0,
    Callback = function(v) Config.JumpValue = v end
})
PlayerTab:AddToggle("Fly", {
    Title = "Fly",
    Default = false,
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
    Title = "Velocidade do Fly",
    Value = 80,
    Min = 20,
    Max = 300,
    Rounding = 0,
    Callback = function(v) Config.FlySpeed = v end
})
PlayerTab:AddToggle("Noclip", {
    Title = "Noclip",
    Default = false,
    Callback = function(v) Config.Noclip = v end
})
PlayerTab:AddToggle("AntiFall", {
    Title = "Anti Fall",
    Default = false,
    Callback = function(v)
        Config.AntiFallAll = v
        if v then
            setHardProtection(true)
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.MaxHealth = 1e9
                    hum.Health = 1e9
                    hum.BreakJointsOnDeath = false
                    hum.RequiresNeck = false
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
    Default = 1,
    Multi = false,
    Callback = function(v) Config.AnimalTPRarity = v end
})
PlayerTab:AddButton({
    Title = "TP Animal",
    Callback = function() teleportToNearestAnimalByRarity(Config.AnimalTPRarity) end
})
PlayerTab:AddSlider("TPSpeed", {
    Title = "Velocidade do TP",
    Value = 350,
    Min = 100,
    Max = 800,
    Rounding = 0,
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
    Title = "Notificacoes de Entrada/Saida",
    Default = false,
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
    Title = "Day Time",
    Default = false,
    Callback = function(v) setForceTime(v and "day" or nil) end
})
ClientTab:AddToggle("ForceNight", {
    Title = "Night Time",
    Default = false,
    Callback = function(v) setForceTime(v and "night" or nil) end
})

ClientTab:AddSection({ Title = "Visual" })
ClientTab:AddSlider("CameraFOV", {
    Title = "FOV Camera",
    Value = 70,
    Min = 40,
    Max = 120,
    Rounding = 0,
    Callback = function(v)
        Config.CameraFOV = v
        if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = v end
    end
})
ClientTab:AddToggle("Fullbright", {
    Title = "Fullbright",
    Default = false,
    Callback = function(v) setFullbright(v) end
})
ClientTab:AddToggle("Xray", {
    Title = "Xray",
    Default = false,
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
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Smoke") or v:IsA("Fire") then
                v.Enabled = false
            end
            if v:IsA("Texture") or v:IsA("Decal") then
                v:Destroy()
            end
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
    Title = "WalkFling",
    Default = false,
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
            return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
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
        local char = LocalPlayer.Character
        if not char then return end
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end
        local closestPlayer, closestRoot, dist = nil, nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local r = p.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = (myRoot.Position - r.Position).Magnitude
                    if d < dist then
                        closestPlayer = p; closestRoot = r; dist = d
                    end
                end
            end
        end
        if closestRoot then
            local ok, msg = instantGoto(closestRoot)
            Fluent:Notify({ Title = "Goto", Content = msg .. " (" .. math.floor(dist) .. "m)", Duration = 3 })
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
    Default = 1,
    Multi = false,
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
            Fluent:Notify({ Title = "Goto", Content = "Selecione um jogador!", Duration = 3 })
            return
        end
        local plr = Players:FindFirstChild(targetName)
        if plr and plr.Character then
            local r = plr.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local ok, msg = instantGoto(r)
                Fluent:Notify({ Title = "Goto", Content = msg .. " -> " .. targetName, Duration = 3 })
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
    Title = "Best Anti-Kick",
    Default = false,
    Callback = function(v) toggleBestAntiKick(v) end
})
AntiTab:AddToggle("BestBestAntiKick", {
    Title = "Best Best Anti-Kick",
    Default = false,
    Callback = function(v)
        setBestBestAntiKick(v)
        if v then
            Fluent:Notify({ Title = "Best Best Anti-Kick", Content = "Ativado!", Duration = 4 })
        end
    end
})

AntiTab:AddSection({ Title = "Anti Input" })
AntiTab:AddToggle("AntiInput", {
    Title = "Anti Input",
    Default = false,
    Callback = function(v)
        Config.AntiInput = v
        setAntiInput(v)
        if v then
            Fluent:Notify({ Title = "Anti Input", Content = "Modo Muralha ativado!", Duration = 4 })
        end
    end
})
AntiTab:AddSlider("AntiInputDist", {
    Title = "Distancia Max",
    Value = 50,
    Min = 10,
    Max = 200,
    Rounding = 0,
    Callback = function(v) Config.AntiInputMaxDistance = v end
})

-- ============================================================
-- INIT
-- ============================================================
pcall(function()
    local c = Drawing.new("Circle")
    c.Thickness = 2
    c.NumSides = 60
    c.Transparency = 0.6
    c.Filled = false
    c.Color = Color3.fromRGB(255, 255, 255)
    State.FOVCircle = c
end)

-- ============================================================
-- ADICIONA CONFIG SAVING OPCIONAL (Fluent tem suporte nativo)
-- ============================================================
InterfaceManager:SetLibrary(Fluent)
SaveManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
InterfaceManager:SetFolder("ChocoHub")
SaveManager:SetFolder("ChocoHub/Westbound")
SaveManager:BuildConfigSection(Tabs.Client)
InterfaceManager:ApplySave("ChocoHub/Westbound/Default.json")
