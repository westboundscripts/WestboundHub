-- ============================================================
-- CHOCO HUB | Blox Fruits — OBSIDIAN VERSION (v3.6)
-- + Shutdown Server + Lag Server + Lag Power (tudo no SERVIDOR)
-- + 9 Anti-Kicks, Fly v15, Anti Input v3, HP Indicator REMOVED
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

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
    sg.Name = "ChocoHubKey"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() sg.Parent = game:GetService("CoreGui") end)
    if not sg.Parent then pcall(function() sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0,360,0,210); frame.Position = UDim2.new(0.5,-180,0.5,-105)
    frame.BackgroundColor3 = Color3.fromRGB(20,20,25); frame.BorderSizePixel = 0; frame.Parent = sg
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0,8); fc.Parent = frame
    local fs = Instance.new("UIStroke"); fs.Color = Color3.fromRGB(0,150,255); fs.Thickness = 1.5; fs.Transparency = 0.3; fs.Parent = frame
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,0,0,44); title.BackgroundTransparency = 1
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
-- CONFIG / STATE
-- ============================================================
local Config = {
    AimbotPlayers = false, AimbotEnemies = false, AimMode = "Auto-Lock", TargetPart = "Head",
    FOV = 350, MaxDistance = 500, Smoothness = 1, TeamCheck = true,
    ESPPlayers = false, ESPEnemies = false, ESPFruits = false, ESPChests = false, ESPMaxDistance = 1200,
    ESPColorPirate = Color3.fromRGB(0,150,255), ESPColorMarine = Color3.fromRGB(255,50,50),
    ESPColorNeutral = Color3.fromRGB(0,255,120), ESPColorEnemy = Color3.fromRGB(255,165,0),
    ESPColorFruit = Color3.fromRGB(255,100,255), ESPColorChest = Color3.fromRGB(255,255,0),
    SpeedEnabled = false, SpeedValue = 60, JumpEnabled = false, JumpValue = 120,
    DoubleJump = false, DoubleJumpPower = 60, FlyEnabled = false, FlySpeed = 80,
    Noclip = false, AntiFallAll = false, AntiInput = false, AntiInputMaxDistance = 1000,
    TeleportSpeed = 350, ForceDay = false, ForceNight = false, CameraFOV = 70,
    Wallbang = false, JoinLeaveNotify = false, DesyncEnabled = false, NPCSVisibilityFix = true,
    ServerLagPower = 5,
}

local State = {
    ScriptClosed = false, AimHeld = false, LockedTarget = nil, FOVCircle = nil, ESPCache = {},
    WalkFlinging = false, Fullbright = false, Xray = false, DayNightConnection = nil,
    FullbrightConnection = nil, XrayPlayerHighlights = {}, Teleporting = false,
    LastSafePosition = nil, SpawnGraceUntil = 0, ManualReset = false,
    FlyConnection = nil, FlyLockConnection = nil, FlyGroundPart = nil, FlyHumanoid = nil,
    FlyLogicalPos = nil, FlySyncTimer = 0, FlyGraceUntil = nil, FlySyncInProgress = false,
    OriginalFallenDestroyHeight = Workspace.FallenPartsDestroyHeight,
    NamecallHooked = false, OldAnti267Namecall = nil,
    NotifyGui = nil, NotifyContainer = nil, DesyncConnection = nil, DesyncGhost = nil,
    DesyncServerCFrame = nil, DesyncVelY = 0, DesyncGrounded = false,
    DesyncOriginalMaxHealth = 100, DesyncHipOffset = nil,
    CharacterParts = {}, OriginalCanCollide = {}, NoclipApplied = false,
    OldIndexHook = nil, FloorSpoofInstalled = false, WallbangCache = {}, WallbangCacheTime = 0,
    ChatTypingSound = nil, SpeedHookInstalled = false, SpeedOldNewIndex = nil,
    AntiInputRevertCount = 0, AntiInputChildConn = nil, FlySpoofHooked = false,
    AntiInputBlockedClasses = {
        "BodyVelocity","BodyPosition","BodyGyro","BodyForce","BodyThrust",
        "RocketPropulsion","LinearVelocity","AlignPosition","AlignOrientation",
        "VectorForce","Torque","AngularVelocity",
    },
    -- SERVER ATTACK STATE
    ServerLagActive = false, ServerLagThread = nil,
    ServerShutdownActive = false, ServerShutdownThread = nil,
    ServerRemotes = {}, ServerLastScan = 0, ServerChatRemote = nil, ServerChatService = nil,
}

local safeTeleport, stopTeleport, startDesync, stopDesync, destroyDesyncGhost
local installNamecallHook, installFloorMaterialSpoof
local setAntiInput, installAntiInputHooks
local installSpeedHook, AntiInput

-- ============================================================
-- HELPERS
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
    if cam and cam.CameraSubject ~= hum then pcall(function() cam.CameraSubject = hum end) end
end

-- ============================================================
-- SERVER ATTACK (LAG + SHUTDOWN)
-- ============================================================
local function serverInitChat()
    local rs = game:GetService("ReplicatedStorage")
    local chatEvents = rs:FindFirstChild("DefaultChatSystemChatEvents")
    if chatEvents then
        local say = chatEvents:FindFirstChild("SayMessageRequest")
        if say then
            State.ServerChatRemote = say
            State.ServerChatService = "Legacy"
            return
        end
    end
    local tcs = game:GetService("TextChatService")
    if tcs then
        State.ServerChatService = "New"
    end
end

local function serverChatSpam(count)
    if not State.ServerChatRemote and not State.ServerChatService then
        serverInitChat()
    end
    if State.ServerChatRemote then
        for i = 1, count do
            pcall(function()
                State.ServerChatRemote:FireServer(tostring(math.random(1, 999999)), "All")
            end)
        end
    elseif State.ServerChatService == "New" then
        local tcs = game:GetService("TextChatService")
        if tcs then
            local channels = tcs:FindFirstChild("TextChannels")
            if channels then
                local general = channels:FindFirstChild("RBXGeneral")
                if general then
                    for i = 1, count do
                        pcall(function()
                            general:SendAsync(tostring(math.random(1, 999999)))
                        end)
                    end
                end
            end
        end
    end
end

