-- ============================================================
-- WESTBOUND TITAN HUB v30 | BEST HUNTER EDITION
-- + Anti Fall (TUDO) | Best Best ANTI KICK | Anti Input
-- + Spectate Fix v30 | Safe Teleport (micro-tween) | TP Animal fix
-- + Aba "Anti Kicks" | SEM God Mode
-- Tecla do Menu: CTRL DIREITO
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ============================================================
-- CONFIG
-- ============================================================
local Config = {
    AimbotPlayers = false,
    AimbotAnimals = false,
    AimMode = "Auto-Lock",
    TargetPart = "Head",
    FOV = 350,
    MaxDistance = 500,
    Smoothness = 1,
    TeamCheck = true,
    AimTeamFilter = "All",
    AimbotSpecificAnimal = "All",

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

    TeleportSpeed = 250,

    Spectating = false,
    SpectateTarget = nil,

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
    BangLoop = nil,
    BangAnim = nil,
    BangTrack = nil,
    Fullbright = false,
    Xray = false,
    DayNightConnection = nil,
    FullbrightConnection = nil,
    XrayPlayerHighlights = {},
}

-- ============================================================
-- FUNÇÕES BÁSICAS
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

local function isTeamMate(plr)
    if not Config.TeamCheck then return false end
    if not LocalPlayer.Team or not plr.Team then return false end
    return LocalPlayer.Team == plr.Team
end

local function getTeamType(plr)
    if not plr.Team then return "Neutral" end
    local t = plr.Team.Name:lower()
    if t:find("cowboy") then return "Cowboy" end
    if t:find("outlaw") then return "Outlaw" end
    return "Neutral"
end

-- ============================================================
-- HARD PROTECTION v30
-- ============================================================
local HardProtect = {
    Enabled = false,
    HooksInstalled = false,
    OldTakeDamage = nil,
    OldChangeState = nil,
    OldBreakJoints = nil,
    OldNewIndex = nil,
    DiedConnections = {},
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

local function hookDiedEvent(hum)
    if not hum then return end
    local conn = hum.Died:Connect(function()
        if Config.AntiFallAll or Config.FlyEnabled then
            task.defer(function()
                pcall(function()
                    if hum and hum.Parent then
                        hum.Health = hum.MaxHealth
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end)
        end
    end)
    table.insert(HardProtect.DiedConnections, conn)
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
                if HardProtect.Enabled and isLocalHumanoid(self) then return end
                return HardProtect.OldTakeDamage(self, amount)
            end))
        end

        if hookfunction and hum.ChangeState then
            HardProtect.OldChangeState = hum.ChangeState
            hookfunction(hum.ChangeState, newcclosure(function(self, state)
                if HardProtect.Enabled and isLocalHumanoid(self) then
                    if state == Enum.HumanoidStateType.Dead
                       or state == Enum.HumanoidStateType.FallingDown
                       or state == Enum.HumanoidStateType.Ragdoll
                       or state == Enum.HumanoidStateType.PlatformStanding then
                        return
                    end
                end
                return HardProtect.OldChangeState(self, state)
            end))
        end

        if hookfunction and char.BreakJoints then
            HardProtect.OldBreakJoints = char.BreakJoints
            hookfunction(char.BreakJoints, newcclosure(function(self, ...)
                if HardProtect.Enabled and self == LocalPlayer.Character then return end
                return HardProtect.OldBreakJoints(self, ...)
            end))
        end

        local mt = getrawmetatable(game)
        if mt and not HardProtect.OldNewIndex then
            setreadonly(mt, false)
            HardProtect.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if HardProtect.Enabled and key == "Health"
                   and self:IsA("Humanoid")
                   and isLocalHumanoid(self)
                   and not checkcaller() then
                    if typeof(value) == "number" and value < self.MaxHealth then
                        return
                    end
                end
                return HardProtect.OldNewIndex(self, key, value)
            end)
            setreadonly(mt, true)
        end

        HardProtect.HooksInstalled = true
        hookDiedEvent(hum)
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
-- ANTI FALL ULTRA + ANTI RAGDOLL
-- ============================================================
local function enforceFallProtection()
    if not Config.AntiFallAll then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if not HardProtect.HooksInstalled then
        installHardProtection()
    end

    pcall(function()
        if hum.MaxHealth < 1e9 then
            hum.MaxHealth = 1e9
        end
        if hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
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
        if s == Enum.HumanoidStateType.Dead then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)

    if hum.PlatformStand then
        pcall(function() hum.PlatformStand = false end)
    end
    if hum.Sit then
        pcall(function() hum.Sit = false end)
    end
    pcall(function()
        local s = hum:GetState()
        if s == Enum.HumanoidStateType.FallingDown
           or s == Enum.HumanoidStateType.Ragdoll
           or s == Enum.HumanoidStateType.PlatformStanding then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)

    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root.Anchored then
        pcall(function() root.Anchored = false end)
    end

    if root then
        local v = root.Velocity
        if v.Y < -50 then
            root.Velocity = Vector3.new(v.X, -50, v.Z)
        end
    end
end

-- ============================================================
-- ANTI INPUT
-- ============================================================
local AntiInput = {
    Enabled = false,
    OldNewIndex = nil,
    OldPivotTo = nil,
    Hooked = false,
}

