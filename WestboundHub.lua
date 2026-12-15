-- ============================================================
-- WESTBOUND TITAN HUB v40 | BEST HUNTER EDITION
-- + FIX: Cavalo (não desmonta + velocity clamp só fora de Seat)
-- + FIX: Reset morre de verdade (ManualReset + dead check no Anti Input)
-- + Aimbot SIMPLIFICADO (sem filtro - só TeamCheck + Blacklist)
-- + Tudo em 1 função: shouldAimAt(model, plr, isAnimal)
-- + Safe Teleport v35 | TP Animal v35 | AntiFall v31
-- + Best Best ANTI KICK | Anti Input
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
    MaxDistance = 300,
    Smoothness = 1,
    TeamCheck = true,          -- sempre ON por padrão
    MyTeam = "Auto",           -- Auto | Cowboy | Outlaw
    AimbotSpecificAnimal = "All",
    AimbotPriority = "Closest",
    AimbotSearchMode = "Nearest",
    ClosePriority = true,
    ClosePriorityDistance = 50,
    HysteresisEnabled = false,
    Blacklist = {},            -- nomes de players para NUNCA mirar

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
    LastTeleportPos = nil,
    LastTeleportTime = 0,
    RespawnRecoveryCount = 0,
    RespawnResetTime = 0,
    ManualReset = false,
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
    local s = hum:GetState()
    return s == Enum.HumanoidStateType.Seated
end

-- ============================================================
-- TEAM DETECTION
-- ============================================================
local function getRawTeamName(plr)
    if not plr then return nil end
    if plr.Team then return plr.Team.Name end
    for _, key in ipairs({"Team", "team", "Side", "side", "TeamName", "teamName", "Faction", "faction"}) do
        local v = plr:GetAttribute(key)
        if v then return tostring(v) end
    end
    local char = plr.Character
    if char then
        for _, key in ipairs({"Team", "team", "Side", "side", "TeamName", "teamName", "Faction", "faction"}) do
            local v = char:GetAttribute(key)
            if v then return tostring(v) end
        end
        for _, name in ipairs({"Team", "TeamName", "Side", "Faction"}) do
            local obj = char:FindFirstChild(name, true)
            if obj and obj:IsA("ValueBase") then return tostring(obj.Value) end
        end
    end
    for _, name in ipairs({"Team", "TeamName", "Side", "Faction"}) do
        local obj = plr:FindFirstChild(name, true)
        if obj and obj:IsA("ValueBase") then return tostring(obj.Value) end
    end
    if char then
        local parent = char.Parent
        if parent and parent ~= Workspace then
            local pn = parent.Name:lower()
            if pn:find("cowboy") or pn:find("outlaw") then return parent.Name end
        end
    end
    return nil
end

local function getTeamType(plr)
    local name = getRawTeamName(plr)
    if not name then return "Neutral" end
    local n = name:lower()
    if n:find("outlaw") or n:find("outlaws") or n:find("bandido") or n:find("criminal") or n:find("gang") then
        return "Outlaw"
    end
    if n:find("cowboy") or n:find("cowboys") or n:find("xerife") or n:find("sheriff") or n:find("lawman") or n:find("lawmen") then
        return "Cowboy"
    end
    return "Neutral"
end

local function getMyTeamType()
    local manual = Config.MyTeam
    if manual and manual ~= "Auto" then return manual end
    return getTeamType(LocalPlayer)
end

-- ============================================================
-- FUNÇÃO ÚNICA: shouldAimAt
-- Centraliza TODA a lógica de filtragem do aimbot
-- ============================================================
local function shouldAimAt(model, plr, isAnimal)
    if not isAlive(model) then return false end

    if isAnimal then
        if Config.AimbotSpecificAnimal ~= "All" then
            if not string.find(model.Name, Config.AimbotSpecificAnimal) then return false end
        end
        return true
    end

    if not plr then return false end

    -- Blacklist (sempre)
    for _, blackName in ipairs(Config.Blacklist) do
        if blackName == plr.Name then return false end
    end

    -- TeamCheck (sempre se ativo)
    if Config.TeamCheck then
        local myTeam = getMyTeamType()
        local theirTeam = getTeamType(plr)
        if myTeam ~= "Neutral" and theirTeam == myTeam then
            return false
        end
    end

    return true
end