local function serverScanRemotes()
    if tick() - State.ServerLastScan < 1 then return end
    State.ServerLastScan = tick()
    State.ServerRemotes = {}
    local rs = game:GetService("ReplicatedStorage")
    for _, d in ipairs(rs:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            table.insert(State.ServerRemotes, d)
        end
    end
end

local function serverRemoteSpam(count)
    serverScanRemotes()
    local remotes = State.ServerRemotes
    if #remotes == 0 then return end
    for i = 1, count do
        local r = remotes[math.random(1, #remotes)]
        if r and r.Parent then
            pcall(function()
                if r:IsA("RemoteEvent") then
                    r:FireServer()
                elseif r:IsA("RemoteFunction") then
                    r:InvokeServer()
                end
            end)
        end
    end
end

local function startServerLag()
    if State.ServerLagActive then return end
    State.ServerLagActive = true
    serverInitChat()
    State.ServerLagThread = task.spawn(function()
        while State.ServerLagActive and not State.ScriptClosed do
            local power = math.clamp(Config.ServerLagPower, 1, 10)
            pcall(serverChatSpam, math.max(1, math.floor(power / 2)))
            pcall(serverRemoteSpam, power * 5)
            task.wait(0.03)
        end
    end)
    Library:Notify("Lag Server on", 2)
end

local function stopServerLag()
    State.ServerLagActive = false
    State.ServerLagThread = nil
    Library:Notify("Lag Server off", 2)
end

local function startServerShutdown()
    if State.ServerShutdownActive then return end
    State.ServerShutdownActive = true
    serverInitChat()
    State.ServerShutdownThread = task.spawn(function()
        while State.ServerShutdownActive and not State.ScriptClosed do
            pcall(serverChatSpam, 25)
            pcall(serverRemoteSpam, 120)
            task.wait(0.01)
        end
    end)
    for i = 1, 4 do
        task.spawn(function()
            while State.ServerShutdownActive and not State.ScriptClosed do
                pcall(serverRemoteSpam, 80)
                task.wait(0.02)
            end
        end)
    end
    Library:Notify("Shutdown Server on", 2)
end

local function stopServerShutdown()
    State.ServerShutdownActive = false
    State.ServerShutdownThread = nil
    Library:Notify("Shutdown Server off", 2)
end

-- ============================================================
-- SOUND
-- ============================================================
local function playSoundById(soundId)
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://" .. tostring(soundId); s.Volume = 2
    local ok = pcall(function() s.Parent = SoundService; SoundService:PlayLocalSound(s) end)
    if not ok then local cam = Workspace.CurrentCamera; if cam then s.Parent = cam else s.Parent = Workspace end; pcall(function() s:Play() end) end
    task.delay(15, function() if s and s.Parent then s:Destroy() end end)
end

-- ============================================================
-- SOM CHAT
-- ============================================================
local CHAT_TYPING_SOUND_ID = "79559653480628"
local function startChatTypingSound()
    if State.ScriptClosed then return end
    if State.ChatTypingSound and State.ChatTypingSound.Parent then
        if not State.ChatTypingSound.IsPlaying then pcall(function() State.ChatTypingSound:Play() end) end
        return
    end
    local s = Instance.new("Sound"); s.Name = "ChocoChatTypingSound"
    s.SoundId = "rbxassetid://" .. CHAT_TYPING_SOUND_ID; s.Looped = true; s.Volume = 2
    local ok = pcall(function() s.Parent = SoundService; SoundService:PlayLocalSound(s) end)
    if not ok or not s.Parent then local cam = Workspace.CurrentCamera; if cam then s.Parent = cam else s.Parent = Workspace end; pcall(function() s:Play() end) end
    State.ChatTypingSound = s
end
local function stopChatTypingSound()
    if State.ChatTypingSound then
        pcall(function() State.ChatTypingSound:Stop(); State.ChatTypingSound:Destroy() end)
        State.ChatTypingSound = nil
    end
end
UserInputService.TextBoxFocused:Connect(function() if not State.ScriptClosed then startChatTypingSound() end end)
UserInputService.TextBoxFocusReleased:Connect(function() stopChatTypingSound() end)
task.spawn(function()
    local wasTyping = false
    while not State.ScriptClosed do
        task.wait(0.1)
        local isTyping = UserInputService:GetFocusedTextBox() ~= nil
        if isTyping then
            if not wasTyping then startChatTypingSound()
            elseif State.ChatTypingSound and State.ChatTypingSound.Parent and not State.ChatTypingSound.IsPlaying then
                pcall(function() State.ChatTypingSound:Play() end)
            end
        elseif wasTyping then stopChatTypingSound() end
        wasTyping = isTyping
    end
end)

-- ============================================================
-- SPEED HOOK
-- ============================================================
installSpeedHook = function()
    if State.SpeedHookInstalled then return end
    State.SpeedHookInstalled = true
    pcall(function()
        local mt = getrawmetatable(game); if not mt then return end
        setreadonly(mt, false)
        State.SpeedOldNewIndex = mt.__newindex
        mt.__newindex = newcclosure(function(self, key, value)
            if State.ScriptClosed then return State.SpeedOldNewIndex(self, key, value) end
            if key == "WalkSpeed" and self:IsA("Humanoid") and self.Parent == LocalPlayer.Character
                and Config.SpeedEnabled and not Config.DesyncEnabled and not checkcaller()
            then
                if typeof(value) == "number" and value < Config.SpeedValue then return end
            end
            return State.SpeedOldNewIndex(self, key, value)
        end)
        setreadonly(mt, true)
    end)
end
pcall(function()
    RunService:BindToRenderStep("ChocoSpeedHack", Enum.RenderPriority.Last.Value + 1, function()
        if State.ScriptClosed then return end
        if not Config.SpeedEnabled or Config.DesyncEnabled then return end
        local char = LocalPlayer.Character; if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed ~= Config.SpeedValue then hum.WalkSpeed = Config.SpeedValue end
    end)
end)

-- ============================================================
-- NOCLIP
-- ============================================================
local function collectCharacterParts(char)
    State.CharacterParts = {}; State.OriginalCanCollide = {}
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then table.insert(State.CharacterParts, d); State.OriginalCanCollide[d] = d.CanCollide end
    end
end
local function addCharacterPart(d)
    if d:IsA("BasePart") then
        table.insert(State.CharacterParts, d); State.OriginalCanCollide[d] = d.CanCollide
        if State.NoclipApplied then d.CanCollide = false end
    end
end
local function applyNoclipToCharacter(enabled)
    for _, part in ipairs(State.CharacterParts) do
        if part and part.Parent then
            if enabled then part.CanCollide = false
            else local orig = State.OriginalCanCollide[part]; part.CanCollide = (orig == nil) and true or orig end
        end
    end
end

-- ============================================================
-- TEAM/FACTION
-- ============================================================
local function getTeamType(plr)
    if not plr then return "Neutral" end
    local team = plr.Team
    if team then
        local n = team.Name:lower()
        if n:find("pirate") or n:find("pirata") then return "Pirate" end
        if n:find("marine") or n:find("marinha") then return "Marine" end
    end
    for _, key in ipairs({"Team","team","Faction","faction"}) do
        local v = plr:GetAttribute(key)
        if v then
            local n = tostring(v):lower()
            if n:find("pirate") or n:find("pirata") then return "Pirate" end
            if n:find("marine") or n:find("marinha") then return "Marine" end
        end
    end
    return "Neutral"
end
local function getTeamColor(teamType)
    if teamType == "Pirate" then return Config.ESPColorPirate end
    if teamType == "Marine" then return Config.ESPColorMarine end
    return Config.ESPColorNeutral
end

-- ============================================================
-- FRUTAS / BAÚS
-- ============================================================
local function isFruitTool(obj)
    return obj and obj:IsA("Tool") and obj:FindFirstChild("Handle") and string.find(obj.Name, "Fruit")
end
local function isChestObject(obj)
    if not obj then return false end
    local n = obj.Name:lower()
    return n:find("chest") or n:find("crate") or n:find("baú") or n:find("bau") or n:find("loot") or n:find("box")
end

-- ============================================================
-- NOTIFICAÇÕES
-- ============================================================
local function ensureNotifyGui()
    if State.NotifyGui and State.NotifyGui.Parent then return end
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "ChocoHubNotifications"; sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.IgnoreGuiInset = true
    pcall(function() sg.Parent = parent end)
    if not sg.Parent then pcall(function() sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end
    local container = Instance.new("Frame")
    container.Name = "Container"; container.Size = UDim2.new(0,320,1,-40)
    container.Position = UDim2.new(1,-20,0,20); container.AnchorPoint = Vector2.new(1,0)
    container.BackgroundTransparency = 1; container.Parent = sg
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0,8); layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.VerticalAlignment = Enum.VerticalAlignment.Top; layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container
    State.NotifyGui = sg; State.NotifyContainer = container
end
local JOIN_SOUND_ID = "140072726814802"
local LEAVE_SOUND_ID = "93825347236067"
local function showJoinLeaveToast(plr, action)
    if not Config.JoinLeaveNotify then return end
    if action == "Entrou" then playSoundById(JOIN_SOUND_ID) else playSoundById(LEAVE_SOUND_ID) end
    ensureNotifyGui()
    if not State.NotifyContainer then return end
    local teamType = getTeamType(plr); local teamColor = getTeamColor(teamType)
    local isJoin = (action == "Entrou")
    local accent = isJoin and Color3.fromRGB(80,220,130) or Color3.fromRGB(255,80,80)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0,300,0,64); card.Position = UDim2.new(0,340,0,0)
    card.BackgroundColor3 = Color3.fromRGB(22,22,26); card.BackgroundTransparency = 0.08
    card.BorderSizePixel = 0; card.ClipsDescendants = true; card.Parent = State.NotifyContainer
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0,8); corner.Parent = card
    local stroke = Instance.new("UIStroke"); stroke.Color = teamColor; stroke.Thickness = 1.5
    stroke.Transparency = 0.25; stroke.Parent = card
    local bar = Instance.new("Frame"); bar.Size = UDim2.new(0,5,1,0); bar.BackgroundColor3 = teamColor
    bar.BorderSizePixel = 0; bar.Parent = card
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,-20,0,24); title.Position = UDim2.new(0,14,0,6)
    title.BackgroundTransparency = 1; title.Text = "Jogador "..action
    title.TextColor3 = accent; title.Font = Enum.Font.GothamBold; title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = card
    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1,-20,0,24); body.Position = UDim2.new(0,14,0,30)
    body.BackgroundTransparency = 1; body.Text = plr.DisplayName.." (@"..plr.Name..") - "..teamType
    body.TextColor3 = Color3.fromRGB(235,235,235); body.Font = Enum.Font.Gotham; body.TextSize = 13
    body.TextXAlignment = Enum.TextXAlignment.Left; body.TextTruncate = Enum.TextTruncate.AtEnd; body.Parent = card
    TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0,0,0,0)}):Play()
    task.delay(4.5, function()
        if not card.Parent then return end
        TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0,340,0,0), BackgroundTransparency = 1}):Play()
        task.delay(0.35, function() if card.Parent then card:Destroy() end end)
    end)
end
Players.PlayerAdded:Connect(function(plr)
    if State.ScriptClosed or plr == LocalPlayer then return end
    task.delay(1, function() if Config.JoinLeaveNotify then showJoinLeaveToast(plr, "Entrou") end end)
end)
Players.PlayerRemoving:Connect(function(plr)
    if State.ScriptClosed or plr == LocalPlayer then return end
    if Config.JoinLeaveNotify then showJoinLeaveToast(plr, "Saiu") end
end)

-- ============================================================
-- HARD PROTECTION
-- ============================================================
local HardProtect = {
    Enabled = false, HooksInstalled = false,
    OldTakeDamage = nil, OldChangeState = nil, OldBreakJoints = nil, OldNewIndex = nil,
    Connections = {},
}
local function getLocalHumanoid()
    local char = LocalPlayer.Character; if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end
local function isLocalHumanoid(hum)
    local localHum = getLocalHumanoid()
    return localHum ~= nil and hum == localHum
end
local function hookDeathAndHealth(hum)
    if not hum then return end
    local diedConn = hum.Died:Connect(function()
        if State.ScriptClosed or State.ManualReset then return end
        if Config.AntiFallAll or Config.FlyEnabled or State.Teleporting or Config.DesyncEnabled then
            pcall(function()
                if hum and hum.Parent then
                    hum.Health = hum.MaxHealth
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                    ensureCameraOnHumanoid(hum)
                end
            end)
        end
    end)
    table.insert(HardProtect.Connections, diedConn)
    local healthConn = hum.HealthChanged:Connect(function(health)
        if State.ScriptClosed or State.ManualReset then return end
        if (Config.AntiFallAll or Config.FlyEnabled or State.Teleporting or Config.DesyncEnabled) and health < hum.MaxHealth then
            pcall(function() hum.Health = hum.MaxHealth end)
        end
    end)
    table.insert(HardProtect.Connections, healthConn)
end
local function installHardProtection()
    if HardProtect.HooksInstalled then return end
    local hum = getLocalHumanoid(); local char = LocalPlayer.Character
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
                    if state == Enum.HumanoidStateType.Dead or state == Enum.HumanoidStateType.FallingDown
                        or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.PlatformStanding
                        or ((Config.FlyEnabled or Config.DesyncEnabled) and (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Physics))
                    then return end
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
                    and key == "Health" and self:IsA("Humanoid") and isLocalHumanoid(self) and not checkcaller()
                then
                    if typeof(value) == "number" and value <= 0 then return end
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
            hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        end
    end
end

-- ============================================================
-- SPOOF FLOOR / GETSTATE
-- ============================================================
installFloorMaterialSpoof = function()
    if State.FloorSpoofInstalled then return end
    State.FloorSpoofInstalled = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or State.OldIndexHook then return end
        setreadonly(mt, false)
        State.OldIndexHook = mt.__index
        mt.__index = newcclosure(function(self, key)
            if not checkcaller() and Config.FlyEnabled and self == State.FlyHumanoid then
                if key == "FloorMaterial" then return Enum.Material.Grass end
                if key == "PlatformStand" then return false end
                if key == "Sit" then return false end
            end
            return State.OldIndexHook(self, key)
        end)
        setreadonly(mt, true)
    end)
end

-- ============================================================
-- WALLBANG
-- ============================================================
local WallbangReentrant = false
local function refreshWallbangCache()
    local cache = {}; local seen = {}
    local function addModel(m)
        if not m or not m.Parent or seen[m] then return end
        if m == LocalPlayer.Character or m == State.DesyncGhost then return end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        if not root then return end
        local head = m:FindFirstChild("Head") or root
        table.insert(cache, {model = m, root = root, target = head})
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then addModel(p.Character) end
    end
    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then for _, e in ipairs(enemies:GetChildren()) do if e:IsA("Model") then addModel(e) end end end
    State.WallbangCache = cache; State.WallbangCacheTime = tick()
end
local function ensureWallbangCache()
    if tick() - State.WallbangCacheTime > 0.5 then refreshWallbangCache() end
end
local function findEnemyAimBased(origin)
    ensureWallbangCache()
    local cam = Workspace.CurrentCamera; if not cam then return nil end
    local lookDir = cam.CFrame.LookVector
    local bestEntry, bestScore = nil, math.huge
    for _, e in ipairs(State.WallbangCache) do
        if e.root and e.root.Parent and e.target and e.target.Parent then
            local toE = e.root.Position - origin; local dist = toE.Magnitude
            if dist > 1 and dist <= 1000 then
                local dot = lookDir:Dot(toE.Unit)
                if dot > 0.92 then
                    local score = (1 - dot) * 1000 + dist * 0.05
                    if score < bestScore then bestScore = score; bestEntry = e end
                end
            end
        end
    end
    return bestEntry