local function installAntiInputHooks()
    if AntiInput.Hooked then return end
    pcall(function()
        local mt = getrawmetatable(game)
        if mt and not AntiInput.OldNewIndex then
            setreadonly(mt, false)
            AntiInput.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if AntiInput.Enabled and key == "CFrame"
                   and self:IsA("BasePart")
                   and self.Name == "HumanoidRootPart"
                   and self.Parent == LocalPlayer.Character
                   and not checkcaller() then
                    if typeof(value) == "CFrame" then
                        local dist = (value.Position - self.Position).Magnitude
                        if dist > Config.AntiInputMaxDistance then
                            return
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
                    local root = getRoot(self)
                    if root and typeof(cframe) == "CFrame" then
                        local dist = (cframe.Position - root.Position).Magnitude
                        if dist > Config.AntiInputMaxDistance then
                            return
                        end
                    end
                end
                return AntiInput.OldPivotTo(self, cframe)
            end))
        end
    end)

    AntiInput.Hooked = true
end

local function setAntiInput(state)
    AntiInput.Enabled = state
    if state then
        installAntiInputHooks()
    end
end

-- ============================================================
-- SAFE TELEPORT (micro-tween) - burla delta check
-- ============================================================
local function safeTeleport(targetCFrame, speed)
    if not targetCFrame then return false end
    speed = speed or Config.TeleportSpeed or 250
    local char = LocalPlayer.Character
    if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return false end

    local startPos = root.Position
    local goalPos = targetCFrame.Position
    local totalDist = (goalPos - startPos).Magnitude
    if totalDist < 1 then return true end

    local wasAntiFall = Config.AntiFallAll
    if not wasAntiFall then
        Config.AntiFallAll = true
    end

    local elapsed = 0
    local duration = math.max(totalDist / speed, 0.1)
    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        pcall(function()
            if not root or not root.Parent then
                conn:Disconnect()
                return
            end
            elapsed = elapsed + dt
            local alpha = math.clamp(elapsed / duration, 0, 1)
            local newPos = startPos:Lerp(goalPos, alpha)
            root.CFrame = CFrame.new(newPos, root.CFrame.LookVector)
            if alpha >= 1 then
                conn:Disconnect()
                task.delay(1, function()
                    if not wasAntiFall then
                        Config.AntiFallAll = false
                    end
                end)
            end
        end)
    end)

    task.delay(5, function()
        if conn and conn.Connected then
            conn:Disconnect()
            if not wasAntiFall then
                Config.AntiFallAll = false
            end
        end
    end)

    return true
end

-- ============================================================
-- ANTI-KICK
-- ============================================================
local Hooks = {}
local function toggleNamecallAntiKick(state)
    if state then pcall(function()
        Hooks.OldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if not checkcaller() and (method == "Kick" or method:lower() == "kick") then
                if self == LocalPlayer or self == Players then return nil end
            end
            return Hooks.OldNamecall(self, ...)
        end))
    end) end
end

local function toggleLocalKickAntiKick(state)
    pcall(function()
        if hookfunction then
            if state then Hooks.OldLocalKick = LocalPlayer.Kick; hookfunction(LocalPlayer.Kick, newcclosure(function(...) return nil end))
            elseif Hooks.OldLocalKick then hookfunction(LocalPlayer.Kick, Hooks.OldLocalKick) end
        end
    end)
end

local function togglePlayersKickAntiKick(state)
    pcall(function()
        if hookfunction and Players.Kick then
            if state then Hooks.OldPlayersKick = Players.Kick; hookfunction(Players.Kick, newcclosure(function(...) return nil end))
            elseif Hooks.OldPlayersKick then hookfunction(Players.Kick, Hooks.OldPlayersKick) end
        end
    end)
end

local function toggleIndexAntiKick(state)
    pcall(function()
        local mt = getrawmetatable(game)
        if mt and mt.__index then
            setreadonly(mt, false)
            if state then
                if not Hooks.OldIndex then Hooks.OldIndex = mt.__index end
                mt.__index = newcclosure(function(self, key)
                    if not checkcaller() and key == "Kick" then return function() end end
                    return Hooks.OldIndex(self, key)
                end)
            elseif Hooks.OldIndex then mt.__index = Hooks.OldIndex end
            setreadonly(mt, true)
        end
    end)
end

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

local BestBestAntiKickState = {
    Enabled = false,
}

local function setBestBestAntiKick(state)
    BestBestAntiKickState.Enabled = state
    toggleNamecallAntiKick(state)
    toggleLocalKickAntiKick(state)
    togglePlayersKickAntiKick(state)
    toggleIndexAntiKick(state)
    toggleBestAntiKick(state)
end