-- ============================================================
-- ANIMAL NAME DETECTION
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
-- HARD PROTECTION
-- ============================================================
local HardProtect = {
    Enabled = false,
    HooksInstalled = false,
    OldTakeDamage = nil,
    OldChangeState = nil,
    OldBreakJoints = nil,
    OldNewIndex = nil,
    Connections = {},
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
            pcall(function() hum.Health = hum.MaxHealth end)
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
                if HardProtect.Enabled and self == LocalPlayer.Character and not checkcaller() and not State.ManualReset then
                    return
                end
                return HardProtect.OldBreakJoints(self, ...)
            end))
        end

        local mt = getrawmetatable(game)
        if mt and not HardProtect.OldNewIndex then
            setreadonly(mt, false)
            HardProtect.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if State.ManualReset then
                    return HardProtect.OldNewIndex(self, key, value)
                end
                if (HardProtect.Enabled or Config.AntiFallAll or State.Teleporting)
                   and key == "Health"
                   and self:IsA("Humanoid")
                   and isLocalHumanoid(self)
                   and not checkcaller() then
                    if typeof(value) == "number" and value <= 0 then
                        return HardProtect.OldNewIndex(self, key, value)
                    end
                    if typeof(value) == "number" and value < self.MaxHealth then
                        return
                    end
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
-- ANTI FALL v40 (FIX: não desmonta do cavalo)
-- ============================================================
local function enforceFallProtection()
    if not Config.AntiFallAll then return end
    if State.ManualReset then return end

    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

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
        if s == Enum.HumanoidStateType.Dead then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)

    -- v40 FIX: só desmonta se PlatformStanding (não Seated!)
    if hum.PlatformStand and not State.Teleporting then
        pcall(function() hum.PlatformStand = false end)
    end
    if hum.Sit and not hum.SeatPart and hum:GetState() ~= Enum.HumanoidStateType.Seated then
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
    if root and root.Anchored then pcall(function() root.Anchored = false end) end

    -- v40 FIX: velocity clamp só fora de Seat
    if root and not State.Teleporting and not isSeated(hum) then
        local v = root.Velocity
        if v.Y < -50 then
            root.Velocity = Vector3.new(v.X, -50, v.Z)
        end
    end
end

-- ============================================================
-- ANTI INPUT v40 (FIX: ManualReset + dead char não bloqueia)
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
                    -- v40 FIX: reset ou personagem morto → não bloqueia
                    if State.ManualReset then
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
                    if State.ManualReset then return AntiInput.OldPivotTo(self, cframe) end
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

    AntiInput.Hooked = true
end

local function setAntiInput(state)
    AntiInput.Enabled = state
    if state then installAntiInputHooks() end
end

-- ============================================================
-- SAFE TELEPORT v35
-- ============================================================
local Teleport = { Active = false, Connection = nil }

local function stopTeleport()
    Teleport.Active = false
    State.Teleporting = false
    if Teleport.Connection then
        pcall(function() Teleport.Connection:Disconnect() end)
        Teleport.Connection = nil
    end
end

local function safeTeleport(targetCFrame, speed, trackFn)
    if not targetCFrame then return false end
    speed = speed or Config.TeleportSpeed or 350
    local char = LocalPlayer.Character
    if not char then return false end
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

    State.LastTeleportPos = goalPos
    State.LastTeleportTime = tick()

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
            if not root or not root.Parent or not hum or not hum.Parent then
                stopTeleport()
                return
            end

            elapsed = elapsed + dt

            if trackFn and elapsed - lastGoalUpdate > 0.05 then
                lastGoalUpdate = elapsed
                local newCF = trackFn()
                if newCF then
                    goalPos = newCF.Position
                    State.LastTeleportPos = goalPos
                end
            end

            local currentDist = (goalPos - root.Position).Magnitude
            local remaining = math.max(duration - elapsed, 0.05)
            local adjustedSpeed = math.max(currentDist / remaining, effectiveSpeed * 0.5)
            local step = adjustedSpeed * dt

            if currentDist <= step then
                root.CFrame = CFrame.new(goalPos, root.CFrame.LookVector)
                root.Velocity = Vector3.new(0, 0, 0)
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
                stopTeleport()
                task.delay(30, function()
                    if not wasAntiFall then Config.AntiFallAll = false end
                end)
                return
            end

            local dir = (goalPos - root.Position).Unit
            local newPos = root.Position + dir * step
            root.CFrame = CFrame.new(newPos, root.CFrame.LookVector)
            root.Velocity = Vector3.new(0, 0, 0)

            pcall(function()
                local s = hum:GetState()
                if s == Enum.HumanoidStateType.Freefall
                   or s == Enum.HumanoidStateType.Physics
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
-- CHARACTER ADDED RECOVERY v40
-- (FIX: ManualReset só reseta depois do spawn CFrame completar)
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(2)
    State.ManualReset = false

    if (tick() - State.RespawnResetTime) > 60 then
        State.RespawnRecoveryCount = 0
        State.RespawnResetTime = tick()
    end

    if State.LastTeleportPos and (tick() - State.LastTeleportTime) < 30 then
        State.RespawnRecoveryCount = State.RespawnRecoveryCount + 1
        if State.RespawnRecoveryCount > 3 then
            Rayfield:Notify({Title = "⚠ Anti-Cheat", Content = "Anti-cheat agressivo (3 mortes). Desistindo.", Duration = 5})
            State.LastTeleportPos = nil
            return
        end
        task.wait(0.2)
        local root = newChar:FindFirstChild("HumanoidRootPart")
        if root and State.LastTeleportPos then
            task.wait(0.1)
            pcall(function() root.CFrame = CFrame.new(State.LastTeleportPos) end)
            task.wait(0.3)
            setHardProtection(true)
            Rayfield:Notify({Title = "🛡 Recovery", Content = "Morto pelo anti-cheat - teleportado de volta! ("..State.RespawnRecoveryCount.."/3)", Duration = 4})
        end
    end

    task.wait(0.5)
    HardProtect.HooksInstalled = false
    HardProtect.OldTakeDamage = nil
    HardProtect.OldChangeState = nil
    HardProtect.OldBreakJoints = nil
    for _, c in ipairs(HardProtect.Connections) do
        pcall(function() c:Disconnect() end)
    end
    HardProtect.Connections = {}

    if HardProtect.Enabled then installHardProtection() end
    if Config.AntiFallAll then
        local hum = newChar:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.MaxHealth = 1e9
                hum.Health = 1e9
                hum.BreakJointsOnDeath = false
                hum.RequiresNeck = false
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
            end)
        end
    end