end
local function performWallbangRay(ray)
    if typeof(ray) ~= "Ray" then return nil end
    local origin = ray.Origin; local dir = ray.Direction
    if not origin or not dir then return nil end
    if dir.Magnitude < 50 then return nil end
    if dir.Unit.Y < -0.8 then return nil end
    ensureWallbangCache()
    if #State.WallbangCache == 0 then return nil end
    local entry = findEnemyAimBased(origin)
    if not entry then
        local unitDir = dir.Unit; local bestEntry, bestScore = nil, math.huge
        for _, e in ipairs(State.WallbangCache) do
            if e.root and e.root.Parent then
                local toE = e.root.Position - origin; local d = toE.Magnitude
                if d > 1 and d < 1000 then
                    local dot = unitDir:Dot(toE.Unit)
                    if dot > 0.85 then
                        local score = (1 - dot) * 1000 + d * 0.05
                        if score < bestScore then bestScore = score; bestEntry = e end
                    end
                end
            end
        end
        entry = bestEntry
    end
    if not entry then return nil end
    local targetPart = entry.target
    if not targetPart or not targetPart.Parent then return nil end
    local dirToEnemy = targetPart.Position - origin
    if dirToEnemy.Magnitude < 0.001 then return nil end
    local rayLen = math.max(dirToEnemy.Magnitude + 5, 50)
    local newParams = RaycastParams.new()
    newParams.FilterType = Enum.RaycastFilterType.Include
    newParams.FilterDescendantsInstances = {entry.model}
    newParams.IgnoreWater = true; newParams.RespectCanCollide = false
    WallbangReentrant = true
    local result = Workspace:Raycast(origin, dirToEnemy.Unit * rayLen, newParams)
    WallbangReentrant = false
    if result and result.Instance then
        if result.Instance:IsDescendantOf(LocalPlayer.Character) then return nil end
        if State.DesyncGhost and result.Instance:IsDescendantOf(State.DesyncGhost) then return nil end
        return result
    end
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
            if WallbangReentrant or checkcaller() then return oldNamecall(self, ...) end
            local method = getnamecallmethod()

            if method == "GetState" and Config.FlyEnabled and State.FlyHumanoid and self == State.FlyHumanoid then
                local realState = oldNamecall(self, ...)
                if realState == Enum.HumanoidStateType.Freefall or realState == Enum.HumanoidStateType.Physics
                    or realState == Enum.HumanoidStateType.FallingDown or realState == Enum.HumanoidStateType.PlatformStanding
                then return Enum.HumanoidStateType.Running end
                return realState
            end

            if method == "MoveTo" or method == "Move" or method == "MoveToAndJump" then
                if AntiInput and AntiInput.Enabled and not State.Teleporting and not State.ManualReset
                    and not Config.FlyEnabled and not Config.DesyncEnabled
                    and not Config.SpeedEnabled and not Config.DoubleJump
                then
                    local isLocalHum = (self:IsA("Humanoid") and self.Parent == LocalPlayer.Character)
                    if isLocalHum then return end
                end
            end

            if method == "PivotTo" or method == "SetPrimaryPartCFrame" then
                if (Config.FlyEnabled or Config.DesyncEnabled) and self == LocalPlayer.Character then return end
                if AntiInput and AntiInput.Enabled and not State.Teleporting and not State.ManualReset
                    and not Config.SpeedEnabled and not Config.DoubleJump
                then
                    local isChar = (self == LocalPlayer.Character)
                    local isCharPart = (typeof(self) == "Instance" and self:IsA("BasePart") and self:IsDescendantOf(LocalPlayer.Character))
                    local isCharModel = (typeof(self) == "Instance" and self:IsA("Model") and self ~= LocalPlayer.Character and self:IsDescendantOf(LocalPlayer.Character))
                    if isChar or isCharPart or isCharModel then return end
                end
            end

            if method == "BulkMoveTo" then
                local args = {...}; local parts = args[1]
                if typeof(parts) == "table" then
                    local touchesChar = false
                    for _, p in ipairs(parts) do
                        if typeof(p) == "Instance" and (p:IsDescendantOf(LocalPlayer.Character) or p == LocalPlayer.Character) then
                            touchesChar = true; break
                        end
                    end
                    if touchesChar then
                        if (Config.FlyEnabled or Config.DesyncEnabled) then return end
                        if AntiInput and AntiInput.Enabled and not State.Teleporting and not State.ManualReset
                            and not Config.SpeedEnabled and not Config.DoubleJump then return end
                    end
                end
            end

            if Config.Wallbang then
                if method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "FindPartOnRayWithWhitelist" then
                    local args = {...}; local ray = args[1]
                    local wallHit = performWallbangRay(ray)
                    if wallHit then return wallHit.Instance, wallHit.Position, wallHit.Normal, wallHit.Material end
                    return oldNamecall(self, ...)
                end
                if method == "Raycast" then
                    local args = {...}; local origin, direction = args[1], args[2]
                    if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                        local wallHit = performWallbangRay(Ray.new(origin, direction))
                        if wallHit then return wallHit end
                    end
                    return oldNamecall(self, ...)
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
        installNamecallHook(); refreshWallbangCache()
        Library:Notify("Wallbang on", 2)
    else Library:Notify("Wallbang off", 2) end
end

-- ============================================================
-- SISTEMA UNIFICADO DE 9 ANTI-KICKS
-- ============================================================
local AK = {
    Classic = false, Shield = false, Guard = false, Fortress = false,
    Block = false, Wall = false, Barrier = false, Armor = false, Ultimate = false,
    HookedNamecall = false, HookedShutdown = false, HookedClearAll = false,
    HookedNetworkClient = false, HookedPlayerKick = false, HookedHttp = false,
}

local function akBlockKick()
    return AK.Classic or AK.Shield or AK.Guard or AK.Fortress
        or AK.Block or AK.Wall or AK.Barrier or AK.Armor or AK.Ultimate
end
local function akBlockDisconnect()
    return AK.Block or AK.Wall or AK.Barrier or AK.Armor or AK.Ultimate
        or AK.Guard or AK.Fortress
end
local function akBlockRemotes()
    return AK.Wall or AK.Barrier or AK.Armor or AK.Ultimate
        or AK.Guard or AK.Fortress
end
local function akBlockShutdown()
    return AK.Barrier or AK.Armor or AK.Ultimate
        or AK.Shield or AK.Guard or AK.Fortress
end
local function akBlockClearAll()
    return AK.Barrier or AK.Armor or AK.Ultimate
        or AK.Shield or AK.Guard or AK.Fortress
end
local function akBlockNetworkClient()
    return AK.Armor or AK.Ultimate or AK.Guard or AK.Fortress
end
local function akBlockPlayerKick()
    return AK.Armor or AK.Ultimate
end
local function akBlockHttp()
    return AK.Ultimate
end
local function akBlockPivot()
    return AK.Ultimate or AK.Fortress
end

local function installAKNamecall()
    if AK.HookedNamecall then return end
    AK.HookedNamecall = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or not mt.__namecall then return end
        setreadonly(mt, false)
        local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if State.ScriptClosed then return old(self, ...) end
            if checkcaller() then return old(self, ...) end
            local method = getnamecallmethod()
            if method == "Kick" and akBlockKick() then return nil end
            if method == "Disconnect" and akBlockDisconnect() then return nil end
            if (method == "FireServer" or method == "InvokeServer") and akBlockRemotes() then
                local name = tostring(self):lower()
                local patterns = {
                    "kick","ban","anticheat","detect","flag","267","exploit","cheat","hack",
                    "violation","kicked","disconnect","remove","report","suspicious","invalid",
                    "illegal","abnormal","teleport","speed","fly","air","ground","banned",
                    "security","moderation","punish","sanction","restrict","block","lock",
                }
                for _, pat in ipairs(patterns) do
                    if name:find(pat) then return nil end
                end
            end
            if (method == "PivotTo" or method == "SetPrimaryPartCFrame") and akBlockPivot() then
                local isChar = (self == LocalPlayer.Character)
                    or (typeof(self) == "Instance" and self:IsA("BasePart") and self:IsDescendantOf(LocalPlayer.Character))
                if isChar and not Config.FlyEnabled and not Config.DesyncEnabled then
                    if not State.Teleporting and not State.ManualReset then return nil end
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
end
local function installAKShutdown()
    if AK.HookedShutdown then return end
    AK.HookedShutdown = true
    pcall(function()
        if hookfunction and game.Shutdown then
            hookfunction(game.Shutdown, newcclosure(function(...) return nil end))
        end
    end)
end
local function installAKClearAll()
    if AK.HookedClearAll then return end
    AK.HookedClearAll = true
    pcall(function()
        if hookfunction and Players.ClearAllChildren then
            hookfunction(Players.ClearAllChildren, newcclosure(function(...) return nil end))
        end
    end)
end
local function installAKNetworkClient()
    if AK.HookedNetworkClient then return end
    AK.HookedNetworkClient = true
    pcall(function()
        local nc = game:GetService("NetworkClient")
        if hookfunction and nc and nc.Disconnect then hookfunction(nc.Disconnect, function() end) end
    end)
end
local function installAKPlayerKick()
    if AK.HookedPlayerKick then return end
    AK.HookedPlayerKick = true
    pcall(function()
        if hookfunction and LocalPlayer.Kick then hookfunction(LocalPlayer.Kick, function() end) end
    end)
end
local function installAKHttp()
    if AK.HookedHttp then return end
    AK.HookedHttp = true
    pcall(function()
        local hs = game:GetService("HttpService")
        if hookfunction and hs and hs.RequestInternal then hookfunction(hs.RequestInternal, function() return nil end) end
        if hookfunction and hs and hs.GetInternal then hookfunction(hs.GetInternal, function() return nil end) end
    end)
end

local function applyAKHooks()
    installAKNamecall()
    if akBlockShutdown() then installAKShutdown() end
    if akBlockClearAll() then installAKClearAll() end
    if akBlockNetworkClient() then installAKNetworkClient() end
    if akBlockPlayerKick() then installAKPlayerKick() end
    if akBlockHttp() then installAKHttp() end
end

local function setAntiKickClassic(state)
    AK.Classic = state
    if state then applyAKHooks(); Library:Notify("Anti Kick on", 2)
    else Library:Notify("Anti Kick off", 2) end
end
local function setKickShield(state)
    AK.Shield = state
    if state then applyAKHooks(); Library:Notify("Kick Shield on", 2)
    else Library:Notify("Kick Shield off", 2) end
end
local function setKickGuard(state)
    AK.Guard = state
    if state then applyAKHooks(); Library:Notify("Kick Guard on", 2)
    else Library:Notify("Kick Guard off", 2) end