-- ============================================================
-- AIMBOT
-- ============================================================
local function getClosestTarget(isAnimalTarget)
    Camera = Workspace.CurrentCamera
    local myRoot = getRoot(LocalPlayer.Character)
    if not myRoot or not Camera then return nil end

    local bestTarget = nil
    local shortestDist = Config.MaxDistance
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    local function evaluate(model, isPlayer, plr)
        if not isAlive(model) then return end
        local root = getRoot(model)
        if not root then return end

        if isAnimalTarget and Config.AimbotSpecificAnimal ~= "All" then
            if not string.find(model.Name, Config.AimbotSpecificAnimal) then return end
        end

        if isPlayer and plr then
            local teamType = getTeamType(plr)
            if Config.AimTeamFilter == "Cowboys" and teamType ~= "Cowboy" then return end
            if Config.AimTeamFilter == "Outlaws" and teamType ~= "Outlaw" then return end
            if Config.AimTeamFilter == "Enemies" and isTeamMate(plr) then return end
            if Config.TeamCheck and isTeamMate(plr) and Config.AimTeamFilter == "All" then return end
        end

        local worldDist = (myRoot.Position - root.Position).Magnitude
        if worldDist < shortestDist then
            local sp, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen then
                local screenDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if screenDist <= Config.FOV then
                    bestTarget = model
                    shortestDist = worldDist
                end
            end
        end
    end

    if isAnimalTarget then
        local animals = Workspace:FindFirstChild("Animals")
        if animals then
            for _, a in ipairs(animals:GetChildren()) do evaluate(a, false) end
        end
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") then
                local n = obj.Name
                if string.find(n, "Wolf") or string.find(n, "Bear") or string.find(n, "Deer") or string.find(n, "Bison") or string.find(n, "Legendary") or string.find(n, "Rare") or string.find(n, "Coyote") or string.find(n, "Fox") or string.find(n, "Moose") or string.find(n, "Boar") then
                    evaluate(obj, false)
                end
            end
        end
    else
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                evaluate(p.Character, true, p)
            end
        end
    end
    return bestTarget
end

local function updateAimbot()
    if not Config.AimbotPlayers and not Config.AimbotAnimals then
        State.LockedTarget = nil
        return
    end
    local isAiming = (Config.AimMode == "Auto-Lock") or (Config.AimMode == "Hold" and State.AimHeld)
    if not isAiming then
        State.LockedTarget = nil
        return
    end

    if State.LockedTarget and not isAlive(State.LockedTarget) then
        State.LockedTarget = nil
    end

    if not State.LockedTarget then
        if Config.AimbotAnimals then
            State.LockedTarget = getClosestTarget(true)
        elseif Config.AimbotPlayers then
            State.LockedTarget = getClosestTarget(false)
        end
    end

    if State.LockedTarget then
        local targetPart = State.LockedTarget:FindFirstChild(Config.TargetPart) or getRoot(State.LockedTarget)
        if targetPart and Camera then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, targetPart.Position), Config.Smoothness)
        end
    end
end

-- ============================================================
-- ESP
-- ============================================================
local translations = {
    Wolf="Lobo", Coyote="Coiote", Bison="Bisão", Bear="Urso", GrizzlyBear="Urso Pardo",
    BlackBear="Urso Negro", Deer="Cervo", Fox="Raposa", Moose="Alce", Boar="Javali",
    Rabbit="Coelho", Horse="Cavalo"
}

local function formatAnimalName(name)
    local isLeg = string.find(name, "Legendary") or string.find(name, "Lendario") or string.find(name, "Lendário")
    local base = string.gsub(name, "Legendary", ""):gsub("Lendario", ""):gsub("Lendário", ""):gsub("Rare", "")
    local display = translations[base] or base
    if isLeg then return "★ LENDÁRIO " .. display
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
    local root = getRoot(model)
    if not root then return end
    local key = model:GetDebugId()
    activeKeys[key] = true

    if not State.ESPCache[key] then
        local hl = Instance.new("Highlight")
        hl.FillColor = color
        hl.OutlineColor = color
        hl.FillTransparency = 0.65
        hl.OutlineTransparency = 0.1
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = model

        local bg = Instance.new("BillboardGui")
        bg.Size = UDim2.new(0, 220, 0, 50)
        bg.StudsOffset = Vector3.new(0, 3.2, 0)
        bg.AlwaysOnTop = true
        bg.Parent = model

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1,0,1,0)
        txt.BackgroundTransparency = 1
        txt.TextColor3 = color
        txt.TextStrokeTransparency = 0.3
        txt.TextStrokeColor3 = Color3.new(0,0,0)
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 14
        txt.Text = text
        txt.Parent = bg

        State.ESPCache[key] = { HL = hl, GUI = bg, Text = txt }
    else
        State.ESPCache[key].Text.Text = text
        State.ESPCache[key].HL.FillColor = color
        State.ESPCache[key].HL.OutlineColor = color
        State.ESPCache[key].Text.TextColor3 = color
    end
end

local function isHorseModel(obj)
    if not obj:IsA("Model") then return false end
    local n = obj.Name:lower()
    if n:find("horse") or n:find("cavalo") or n:find("pony") or n:find("steed") or n:find("mare") or n:find("stallion") then return true end
    local horseNames = {"standardbred", "shetland", "morgan", "tennessee", "kentucky", "quarterhorse", "draft", "thoroughbred", "arabian", "skeleton", "nightmare", "spectral", "reindeer"}
    for _, hn in ipairs(horseNames) do
        if n:find(hn) then return true end
    end
    if obj:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(obj) then
        if obj:FindFirstChild("Saddle") or obj:FindFirstChild("Seat") or obj:FindFirstChild("Ride") then
            return true
        end
    end
    return false
end