end)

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

local function setBestBestAntiKick(state)
    toggleNamecallAntiKick(state)
    toggleLocalKickAntiKick(state)
    togglePlayersKickAntiKick(state)
    toggleIndexAntiKick(state)
    toggleBestAntiKick(state)
end

-- ============================================================
-- AIMBOT v40 (simplificado - 1 função shouldAimAt)
-- ============================================================
local AimbotState = {
    Target = nil,
    TargetRoot = nil,
    HysteresisFactor = 0.85,
}

local function getValidTargets(isAnimalTarget)
    Camera = Workspace.CurrentCamera
    local myRoot = getRoot(LocalPlayer.Character)
    if not myRoot or not Camera then return {} end

    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local candidates = {}
    local searchMode = Config.AimbotSearchMode or "Nearest"

    local function evaluate(model, isPlayer, plr)
        if not shouldAimAt(model, plr, not isPlayer) then return end
        local root = getRoot(model)
        if not root then return end

        local worldDist = (myRoot.Position - root.Position).Magnitude
        if worldDist > Config.MaxDistance then return end

        local sp, onScreen = Camera:WorldToViewportPoint(root.Position)
        local inFront = sp.Z > 0
        local isClose = Config.ClosePriority and worldDist <= Config.ClosePriorityDistance

        if not isClose and searchMode ~= "Nearest" then
            if searchMode == "Front" then
                if not inFront then return end
            elseif searchMode == "FOV" then
                if not onScreen then return end
                local screenDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if screenDist > Config.FOV then return end
            end
        end

        table.insert(candidates, { model = model, root = root, worldDist = worldDist, isClose = isClose })
    end

    if isAnimalTarget then
        local animals = Workspace:FindFirstChild("Animals")
        if animals then
            for _, a in ipairs(animals:GetDescendants()) do
                if a:IsA("Model") then pcall(evaluate, a, false) end
            end
        end
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                if Players:GetPlayerFromCharacter(obj) == nil and isAnimalName(obj.Name) then
                    pcall(evaluate, obj, false)
                end
            end
        end
    else
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                pcall(evaluate, p.Character, true, p)
            end
        end
    end

    return candidates
end