end
local function setKickFortress(state)
    AK.Fortress = state
    if state then
        applyAKHooks()
        Config.AntiInput = true
        if setAntiInput then setAntiInput(true) end
        Library:Notify("Kick Fortress on", 2)
    else
        Config.AntiInput = false
        if setAntiInput then setAntiInput(false) end
        Library:Notify("Kick Fortress off", 2)
    end
end
local function setKickBlock(state)
    AK.Block = state
    if state then applyAKHooks(); Library:Notify("Kick Block on", 2)
    else Library:Notify("Kick Block off", 2) end
end
local function setKickWall(state)
    AK.Wall = state
    if state then applyAKHooks(); Library:Notify("Kick Wall on", 2)
    else Library:Notify("Kick Wall off", 2) end
end
local function setKickBarrier(state)
    AK.Barrier = state
    if state then applyAKHooks(); Library:Notify("Kick Barrier on", 2)
    else Library:Notify("Kick Barrier off", 2) end
end
local function setKickArmor(state)
    AK.Armor = state
    if state then applyAKHooks(); Library:Notify("Kick Armor on", 2)
    else Library:Notify("Kick Armor off", 2) end
end
local function setKickUltimate(state)
    AK.Ultimate = state
    if state then applyAKHooks(); Library:Notify("Kick Ultimate on", 2)
    else Library:Notify("Kick Ultimate off", 2) end
end

-- ============================================================
-- ANTI INPUT v3
-- ============================================================
AntiInput = { Enabled = false, OldNewIndex = nil, Hooked = false }

local function destroyCharacterMovers(char)
    if not char then return end
    if Config.FlyEnabled or Config.DesyncEnabled then return end
    for _, d in ipairs(char:GetDescendants()) do
        local cn = d.ClassName
        for _, blocked in ipairs(State.AntiInputBlockedClasses) do
            if cn == blocked then pcall(function() d:Destroy() end); break end
        end
    end
end
local function attachAntiInputChildListener(char)
    if State.AntiInputChildConn then pcall(function() State.AntiInputChildConn:Disconnect() end); State.AntiInputChildConn = nil end
    if not char then return end
    State.AntiInputChildConn = char.DescendantAdded:Connect(function(d)
        if not AntiInput.Enabled then return end
        if State.Teleporting or State.ManualReset then return end
        if Config.FlyEnabled or Config.DesyncEnabled then return end
        if Config.SpeedEnabled or Config.DoubleJump then return end
        local cn = d.ClassName
        for _, blocked in ipairs(State.AntiInputBlockedClasses) do
            if cn == blocked then
                task.defer(function() if d and d.Parent then pcall(function() d:Destroy() end) end end)
                break
            end
        end
    end)
end
installAntiInputHooks = function()
    if AntiInput.Hooked then return end
    pcall(function()
        local mt = getrawmetatable(game)
        if mt and not AntiInput.OldNewIndex then
            setreadonly(mt, false)
            AntiInput.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if State.ScriptClosed then return AntiInput.OldNewIndex(self, key, value) end
                if AntiInput.Enabled and not checkcaller() then
                    if (key == "CFrame" or key == "Position") and self:IsA("BasePart")
                        and self:IsDescendantOf(LocalPlayer.Character)
                    then
                        if Config.SpeedEnabled or Config.FlyEnabled or Config.DoubleJump then
                            return AntiInput.OldNewIndex(self, key, value)
                        end
                        if Config.DesyncEnabled or State.ManualReset or State.Teleporting then
                            return AntiInput.OldNewIndex(self, key, value)
                        end
                        if tick() < State.SpawnGraceUntil then return AntiInput.OldNewIndex(self, key, value) end
                        local char = LocalPlayer.Character
                        if char then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum and hum.Health <= 0 then return AntiInput.OldNewIndex(self, key, value) end
                        end
                        if typeof(value) == "CFrame" or typeof(value) == "Vector3" then
                            local pos = (typeof(value) == "CFrame") and value.Position or value
                            local dist = (pos - self.Position).Magnitude
                            if dist > 3 then return end
                        end
                    end
                    if (key == "WalkSpeed" or key == "JumpPower") and self:IsA("Humanoid")
                        and self.Parent == LocalPlayer.Character
                        and not Config.SpeedEnabled and not Config.JumpEnabled
                    then
                        if typeof(value) == "number" and (
                            (key == "WalkSpeed" and value < 16) or (key == "JumpPower" and value < 50)
                        ) then return end
                    end
                end
                return AntiInput.OldNewIndex(self, key, value)
            end)
            setreadonly(mt, true)
        end
    end)
    AntiInput.Hooked = true
end
setAntiInput = function(state)
    AntiInput.Enabled = state
    if state then
        installAntiInputHooks(); installNamecallHook()
        local char = LocalPlayer.Character
        if char then
            local root = getRoot(char)
            if root then State.LastSafePosition = root.Position end
            attachAntiInputChildListener(char); destroyCharacterMovers(char)
        end
    else
        State.LastSafePosition = nil
        if State.AntiInputChildConn then pcall(function() State.AntiInputChildConn:Disconnect() end); State.AntiInputChildConn = nil end
    end
end

RunService.Heartbeat:Connect(function(dt)
    if State.ScriptClosed then return end
    if not AntiInput.Enabled then return end
    local char = LocalPlayer.Character; if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root or not root.Parent then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return end
    if Config.SpeedEnabled or Config.FlyEnabled or Config.DoubleJump then
        State.LastSafePosition = root.Position
        return
    end
    if tick() < State.SpawnGraceUntil then State.LastSafePosition = root.Position; return end
    if State.Teleporting or State.ManualReset then State.LastSafePosition = root.Position; return end
    if Config.DesyncEnabled then
        if State.LastSafePosition then
            local actualDist = (root.Position - State.LastSafePosition).Magnitude
            local velMag = math.min(root.Velocity.Magnitude, 400)
            local expectedDist = math.max(velMag * dt * 3, 12)
            if actualDist > expectedDist then
                pcall(function()
                    root.CFrame = CFrame.new(State.LastSafePosition)
                    root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
                end)
            end
        end
        State.LastSafePosition = root.Position
        return
    end
    if State.LastSafePosition then
        local dist = (root.Position - State.LastSafePosition).Magnitude
        local frameRatio = math.clamp(dt / (1/60), 0.5, 3)
        local maxAllowed = 10 * frameRatio
        if dist > maxAllowed then
            State.AntiInputRevertCount = (State.AntiInputRevertCount or 0) + 1
            pcall(function()
                root.CFrame = CFrame.new(State.LastSafePosition)
                root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
            end)
            if State.AntiInputRevertCount >= 60 then State.AntiInputRevertCount = 0 end
            return
        end
    end
    State.LastSafePosition = root.Position
    destroyCharacterMovers(char)
end)

pcall(function()
    RunService:BindToRenderStep("ChocoAntiInputPin", Enum.RenderPriority.Last.Value + 1, function()
        if State.ScriptClosed then return end
        if not AntiInput.Enabled then return end
        if Config.SpeedEnabled or Config.FlyEnabled or Config.DoubleJump then return end
        if Config.DesyncEnabled then return end
        if State.Teleporting or State.ManualReset then return end
        if tick() < State.SpawnGraceUntil then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root or not root.Parent then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then return end
        if State.LastSafePosition then
            local dist = (root.Position - State.LastSafePosition).Magnitude
            if dist > 15 then
                pcall(function()
                    root.CFrame = CFrame.new(State.LastSafePosition)
                    root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
                end)
            end
        end
    end)
end)

-- ============================================================
-- ANTI FALL
-- ============================================================
local function enforceFallProtection()
    if State.ScriptClosed or not Config.AntiFallAll or State.ManualReset then return end
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    if not HardProtect.HooksInstalled then installHardProtection() end
    pcall(function()
        hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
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
        if s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.PlatformStanding then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root.Anchored and not Config.DesyncEnabled then pcall(function() root.Anchored = false end) end
    if root and not State.Teleporting and not isSeated(hum) and not Config.FlyEnabled and not Config.DesyncEnabled then
        local v = root.Velocity
        if v.Y < -50 then root.Velocity = Vector3.new(v.X, -50, v.Z) end
    end
end

-- ============================================================
-- FLY v15
-- ============================================================
local FlyKeys = {W=false, A=false, S=false, D=false, E=false, Shift=false, Space=false}

local function ensureFlyGround(root)
    if not root or not root.Parent then return end
    if State.FlyGroundPart and State.FlyGroundPart.Parent then
        State.FlyGroundPart.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.5, 0))
        return
    end
    local p = Instance.new("Part")
    p.Name = "FlyGround"; p.Size = Vector3.new(300, 1, 300)
    p.Transparency = 1; p.CanCollide = false; p.Anchored = true; p.Parent = Workspace
    State.FlyGroundPart = p
end
local function destroyFlyGround()
    if State.FlyGroundPart then pcall(function() State.FlyGroundPart:Destroy() end); State.FlyGroundPart = nil end
end
local function enforceFlyProtection()
    if State.ScriptClosed or not Config.FlyEnabled then return end
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end
    State.FlyHumanoid = hum
    ensureCameraOnHumanoid(hum)
    ensureFlyGround(root)
    if not HardProtect.Enabled or not HardProtect.HooksInstalled then setHardProtection(true) end
    installFloorMaterialSpoof()
    pcall(function() Workspace.FallenPartsDestroyHeight = -math.huge end)
    pcall(function() hum.BreakJointsOnDeath = false; hum.RequiresNeck = false end)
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
        if s == Enum.HumanoidStateType.Dead or s == Enum.HumanoidStateType.Freefall or s == Enum.HumanoidStateType.Physics
            or s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.PlatformStanding
        then hum:ChangeState(Enum.HumanoidStateType.Running) end
    end)
    if not root.Anchored and not State.FlySyncInProgress then
        pcall(function() root.Anchored = true end)
    end
end