local function updateESP()
    Camera = Workspace.CurrentCamera
    local myRoot = getRoot(LocalPlayer.Character)
    if not myRoot then return end

    local activeKeys = {}

    if Config.ESPPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and isAlive(p.Character) then
                local root = getRoot(p.Character)
                if root then
                    local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                    if dist <= Config.ESPMaxDistance then
                        local teamName = "Neutro"
                        local color = Config.ESPColorNeutral
                        local teamType = getTeamType(p)
                        if teamType == "Cowboy" then
                            color = Config.ESPColorCowboy
                            teamName = "Cowboy"
                        elseif teamType == "Outlaw" then
                            color = Config.ESPColorOutlaw
                            teamName = "Outlaw"
                        end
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
            local root = getRoot(a)
            if not root then return end
            local dist = math.floor((myRoot.Position - root.Position).Magnitude)
            if dist <= Config.ESPMaxDistance then
                local isLeg = string.find(a.Name, "Legendary") or string.find(a.Name, "Lendario")
                local color = isLeg and Config.ESPColorLegendary or Config.ESPColorAnimal
                updateESPForModel(a, formatAnimalName(a.Name) .. " ("..dist.."m)", color, activeKeys)
            end
        end

        local animalsFolder = Workspace:FindFirstChild("Animals")
        if animalsFolder then
            for _, a in ipairs(animalsFolder:GetChildren()) do processAnimal(a) end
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
                        updateESPForModel(obj, "🐎 Cavalo ("..dist.."m)", Config.ESPColorHorse, activeKeys)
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
                            updateESPForModel(obj, "★ BAÚ ("..dist.."m)", Config.ESPColorChest, activeKeys)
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
-- TP PARA ANIMAL POR RARIDADE (v30 - pcall + safeTeleport)
-- ============================================================
local function getAnimalRarity(name)
    name = name:lower()
    if name:find("legendary") or name:find("lendario") or name:find("lendário") then
        return "Legendary"
    elseif name:find("rare") or name:find("raro") then
        return "Rare"
    else
        return "Comum"
    end
end

local function teleportToNearestAnimalByRarity(rarity)
    local ok, err = pcall(function()
        local char = LocalPlayer.Character
        if not char then
            Rayfield:Notify({Title = "TP Animal", Content = "Personagem não encontrado!", Duration = 3})
            return
        end
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if not myRoot then
            Rayfield:Notify({Title = "TP Animal", Content = "HumanoidRootPart não encontrado!", Duration = 3})
            return
        end

        local closest, shortest = nil, math.huge

        local function checkAnimal(model)
            if not isAlive(model) then return end
            local animalRarity = getAnimalRarity(model.Name)
            if rarity ~= "All" and animalRarity ~= rarity then return end
            local root = getRoot(model)
            if not root or not root.Parent then return end
            local dist = (myRoot.Position - root.Position).Magnitude
            if dist < shortest then
                shortest = dist
                closest = root
            end
        end

        local animalsFolder = Workspace:FindFirstChild("Animals")
        if animalsFolder then
            for _, a in ipairs(animalsFolder:GetChildren()) do
                pcall(checkAnimal, a)
            end
        end

        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                local n = obj.Name
                if string.find(n, "Wolf") or string.find(n, "Coyote") or string.find(n, "Bison") or
                   string.find(n, "Bear") or string.find(n, "Deer") or string.find(n, "Fox") or
                   string.find(n, "Moose") or string.find(n, "Boar") or string.find(n, "Rabbit") or
                   string.find(n, "Legendary") or string.find(n, "Rare") then
                    pcall(checkAnimal, obj)
                end
            end
        end

        if closest and closest.Parent then
            local targetCFrame = closest.CFrame + Vector3.new(0, 5, 0)
            safeTeleport(targetCFrame, Config.TeleportSpeed)
            Rayfield:Notify({
                Title = "TP Animal",
                Content = "Teleportando suave... Distância: "..math.floor(shortest).."m",
                Duration = 4
            })
        else
            Rayfield:Notify({
                Title = "TP Animal",
                Content = "Nenhum animal da raridade \""..rarity.."\" encontrado.",
                Duration = 4
            })
        end
    end)

    if not ok then
        Rayfield:Notify({
            Title = "TP Animal ERRO",
            Content = tostring(err):sub(1, 80),
            Duration = 6
        })
    end
end

-- ============================================================
-- WALKFLING + BANG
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
            root.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
            RunService.RenderStepped:Wait()
            if char and root and root.Parent then
                root.Velocity = vel
            end
            RunService.Stepped:Wait()
            if char and root and root.Parent then
                root.Velocity = vel + Vector3.new(0, 0.1, 0)
            end
        end
    end)
end

local function stopWalkFling()
    State.WalkFlinging = false
    Config.Noclip = false
end

local function startBang(targetPlayer)
    stopBang()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://5918726674"
    local track = hum:LoadAnimation(anim)
    track:Play(0.1, 1, 1)
    track:AdjustSpeed(3)
    State.BangAnim = anim
    State.BangTrack = track

    if targetPlayer and targetPlayer.Character then
        State.BangLoop = RunService.Stepped:Connect(function()
            pcall(function()
                local otherRoot = getRoot(targetPlayer.Character)
                local myRoot = getRoot(LocalPlayer.Character)
                if otherRoot and myRoot then
                    myRoot.CFrame = otherRoot.CFrame * CFrame.new(0, 0, 1.1)
                end
            end)
        end)
    end
end

local function stopBang()
    if State.BangLoop then State.BangLoop:Disconnect() State.BangLoop = nil end
    if State.BangTrack then State.BangTrack:Stop() State.BangTrack = nil end
    if State.BangAnim then State.BangAnim:Destroy() State.BangAnim = nil end
end

-- ============================================================
-- SPECTATE FIX v30
-- Sem hook de CameraType, prioridade Last, Scriptable forçado
-- ============================================================
local Spectate = {
    Active = false,
    Target = nil,
    BindName = "WestboundSpectateFix30",
    OriginalCameraType = nil,
    OriginalCameraSubject = nil,
}