local function updateAimbot()
    if not Config.AimbotPlayers and not Config.AimbotAnimals then
        State.LockedTarget = nil
        AimbotState.Target = nil
        AimbotState.TargetRoot = nil
        return
    end
    local isAiming = (Config.AimMode == "Auto-Lock") or (Config.AimMode == "Hold" and State.AimHeld)
    if not isAiming then
        State.LockedTarget = nil
        AimbotState.Target = nil
        AimbotState.TargetRoot = nil
        return
    end

    local candidates = {}
    if Config.AimbotAnimals then
        for _, c in ipairs(getValidTargets(true)) do
            c.isAnimal = true
            table.insert(candidates, c)
        end
    end
    if Config.AimbotPlayers then
        for _, c in ipairs(getValidTargets(false)) do
            c.isAnimal = false
            table.insert(candidates, c)
        end
    end

    if #candidates == 0 then
        State.LockedTarget = nil
        AimbotState.Target = nil
        AimbotState.TargetRoot = nil
        return
    end

    local priority = Config.AimbotPriority or "Closest"
    if priority == "Animals" then
        table.sort(candidates, function(a, b)
            if a.isClose ~= b.isClose then return a.isClose end
            if a.isAnimal ~= b.isAnimal then return a.isAnimal end
            return a.worldDist < b.worldDist
        end)
    elseif priority == "Players" then
        table.sort(candidates, function(a, b)
            if a.isClose ~= b.isClose then return a.isClose end
            if a.isAnimal ~= b.isAnimal then return not a.isAnimal end
            return a.worldDist < b.worldDist
        end)
    else
        table.sort(candidates, function(a, b)
            if a.isClose ~= b.isClose then return a.isClose end
            return a.worldDist < b.worldDist
        end)
    end

    local best = candidates[1]

    if Config.HysteresisEnabled and State.LockedTarget then
        for _, c in ipairs(candidates) do
            if c.model == State.LockedTarget then
                if c == best then break end
                local shouldSwitch = false
                if c.isAnimal ~= best.isAnimal and priority ~= "Closest" then
                    shouldSwitch = true
                elseif best.isClose and not c.isClose then
                    shouldSwitch = true
                elseif best.worldDist < c.worldDist * AimbotState.HysteresisFactor then
                    shouldSwitch = true
                end
                if not shouldSwitch then best = c end
                break
            end
        end
    end

    State.LockedTarget = best.model
    AimbotState.Target = best.model
    AimbotState.TargetRoot = best.root

    local targetPart = best.model:FindFirstChild(Config.TargetPart) or best.root
    if targetPart and Camera then
        local desiredCFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
        if Config.Smoothness >= 0.99 then
            Camera.CFrame = desiredCFrame
        else
            Camera.CFrame = Camera.CFrame:Lerp(desiredCFrame, Config.Smoothness)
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
-- TP PARA ANIMAL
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
        if not char then Rayfield:Notify({Title = "TP Animal", Content = "Personagem não encontrado!", Duration = 3}) return end
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if not myRoot then Rayfield:Notify({Title = "TP Animal", Content = "Root não encontrado!", Duration = 3}) return end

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
            safeTeleport(closest.CFrame + Vector3.new(0, 5, 0), Config.TeleportSpeed, function()
                if closest and closest.Parent then return closest.CFrame + Vector3.new(0, 5, 0) end
                return nil
            end)
            Rayfield:Notify({Title = "TP Animal", Content = "Teleportando... ("..math.floor(shortest).."m) - "..animalCount.." animais", Duration = 4})
        else
            Rayfield:Notify({Title = "TP Animal", Content = "Nenhum animal encontrado (checados: "..checkedCount..")", Duration = 4})
        end
    end)
    if not ok then Rayfield:Notify({Title = "TP Animal ERRO", Content = tostring(err):sub(1, 100), Duration = 6}) end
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
            root.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
            RunService.RenderStepped:Wait()
            if char and root and root.Parent then root.Velocity = vel end
            RunService.Stepped:Wait()
            if char and root and root.Parent then root.Velocity = vel + Vector3.new(0, 0.1, 0) end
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
-- LOOPS
-- ============================================================
RunService.Stepped:Connect(function()
    pcall(function() enforceFallProtection() end)
end)