local function stopFly()
    local savedPos = State.FlyLogicalPos
    destroyFlyGround()
    State.FlyHumanoid = nil
    State.FlyLogicalPos = nil
    State.FlySyncTimer = 0
    if State.FlyConnection then pcall(function() State.FlyConnection:Disconnect() end); State.FlyConnection = nil end
    if State.FlyLockConnection then pcall(function() State.FlyLockConnection:Disconnect() end); State.FlyLockConnection = nil end
    pcall(function() Workspace.FallenPartsDestroyHeight = State.OriginalFallenDestroyHeight end)
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            pcall(function() root.Anchored = false end)
            if savedPos then
                pcall(function()
                    root.CFrame = CFrame.new(savedPos)
                    root.Velocity = Vector3.zero
                    root.AssemblyLinearVelocity = Vector3.zero
                end)
                State.FlyGraceUntil = tick() + 5
                local keepConn
                keepConn = RunService.Heartbeat:Connect(function()
                    if State.ScriptClosed then if keepConn then keepConn:Disconnect() end; return end
                    if not root or not root.Parent then if keepConn then keepConn:Disconnect() end; return end
                    local curPos = root.Position
                    if (curPos - savedPos).Magnitude > 2 then
                        pcall(function()
                            root.CFrame = CFrame.new(savedPos)
                            root.Velocity = Vector3.zero
                            root.AssemblyLinearVelocity = Vector3.zero
                        end)
                    end
                end)
                task.delay(5, function()
                    if keepConn then keepConn:Disconnect() end
                    State.FlyGraceUntil = nil
                end)
            end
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
    State.FlyHumanoid = hum
    ensureCameraOnHumanoid(hum)
    installFloorMaterialSpoof(); enforceFlyProtection()

    State.FlyLogicalPos = root.Position
    State.FlySyncTimer = 0
    root.Anchored = true
    root.Velocity = Vector3.zero
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    State.FlyConnection = RunService.RenderStepped:Connect(function(dt)
        if State.ScriptClosed or not Config.FlyEnabled then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not root.Parent or not hum then return end
        State.FlyHumanoid = hum
        ensureCameraOnHumanoid(hum); enforceFlyProtection()
        local cam = Workspace.CurrentCamera; if not cam then return end

        local moveDir = Vector3.zero
        if FlyKeys.W then moveDir += cam.CFrame.LookVector end
        if FlyKeys.S then moveDir -= cam.CFrame.LookVector end
        if FlyKeys.A then moveDir -= cam.CFrame.RightVector end
        if FlyKeys.D then moveDir += cam.CFrame.RightVector end
        if FlyKeys.E then moveDir += Vector3.new(0,1,0) end
        if FlyKeys.Shift then moveDir -= Vector3.new(0,1,0) end
        if FlyKeys.Space and not FlyKeys.E then moveDir += Vector3.new(0,1,0) end

        local step = Vector3.zero
        if moveDir.Magnitude > 0 then
            step = moveDir.Unit * Config.FlySpeed * dt
        else
            local t = tick()
            step = Vector3.new(math.sin(t*7)*0.02, math.cos(t*9)*0.02, math.sin(t*11)*0.02)
        end

        if not State.FlyLogicalPos then State.FlyLogicalPos = root.Position end
        State.FlyLogicalPos = State.FlyLogicalPos + step

        local look = cam.CFrame.LookVector
        if not State.FlySyncInProgress then
            root.CFrame = CFrame.lookAt(State.FlyLogicalPos, State.FlyLogicalPos + look)
            root.Velocity = Vector3.zero
            root.AssemblyLinearVelocity = Vector3.zero
        end
        State.LastSafePosition = State.FlyLogicalPos

        pcall(function()
            if hum:GetState() ~= Enum.HumanoidStateType.Running then
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end)

        State.FlySyncTimer = (State.FlySyncTimer or 0) + dt
        if State.FlySyncTimer >= 0.5 and not State.FlySyncInProgress then
            State.FlySyncTimer = 0
            State.FlySyncInProgress = true
            task.spawn(function()
                if not root or not root.Parent or not Config.FlyEnabled then
                    State.FlySyncInProgress = false
                    return
                end
                local curLook = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector or root.CFrame.LookVector
                local targetCF = CFrame.lookAt(State.FlyLogicalPos, State.FlyLogicalPos + curLook)
                root.Anchored = false
                task.wait()
                if not root or not root.Parent or not Config.FlyEnabled then
                    if root and root.Parent then pcall(function() root.Anchored = true end) end
                    State.FlySyncInProgress = false
                    return
                end
                root.CFrame = targetCF
                task.wait()
                if root and root.Parent and Config.FlyEnabled then
                    pcall(function() root.Anchored = true end)
                end
                State.FlySyncInProgress = false
            end)
        end
    end)

    State.FlyLockConnection = RunService.Heartbeat:Connect(function()
        if State.ScriptClosed or not Config.FlyEnabled then return end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root or not State.FlyLogicalPos then return end
        if State.FlySyncInProgress or not root.Anchored then return end
        local currentPos = root.Position
        local logicalPos = State.FlyLogicalPos
        local dist = (currentPos - logicalPos).Magnitude
        if dist > 0.5 then
            pcall(function()
                local look = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector or root.CFrame.LookVector
                root.CFrame = CFrame.lookAt(logicalPos, logicalPos + look)
                root.Velocity = Vector3.zero
                root.AssemblyLinearVelocity = Vector3.zero
            end)
        end
    end)
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp or State.ScriptClosed then return end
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

pcall(function()
    if State.FlySpoofHooked then return end
    local mt = getrawmetatable(game)
    if not mt then return end
    setreadonly(mt, false)
    local old = mt.__newindex
    mt.__newindex = newcclosure(function(self, key, value)
        if State.ScriptClosed then return old(self, key, value) end
        local blockActive = Config.FlyEnabled or (State.FlyGraceUntil and tick() < State.FlyGraceUntil)
        if not checkcaller() and blockActive
            and self:IsA("BasePart") and self:IsDescendantOf(LocalPlayer.Character)
            and not State.Teleporting and not State.ManualReset
        then
            if key == "CFrame" or key == "Position" then return end
            if key == "Anchored" then return end
        end
        return old(self, key, value)
    end)
    setreadonly(mt, true)
    State.FlySpoofHooked = true
end)

-- ============================================================
-- DESYNC
-- ============================================================
destroyDesyncGhost = function()
    if State.DesyncGhost then pcall(function() State.DesyncGhost:Destroy() end); State.DesyncGhost = nil end
end
local function createDesyncGhost(serverCF)
    destroyDesyncGhost()
    local char = LocalPlayer.Character; if not char then return end
    local ok, ghost = pcall(function()
        local oldArch = char.Archivable; char.Archivable = true
        local clone = char:Clone(); char.Archivable = oldArch
        if not clone then return nil end
        clone.Name = "DesyncGhost"
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Humanoid") or d:IsA("Tool") or d:IsA("Highlight") or d:IsA("BillboardGui") then d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored = true; d.CanCollide = false; d.CanQuery = false
                d.Massless = true; d.Transparency = 0.55
            end
        end
        local root = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChildWhichIsA("BasePart")
        if root then clone.PrimaryPart = root end
        local hl = Instance.new("Highlight")
        hl.Name = "DesyncGhostHighlight"; hl.FillColor = Color3.fromRGB(0,170,255); hl.OutlineColor = Color3.fromRGB(255,255,255)
        hl.FillTransparency = 0.55; hl.OutlineTransparency = 0.1
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = clone
        if root then
            local bg = Instance.new("BillboardGui"); bg.Size = UDim2.new(0,180,0,36)
            bg.StudsOffset = Vector3.new(0,3.2,0); bg.AlwaysOnTop = true; bg.Parent = root
            local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1,0,1,0); lbl.BackgroundTransparency = 1
            lbl.Text = "GHOST (SERVIDOR)"; lbl.TextColor3 = Color3.fromRGB(0,200,255)
            lbl.TextStrokeTransparency = 0.2; lbl.TextStrokeColor3 = Color3.new(0,0,0)
            lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12; lbl.Parent = bg
        end
        clone.Parent = Workspace
        if clone.PivotTo then clone:PivotTo(serverCF) elseif root then root.CFrame = serverCF end
        return clone
    end)
    if ok and ghost then State.DesyncGhost = ghost end
end
local function enforceDesyncProtection(char, root, hum)
    if State.ScriptClosed or not char or not root or not hum or State.ManualReset then return end
    ensureCameraOnHumanoid(hum); setHardProtection(true)
    pcall(function()
        hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
        if hum.PlatformStand then hum.PlatformStand = false end
        local s = hum:GetState()
        if s ~= Enum.HumanoidStateType.Running then hum:ChangeState(Enum.HumanoidStateType.Running) end
    end)
    if not State.Teleporting and not State.ManualReset then
        if not root.Anchored then root.Anchored = true end
        root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
    end
end
local function computeDesyncHipOffset(char, root, hum)
    if State.DesyncHipOffset then return State.DesyncHipOffset end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}; params.RespectCanCollide = false
    local hit = Workspace:Raycast(root.Position + Vector3.new(0,5,0), Vector3.new(0,-500,0), params)
    if hit then
        local off = root.Position.Y - hit.Position.Y
        if off > 0.5 and off < 15 then State.DesyncHipOffset = off; return off end
    end
    local off = (root.Size.Y * 0.5) + (hum.HipHeight or 2)
    if off < 2 then off = 3 end
    State.DesyncHipOffset = off; return off
end

startDesync = function()
    if State.ScriptClosed or Config.DesyncEnabled then return end
    local char = LocalPlayer.Character
    if not char then Library:Notify("Desync: personagem nao encontrado!", 3); Config.DesyncEnabled = false; return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then Library:Notify("Desync: Root/Humanoid nao encontrado!", 3); Config.DesyncEnabled = false; return end
    Config.DesyncEnabled = true
    State.DesyncServerCFrame = root.CFrame
    State.DesyncVelY = 0; State.DesyncGrounded = false
    State.DesyncOriginalMaxHealth = hum.MaxHealth; State.DesyncHipOffset = nil
    computeDesyncHipOffset(char, root, hum)
    installNamecallHook(); setHardProtection(true); ensureCameraOnHumanoid(hum)
    root.Anchored = true
    root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
    State.LastSafePosition = root.Position; enforceDesyncProtection(char, root, hum)
    createDesyncGhost(State.DesyncServerCFrame)
    if State.DesyncConnection then pcall(function() State.DesyncConnection:Disconnect() end); State.DesyncConnection = nil end
    State.DesyncConnection = RunService.RenderStepped:Connect(function(dt)
        if State.ScriptClosed or not Config.DesyncEnabled or State.ManualReset then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        enforceDesyncProtection(char, root, hum)
        if State.Teleporting or Config.FlyEnabled then return end
        local cam = Workspace.CurrentCamera; if not cam then return end
        local moveDir = Vector3.zero
        if UserInputService:GetFocusedTextBox() == nil then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
        end
        moveDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        if moveDir.Magnitude > 0 then moveDir = moveDir.Unit * (Config.SpeedEnabled and Config.SpeedValue or 16) end
        local jumpHeld = UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E)
        if State.DesyncGrounded and jumpHeld then
            State.DesyncVelY = math.clamp((Config.JumpEnabled and Config.JumpValue or 50) * 0.7, 35, 120)
            State.DesyncGrounded = false
        else
            State.DesyncVelY = State.DesyncVelY - 196.2 * dt
            if State.DesyncVelY < -150 then State.DesyncVelY = -150 end
        end
        local currentPos = root.Position
        local newPos = currentPos + moveDir * dt + Vector3.new(0, State.DesyncVelY * dt, 0)
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        local excludeList = {char}
        if State.DesyncGhost then table.insert(excludeList, State.DesyncGhost) end
        rayParams.FilterDescendantsInstances = excludeList; rayParams.RespectCanCollide = false
        local rayRes = Workspace:Raycast(newPos + Vector3.new(0,10,0), Vector3.new(0,-500,0), rayParams)
        local hipOffset = State.DesyncHipOffset or computeDesyncHipOffset(char, root, hum)
        if rayRes then
            local floorY = rayRes.Position.Y + hipOffset
            if newPos.Y <= floorY then newPos = Vector3.new(newPos.X, floorY, newPos.Z); State.DesyncVelY = 0; State.DesyncGrounded = true
            elseif (newPos.Y - floorY) < 8 and State.DesyncVelY <= 0 then newPos = Vector3.new(newPos.X, floorY, newPos.Z); State.DesyncVelY = 0; State.DesyncGrounded = true
            else State.DesyncGrounded = false end
        else
            State.DesyncGrounded = false
            local minY = (State.DesyncServerCFrame and State.DesyncServerCFrame.Position.Y or currentPos.Y) - 80
            if newPos.Y < minY then newPos = Vector3.new(newPos.X, minY, newPos.Z); State.DesyncVelY = 0 end
        end
        local look = cam.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        local newCF
        if flatLook.Magnitude > 0.01 then newCF = CFrame.lookAt(newPos, newPos + flatLook.Unit)
        else newCF = CFrame.new(newPos) * (root.CFrame - root.CFrame.Position) end
        root.CFrame = newCF; State.LastSafePosition = newPos
    end)
    Library:Notify("Desync on", 2)