local function stopSpectate()
    Spectate.Active = false
    Spectate.Target = nil
    pcall(function()
        RunService:UnbindFromRenderStep(Spectate.BindName)
    end)
    if Spectate.OriginalCameraType then
        pcall(function() Camera.CameraType = Spectate.OriginalCameraType end)
    end
    if Spectate.OriginalCameraSubject then
        pcall(function() Camera.CameraSubject = Spectate.OriginalCameraSubject end)
    end
    Config.Spectating = false
    Config.SpectateTarget = nil
end

local function startSpectate(plr)
    if not plr or plr == LocalPlayer or not plr.Parent then return end
    stopSpectate()
    Spectate.Active = true
    Spectate.Target = plr
    Spectate.OriginalCameraType = Camera.CameraType
    Spectate.OriginalCameraSubject = Camera.CameraSubject
    Config.Spectating = true
    Config.SpectateTarget = plr

    pcall(function()
        RunService:BindToRenderStep(Spectate.BindName, Enum.RenderPriority.Last.Value, function(dt)
            pcall(function()
                if not Spectate.Active then return end
                local target = Spectate.Target
                if not target or not target.Parent then
                    stopSpectate()
                    return
                end
                local tchar = target.Character
                if not tchar then return end
                local head = tchar:FindFirstChild("Head") or tchar:FindFirstChild("HumanoidRootPart")
                if not head then return end
                Camera.CameraType = Enum.CameraType.Scriptable
                local behind = head.CFrame * CFrame.new(0, 2, 8)
                Camera.CFrame = CFrame.new(behind.Position, head.Position)
            end)
        end)
    end)
end

-- ============================================================
-- DAY / NIGHT + FULLBRIGHT
-- ============================================================
local function setForceTime(mode)
    if State.DayNightConnection then
        State.DayNightConnection:Disconnect()
        State.DayNightConnection = nil
    end

    Config.ForceDay = (mode == "day")
    Config.ForceNight = (mode == "night")

    if mode == "day" then
        State.DayNightConnection = RunService.RenderStepped:Connect(function()
            Lighting.ClockTime = 14
        end)
    elseif mode == "night" then
        State.DayNightConnection = RunService.RenderStepped:Connect(function()
            Lighting.ClockTime = 0
        end)
    end
end

local function setFullbright(state)
    if State.FullbrightConnection then
        State.FullbrightConnection:Disconnect()
        State.FullbrightConnection = nil
    end

    State.Fullbright = state

    if state then
        State.FullbrightConnection = RunService.RenderStepped:Connect(function()
            Lighting.Brightness = 3
            Lighting.Ambient = Color3.fromRGB(180, 180, 180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
            Lighting.FogEnd = 1000000
            Lighting.FogStart = 0
            Lighting.GlobalShadows = false
            Lighting.ClockTime = 14
        end)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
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
                hl.FillColor = Color3.fromRGB(255, 40, 40)
                hl.OutlineColor = Color3.fromRGB(255, 0, 0)
                hl.FillTransparency = 0.55
                hl.OutlineTransparency = 0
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
                hl.FillColor = Color3.fromRGB(255, 40, 40)
                hl.OutlineColor = Color3.fromRGB(255, 0, 0)
                hl.FillTransparency = 0.55
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = char
                State.XrayPlayerHighlights[plr] = hl
            end
        end)
    end
end)

-- ============================================================
-- LOOPS v30
-- ============================================================
RunService.Stepped:Connect(function()
    pcall(function()
        enforceFallProtection()
    end)
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
        Camera = Workspace.CurrentCamera
        if Camera and Config.CameraFOV then
            Camera.FieldOfView = Config.CameraFOV
        end
        if State.FOVCircle and Camera then
            State.FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            State.FOVCircle.Radius = Config.FOV
            State.FOVCircle.Visible = Config.AimbotPlayers or Config.AimbotAnimals
        end
        updateAimbot()
        updateESP()
        enforceFallProtection()
    end)
end)