RunService.RenderStepped:Connect(function()
    pcall(function()
        Camera = Workspace.CurrentCamera
        if Camera and Config.CameraFOV then Camera.FieldOfView = Config.CameraFOV end
        if State.FOVCircle and Camera then
            State.FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            State.FOVCircle.Radius = Config.FOV
            State.FOVCircle.Visible = (Config.AimbotPlayers or Config.AimbotAnimals) and Config.AimbotSearchMode == "FOV"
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

        if hum and Config.SpeedEnabled then hum.WalkSpeed = Config.SpeedValue end
        if hum and Config.JumpEnabled then
            hum.UseJumpPower = true
            hum.JumpPower = Config.JumpValue
        end

        if Config.Noclip or State.WalkFlinging then
            if not isNearSeat(char) then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            else
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                        p.CanCollide = true
                    end
                end
            end
        end

        if Config.FlyEnabled and root and hum then
            if not HardProtect.HooksInstalled then installHardProtection() end
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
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
    Name = "Westbound BEST HUNTER v40",
    LoadingTitle = "Carregando...",
    LoadingSubtitle = "Aimbot SIMPLIFICADO | FIX Cavalo | FIX Reset",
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

CombatTab:CreateToggle({
    Name = "🚫 Não mirar em aliados (TeamCheck)",
    CurrentValue = true,
    Callback = function(v) Config.TeamCheck = v end
})

CombatTab:CreateDropdown({
    Name = "Meu Time (se detecção falhar)",
    Options = {"Auto", "Cowboy", "Outlaw"},
    CurrentOption = "Auto",
    Callback = function(v)
        if type(v) == "table" then v = v[1] end
        Config.MyTeam = v
    end
})

CombatTab:CreateDropdown({
    Name = "Filtro Aimbot Animal",
    Options = {"All", "Legendary", "Rare", "Wolf", "Coyote", "Bison", "Bear", "GrizzlyBear", "BlackBear", "Deer", "Fox", "Moose", "Boar", "Rabbit"},
    CurrentOption = "All",
    Callback = function(v)
        if type(v) == "table" then v = v[1] end
        Config.AimbotSpecificAnimal = v
    end
})

CombatTab:CreateDropdown({
    Name = "Modo de Mira",
    Options = {"Auto-Lock", "Hold"},
    CurrentOption = "Auto-Lock",
    Callback = function(v)
        if type(v) == "table" then v = v[1] end
        Config.AimMode = v
    end
})

CombatTab:CreateSlider({ Name = "FOV", Range = {20, 800}, Increment = 10, CurrentValue = 350, Callback = function(v) Config.FOV = v end })
CombatTab:CreateSlider({ Name = "Suavização", Range = {0.05, 1}, Increment = 0.01, CurrentValue = 1, Callback = function(v) Config.Smoothness = v end })
CombatTab:CreateSlider({ Name = "Distância Max. Aimbot", Range = {50, 2000}, Increment = 50, CurrentValue = 300, Callback = function(v) Config.MaxDistance = v end })

CombatTab:CreateDropdown({
    Name = "Prioridade (quando ambos ligados)",
    Options = {"Closest", "Players", "Animals"},
    CurrentOption = "Closest",
    Callback = function(v)
        if type(v) == "table" then v = v[1] end
        Config.AimbotPriority = v
    end
})

CombatTab:CreateDropdown({
    Name = "Modo de Busca",
    Options = {"Nearest", "FOV", "Front", "360"},
    CurrentOption = "Nearest",
    Callback = function(v)
        if type(v) == "table" then v = v[1] end
        Config.AimbotSearchMode = v
    end
})

CombatTab:CreateToggle({
    Name = "🎯 Prioridade de Proximidade",
    CurrentValue = true,
    Callback = function(v) Config.ClosePriority = v end
})

CombatTab:CreateSlider({
    Name = "Distância da Prioridade (studs)",
    Range = {10, 100},
    Increment = 5,
    CurrentValue = 50,
    Callback = function(v) Config.ClosePriorityDistance = v
end
})

CombatTab:CreateToggle({
    Name = "Hysteresis (evita troca de alvo)",
    CurrentValue = false,
    Callback = function(v) Config.HysteresisEnabled = v end
})

CombatTab:CreateSection("Blacklist (nunca mirar)")

local function updateBlacklistFromText(text)
    Config.Blacklist = {}
    for name in string.gmatch(text, "[^,]+") do
        local trimmed = string.match(name, "^%s*(.-)%s*$")
        if trimmed and trimmed ~= "" then
            table.insert(Config.Blacklist, trimmed)
        end
    end
end

CombatTab:CreateInput({
    Name = "Blacklist (nomes separados por vírgula)",
    CurrentValue = "",
    PlaceholderText = "Player1, Player2, ...",
    RemoveTextAfterFocusLost = false,
    Callback = function(text) updateBlacklistFromText(text) end
})

CombatTab:CreateButton({
    Name = "🚫 Adicionar jogador mais próximo à Blacklist",
    Callback = function()
        local myRoot = getRoot(LocalPlayer.Character)
        if not myRoot then return end
        local closest, dist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local r = getRoot(p.Character)
                if r then
                    local d = (myRoot.Position - r.Position).Magnitude
                    if d < dist then closest = p; dist = d end
                end
            end
        end
        if closest then
            table.insert(Config.Blacklist, closest.Name)
            Rayfield:Notify({Title = "Blacklist", Content = closest.Name.." adicionado ("..math.floor(dist).."m)", Duration = 3})
        end
    end
})

CombatTab:CreateButton({
    Name = "🗑️ Limpar Blacklist",
    Callback = function()
        Config.Blacklist = {}
        Rayfield:Notify({Title = "Blacklist", Content = "Lista limpa!", Duration = 2})
    end
})

CombatTab:CreateSection("Debug")
CombatTab:CreateButton({
    Name = "🔍 Debug: Ver Times Detectados",
    Callback = function()
        print("===== TEAM DEBUG v40 =====")
        print("MyTeam (config):", Config.MyTeam)
        print("LocalPlayer:", LocalPlayer.Name, "-> raw:", tostring(getRawTeamName(LocalPlayer)), "type:", getMyTeamType())
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local tt = getTeamType(p)
                local shouldAim = shouldAimAt(p.Character, p, false)
                local blacklisted = false
                for _, n in ipairs(Config.Blacklist) do
                    if n == p.Name then blacklisted = true break end
                end
                print(p.Name, "-> raw:", tostring(getRawTeamName(p)), "type:", tt, "shouldAim:", tostring(shouldAim), "blacklist:", tostring(blacklisted))
            end
        end
        Rayfield:Notify({Title = "Debug Times", Content = "Abra o F9 pra ver o console!", Duration = 5})
    end
})

-- ABA ESP
local VisualTab = Window:CreateTab("ESP (Radar)", nil)
VisualTab:CreateSection("Entidades")
VisualTab:CreateDropdown({ Name = "Filtro ESP Animal", Options = {"All", "Legendary", "Rare", "Wolf", "Coyote", "Bison", "Bear", "GrizzlyBear", "BlackBear", "Deer", "Fox", "Moose", "Boar", "Rabbit"}, CurrentOption = "All", Callback = function(v) if type(v) == "table" then v = v[1] end; Config.ESPSpecificAnimal = v end })
VisualTab:CreateToggle({ Name = "ESP Animais", CurrentValue = false, Callback = function(v) Config.ESPAnimals = v; if not v then task.defer(updateESP) end end })
VisualTab:CreateToggle({ Name = "ESP Cavalos", CurrentValue = false, Callback = function(v) Config.ESPHorses = v end })
VisualTab:CreateToggle({ Name = "ESP Baús", CurrentValue = false, Callback = function(v) Config.ESPChests = v end })
VisualTab:CreateToggle({ Name = "ESP Jogadores", CurrentValue = false, Callback = function(v) Config.ESPPlayers = v end })
VisualTab:CreateSlider({ Name = "Distância Max. ESP", Range = {100, 5000}, Increment = 100, CurrentValue = 1200, Callback = function(v) Config.ESPMaxDistance = v end })
VisualTab:CreateButton({ Name = "Limpar todo ESP agora", Callback = function() clearAllESP(); Rayfield:Notify({Title = "ESP", Content = "Cache limpo!", Duration = 3}) end })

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
        if v then setHardProtection(true) end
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
PlayerTab:CreateToggle({ Name = "Noclip (não bloqueia cavalos)", CurrentValue = false, Callback = function(v) Config.Noclip = v end })

PlayerTab:CreateToggle({
    Name = "🛡 Anti Fall (TUDO: Fall + Ragdoll + Hooks + Died + Velocity Clamp)",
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
            Rayfield:Notify({Title = "Anti Fall v40", Content = "Não desmonta mais do cavalo! Anti-ragdoll + Health + Died.", Duration = 5})
        end
    end
})

PlayerTab:CreateSection("🐎 Cavalo")
PlayerTab:CreateButton({
    Name = "🐎 Montar no cavalo/assento mais próximo (forçado)",
    Callback = function()
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local myRoot = getRoot(char)
        if not hum or not myRoot then return end
        if hum.SeatPart then Rayfield:Notify({Title = "Montar", Content = "Você já está montado!", Duration = 3}) return end

        local closestSeat, dist = nil, math.huge
        local myPos = myRoot.Position
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("VehicleSeat") or obj:IsA("Seat") then
                if obj.Parent then
                    local ok, pos = pcall(function() return obj.Position end)
                    if ok and pos then
                        local d = (myPos - pos).Magnitude
                        if d < dist then closestSeat = obj; dist = d end
                    end
                end
            end
        end

        if closestSeat then
            local ok, err = pcall(function() closestSeat:Sit(hum) end)
            if ok then
                Rayfield:Notify({Title = "Montar", Content = "Tentando montar... ("..math.floor(dist).."m) - "..closestSeat.Name, Duration = 3})
            else
                Rayfield:Notify({Title = "Montar", Content = "Erro: "..tostring(err):sub(1, 60), Duration = 5})
            end
        else
            Rayfield:Notify({Title = "Montar", Content = "Nenhum Seat encontrado.", Duration = 3})
        end
    end
})

-- TP para Animal
PlayerTab:CreateSection("TP para Animal")
PlayerTab:CreateDropdown({ Name = "Raridade do Animal", Options = {"All", "Legendary", "Rare", "Comum"}, CurrentOption = "Legendary", Callback = function(v) if type(v) == "table" then v = v[1] end; Config.AnimalTPRarity = v end })
PlayerTab:CreateButton({ Name = "TP no animal mais próximo dessa raridade", Callback = function() teleportToNearestAnimalByRarity(Config.AnimalTPRarity) end })
PlayerTab:CreateSlider({ Name = "Velocidade do Teleporte", Range = {100, 800}, Increment = 25, CurrentValue = 350, Callback = function(v) Config.TeleportSpeed = v end })
PlayerTab:CreateButton({ Name = "⏹ Parar Teleporte", Callback = function() stopTeleport(); Rayfield:Notify({Title = "TP", Content = "Parado!", Duration = 2}) end })

-- ABA CLIENT
local ClientTab = Window:CreateTab("Client", nil)
ClientTab:CreateSection("Tempo")
ClientTab:CreateToggle({ Name = "Forçar Day Time", CurrentValue = false, Callback = function(v) if v then setForceTime("day") else setForceTime(nil) end end })
ClientTab:CreateToggle({ Name = "Forçar Night Time", CurrentValue = false, Callback = function(v) if v then setForceTime("night") else setForceTime(nil) end end })

ClientTab:CreateSection("Visual")
ClientTab:CreateSlider({ Name = "FOV da Visão (Câmera)", Range = {40, 120}, Increment = 1, CurrentValue = 70, Callback = function(v) Config.CameraFOV = v; if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = v end end })
ClientTab:CreateToggle({ Name = "Fullbright (real)", CurrentValue = false, Callback = function(v) setFullbright(v) end })
ClientTab:CreateToggle({ Name = "Xray", CurrentValue = false, Callback = function(v) setXray(v) end })
ClientTab:CreateButton({ Name = "Remove Fog", Callback = function() Lighting.FogEnd = 1000000; Lighting.FogStart = 0 end })
ClientTab:CreateButton({ Name = "No Shadows", Callback = function() Lighting.GlobalShadows = false end })

ClientTab:CreateSection("Performance")
ClientTab:CreateButton({
    Name = "FPS Boost",
    Callback = function()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Smoke") or v:IsA("Fire") then v.Enabled = false end
            if v:IsA("Texture") or v:IsA("Decal") then v:Destroy() end
        end
        settings().Rendering.QualityLevel = 1
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1000000
        Rayfield:Notify({Title = "FPS Boost", Content = "Ativado!", Duration = 5})
    end
})

-- ABA COMANDOS
local CmdTab = Window:CreateTab("Comandos IY", nil)
CmdTab:CreateSection("Fling")
CmdTab:CreateToggle({ Name = "WalkFling", CurrentValue = false, Callback = function(v) if v then startWalkFling() else stopWalkFling() end end })

CmdTab:CreateSection("Utilidades")
CmdTab:CreateButton({ Name = "Rejoin Server", Callback = function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end })
CmdTab:CreateButton({
    Name = "Server Hop",
    Callback = function()
        local ts = game:GetService("TeleportService")
        local hs = game:GetService("HttpService")
        local servers = {}
        local req = game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100")
        local data = hs:JSONDecode(req)
        for _, v in pairs(data.data) do
            if v.playing < v.maxPlayers and v.id ~= game.JobId then table.insert(servers, v.id) end
        end
        if #servers > 0 then ts:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer) end
    end
})

CmdTab:CreateSection("Teleport / Player")
CmdTab:CreateButton({
    Name = "Goto (jogador mais próximo)",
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
                    if d < dist then closestPlayer = p; closestRoot = r; dist = d end
                end
            end
        end
        if closestRoot then
            safeTeleport(closestRoot.CFrame + Vector3.new(0, 3, 0), Config.TeleportSpeed, function()
                if closestPlayer and closestPlayer.Character then
                    local rr = closestPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if rr then return rr.CFrame + Vector3.new(0, 3, 0) end
                end
                return nil
            end)
            Rayfield:Notify({Title = "Goto", Content = "Teleportando... ("..math.floor(dist).."m)", Duration = 3})
        else
            Rayfield:Notify({Title = "Goto", Content = "Nenhum jogador próximo.", Duration = 3})
        end
    end
})

local function getOtherPlayerList()
    local list = {"Nenhum"}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.Name) end
    end
    return list
end

local gotoTargetDropdown = CmdTab:CreateDropdown({
    Name = "Jogador para Goto (específico)",
    Options = getOtherPlayerList(),
    CurrentOption = "Nenhum",
    Callback = function(v)
        local name = v
        if type(v) == "table" then name = v[1] end
        if name and name ~= "Nenhum" then Config.GotoTarget = name else Config.GotoTarget = nil end
    end
})

Players.PlayerAdded:Connect(function()
    task.wait(0.3)
    pcall(function() if gotoTargetDropdown and gotoTargetDropdown.Refresh then gotoTargetDropdown:Refresh(getOtherPlayerList()) end end)
end)

Players.PlayerRemoving:Connect(function(leaving)
    task.wait(0.3)
    pcall(function() if gotoTargetDropdown and gotoTargetDropdown.Refresh then gotoTargetDropdown:Refresh(getOtherPlayerList()) end end)
    if Config.GotoTarget == leaving.Name then Config.GotoTarget = nil end
end)

CmdTab:CreateButton({
    Name = "🔄 Atualizar lista (Goto)",
    Callback = function()
        pcall(function() if gotoTargetDropdown and gotoTargetDropdown.Refresh then gotoTargetDropdown:Refresh(getOtherPlayerList()) end end)
        Rayfield:Notify({Title = "Goto", Content = "Lista atualizada!", Duration = 2})
    end
})

CmdTab:CreateButton({
    Name = "▶ Goto no jogador selecionado",
    Callback = function()
        local targetName = Config.GotoTarget
        if not targetName then Rayfield:Notify({Title = "Goto", Content = "Selecione um jogador!", Duration = 3}) return end
        local plr = Players:FindFirstChild(targetName)
        if plr and plr.Character then
            local r = plr.Character:FindFirstChild("HumanoidRootPart")
            if r then
                safeTeleport(r.CFrame + Vector3.new(0, 3, 0), Config.TeleportSpeed, function()
                    if plr and plr.Character then
                        local rr = plr.Character:FindFirstChild("HumanoidRootPart")
                        if rr then return rr.CFrame + Vector3.new(0, 3, 0) end
                    end
                    return nil
                end)
                Rayfield:Notify({Title = "Goto", Content = "Teleportando para: "..targetName, Duration = 3})
            else Rayfield:Notify({Title = "Goto", Content = "Alvo sem root!", Duration = 3}) end
        else Rayfield:Notify({Title = "Goto", Content = "Jogador não encontrado!", Duration = 3}) end
    end
})

CmdTab:CreateButton({ Name = "⏹ Parar Teleporte", Callback = function() stopTeleport(); Rayfield:Notify({Title = "TP", Content = "Parado!", Duration = 2}) end })

CmdTab:CreateSection("Extras")
CmdTab:CreateButton({
    Name = "💀 Reset Character (morrer de verdade)",
    Callback = function()
        State.ManualReset = true
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum.Health = 0 end) end
            if not hum or hum.Health > 0 then pcall(function() char:BreakJoints() end) end
        end
        Rayfield:Notify({Title = "Reset", Content = "Reset ativado. Você vai morrer e respawnar!", Duration = 3})
        task.delay(5, function() State.ManualReset = false end)
    end
})