end

stopDesync = function()
    if State.ScriptClosed then return end
    if not Config.DesyncEnabled and not State.DesyncConnection and not State.DesyncGhost then return end
    Config.DesyncEnabled = false
    if State.DesyncConnection then pcall(function() State.DesyncConnection:Disconnect() end); State.DesyncConnection = nil end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if root and State.DesyncServerCFrame then
        pcall(function()
            root.CFrame = State.DesyncServerCFrame
            root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
        end)
    end
    destroyDesyncGhost()
    State.DesyncServerCFrame = nil; State.DesyncVelY = 0; State.DesyncGrounded = false; State.DesyncHipOffset = nil
    if root then
        pcall(function()
            root.Anchored = false
            root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
        end)
        State.LastSafePosition = root.Position
    end
    if hum then
        ensureCameraOnHumanoid(hum)
        task.delay(1.5, function()
            if State.ScriptClosed then return end
            if not Config.DesyncEnabled and not Config.FlyEnabled and not Config.AntiFallAll then
                local c = LocalPlayer.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h and h.Parent then
                    pcall(function()
                        h.BreakJointsOnDeath = true; h.RequiresNeck = true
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
    Library:Notify("Desync off", 2)
end

-- ============================================================
-- TELEPORTE SUAVE
-- ============================================================
local Teleport = {Active = false, Connection = nil, Tween = nil}
stopTeleport = function()
    Teleport.Active = false; State.Teleporting = false
    if Teleport.Tween then pcall(function() Teleport.Tween:Cancel() end); Teleport.Tween = nil end
    if Teleport.Connection then pcall(function() Teleport.Connection:Disconnect() end); Teleport.Connection = nil end
end
safeTeleport = function(targetCFrame, speed, trackFn)
    if State.ScriptClosed or not targetCFrame then return false end
    speed = speed or Config.TeleportSpeed or 350
    local char = LocalPlayer.Character; if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end
    local startPos = root.Position; local goalPos = targetCFrame.Position
    local totalDist = (goalPos - startPos).Magnitude
    if totalDist < 1 then return true end
    local wasAntiInput = AntiInput.Enabled
    if wasAntiInput then setAntiInput(false) end
    stopTeleport()
    local wasAntiFall = Config.AntiFallAll
    Config.AntiFallAll = true; State.Teleporting = true; Teleport.Active = true
    if not HardProtect.Enabled then setHardProtection(true) end
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end)
    local tweenSpeed = 80
    local duration = math.clamp(totalDist / tweenSpeed, 0.12, 2.5)
    local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
    Teleport.Tween = tween; tween:Play()
    local finished = false; local conn
    conn = tween.Completed:Connect(function()
        if finished then return end
        finished = true; if conn then conn:Disconnect() end
        if State.ScriptClosed then return end
        pcall(function()
            root.CFrame = targetCFrame
            root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
            char:PivotTo(targetCFrame); State.LastSafePosition = goalPos
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
        stopTeleport()
        task.delay(30, function() if not wasAntiFall then Config.AntiFallAll = false end end)
        if wasAntiInput then setAntiInput(true) end
    end)
    Teleport.Connection = conn
    task.delay(duration + 0.8, function()
        if finished then return end
        finished = true; if conn then conn:Disconnect() end
        if Teleport.Active then
            stopTeleport()
            task.delay(1, function() if not wasAntiFall then Config.AntiFallAll = false end end)
            if wasAntiInput then setAntiInput(true) end
        end
    end)
    return true
end

-- ============================================================
-- X = TP MOUSE
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gp)
    if gp or State.ScriptClosed then return end
    if input.KeyCode ~= Enum.KeyCode.X or State.Teleporting then return end
    local cam = Workspace.CurrentCamera; if not cam then return end
    local mousePos = UserInputService:GetMouseLocation()
    local ray = cam:ViewportPointToRay(mousePos.X, mousePos.Y)
    local char = LocalPlayer.Character; if not char then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    if State.DesyncGhost then table.insert(params.FilterDescendantsInstances, State.DesyncGhost) end
    params.IgnoreWater = true
    local result = Workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
    if result and result.Position then
        safeTeleport(CFrame.new(result.Position + Vector3.new(0, 5, 0)), Config.TeleportSpeed)
    end
end)

-- ============================================================
-- CHARACTER ADDED
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
    if State.ScriptClosed then return end
    if State.DesyncConnection then pcall(function() State.DesyncConnection:Disconnect() end); State.DesyncConnection = nil end
    destroyDesyncGhost()
    State.DesyncServerCFrame = nil; State.DesyncHipOffset = nil
    State.LastSafePosition = nil; State.Teleporting = false; State.ManualReset = false
    State.SpawnGraceUntil = tick() + 2.5; State.FlyHumanoid = nil; State.FlyLogicalPos = nil
    State.FlySyncTimer = 0; State.FlySyncInProgress = false; State.FlyGraceUntil = nil
    State.AntiInputRevertCount = 0
    destroyFlyGround(); collectCharacterParts(newChar)
    newChar.DescendantAdded:Connect(addCharacterPart)
    task.wait(0.5)
    local root = newChar:FindFirstChild("HumanoidRootPart")
    local hum = newChar:FindFirstChildOfClass("Humanoid")
    if root then State.LastSafePosition = root.Position end
    if hum then ensureCameraOnHumanoid(hum) end
    HardProtect.HooksInstalled = false
    HardProtect.OldTakeDamage = nil; HardProtect.OldChangeState = nil; HardProtect.OldBreakJoints = nil
    for _, c in ipairs(HardProtect.Connections) do pcall(function() c:Disconnect() end) end
    HardProtect.Connections = {}
    if HardProtect.Enabled or Config.AntiFallAll or Config.FlyEnabled or Config.DesyncEnabled then setHardProtection(true) end
    AntiInput.Hooked = false
    if AntiInput.Enabled then
        installAntiInputHooks(); installNamecallHook(); attachAntiInputChildListener(newChar)
        if root then State.LastSafePosition = root.Position end
    end
    if Config.AntiFallAll and hum then
        pcall(function()
            hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        end)
    end
    if Config.FlyEnabled then
        task.wait(0.2); setHardProtection(true)
        if hum then State.FlyHumanoid = hum end
        installFloorMaterialSpoof(); enforceFlyProtection(); startFly()
    end
    if Config.DesyncEnabled then task.wait(0.5); startDesync() end
end)

-- ============================================================
-- AIMBOT
-- ============================================================
local function updateAimbot()
    if State.ScriptClosed then return end
    if not Config.AimbotPlayers and not Config.AimbotEnemies then State.LockedTarget = nil; return end
    local isAiming = (Config.AimMode == "Auto-Lock") or (Config.AimMode == "Hold" and State.AimHeld)
    if not isAiming then State.LockedTarget = nil; return end
    Camera = Workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not char or not Camera then State.LockedTarget = nil; return end
    local myRoot = getRoot(char); if not myRoot then State.LockedTarget = nil; return end
    local localTeam = getTeamType(LocalPlayer)
    local bestModel, bestRoot, bestDist = nil, nil, Config.MaxDistance
    if Config.AimbotPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and isAlive(p.Character) then
                local teamType = getTeamType(p)
                local skip = false
                if Config.TeamCheck and localTeam ~= "Neutral" and teamType == localTeam then skip = true end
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
    if Config.AimbotEnemies then
        local enemiesFolder = Workspace:FindFirstChild("Enemies")
        if enemiesFolder then
            for _, e in ipairs(enemiesFolder:GetChildren()) do
                if e:IsA("Model") and isAlive(e) then
                    local r = getRoot(e)
                    if r then
                        local d = (myRoot.Position - r.Position).Magnitude
                        if d < bestDist then bestDist = d; bestModel = e; bestRoot = r end
                    end
                end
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
local function clearAllESP()
    for key, data in pairs(State.ESPCache) do
        if data.HL and data.HL.Parent then data.HL:Destroy() end
        if data.GUI and data.GUI.Parent then data.GUI:Destroy() end
        State.ESPCache[key] = nil
    end