RunService.Heartbeat:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = getRoot(char)

        if hum and Config.SpeedEnabled then
            hum.WalkSpeed = Config.SpeedValue
        end

        if hum then
            if Config.JumpEnabled then
                hum.UseJumpPower = true
                hum.JumpPower = Config.JumpValue
            end
        end

        if Config.Noclip or State.WalkFlinging then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end

        if Config.FlyEnabled and root and hum then
            if not HardProtect.HooksInstalled then installHardProtection() end
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            if hum.Health < hum.MaxHealth then
                hum.Health = hum.MaxHealth
            end

            local move = hum.MoveDirection
            if move.Magnitude > 0 then
                root.Velocity = move * Config.FlySpeed + Vector3.new(0, 3, 0)
            else
                root.Velocity = Vector3.new(0, 0, 0)
            end
        end

        enforceFallProtection()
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
-- INTERFACE
-- ============================================================
local Window = Rayfield:CreateWindow({
    Name = "Westbound BEST HUNTER v30",
    LoadingTitle = "Carregando...",
    LoadingSubtitle = "Spectate v30 | Safe Teleport | TP Animal fix",
    Theme = "Default",
    ToggleUIKeybind = Enum.KeyCode.RightControl,
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

-- ABA COMBAT
local CombatTab = Window:CreateTab("Combat", nil)
CombatTab:CreateSection("Aimbot")
CombatTab:CreateToggle({ Name = "Aimbot Jogadores", CurrentValue = false, Callback = function(v) Config.AimbotPlayers = v end })
CombatTab:CreateToggle({ Name = "Aimbot Animais", CurrentValue = false, Callback = function(v) Config.AimbotAnimals = v end })

CombatTab:CreateDropdown({
    Name = "Filtro de Time (Aimbot)",
    Options = {"All", "Cowboys", "Outlaws", "Enemies"},
    CurrentOption = "All",
    Callback = function(v) Config.AimTeamFilter = v end
})

CombatTab:CreateDropdown({
    Name = "Filtro Aimbot Animal",
    Options = {"All", "Legendary", "Rare", "Wolf", "Coyote", "Bison", "Bear", "GrizzlyBear", "BlackBear", "Deer", "Fox", "Moose", "Boar", "Rabbit"},
    CurrentOption = "All",
    Callback = function(v) Config.AimbotSpecificAnimal = v end
})

CombatTab:CreateDropdown({ Name = "Modo de Mira", Options = {"Auto-Lock", "Hold"}, CurrentOption = "Auto-Lock", Callback = function(v) Config.AimMode = v end })
CombatTab:CreateSlider({ Name = "FOV", Range = {20, 800}, Increment = 10, CurrentValue = 350, Callback = function(v) Config.FOV = v end })
CombatTab:CreateSlider({ Name = "Suavização", Range = {0.05, 1}, Increment = 0.01, CurrentValue = 1, Callback = function(v) Config.Smoothness = v end })

-- ABA ESP
local VisualTab = Window:CreateTab("ESP (Radar)", nil)
VisualTab:CreateSection("Entidades")
VisualTab:CreateDropdown({
    Name = "Filtro ESP Animal",
    Options = {"All", "Legendary", "Rare", "Wolf", "Coyote", "Bison", "Bear", "GrizzlyBear", "BlackBear", "Deer", "Fox", "Moose", "Boar", "Rabbit"},
    CurrentOption = "All",
    Callback = function(v) Config.ESPSpecificAnimal = v end
})
VisualTab:CreateToggle({
    Name = "ESP Animais",
    CurrentValue = false,
    Callback = function(v)
        Config.ESPAnimals = v
        if not v then task.defer(updateESP) end
    end
})
VisualTab:CreateToggle({ Name = "ESP Cavalos", CurrentValue = false, Callback = function(v) Config.ESPHorses = v end })
VisualTab:CreateToggle({ Name = "ESP Baús", CurrentValue = false, Callback = function(v) Config.ESPChests = v end })
VisualTab:CreateToggle({ Name = "ESP Jogadores", CurrentValue = false, Callback = function(v) Config.ESPPlayers = v end })
VisualTab:CreateSlider({ Name = "Distância Max. ESP", Range = {100, 5000}, Increment = 100, CurrentValue = 1200, Callback = function(v) Config.ESPMaxDistance = v end })
VisualTab:CreateButton({
    Name = "Limpar todo ESP agora",
    Callback = function()
        clearAllESP()
        Rayfield:Notify({Title = "ESP", Content = "Cache limpo!", Duration = 3})
    end
})

-- ABA PLAYER
local PlayerTab = Window:CreateTab("Player", nil)
PlayerTab:CreateSection("Movimento")
PlayerTab:CreateToggle({ Name = "Speed Hack", CurrentValue = false, Callback = function(v) Config.SpeedEnabled = v end })
PlayerTab:CreateSlider({ Name = "Velocidade", Range = {16, 60}, Increment = 1, CurrentValue = 60, Callback = function(v) Config.SpeedValue = v end })
PlayerTab:CreateToggle({ Name = "Jump Power", CurrentValue = false, Callback = function(v) Config.JumpEnabled = v end })
PlayerTab:CreateSlider({ Name = "Altura do Pulo", Range = {50, 500}, Increment = 10, CurrentValue = 120, Callback = function(v) Config.JumpValue = v end })

PlayerTab:CreateToggle({
    Name = "Voo (Fly) - Seguro",
    CurrentValue = false,
    Callback = function(v)
        Config.FlyEnabled = v
        if v then
            setHardProtection(true)
        end
        if not v then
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
PlayerTab:CreateSlider({ Name = "Velocidade do Voo", Range = {20, 300}, Increment = 5, CurrentValue = 80, Callback = function(v) Config.FlySpeed = v end })
PlayerTab:CreateToggle({ Name = "Noclip", CurrentValue = false, Callback = function(v) Config.Noclip = v end })

PlayerTab:CreateToggle({
    Name = "🛡 Anti Fall (TUDO: Fall + Ragdoll + Hooks + Died)",
    CurrentValue = false,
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
            Rayfield:Notify({
                Title = "Anti Fall (TUDO)",
                Content = "Fall + Ragdoll + Hooks + Died + Velocity clamp ATIVADOS",
                Duration = 5
            })
        end
    end
})

-- SPECTATE v30
PlayerTab:CreateSection("Spectate")

local SpectateState = {
    Dropdown = nil,
    SelectedName = nil,
}

local function getSpectateList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.Name) end
    end
    if #list == 0 then table.insert(list, "Nenhum") end
    return list
end

local function refreshSpectateDropdown()
    if not SpectateState.Dropdown then return end
    local list = getSpectateList()
    pcall(function()
        if SpectateState.Dropdown.Refresh then
            SpectateState.Dropdown:Refresh(list)
        end
    end)
end

local function getSelectedSpectatePlayer()
    if SpectateState.SelectedName then
        local plr = Players:FindFirstChild(SpectateState.SelectedName)
        if plr and plr ~= LocalPlayer then return plr end
    end
    if SpectateState.Dropdown then
        local co = SpectateState.Dropdown.CurrentOption
        if type(co) == "string" then
            local plr = Players:FindFirstChild(co)
            if plr and plr ~= LocalPlayer then return plr end
        elseif type(co) == "table" and co[1] then
            local plr = Players:FindFirstChild(co[1])
            if plr and plr ~= LocalPlayer then return plr end
        end
    end
    if Config.SpectateTarget and Config.SpectateTarget.Parent then
        return Config.SpectateTarget
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then return p end
    end
    return nil
end

local initialSpectateList = getSpectateList()
SpectateState.SelectedName = initialSpectateList[1]

SpectateState.Dropdown = PlayerTab:CreateDropdown({
    Name = "Jogador para Spectate",
    Options = initialSpectateList,
    CurrentOption = SpectateState.SelectedName,
    Callback = function(v)
        local name = v
        if type(v) == "table" then name = v[1] end
        SpectateState.SelectedName = name
        local plr = name and Players:FindFirstChild(name)
        if plr and plr ~= LocalPlayer then
            Config.SpectateTarget = plr
            if Spectate.Active then
                startSpectate(plr)
            end
        end
    end
})

Players.PlayerAdded:Connect(function()
    task.wait(0.3)
    refreshSpectateDropdown()
end)

Players.PlayerRemoving:Connect(function(leaving)
    task.wait(0.3)
    refreshSpectateDropdown()
    if Spectate.Target == leaving then
        stopSpectate()
    end
end)

PlayerTab:CreateButton({
    Name = "🔄 Atualizar lista de jogadores",
    Callback = function()
        refreshSpectateDropdown()
        Rayfield:Notify({Title = "Spectate", Content = "Lista atualizada!", Duration = 2})
    end
})

PlayerTab:CreateButton({
    Name = "▶ Forçar Spectate no selecionado",
    Callback = function()
        local target = getSelectedSpectatePlayer()
        if target then
            startSpectate(target)
            Rayfield:Notify({
                Title = "Spectate",
                Content = "Spectando: "..target.Name,
                Duration = 3
            })
        else
            Rayfield:Notify({
                Title = "Spectate",
                Content = "Nenhum jogador disponível.",
                Duration = 3
            })
        end
    end
})

PlayerTab:CreateToggle({
    Name = "Spectate Player",
    CurrentValue = false,
    Callback = function(v)
        if v then
            local target = getSelectedSpectatePlayer()
            if target then
                startSpectate(target)
                Rayfield:Notify({
                    Title = "Spectate",
                    Content = "Spectando: "..target.Name,
                    Duration = 3
                })
            else
                Rayfield:Notify({
                    Title = "Spectate",
                    Content = "Nenhum jogador disponível.",
                    Duration = 3
                })
            end
        else
            stopSpectate()
        end
    end
})

PlayerTab:CreateSection("TP para Animal")
PlayerTab:CreateDropdown({
    Name = "Raridade do Animal",
    Options = {"All", "Legendary", "Rare", "Comum"},
    CurrentOption = "Legendary",
    Callback = function(v)
        Config.AnimalTPRarity = v
    end
})
PlayerTab:CreateButton({
    Name = "TP no animal mais próximo dessa raridade",
    Callback = function()
        teleportToNearestAnimalByRarity(Config.AnimalTPRarity)
    end
})
PlayerTab:CreateSlider({
    Name = "Velocidade do Teleporte (studs/s)",
    Range = {100, 600},
    Increment = 25,
    CurrentValue = 250,
    Callback = function(v)
        Config.TeleportSpeed = v
    end
})

-- ABA CLIENT
local ClientTab = Window:CreateTab("Client", nil)

ClientTab:CreateSection("Tempo (só você vê)")
ClientTab:CreateToggle({
    Name = "Forçar Day Time",
    CurrentValue = false,
    Callback = function(v)
        if v then setForceTime("day") else setForceTime(nil) end
    end
})
ClientTab:CreateToggle({
    Name = "Forçar Night Time",
    CurrentValue = false,
    Callback = function(v)
        if v then setForceTime("night") else setForceTime(nil) end
    end
})

ClientTab:CreateSection("Visual Client")
ClientTab:CreateSlider({
    Name = "FOV da Visão (Câmera)",
    Range = {40, 120},
    Increment = 1,
    CurrentValue = 70,
    Callback = function(v)
        Config.CameraFOV = v
        if Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = v
        end
    end
})
ClientTab:CreateToggle({
    Name = "Fullbright (real)",
    CurrentValue = false,
    Callback = function(v) setFullbright(v) end
})
ClientTab:CreateToggle({
    Name = "Xray (vê através + Highlight vermelho)",
    CurrentValue = false,
    Callback = function(v) setXray(v) end
})
ClientTab:CreateButton({
    Name = "Remove Fog",
    Callback = function()
        Lighting.FogEnd = 1000000
        Lighting.FogStart = 0
    end
})
ClientTab:CreateButton({
    Name = "No Shadows",
    Callback = function()
        Lighting.GlobalShadows = false
    end
})

ClientTab:CreateSection("Performance")
ClientTab:CreateButton({
    Name = "FPS Boost (Remove Texturas)",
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
        Rayfield:Notify({Title = "FPS Boost", Content = "Texturas removidas + partículas desativadas!", Duration = 5})
    end
})

-- ABA COMANDOS
local CmdTab = Window:CreateTab("Comandos IY", nil)
CmdTab:CreateSection("Fling / Bang")
CmdTab:CreateToggle({
    Name = "WalkFling (Infinite Yield)",
    CurrentValue = false,
    Callback = function(v)
        if v then startWalkFling() else stopWalkFling() end
    end
})
CmdTab:CreateButton({
    Name = "Bang (no jogador mais próximo)",
    Callback = function()
        local closest, dist = nil, 50
        local myRoot = getRoot(LocalPlayer.Character)
        if not myRoot then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local r = getRoot(p.Character)
                if r then
                    local d = (myRoot.Position - r.Position).Magnitude
                    if d < dist then closest = p; dist = d end
                end
            end
        end
        if closest then startBang(closest) end
    end
})
CmdTab:CreateButton({ Name = "Unbang", Callback = function() stopBang() end })

CmdTab:CreateSection("Utilidades")
CmdTab:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
})
CmdTab:CreateButton({
    Name = "Server Hop",
    Callback = function()
        local ts = game:GetService("TeleportService")
        local hs = game:GetService("HttpService")
        local servers = {}
        local req = game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100")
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

CmdTab:CreateSection("Teleport / Player")
CmdTab:CreateButton({
    Name = "Goto (teleporte suave - não morre)",
    Callback = function()
        local char = LocalPlayer.Character
        if not char then return end
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end

        local closestRoot, dist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local r = p.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = (myRoot.Position - r.Position).Magnitude
                    if d < dist then closestRoot = r; dist = d end
                end
            end
        end

        if closestRoot then
            safeTeleport(closestRoot.CFrame + Vector3.new(0, 3, 0), Config.TeleportSpeed)
            Rayfield:Notify({
                Title = "Goto",
                Content = "Teleportando suave... ("..math.floor(dist).."m)",
                Duration = 3
            })
        else
            Rayfield:Notify({
                Title = "Goto",
                Content = "Nenhum jogador próximo.",
                Duration = 3
            })
        end
    end
})

CmdTab:CreateSection("Extras")
CmdTab:CreateButton({ Name = "Reset Character", Callback = function() LocalPlayer.Character:BreakJoints() end })
CmdTab:CreateButton({
    Name = "Infinite Jump (toggle rápido)",
    Callback = function()
        UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        Rayfield:Notify({Title = "Infinite Jump", Content = "Ativado (reinicie o script pra desligar)", Duration = 4})
    end
})
CmdTab:CreateButton({
    Name = "Copy JobId",
    Callback = function()
        if setclipboard then setclipboard(game.JobId) end
        Rayfield:Notify({Title = "JobId", Content = "Copiado: "..game.JobId, Duration = 3})
    end
})
CmdTab:CreateButton({
    Name = "Copy PlaceId",
    Callback = function()
        if setclipboard then setclipboard(tostring(game.PlaceId)) end
        Rayfield:Notify({Title = "PlaceId", Content = "Copiado!", Duration = 3})
    end
})

-- ABA ANTI KICKS
local ExploitTab = Window:CreateTab("Anti Kicks", nil)
ExploitTab:CreateSection("Anti-Kicks Individuais")
ExploitTab:CreateToggle({ Name = "1. Namecall", CurrentValue = false, Callback = function(v) toggleNamecallAntiKick(v) end })
ExploitTab:CreateToggle({ Name = "2. LocalPlayer", CurrentValue = false, Callback = function(v) toggleLocalKickAntiKick(v) end })
ExploitTab:CreateToggle({ Name = "3. Players Service", CurrentValue = false, Callback = function(v) togglePlayersKickAntiKick(v) end })
ExploitTab:CreateToggle({ Name = "4. Metatable Index", CurrentValue = false, Callback = function(v) toggleIndexAntiKick(v) end })
ExploitTab:CreateToggle({ Name = "🔥 5. BEST ANTI-KICK", CurrentValue = false, Callback = function(v) toggleBestAntiKick(v) end })

ExploitTab:CreateSection("Master")
ExploitTab:CreateToggle({
    Name = "💥 Best Best ANTI KICK (TUDO de uma vez)",
    CurrentValue = false,
    Callback = function(v)
        setBestBestAntiKick(v)
        if v then
            Rayfield:Notify({
                Title = "Best Best ANTI KICK",
                Content = "Todos os 5 anti-kicks ativados de uma vez!",
                Duration = 5
            })
        end
    end
})

ExploitTab:CreateSection("Anti Input (anti-teleporte)")
ExploitTab:CreateToggle({
    Name = "🚫 Anti Input (bloqueia teleporte de anti-cheat)",
    CurrentValue = false,
    Callback = function(v)
        Config.AntiInput = v
        setAntiInput(v)
        if v then
            Rayfield:Notify({
                Title = "Anti Input",
                Content = "Bloqueia teleportes do jogo/anti-cheat. Speed > 100 não te puxa mais.",
                Duration = 5
            })
        end
    end
})
ExploitTab:CreateSlider({
    Name = "Distância max. permitida (studs)",
    Range = {10, 200},
    Increment = 5,
    CurrentValue = 50,
    Callback = function(v)
        Config.AntiInputMaxDistance = v
    end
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

Rayfield:Notify({
    Title = "BEST HUNTER v30",
    Content = "Spectate v30 • Safe Teleport • TP Animal fix • AntiFall TUDO • Best Best ANTI KICK • Anti Input",
    Duration = 7,
})