CmdTab:CreateButton({
    Name = "Infinite Jump",
    Callback = function()
        UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        Rayfield:Notify({Title = "Infinite Jump", Content = "Ativado!", Duration = 4})
    end
})
CmdTab:CreateButton({ Name = "Copy JobId", Callback = function() if setclipboard then setclipboard(game.JobId) end; Rayfield:Notify({Title = "JobId", Content = "Copiado!", Duration = 3}) end })
CmdTab:CreateButton({ Name = "Copy PlaceId", Callback = function() if setclipboard then setclipboard(tostring(game.PlaceId)) end; Rayfield:Notify({Title = "PlaceId", Content = "Copiado!", Duration = 3}) end })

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
    Name = "💥 Best Best ANTI KICK (TUDO)",
    CurrentValue = false,
    Callback = function(v)
        setBestBestAntiKick(v)
        if v then Rayfield:Notify({Title = "Best Best ANTI KICK", Content = "Todos os 5 ativados!", Duration = 5}) end
    end
})

ExploitTab:CreateSection("Anti Input")
ExploitTab:CreateToggle({
    Name = "🚫 Anti Input (bloqueia teleporte de anti-cheat)",
    CurrentValue = false,
    Callback = function(v)
        Config.AntiInput = v
        setAntiInput(v)
        if v then Rayfield:Notify({Title = "Anti Input", Content = "Bloqueia teleportes. NÃO bloqueia durante reset/respawn.", Duration = 5}) end
    end
})
ExploitTab:CreateSlider({ Name = "Distância max. permitida", Range = {10, 200}, Increment = 5, CurrentValue = 50, Callback = function(v) Config.AntiInputMaxDistance = v end })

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
    Title = "BEST HUNTER v40",
    Content = "FIX Cavalo • FIX Reset • Aimbot SIMPLIFICADO (só TeamCheck + Blacklist)",
    Duration = 7,
})