end
local function updateESPForModel(model, text, color, activeKeys)
    local root = getRoot(model); if not root then return end
    local key = model:GetDebugId(); activeKeys[key] = true
    if not State.ESPCache[key] then
        local hl = Instance.new("Highlight")
        hl.FillColor = color; hl.OutlineColor = color
        hl.FillTransparency = 0.65; hl.OutlineTransparency = 0.1
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = model
        local bg = Instance.new("BillboardGui")
        bg.Size = UDim2.new(0,220,0,50); bg.StudsOffset = Vector3.new(0,3.2,0)
        bg.AlwaysOnTop = true; bg.Parent = model
        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1,0,1,0); txt.BackgroundTransparency = 1
        txt.TextColor3 = color; txt.TextStrokeTransparency = 0.3
        txt.TextStrokeColor3 = Color3.new(0,0,0); txt.Font = Enum.Font.GothamBold
        txt.TextSize = 14; txt.Text = text; txt.Parent = bg
        State.ESPCache[key] = {HL = hl, GUI = bg, Text = txt}
    else
        State.ESPCache[key].Text.Text = text
        State.ESPCache[key].HL.FillColor = color
        State.ESPCache[key].HL.OutlineColor = color
        State.ESPCache[key].Text.TextColor3 = color
    end
    if Config.NPCSVisibilityFix then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                if d.LocalTransparencyModifier ~= 0 then pcall(function() d.LocalTransparencyModifier = 0 end) end
                if d.Transparency > 0.95 and d.Transparency < 1 then pcall(function() d.Transparency = 0 end) end
            end
        end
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
                        local teamType = getTeamType(p)
                        updateESPForModel(p.Character, string.format("%s\n[%s] - %dm", p.Name, teamType, dist), getTeamColor(teamType), activeKeys)
                    end
                end
            end
        end
    end
    if Config.ESPEnemies then
        local enemiesFolder = Workspace:FindFirstChild("Enemies")
        if enemiesFolder then
            for _, e in ipairs(enemiesFolder:GetChildren()) do
                if e:IsA("Model") and isAlive(e) then
                    local root = getRoot(e)
                    if root then
                        local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                        if dist <= Config.ESPMaxDistance then
                            updateESPForModel(e, string.format("[Inimigo] %s (%dm)", e.Name, dist), Config.ESPColorEnemy, activeKeys)
                        end
                    end
                end
            end
        end
    end
    if Config.ESPFruits then
        for _, obj in ipairs(Workspace:GetChildren()) do
            if isFruitTool(obj) then
                local handle = obj:FindFirstChild("Handle")
                if handle then
                    local dist = math.floor((myRoot.Position - handle.Position).Magnitude)
                    if dist <= Config.ESPMaxDistance then
                        updateESPForModel(obj, string.format("[Fruta] %s (%dm)", obj.Name, dist), Config.ESPColorFruit, activeKeys)
                    end
                end
            end
        end
        for _, spawnerName in ipairs({"PineappleSpawner","BananaSpawner","AppleSpawner"}) do
            local spawner = Workspace:FindFirstChild(spawnerName)
            if spawner then
                for _, obj in ipairs(spawner:GetChildren()) do
                    if isFruitTool(obj) then
                        local handle = obj:FindFirstChild("Handle")
                        if handle then
                            local dist = math.floor((myRoot.Position - handle.Position).Magnitude)
                            if dist <= Config.ESPMaxDistance then
                                updateESPForModel(obj, string.format("[Fruta] %s (%dm)", obj.Name, dist), Config.ESPColorFruit, activeKeys)
                            end
                        end
                    end
                end
            end
        end
    end
    if Config.ESPChests then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart")) and not obj:IsDescendantOf(LocalPlayer.Character)
                and obj ~= State.DesyncGhost and isChestObject(obj)
            then
                local root = getRoot(obj) or (obj:IsA("BasePart") and obj)
                if root and root.Position then
                    local dist = math.floor((myRoot.Position - root.Position).Magnitude)
                    if dist <= Config.ESPMaxDistance then
                        updateESPForModel(obj, string.format("BAU (%dm)", dist), Config.ESPColorChest, activeKeys)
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
-- TP FRUTA / RESET
-- ============================================================
local function teleportToNearestFruit()
    if State.ScriptClosed then return end
    local ok, err = pcall(function()
        local char = LocalPlayer.Character
        if not char then Library:Notify("TP Fruta: personagem nao encontrado!", 3); return end
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if not myRoot then Library:Notify("TP Fruta: root nao encontrado!", 3); return end
        local closest, shortest = nil, math.huge
        local function checkObj(obj)
            if not isFruitTool(obj) then return end
            local handle = obj:FindFirstChild("Handle"); if not handle then return end
            local dist = (myRoot.Position - handle.Position).Magnitude
            if dist < shortest then shortest = dist; closest = handle end
        end
        for _, obj in ipairs(Workspace:GetChildren()) do pcall(checkObj, obj) end
        for _, spawnerName in ipairs({"PineappleSpawner","BananaSpawner","AppleSpawner"}) do
            local spawner = Workspace:FindFirstChild(spawnerName)
            if spawner then for _, obj in ipairs(spawner:GetChildren()) do pcall(checkObj, obj) end end
        end
        if closest and closest.Parent then
            safeTeleport(closest.CFrame + Vector3.new(0,5,0), Config.TeleportSpeed, function()
                if closest and closest.Parent then return closest.CFrame + Vector3.new(0,5,0) end
                return nil
            end)
            Library:Notify("TP Fruta: ("..math.floor(shortest).."m)", 4)
        else Library:Notify("TP Fruta: nenhuma fruta encontrada!", 4) end
    end)
    if not ok then Library:Notify("TP Fruta ERRO: "..tostring(err):sub(1,100), 6) end
end
local function resetCharacter()
    State.ManualReset = true
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.Health = 0 end)
        else pcall(function() char:BreakJoints() end) end
    end
    task.delay(1.5, function() State.ManualReset = false end)
    Library:Notify("Reset done", 2)
end

-- ============================================================
-- DIA/NOITE / FULLBRIGHT / XRAY
-- ============================================================
local function setForceTime(mode)
    if State.ScriptClosed then return end
    if State.DayNightConnection then State.DayNightConnection:Disconnect(); State.DayNightConnection = nil end
    Config.ForceDay = (mode == "day"); Config.ForceNight = (mode == "night")
    if mode == "day" then
        State.DayNightConnection = RunService.RenderStepped:Connect(function()
            if State.ScriptClosed then return end; Lighting.ClockTime = 14
        end)
    elseif mode == "night" then
        State.DayNightConnection = RunService.RenderStepped:Connect(function()
            if State.ScriptClosed then return end; Lighting.ClockTime = 0
        end)
    end
end
local function setFullbright(state)
    if State.ScriptClosed then return end
    if State.FullbrightConnection then State.FullbrightConnection:Disconnect(); State.FullbrightConnection = nil end
    State.Fullbright = state
    if state then
        State.FullbrightConnection = RunService.RenderStepped:Connect(function()
            if State.ScriptClosed then return end
            Lighting.Brightness = 3; Lighting.Ambient = Color3.fromRGB(180,180,180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180)
            Lighting.FogEnd = 1000000; Lighting.FogStart = 0
            Lighting.GlobalShadows = false; Lighting.ClockTime = 14
        end)
    else
        Lighting.Brightness = 1; Lighting.Ambient = Color3.fromRGB(70,70,70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
        Lighting.FogEnd = 1000; Lighting.GlobalShadows = true
    end
end
local function clearXrayPlayerHighlights()
    for _, hl in pairs(State.XrayPlayerHighlights) do if hl and hl.Parent then hl:Destroy() end end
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
                hl.FillColor = Color3.fromRGB(255,40,40); hl.OutlineColor = Color3.fromRGB(255,0,0)
                hl.FillTransparency = 0.55; hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = plr.Character
                State.XrayPlayerHighlights[plr] = hl
            end
        end
    end
end

-- ============================================================
-- DOUBLE JUMP v2
-- ============================================================
local djAirJumps = 0; local djLastGroundTime = 0; local djLastSpaceTime = 0
RunService.Heartbeat:Connect(function(dt)
    if State.ScriptClosed then return end
    if not Config.DoubleJump then djAirJumps = 0; return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then djAirJumps = 0; return end
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.Running or st == Enum.HumanoidStateType.Landed or st == Enum.HumanoidStateType.Seated
        or st == Enum.HumanoidStateType.Climbing or st == Enum.HumanoidStateType.Swimming or st == Enum.HumanoidStateType.Dead
    then djAirJumps = 0; djLastGroundTime = tick() end
end)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp or State.ScriptClosed then return end
    if input.KeyCode ~= Enum.KeyCode.Space then return end
    djLastSpaceTime = tick()
    if not Config.DoubleJump then return end
    if Config.FlyEnabled or Config.DesyncEnabled then return end
    if State.Teleporting or State.ManualReset then return end
    if tick() - djLastGroundTime < 0.12 then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    local st = hum:GetState()
    if st ~= Enum.HumanoidStateType.Jumping and st ~= Enum.HumanoidStateType.Freefall then return end
    if djAirJumps >= 1 then return end
    djAirJumps = djAirJumps + 1
    local power = Config.DoubleJumpPower or 60
    if Config.JumpEnabled and Config.JumpValue and Config.JumpValue > power then power = Config.JumpValue end
    if hum.UseJumpPower and hum.JumpPower and hum.JumpPower > power then power = hum.JumpPower end
    root.Velocity = Vector3.new(root.Velocity.X, math.max(power, 50), root.Velocity.Z)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    task.spawn(function()
        for i = 1, 3 do
            task.wait()
            if State.ScriptClosed or not root or not root.Parent or not hum or not hum.Parent then return end
            local v = root.Velocity
            if v.Y < power * 0.4 then root.Velocity = Vector3.new(v.X, power, v.Z) end
        end
    end)
end)

-- ============================================================
-- LOOPS PRINCIPAIS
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
            State.FOVCircle.Visible = Config.AimbotPlayers or Config.AimbotEnemies
        end
        updateAimbot(); updateESP()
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
        if hum and Config.SpeedEnabled and not Config.DesyncEnabled then
            if hum.WalkSpeed ~= Config.SpeedValue then hum.WalkSpeed = Config.SpeedValue end
        end
        if hum and Config.JumpEnabled and not Config.DesyncEnabled then
            hum.UseJumpPower = true; hum.JumpPower = Config.JumpValue
        end
        if hum and not State.ManualReset then
            if (HardProtect.Enabled or Config.AntiFallAll or Config.FlyEnabled or Config.DesyncEnabled)
                and hum.Health < hum.MaxHealth then
                pcall(function() hum.Health = hum.MaxHealth end)
            end
        end
        local wantNoclip = (Config.Noclip or State.WalkFlinging) and hum and not hum.SeatPart and hum:GetState() ~= Enum.HumanoidStateType.Seated
        if wantNoclip ~= State.NoclipApplied then State.NoclipApplied = wantNoclip; applyNoclipToCharacter(wantNoclip) end
        enforceFallProtection()
        if Config.FlyEnabled then
            enforceFlyProtection()
            if hum then
                pcall(function()
                    if hum:GetState() ~= Enum.HumanoidStateType.Running then
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end
        end
    end)
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp or State.ScriptClosed then return end
    if input.KeyCode == Enum.KeyCode.E and not Config.FlyEnabled and not Config.DesyncEnabled then State.AimHeld = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.E then State.AimHeld = false end
end)

-- ============================================================
-- UI
-- ============================================================
local Window = Library:CreateWindow({
    Title = "Choco Hub", Footer = "Blox Fruits",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Center = true, AutoShow = true, NotifySide = "Right",
    Resizable = true, ShowCustomCursor = true,
})
local Tabs = {
    Combat    = Window:AddTab("Combat", "swords"),
    ESP       = Window:AddTab("ESP", "eye"),
    Player    = Window:AddTab("Player", "user"),
    Client    = Window:AddTab("Client", "settings"),
    Commands  = Window:AddTab("Comandos", "terminal"),
    AntiKicks = Window:AddTab("Anti Kicks", "shield"),
}

-- TAB COMBAT
local CombatLeft  = Tabs.Combat:AddLeftGroupbox("Aimbot")
local CombatRight = Tabs.Combat:AddRightGroupbox("Wallbang")
CombatLeft:AddToggle("AimbotPlayers", {Text = "Aimbot Jogadores", Default = false, Callback = function(v) Config.AimbotPlayers = v end})
CombatLeft:AddToggle("AimbotEnemies", {Text = "Aimbot Inimigos/NPCs", Default = false, Callback = function(v) Config.AimbotEnemies = v end})
CombatLeft:AddToggle("TeamCheck", {Text = "Team Check (Pirate/Marine)", Default = true, Callback = function(v) Config.TeamCheck = v end})
CombatLeft:AddDropdown("AimMode", {Text = "Modo de Mira", Values = {"Auto-Lock","Hold"}, Default = 1, Multi = false, Callback = function(v) Config.AimMode = v end})
CombatLeft:AddDropdown("TargetPart", {Text = "Parte Alvo", Values = {"Head","HumanoidRootPart","Torso"}, Default = 1, Multi = false, Callback = function(v) Config.TargetPart = v end})
CombatLeft:AddSlider("AimbotFOV", {Text = "FOV", Default = 350, Min = 20, Max = 800, Rounding = 0, Callback = function(v) Config.FOV = v end})
CombatLeft:AddSlider("AimbotSmooth", {Text = "Suavizacao", Default = 1, Min = 0.05, Max = 1, Rounding = 2, Callback = function(v) Config.Smoothness = v end})
CombatLeft:AddSlider("AimbotDistance", {Text = "Distancia Max", Default = 500, Min = 50, Max = 3000, Rounding = 0, Callback = function(v) Config.MaxDistance = v end})
CombatRight:AddToggle("Wallbang", {Text = "Wallbang (raycast livre)", Default = false, Tooltip = "Atravessa paredes sem mexer nos remotes de dano.", Callback = function(v) setWallbang(v) end})

-- TAB ESP
local ESPLeft  = Tabs.ESP:AddLeftGroupbox("Entidades")
local ESPRight = Tabs.ESP:AddRightGroupbox("Config")
ESPLeft:AddToggle("ESPPlayers", {Text = "ESP Jogadores", Default = false, Callback = function(v) Config.ESPPlayers = v end})
ESPLeft:AddToggle("ESPEnemies", {Text = "ESP Inimigos/NPCs", Default = false, Callback = function(v) Config.ESPEnemies = v end})
ESPLeft:AddToggle("ESPFruits", {Text = "ESP Frutas", Default = false, Callback = function(v) Config.ESPFruits = v end})
ESPLeft:AddToggle("ESPChests", {Text = "ESP Baus", Default = false, Callback = function(v) Config.ESPChests = v end})
ESPRight:AddSlider("ESPMaxDistance", {Text = "Distancia Max ESP", Default = 1200, Min = 100, Max = 5000, Rounding = 0, Callback = function(v) Config.ESPMaxDistance = v end})
ESPRight:AddButton({Text = "Limpar ESP", Func = function() clearAllESP(); Library:Notify("ESP: cache limpo!", 3) end})

-- TAB PLAYER
local PlayerLeft  = Tabs.Player:AddLeftGroupbox("Movimento")
local PlayerRight = Tabs.Player:AddRightGroupbox("Utilidades")
PlayerLeft:AddToggle("SpeedHack", {Text = "Speed Hack", Default = false, Callback = function(v) Config.SpeedEnabled = v; if v then installSpeedHook() end end})
PlayerLeft:AddSlider("SpeedValue", {Text = "Velocidade", Default = 60, Min = 16, Max = 100, Rounding = 0, Callback = function(v) Config.SpeedValue = v end})
PlayerLeft:AddToggle("JumpPower", {Text = "Jump Power", Default = false, Callback = function(v) Config.JumpEnabled = v end})
PlayerLeft:AddSlider("JumpValue", {Text = "Altura do Pulo", Default = 120, Min = 50, Max = 500, Rounding = 0, Callback = function(v) Config.JumpValue = v end})
PlayerLeft:AddToggle("DoubleJump", {Text = "Double Jump v2", Default = false, Callback = function(v) Config.DoubleJump = v end})
PlayerLeft:AddSlider("DoubleJumpPower", {Text = "Forca do Double Jump", Default = 60, Min = 50, Max = 300, Rounding = 0, Callback = function(v) Config.DoubleJumpPower = v end})
PlayerLeft:AddToggle("Fly", {Text = "Fly v15 [E sobe | SHIFT desce]", Default = false, Callback = function(v)
    Config.FlyEnabled = v
    if v then
        State.AimHeld = false; setHardProtection(true)
        installFloorMaterialSpoof(); enforceFlyProtection(); startFly()
        local char = LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then State.FlyHumanoid = hum; ensureCameraOnHumanoid(hum) end
        Library:Notify("Fly on", 2)
    else
        stopFly()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                ensureCameraOnHumanoid(hum)
                if not Config.DesyncEnabled and not Config.AntiFallAll then
                    pcall(function()
                        hum.BreakJointsOnDeath = true; hum.RequiresNeck = true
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
        Library:Notify("Fly off", 2)
    end
end})
PlayerLeft:AddSlider("FlySpeed", {Text = "Velocidade do Fly", Default = 80, Min = 20, Max = 300, Rounding = 0, Callback = function(v) Config.FlySpeed = v end})
PlayerLeft:AddToggle("Noclip", {Text = "Noclip", Default = false, Callback = function(v) Config.Noclip = v end})
PlayerLeft:AddToggle("AntiFall", {Text = "Anti Fall", Default = false, Callback = function(v)
    Config.AntiFallAll = v
    if v then
        setHardProtection(true)
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
            end
        end
        Library:Notify("Anti Fall on", 2)
    else
        if not Config.FlyEnabled and not Config.DesyncEnabled then
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    pcall(function()
                        hum.BreakJointsOnDeath = true; hum.RequiresNeck = true
                        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
                    end)
                    HardProtect.Enabled = false
                end
            end
        end
        Library:Notify("Anti Fall off", 2)
    end
end})
PlayerRight:AddButton({Text = "TP para Fruta Mais Proxima", Func = function() teleportToNearestFruit() end})
PlayerRight:AddButton({Text = "Parar TP", Func = function() stopTeleport(); Library:Notify("TP parado.", 2) end})
PlayerRight:AddButton({Text = "Resetar Personagem", Func = function() resetCharacter() end})

-- TAB CLIENT
local ClientLeft  = Tabs.Client:AddLeftGroupbox("Ambiente")
local ClientRight = Tabs.Client:AddRightGroupbox("Visual")
ClientLeft:AddToggle("Fullbright", {Text = "Fullbright", Default = false, Callback = function(v) setFullbright(v) end})
ClientLeft:AddButton({Text = "Forcar Dia", Func = function() setForceTime("day") end})
ClientLeft:AddButton({Text = "Forcar Noite", Func = function() setForceTime("night") end})
ClientLeft:AddButton({Text = "Parar Forcar Tempo", Func = function()
    if State.DayNightConnection then State.DayNightConnection:Disconnect(); State.DayNightConnection = nil end
    Config.ForceDay = false; Config.ForceNight = false
end})
ClientRight:AddToggle("Xray", {Text = "Xray", Default = false, Callback = function(v) setXray(v) end})
ClientRight:AddToggle("JoinLeaveNotify", {Text = "Notificar Entrada/Saida", Default = false, Callback = function(v) Config.JoinLeaveNotify = v end})

-- TAB COMANDOS (agora com Server Control)
local CmdLeft  = Tabs.Commands:AddLeftGroupbox("Utilidades")
local CmdRight = Tabs.Commands:AddRightGroupbox("Server Control")

CmdLeft:AddButton({Text = "TP para Fruta Mais Proxima", Func = function() teleportToNearestFruit() end})
CmdLeft:AddButton({Text = "Parar TP", Func = function() stopTeleport(); Library:Notify("TP parado.", 2) end})
CmdLeft:AddButton({Text = "Resetar Personagem", Func = function() resetCharacter() end})

CmdRight:AddToggle("LagServer", {
    Text = "Lag Server",
    Default = false,
    Callback = function(v)
        if v then startServerLag() else stopServerLag() end
    end,
})
CmdRight:AddSlider("LagPower", {
    Text = "Lag Power",
    Default = 5,
    Min = 1,
    Max = 10,
    Rounding = 0,
    Callback = function(v) Config.ServerLagPower = v end,
})
CmdRight:AddToggle("ShutdownServer", {
    Text = "Shutdown Server",
    Default = false,
    Callback = function(v)
        if v then startServerShutdown() else stopServerShutdown() end
    end,
})

-- TAB ANTI KICKS
local AKLeft1 = Tabs.AntiKicks:AddLeftGroupbox("Anti-Kick")
AKLeft1:AddToggle("AntiKickClassic", {Text = "Anti Kick", Default = false, Callback = function(v) setAntiKickClassic(v) end})
AKLeft1:AddToggle("KickShield", {Text = "Kick Shield", Default = false, Callback = function(v) setKickShield(v) end})
AKLeft1:AddToggle("KickGuard", {Text = "Kick Guard", Default = false, Callback = function(v) setKickGuard(v) end})
AKLeft1:AddToggle("KickFortress", {Text = "Kick Fortress", Default = false, Callback = function(v) setKickFortress(v) end})
AKLeft1:AddToggle("KickBlock", {Text = "Kick Block", Default = false, Callback = function(v) setKickBlock(v) end})

local AKLeft2 = Tabs.AntiKicks:AddLeftGroupbox("Anti-Kick Advanced")
AKLeft2:AddToggle("KickWall", {Text = "Kick Wall", Default = false, Callback = function(v) setKickWall(v) end})
AKLeft2:AddToggle("KickBarrier", {Text = "Kick Barrier", Default = false, Callback = function(v) setKickBarrier(v) end})
AKLeft2:AddToggle("KickArmor", {Text = "Kick Armor", Default = false, Callback = function(v) setKickArmor(v) end})
AKLeft2:AddToggle("KickUltimate", {Text = "Kick Ultimate", Default = false, Callback = function(v) setKickUltimate(v) end})

local AKRight = Tabs.AntiKicks:AddRightGroupbox("Anti Input / Desync")
AKRight:AddToggle("AntiInput", {Text = "Anti Input v3", Default = false, Callback = function(v) setAntiInput(v) end})
AKRight:AddToggle("Desync", {Text = "Desync", Default = false, Callback = function(v) if v then startDesync() else stopDesync() end end})

-- ============================================================
-- FINALIZAÇÃO
-- ============================================================
task.spawn(function() while not State.ScriptClosed do task.wait(1) end end)
Library:Notify("Choco Hub v3.6 | Server Control + 9 Anti-Kicks | X = TP mouse", 6)
