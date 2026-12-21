-- ============================================================
-- arsenal.lua
-- ============================================================

local Arsenal = {}

function Arsenal.Init(ctx)
    local UI = ctx.UI
    local gameName = ctx.gameName or "arsenal"
    local GAME_VERSION = "1.1"
    local FULL_VERSION = "BetaX V" .. GAME_VERSION .. " - " .. gameName
    local SHORT_VERSION = "V" .. GAME_VERSION .. " - " .. gameName

    print("[BetaX] Initializing " .. FULL_VERSION .. "...")

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local VirtualInput = game:GetService("VirtualInputManager")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local HttpService = game:GetService("HttpService")
    local Lighting = game:GetService("Lighting")
    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local UNLOADED = false
    local tr = function(k, ...) return UI.tr(k, ...) end

    local function isEnemy(player)
        if player == LocalPlayer then return false end
        if not player.Character then return false end
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return false end
        local myTeam = LocalPlayer.Team
        if myTeam == nil then return true end
        if player.Team == nil then return false end
        return player.Team ~= myTeam
    end

    local State = {
        silentHeadshot = false, silentFov = 120,
        aimbot = false, aimbotMode = "Legit", aimbotFov = 120,
        wallCheck = false,
        headExpander = false, headExpanderSize = 3,
        backstab = false,
        triggerbot = false, triggerDelay = 30,
        noRecoil = false, rapidFire = false, fastReload = false, instaReload = false,
        autoShoot = false, autoShootFov = 100,
        speed = false, speedValue = 50,
        airJump = false,
        antiAfk = false,
        esp = false, espBox = true, espName = true, espDistance = true,
        espHealth = true, espTracer = false, espHeadDot = true,
        espMaxDistance = 500,
        fovChanger = false, fovValue = 70,
        lowGraphics = false, noShadows = false, noFog = false, noParticles = false,
        language = "en",
        callbacks = {},
        keybinds = {
            silentHeadshot = "X", backstab = "E",
            aimbot = nil, headExpander = nil, triggerbot = nil,
            noRecoil = nil, rapidFire = nil, fastReload = nil, instaReload = nil,
            autoShoot = nil, speed = nil, airJump = nil, antiAfk = nil, esp = nil,
            fovChanger = nil,
        },
    }

    local originalFOV = Camera and Camera.FieldOfView or 70

    local FeatureNameKeys = {
        silentHeadshot = "feat_silent_headshot",
        aimbot = "feat_aimbot",
        headExpander = "feat_head_expander",
        backstab = "feat_backstab",
        triggerbot = "feat_triggerbot",
        noRecoil = "feat_no_recoil",
        rapidFire = "feat_rapid_fire",
        fastReload = "feat_fast_reload",
        instaReload = "feat_insta_reload",
        autoShoot = "feat_auto_shoot",
        speed = "feat_speed",
        airJump = "feat_infinite_jump",
        antiAfk = "feat_anti_afk",
        esp = "feat_player_esp",
        fovChanger = "feat_fov_changer",
    }

    local function getBasePart(parent, ...)
        if not parent then return nil end
        for _, name in ipairs({ ... }) do
            for _, child in ipairs(parent:GetChildren()) do
                if child.Name == name and child:IsA("BasePart") then return child end
            end
        end
        return nil
    end

    local function hasLineOfSight(fromPos, targetPart)
        if not targetPart or not targetPart.Parent then return false end
        if not targetPart:IsA("BasePart") then return false end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        local exclusions = {}
        if LocalPlayer.Character then table.insert(exclusions, LocalPlayer.Character) end
        table.insert(exclusions, targetPart.Parent)
        params.FilterDescendantsInstances = exclusions
        local direction = targetPart.Position - fromPos
        local distance = direction.Magnitude
        if distance < 0.1 then return true end
        local unitDir = direction.Unit
        local origin = fromPos + unitDir * 2
        local rayLength = distance - 2
        if rayLength <= 0 then return true end
        return workspace:Raycast(origin, unitDir * rayLength, params) == nil
    end

    local Window = UI:CreateWindow({ ToggleKey = Enum.KeyCode.K })
    Window:setSubtitle(SHORT_VERSION)

    -- ========================================================
    -- KEYBIND MANAGER
    -- ========================================================

    local Keybind = { recordingFor = nil, handle = nil }

    function Keybind.startRecording(featKey, handle)
        if Keybind.recordingFor then return end
        Keybind.recordingFor = featKey
        Keybind.handle = handle
        if handle and handle.keyBtn then
            handle.keyBtn.Text = "..."
            handle.keyBtn.BackgroundColor3 = UI.Theme.Warning
        end
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if UNLOADED or gp then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        if Keybind.recordingFor then
            local featKey = Keybind.recordingFor
            local handle = Keybind.handle
            local function restore()
                Keybind.recordingFor = nil
                Keybind.handle = nil
                if handle then handle.setKeybind(State.keybinds[featKey]) end
            end
            if input.KeyCode == Enum.KeyCode.Escape then
                restore()
                return
            end
            local newKey = input.KeyCode.Name
            if newKey == "K" then
                Window:Notify(tr("notify_keybind_blocked"), tr("notify_k_reserved"), 4, "error")
                restore()
                return
            end
            for otherId, otherKey in pairs(State.keybinds) do
                if otherKey == newKey and otherId ~= featKey then
                    local lbl = tr(FeatureNameKeys[otherId] or otherId)
                    Window:Notify(tr("notify_keybind_in_use"), string.format(tr("msg_key_in_use"), newKey, lbl), 4, "error")
                    restore()
                    return
                end
            end
            State.keybinds[featKey] = newKey
            Keybind.recordingFor = nil
            Keybind.handle = nil
            if handle then handle.setKeybind(newKey) end
            return
        end

        local keyName = input.KeyCode.Name
        for featKey, bound in pairs(State.keybinds) do
            if bound and bound == keyName then
                if featKey == "backstab" then
                    if State.backstab then
                        local fn = State.callbacks["doBackstabAction"]
                        if fn then fn() end
                    end
                else
                    local h = Window.handles[featKey]
                    if h and h.Toggle then
                        h.Toggle()
                    else
                        State[featKey] = not State[featKey]
                        local cb = State.callbacks[featKey]
                        if cb then pcall(cb, State[featKey]) end
                        if h and h.SetState then h.SetState(State[featKey], true) end
                    end
                end
            end
        end
    end)

    -- ========================================================
    -- FOV CIRCLE
    -- ========================================================

    local fovCircle = nil
    if Drawing and Drawing.new then
        local ok, c = pcall(function()
            local d = Drawing.new("Circle")
            d.Color = Color3.fromRGB(255, 30, 40)
            d.Thickness = 1.5
            d.Filled = false
            d.NumSides = 100
            d.Transparency = 1
            d.Radius = 25
            d.Visible = false
            return d
        end)
        if ok then fovCircle = c end
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not fovCircle then return end
        local mouse = UserInputService:GetMouseLocation()
        fovCircle.Position = Vector2.new(mouse.X, mouse.Y)
        if State.silentHeadshot then
            fovCircle.Visible = true
            fovCircle.Radius = State.silentFov / 6
        elseif State.autoShoot then
            fovCircle.Visible = true
            fovCircle.Radius = State.autoShootFov / 6
        elseif State.aimbot then
            fovCircle.Visible = true
            fovCircle.Radius = (State.aimbotMode == "Normal") and (State.aimbotFov / 6) or 25
        else
            fovCircle.Visible = false
        end
    end)

    -- ========================================================
    -- CAMERA FOV CHANGER
    -- ========================================================

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not State.fovChanger then return end
        local cam = workspace.CurrentCamera
        if cam and cam.FieldOfView ~= State.fovValue then
            cam.FieldOfView = State.fovValue
        end
    end)

    -- ========================================================
    -- AIMBOT + WALL CHECK
    -- ========================================================

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not State.aimbot then return end
        local mouse = UserInputService:GetMouseLocation()
        local minDist = (State.aimbotMode == "Normal") and (State.aimbotFov or 120) or 25
        local closest, best = nil, minDist
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < best then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                best = d
                                closest = head
                            end
                        end
                    end
                end
            end
        end
        if closest then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position)
        end
    end)

    -- ========================================================
    -- SILENT HEADSHOT
    -- ========================================================

    local silentHolding, silentTarget, silentOriginalCam = false, nil, nil

    local function getClosestHeadInFov()
        local mouse = UserInputService:GetMouseLocation()
        local closest, minDist = nil, State.silentFov
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < minDist then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                minDist = d
                                closest = p
                            end
                        end
                    end
                end
            end
        end
        return closest
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not silentHolding then return end
        if not silentTarget or not silentTarget.Character then silentHolding = false; return end
        local head = silentTarget.Character:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then silentHolding = false; return end
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if UNLOADED or gp or not State.silentHeadshot then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        silentOriginalCam = Camera.CFrame
        local target = getClosestHeadInFov()
        if not target or not target.Character then return end
        silentTarget = target
        silentHolding = true
        local head = target.Character:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
        end
    end)

    UserInputService.InputEnded:Connect(function(input, gp)
        if UNLOADED or gp then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        if silentHolding then
            silentHolding = false
            silentTarget = nil
            if silentOriginalCam then
                Camera.CFrame = silentOriginalCam
                silentOriginalCam = nil
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        silentHolding = false
        silentTarget = nil
        silentOriginalCam = nil
    end)

    -- ========================================================
    -- TRIGGERBOT
    -- ========================================================

    local lastTrigger = 0

    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.triggerbot then return end
        local now = tick()
        local delaySec = (State.triggerDelay or 30) / 1000
        if now - lastTrigger < delaySec then return end
        local mouse = UserInputService:GetMouseLocation()
        local hit = false
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d <= 15 then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                hit = true
                                break
                            end
                        end
                    end
                end
            end
        end
        if hit then
            lastTrigger = now
            pcall(function()
                VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            pcall(function() mouse1click() end)
        end
    end)

    -- ========================================================
    -- AUTO SHOOT
    -- ========================================================

    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.autoShoot then return end
        local mouse = UserInputService:GetMouseLocation()
        local targetInFov = false
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < State.autoShootFov then
                            if (not State.wallCheck) or hasLineOfSight(Camera.CFrame.Position, head) then
                                targetInFov = true
                                break
                            end
                        end
                    end
                end
            end
        end
        if targetInFov then
            pcall(function()
                VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.01)
                VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            pcall(function() mouse1click() end)
        end
    end)

    -- ========================================================
    -- HEAD EXPANDER
    -- ========================================================

    local hitboxSaved = {}

    local function saveOriginal(player, part)
        if not player or not part or not part:IsA("BasePart") then return end
        if not hitboxSaved[player] then hitboxSaved[player] = {} end
        if not hitboxSaved[player][part] then
            local ok, sz = pcall(function() return part.Size end)
            if ok and sz then hitboxSaved[player][part] = sz end
        end
    end

    local function restorePlayer(player)
        local saved = hitboxSaved[player]
        if not saved then return end
        for part, size in pairs(saved) do
            if part and part.Parent and part:IsA("BasePart") then
                pcall(function() part.Size = size end)
            end
        end
        hitboxSaved[player] = nil
    end

    local function restoreAll()
        for player in pairs(hitboxSaved) do restorePlayer(player) end
        hitboxSaved = {}
    end

    local function expandPlayer(p, size)
        if not p.Character then return end
        local head = getBasePart(p.Character, "Head")
        if head then
            saveOriginal(p, head)
            local base = hitboxSaved[p] and hitboxSaved[p][head]
            if base then
                pcall(function()
                    head.Size = Vector3.new(base.X * size, base.Y * math.min(size, 4), base.Z * size)
                    head.Transparency = 0.7
                    head.CanCollide = false
                    head.Massless = true
                end)
            end
        end
        local headHB = getBasePart(p.Character, "HeadHB")
        if headHB then
            saveOriginal(p, headHB)
            local base = hitboxSaved[p] and hitboxSaved[p][headHB]
            if base then
                local hbMult = math.min(size * 1.5, 12)
                pcall(function()
                    headHB.Size = Vector3.new(base.X * hbMult, base.Y * hbMult, base.Z * hbMult)
                    headHB.Transparency = 1
                    headHB.CanCollide = false
                    headHB.Massless = true
                end)
            end
        end
        local torso = getBasePart(p.Character, "Torso", "UpperTorso")
        if torso then
            saveOriginal(p, torso)
            local base = hitboxSaved[p] and hitboxSaved[p][torso]
            if base then
                local tMult = math.min(size * 0.7, 3)
                pcall(function()
                    torso.Size = Vector3.new(base.X * tMult, base.Y * tMult, base.Z * tMult)
                    torso.Transparency = 0.7
                    torso.CanCollide = false
                    torso.Massless = true
                end)
            end
        end
    end

    local heTick = 0
    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.headExpander then return end
        heTick = heTick + 1
        if heTick % 3 ~= 0 then return end
        pcall(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p == LocalPlayer then
                elseif isEnemy(p) then
                    if p.Character then expandPlayer(p, State.headExpanderSize) end
                elseif hitboxSaved[p] then
                    restorePlayer(p)
                end
            end
        end)
    end)

    -- ========================================================
    -- BACKSTAB
    -- ========================================================

    local backstabLock = { active = false, target = nil, endTime = 0 }

    local function getClosestEnemyAnywhere()
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myHRP then return nil end
        local closest, closestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if isEnemy(p) and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and hrp:IsA("BasePart") then
                    local d = (hrp.Position - myHRP.Position).Magnitude
                    if d and d < closestDist then
                        closestDist = d
                        closest = p
                    end
                end
            end
        end
        return closest
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not backstabLock.active then return end
        if tick() >= backstabLock.endTime then
            backstabLock.active = false
            backstabLock.target = nil
            return
        end
        local target = backstabLock.target
        if target and target.Character then
            local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
            local mHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if tHRP and mHRP and tHRP:IsA("BasePart") and mHRP:IsA("BasePart") then
                Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
            end
        end
    end)

    local function doBackstab()
        if UNLOADED then return end
        local target = getClosestEnemyAnywhere()
        if not target or not target.Character then return end
        local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
        local mHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not tHRP or not mHRP then return end
        if not tHRP:IsA("BasePart") or not mHRP:IsA("BasePart") then return end
        mHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 2)
        backstabLock.active = true
        backstabLock.target = target
        backstabLock.endTime = tick() + 0.5
        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
        task.wait(0.08)
        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
        task.wait(0.02)
        for _ = 1, 3 do
            pcall(function()
                VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.02)
                VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            pcall(function() mouse1click() end)
            task.wait(0.05)
        end
    end
    State.callbacks["doBackstabAction"] = doBackstab

    -- ========================================================
    -- WEAPON MODS
    -- ========================================================

    local reloadOriginals = {}

    RunService.Heartbeat:Connect(function()
        if UNLOADED then return end
        if not (State.rapidFire or State.noRecoil or State.fastReload or State.instaReload) then return end
        local char = LocalPlayer.Character
        if not char then return end
        local containers = { char }
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then table.insert(containers, backpack) end
        for _, container in ipairs(containers) do
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    if State.rapidFire then
                        pcall(function()
                            for _, name in ipairs({ "FireRate", "BFireRate", "RateOfFire" }) do
                                local f = tool:FindFirstChild(name)
                                if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                                    f.Value = 0.03
                                elseif typeof(tool[name]) == "number" then
                                    tool[name] = 0.03
                                end
                            end
                            for _, name in ipairs({ "Cooldown", "EquipTime", "EquipCooldown", "SwapCooldown", "NextFire" }) do
                                local f = tool:FindFirstChild(name)
                                if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                                    f.Value = 0
                                elseif typeof(tool[name]) == "number" then
                                    tool[name] = 0
                                end
                            end
                        end)
                    end
                    if State.noRecoil then
                        pcall(function()
                            for _, d in ipairs(tool:GetDescendants()) do
                                if d:IsA("NumberValue") or d:IsA("IntValue") then
                                    local n = d.Name:lower()
                                    if n:find("recoil") or n:find("kick") or n:find("spread") then
                                        d.Value = 0
                                    end
                                end
                            end
                        end)
                    end
                    if State.fastReload and not State.instaReload then
                        pcall(function()
                            for _, d in ipairs(tool:GetDescendants()) do
                                if d:IsA("NumberValue") or d:IsA("IntValue") then
                                    if d.Name:lower():find("reload") then
                                        if not reloadOriginals[d] then
                                            reloadOriginals[d] = d.Value
                                        end
                                        d.Value = reloadOriginals[d] * 0.3
                                    end
                                end
                            end
                        end)
                    end
                    if State.instaReload then
                        pcall(function()
                            for _, d in ipairs(tool:GetDescendants()) do
                                if d:IsA("NumberValue") or d:IsA("IntValue") then
                                    if d.Name:lower():find("reload") then
                                        d.Value = 0
                                    end
                                end
                            end
                        end)
                    end
                end
            end
        end
    end)

    coroutine.wrap(function()
        while true do
            if UNLOADED then return end
            if State.rapidFire or State.noRecoil or State.fastReload or State.instaReload then
                pcall(function()
                    if ReplicatedStorage:FindFirstChild("Weapons") then
                        for _, d in ipairs(ReplicatedStorage.Weapons:GetDescendants()) do
                            if d:IsA("NumberValue") or d:IsA("IntValue") then
                                local n = d.Name:lower()
                                if State.rapidFire and (n == "firerate" or n == "bfirerate" or n == "rateoffire") then
                                    d.Value = 0.03
                                elseif State.rapidFire and (n:find("cooldown") or n:find("equip") or n:find("swap")) then
                                    d.Value = 0
                                elseif State.noRecoil and (n == "recoilcontrol" or n:find("recoil")) then
                                    d.Value = 0
                                elseif State.fastReload and not State.instaReload and n:find("reload") then
                                    if not reloadOriginals[d] then reloadOriginals[d] = d.Value end
                                    d.Value = reloadOriginals[d] * 0.3
                                elseif State.instaReload and n:find("reload") then
                                    d.Value = 0
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(1)
        end
    end)()

    -- ========================================================
    -- SPEED, JUMP, ANTI-AFK
    -- ========================================================

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not State.speed then return end
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= State.speedValue then
                hum.WalkSpeed = State.speedValue
            end
        end
    end)

    local airJumpConn = nil
    local function startAirJump()
        if airJumpConn then airJumpConn:Disconnect() end
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hum = char:WaitForChild("Humanoid")
        hum.JumpPower = 70
        airJumpConn = UserInputService.JumpRequest:Connect(function()
            if UNLOADED or not State.airJump then return end
            if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end

    local function stopAirJump()
        if airJumpConn then airJumpConn:Disconnect(); airJumpConn = nil end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 50 end
    end

    LocalPlayer.Idled:Connect(function()
        if UNLOADED or not State.antiAfk then return end
        pcall(function()
            VirtualInput:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
            task.wait(0.1)
            VirtualInput:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
        end)
    end)

    -- ========================================================
    -- ESP MODULAR
    -- ========================================================

    local ESP = { data = {} }

    local function createESP(p)
        if ESP.data[p] or not p.Character then return end
        local chams = Instance.new("Highlight")
        chams.Adornee = p.Character
        chams.FillColor = Color3.fromRGB(255, 30, 40)
        chams.FillTransparency = 0.6
        chams.OutlineColor = Color3.fromRGB(255, 255, 255)
        chams.OutlineTransparency = 0.3
        chams.Parent = p.Character

        local function newDrawing(class, props)
            if not Drawing or not Drawing.new then return nil end
            local ok, d = pcall(function()
                local dr = Drawing.new(class)
                for k, v in pairs(props) do dr[k] = v end
                dr.Visible = false
                return dr
            end)
            return ok and d or nil
        end
        ESP.data[p] = {
            chams = chams,
            box = newDrawing("Square", { Thickness = 1.5, Color = Color3.fromRGB(255, 30, 40), Filled = false, Transparency = 1 }),
            name = newDrawing("Text", { Size = 14, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255) }),
            distance = newDrawing("Text", { Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 80, 80) }),
            health = newDrawing("Line", { Thickness = 3, Color = Color3.fromRGB(0, 255, 0) }),
            tracer = newDrawing("Line", { Thickness = 1.2, Color = Color3.fromRGB(255, 30, 40) }),
            headDot = newDrawing("Circle", { Radius = 4, NumSides = 20, Thickness = 1, Filled = false, Color = Color3.fromRGB(255, 255, 255) }),
        }
    end

    local function removeESP(p)
        local d = ESP.data[p]
        if not d then return end
        if d.chams then d.chams:Destroy() end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            if d[key] and d[key].Remove then pcall(function() d[key]:Remove() end) end
        end
        ESP.data[p] = nil
    end

    local function clearAllESP()
        for p in pairs(ESP.data) do removeESP(p) end
        ESP.data = {}
    end

    local function hideAll(p)
        local d = ESP.data[p]
        if not d then return end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            if d[key] then d[key].Visible = false end
        end
        if d.chams then d.chams.Enabled = false end
    end

    local function updateESP(p, char)
        local d = ESP.data[p]
        if not d then return end
        if not State.esp or not isEnemy(p) then hideAll(p); return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not head or not hrp then hideAll(p); return end
        if not head:IsA("BasePart") or not hrp:IsA("BasePart") then hideAll(p); return end

        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myHRP then return end
        local dist = math.floor((head.Position - myHRP.Position).Magnitude)
        if dist > State.espMaxDistance then hideAll(p); return end

        if d.chams then d.chams.Enabled = true end

        local headSp, headOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local hrpSp, hrpOn = Camera:WorldToViewportPoint(hrp.Position)
        local footSp, footOn = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

        if d.box then
            if State.espBox and headOn and footOn then
                local h = math.abs(footSp.Y - headSp.Y)
                local w = h * 0.6
                local cx = (headSp.X + footSp.X) / 2
                local cy = (headSp.Y + footSp.Y) / 2
                d.box.Position = Vector2.new(cx - w / 2, cy - h / 2)
                d.box.Size = Vector2.new(w, h)
                d.box.Visible = true
            else
                d.box.Visible = false
            end
        end

        if d.name then
            if State.espName and headOn then
                d.name.Position = Vector2.new(headSp.X, headSp.Y - 20)
                d.name.Text = p.Name
                d.name.Visible = true
            else
                d.name.Visible = false
            end
        end

        if d.distance then
            if State.espDistance and headOn then
                d.distance.Position = Vector2.new(headSp.X, headSp.Y - 6)
                d.distance.Text = dist .. "m"
                d.distance.Visible = true
            else
                d.distance.Visible = false
            end
        end

        if d.health then
            if State.espHealth and headOn and footOn then
                local h = math.abs(footSp.Y - headSp.Y)
                local maxHP = hum.MaxHealth
                local hr = 1
                if maxHP and maxHP > 0 then
                    hr = math.max(0, math.min(1, hum.Health / maxHP))
                end
                local bx = headSp.X + (h * 0.6) / 2 + 5
                local by = headSp.Y + h
                local fy = by - (h * hr)
                d.health.From = Vector2.new(bx, fy)
                d.health.To = Vector2.new(bx, by)
                if hr > 0.6 then
                    d.health.Color = Color3.fromRGB(0, 255, 0)
                elseif hr > 0.3 then
                    d.health.Color = Color3.fromRGB(255, 200, 0)
                else
                    d.health.Color = Color3.fromRGB(255, 40, 40)
                end
                d.health.Visible = true
            else
                d.health.Visible = false
            end
        end

        if d.tracer then
            if State.espTracer and hrpOn then
                d.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                d.tracer.To = Vector2.new(hrpSp.X, hrpSp.Y)
                d.tracer.Visible = true
            else
                d.tracer.Visible = false
            end
        end

        if d.headDot then
            if State.espHeadDot and headOn then
                d.headDot.Position = Vector2.new(headSp.X, headSp.Y)
                d.headDot.Visible = true
            else
                d.headDot.Visible = false
            end
        end
    end

    RunService.RenderStepped:Connect(function()
        if UNLOADED or not State.esp then return end
        pcall(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    if not ESP.data[p] then createESP(p) end
                    updateESP(p, p.Character)
                end
            end
        end)
    end)
    Players.PlayerRemoving:Connect(function(p) removeESP(p) end)

    -- ========================================================
    -- OPTIMIZATIONS
    -- ========================================================

    local optBackup = {
        fogEnd = Lighting.FogEnd,
        fogStart = Lighting.FogStart,
        globalShadows = Lighting.GlobalShadows,
        qualityLevel = nil,
        atmosphereData = {},
        particles = {},
    }
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("Atmosphere") then
            table.insert(optBackup.atmosphereData, { obj = c, D = c.Density, H = c.Haze, G = c.Glare })
        end
    end
    pcall(function() optBackup.qualityLevel = settings().Rendering.QualityLevel end)

    local function applyLowGraphics(v)
        if v then
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        elseif optBackup.qualityLevel then
            pcall(function() settings().Rendering.QualityLevel = optBackup.qualityLevel end)
        end
    end

    local function applyNoShadows(v)
        pcall(function() Lighting.GlobalShadows = not v end)
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                pcall(function() d.CastShadow = not v end)
            end
        end
    end

    local function applyNoFog(v)
        if v then
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
            for _, c in ipairs(Lighting:GetChildren()) do
                if c:IsA("Atmosphere") then
                    c.Density = 0
                    c.Haze = 0
                    c.Glare = 0
                end
            end
        else
            Lighting.FogEnd = optBackup.fogEnd
            Lighting.FogStart = optBackup.fogStart
            for _, data in ipairs(optBackup.atmosphereData) do
                if data.obj and data.obj.Parent then
                    pcall(function()
                        data.obj.Density = data.D
                        data.obj.Haze = data.H
                        data.obj.Glare = data.G
                    end)
                end
            end
        end
    end

    local function applyNoParticles(v)
        if v then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Trail") then
                    if optBackup.particles[d] == nil then optBackup.particles[d] = d.Enabled end
                    pcall(function() d.Enabled = false end)
                end
            end
        else
            for obj, orig in pairs(optBackup.particles) do
                if obj and obj.Parent then
                    pcall(function() obj.Enabled = orig end)
                end
            end
            optBackup.particles = {}
        end
    end

    RunService.Heartbeat:Connect(function()
        if UNLOADED or not State.noParticles then return end
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
                pcall(function() d.Enabled = false end)
            end
        end
    end)

    -- ========================================================
    -- CONFIG SYSTEM
    -- ========================================================

    local BASE_FOLDER = "BetaX_Configs"
    local CONFIG_FOLDER = BASE_FOLDER .. "/Arsenal"
    local AUTOLOAD_FILE = "BetaX_Arsenal_Autoload.txt"

    local function ensureFolder()
        if makefolder then
            if not isfolder(BASE_FOLDER) then pcall(function() makefolder(BASE_FOLDER) end) end
            if not isfolder(CONFIG_FOLDER) then pcall(function() makefolder(CONFIG_FOLDER) end) end
        end
    end

    local function getConfigPath(name) return CONFIG_FOLDER .. "/" .. name .. ".json" end
    local function getAutoloadPath() return AUTOLOAD_FILE end

    local function saveConfigNamed(name)
        ensureFolder()
        local data = { version = GAME_VERSION, state = {}, keybinds = State.keybinds }
        for k, v in pairs(State) do
            if k ~= "keybinds" and k ~= "callbacks" and type(v) ~= "function" and type(v) ~= "table" then
                data.state[k] = v
            end
        end
        local json = HttpService:JSONEncode(data)
        local ok = pcall(function() writefile(getConfigPath(name), json) end)
        if ok then
            Window:Notify(tr("notify_saved", name), "", 3, "success")
            return true
        else
            Window:Notify(tr("notify_error"), tr("notify_failed_save"), 4, "error")
            return false
        end
    end

    local function applyStateToUIAndCallbacks()
        if UI.setLanguage and State.language then UI:setLanguage(State.language) end
        for id, setter in pairs(Window.featureSetters) do
            local v = State[id]
            if v ~= nil then pcall(setter, v) end
        end
        for id, h in pairs(Window.handles) do
            if h.setKeybind then pcall(h.setKeybind, State.keybinds[id]) end
        end
        if State.headExpander then
            for _, p in ipairs(Players:GetPlayers()) do
                if isEnemy(p) and p.Character then
                    expandPlayer(p, State.headExpanderSize)
                end
            end
        else
            restoreAll()
        end
        if State.esp then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and not ESP.data[p] then
                    createESP(p)
                end
            end
        else
            clearAllESP()
        end
        if State.airJump then startAirJump() else stopAirJump() end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if State.speed then
                hum.WalkSpeed = State.speedValue
            else
                hum.WalkSpeed = 16
            end
        end
        if workspace.CurrentCamera then
            if State.fovChanger then
                workspace.CurrentCamera.FieldOfView = State.fovValue or 70
            else
                workspace.CurrentCamera.FieldOfView = originalFOV
            end
        end
        if not State.fastReload and not State.instaReload then
            for value, original in pairs(reloadOriginals) do
                pcall(function() value.Value = original end)
            end
            reloadOriginals = {}
        end
        applyLowGraphics(State.lowGraphics)
        applyNoShadows(State.noShadows)
        applyNoFog(State.noFog)
        applyNoParticles(State.noParticles)
        for id, cb in pairs(State.callbacks) do
            if id ~= "doBackstabAction" then pcall(cb, State[id]) end
        end
    end

    local function loadConfigNamed(name)
        local ok, content = pcall(function() return readfile(getConfigPath(name)) end)
        if not ok or not content then
            Window:Notify(tr("notify_error"), tr("notify_not_found"), 4, "error")
            return false
        end
        local success, data = pcall(function() return HttpService:JSONDecode(content) end)
        if not success or not data then
            Window:Notify(tr("notify_error"), tr("notify_corrupted"), 4, "error")
            return false
        end
        if data.state then
            for k, v in pairs(data.state) do
                if type(v) ~= "table" and type(v) ~= "function" then
                    State[k] = v
                end
            end
        end
        if data.keybinds then
            for k, v in pairs(data.keybinds) do State.keybinds[k] = v end
        end
        applyStateToUIAndCallbacks()
        Window:Notify(tr("notify_loaded", name), "", 3, "info")
        return true
    end

    local function deleteConfigNamed(name)
        local path = getConfigPath(name)
        if isfile and isfile(path) then
            pcall(function() delfile(path) end)
            Window:Notify(tr("notify_deleted", name), "", 3, "info")
            return true
        end
        return false
    end

    local function listConfigs()
        local list = {}
        if listfiles and isfolder and isfolder(CONFIG_FOLDER) then
            for _, file in ipairs(listfiles(CONFIG_FOLDER)) do
                if file:sub(-5) == ".json" then
                    local name = file:match("([^/\\]+)%.json$")
                    if name then table.insert(list, name) end
                end
            end
        end
        return list
    end

    local function setAutoload(name)
        ensureFolder()
        local ok = pcall(function() writefile(getAutoloadPath(), name) end)
        if ok then Window:Notify(tr("notify_autoload_set", name), "", 3, "success") end
    end

    local function clearAutoload()
        pcall(function()
            if isfile and isfile(getAutoloadPath()) then delfile(getAutoloadPath()) end
        end)
        Window:Notify(tr("notify_autoload_off"), "", 3, "info")
    end

    local function getAutoload()
        local ok, content = pcall(function() return readfile(getAutoloadPath()) end)
        if ok and content and content ~= "" then return content end
        return nil
    end

    -- ========================================================
    -- TABS
    -- ========================================================

    local function hookKeybind(cfg)
        cfg.OnKeybindClick = function(featKey, handle)
            Keybind.startRecording(featKey, handle)
        end
        return cfg
    end

    local CombatTab = Window:CreateTab("tab_combat", "⚔️")
    CombatTab:CreateSection("sec_aim")

    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_silent_headshot",
        Icon = "🎯",
        FeatureId = "silentHeadshot",
        Keybind = State.keybinds.silentHeadshot,
        Default = State.silentHeadshot,
        Callback = function(v) State.silentHeadshot = v end,
    }))

    CombatTab:CreateSlider({
        NameKey = "feat_silent_fov",
        Icon = "📐",
        FeatureId = "silentFov",
        Min = 30,
        Max = 300,
        Default = State.silentFov,
        Callback = function(v) State.silentFov = v end,
    })

    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_aimbot",
        Icon = "🤖",
        FeatureId = "aimbot",
        Keybind = State.keybinds.aimbot,
        Default = State.aimbot,
        Callback = function(v) State.aimbot = v end,
    }))

    local function updateAimbotModeButton()
        local modeKey = (State.aimbotMode == "Normal") and "mode_normal" or "mode_legit"
        return tr("feat_aimbot_mode") .. ": " .. tr(modeKey)
    end

    CombatTab:CreateButton({
        GetText = updateAimbotModeButton,
        Callback = function()
            State.aimbotMode = (State.aimbotMode == "Legit") and "Normal" or "Legit"
        end,
    })

    CombatTab:CreateSlider({
        NameKey = "feat_aimbot_fov",
        Icon = "📐",
        FeatureId = "aimbotFov",
        Min = 30,
        Max = 300,
        Default = State.aimbotFov,
        Callback = function(v) State.aimbotFov = v end,
    })

    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_wall_check",
        Icon = "🧱",
        FeatureId = "wallCheck",
        Default = State.wallCheck,
        Callback = function(v) State.wallCheck = v end,
    }))

    CombatTab:CreateSection("sec_hitbox")
    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_head_expander",
        Icon = "🔴",
        FeatureId = "headExpander",
        Default = State.headExpander,
        Callback = function(v)
            State.headExpander = v
            if not v then restoreAll() end
        end,
    }))
    CombatTab:CreateSlider({
        NameKey = "feat_head_size",
        Icon = "📏",
        FeatureId = "headExpanderSize",
        Min = 1,
        Max = 8,
        Default = State.headExpanderSize,
        Callback = function(v) State.headExpanderSize = v end,
    })

    CombatTab:CreateSection("sec_triggerbot")
    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_triggerbot",
        Icon = "⚡",
        FeatureId = "triggerbot",
        Keybind = State.keybinds.triggerbot,
        Default = State.triggerbot,
        Callback = function(v) State.triggerbot = v end,
    }))
    CombatTab:CreateSlider({
        NameKey = "feat_trigger_delay",
        Icon = "⏱️",
        FeatureId = "triggerDelay",
        Min = 0,
        Max = 300,
        Default = State.triggerDelay,
        Callback = function(v) State.triggerDelay = v end,
    })

    CombatTab:CreateSection("sec_melee")
    CombatTab:CreateToggle(hookKeybind({
        NameKey = "feat_backstab",
        Icon = "🗡️",
        FeatureId = "backstab",
        Keybind = State.keybinds.backstab,
        Default = State.backstab,
        Callback = function(v) State.backstab = v end,
    }))

    local WeaponTab = Window:CreateTab("tab_weapon", "🔫")
    WeaponTab:CreateSection("sec_recoil")
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_recoil",
        Icon = "🎯",
        FeatureId = "noRecoil",
        Default = State.noRecoil,
        Callback = function(v) State.noRecoil = v end,
    }))
    WeaponTab:CreateSection("sec_firerate")
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_rapid_fire",
        Icon = "⚡",
        FeatureId = "rapidFire",
        Default = State.rapidFire,
        Callback = function(v) State.rapidFire = v end,
    }))
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_fast_reload",
        Icon = "🔄",
        FeatureId = "fastReload",
        Default = State.fastReload,
        Callback = function(v)
            State.fastReload = v
            if not v then
                for value, original in pairs(reloadOriginals) do
                    pcall(function() value.Value = original end)
                end
                reloadOriginals = {}
            end
        end,
    }))
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_insta_reload",
        Icon = "💨",
        FeatureId = "instaReload",
        Default = State.instaReload,
        Callback = function(v) State.instaReload = v end,
    }))
    WeaponTab:CreateSection("sec_auto")
    WeaponTab:CreateToggle(hookKeybind({
        NameKey = "feat_auto_shoot",
        Icon = "🔥",
        FeatureId = "autoShoot",
        Default = State.autoShoot,
        Callback = function(v) State.autoShoot = v end,
    }))
    WeaponTab:CreateSlider({
        NameKey = "feat_auto_shoot_fov",
        Icon = "📐",
        FeatureId = "autoShootFov",
        Min = 30,
        Max = 300,
        Default = State.autoShootFov,
        Callback = function(v) State.autoShootFov = v end,
    })

    local MoveTab = Window:CreateTab("tab_movement", "🏃")
    MoveTab:CreateSection("sec_speed")
    MoveTab:CreateToggle(hookKeybind({
        NameKey = "feat_speed",
        Icon = "⚡",
        FeatureId = "speed",
        Default = State.speed,
        Callback = function(v)
            State.speed = v
            if not v then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = 16 end
            end
        end,
    }))
    MoveTab:CreateSlider({
        NameKey = "feat_speed_value",
        Icon = "📏",
        FeatureId = "speedValue",
        Min = 16,
        Max = 300,
        Default = State.speedValue,
        Callback = function(v) State.speedValue = v end,
    })
    MoveTab:CreateSection("sec_jump")
    MoveTab:CreateToggle(hookKeybind({
        NameKey = "feat_infinite_jump",
        Icon = "🦘",
        FeatureId = "airJump",
        Keybind = State.keybinds.airJump,
        Default = State.airJump,
        Callback = function(v)
            State.airJump = v
            if v then startAirJump() else stopAirJump() end
        end,
    }))
    MoveTab:CreateSection("sec_anti_afk")
    MoveTab:CreateToggle(hookKeybind({
        NameKey = "feat_anti_afk",
        Icon = "🛡️",
        FeatureId = "antiAfk",
        Default = State.antiAfk,
        Callback = function(v) State.antiAfk = v end,
    }))

    local VisualsTab = Window:CreateTab("tab_visuals", "👁️")
    VisualsTab:CreateSection("sec_esp")
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_player_esp",
        Icon = "👤",
        FeatureId = "esp",
        Default = State.esp,
        Callback = function(v)
            State.esp = v
            if v then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then createESP(p) end
                end
            else
                clearAllESP()
            end
        end,
    }))
    VisualsTab:CreateSlider({
        NameKey = "feat_max_distance",
        Icon = "📐",
        FeatureId = "espMaxDistance",
        Min = 100,
        Max = 10000,
        Default = State.espMaxDistance,
        Callback = function(v) State.espMaxDistance = v end,
    })
    VisualsTab:CreateSection("sec_esp_modules")
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_box",
        Icon = "🔲",
        FeatureId = "espBox",
        Default = State.espBox,
        Callback = function(v) State.espBox = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_name",
        Icon = "🏷️",
        FeatureId = "espName",
        Default = State.espName,
        Callback = function(v) State.espName = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_distance",
        Icon = "📏",
        FeatureId = "espDistance",
        Default = State.espDistance,
        Callback = function(v) State.espDistance = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_health",
        Icon = "❤️",
        FeatureId = "espHealth",
        Default = State.espHealth,
        Callback = function(v) State.espHealth = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_tracer",
        Icon = "📈",
        FeatureId = "espTracer",
        Default = State.espTracer,
        Callback = function(v) State.espTracer = v end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_esp_headdot",
        Icon = "⚪",
        FeatureId = "espHeadDot",
        Default = State.espHeadDot,
        Callback = function(v) State.espHeadDot = v end,
    }))

    VisualsTab:CreateSection("sec_environment")

    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_fov_changer",
        Icon = "🎥",
        FeatureId = "fovChanger",
        Keybind = State.keybinds.fovChanger,
        Default = State.fovChanger,
        Callback = function(v)
            State.fovChanger = v
            local cam = workspace.CurrentCamera
            if not cam then return end
            if v then
                originalFOV = cam.FieldOfView
                cam.FieldOfView = State.fovValue
            else
                cam.FieldOfView = originalFOV
            end
        end,
    }))

    VisualsTab:CreateSlider({
        NameKey = "feat_fov_value",
        Icon = "📐",
        FeatureId = "fovValue",
        Min = 30,
        Max = 180,
        Default = State.fovValue,
        Callback = function(v)
            State.fovValue = v
            if State.fovChanger and workspace.CurrentCamera then
                workspace.CurrentCamera.FieldOfView = v
            end
        end,
    })

    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_low_graphics",
        Icon = "📉",
        FeatureId = "lowGraphics",
        Default = State.lowGraphics,
        Callback = function(v)
            State.lowGraphics = v
            applyLowGraphics(v)
        end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_shadows",
        Icon = "🌑",
        FeatureId = "noShadows",
        Default = State.noShadows,
        Callback = function(v)
            State.noShadows = v
            applyNoShadows(v)
        end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_fog",
        Icon = "🌫️",
        FeatureId = "noFog",
        Default = State.noFog,
        Callback = function(v)
            State.noFog = v
            applyNoFog(v)
        end,
    }))
    VisualsTab:CreateToggle(hookKeybind({
        NameKey = "feat_no_particles",
        Icon = "✨",
        FeatureId = "noParticles",
        Default = State.noParticles,
        Callback = function(v)
            State.noParticles = v
            applyNoParticles(v)
        end,
    }))

    -- ========================================================
    -- LANGUAGE TAB
    -- ========================================================

    local LangTab = Window:CreateTab("tab_language", "🌐")
    LangTab:CreateSection("sec_languages")
    LangTab:CreateLabel({ TextKey = "lang_desc" })
    for _, lang in ipairs(UI.Languages) do
        LangTab:CreateButton({
            Name = lang.name,
            Callback = function()
                State.language = lang.code
                UI:setLanguage(lang.code)
                Window:Notify(
                    tr("tab_language"),
                    string.format(tr("notify_lang_changed"), UI:getLanguageName(lang.code)),
                    3,
                    "info"
                )
            end,
        })
    end

    -- ========================================================
    -- SETTINGS TAB
    -- ========================================================

    local SettingsTab = Window:CreateTab("tab_settings", "⚙️")
    SettingsTab:CreateSection("sec_create_config")

    local configInputFrame = Instance.new("Frame", SettingsTab.container)
    configInputFrame.Size = UDim2.new(1, -10, 0, 38)
    configInputFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    configInputFrame.BorderSizePixel = 0
    Instance.new("UICorner", configInputFrame).CornerRadius = UDim.new(0, 8)

    local cInput = Instance.new("TextBox", configInputFrame)
    cInput.Size = UDim2.new(1, -20, 1, -8)
    cInput.Position = UDim2.new(0, 10, 0, 4)
    cInput.BackgroundTransparency = 1
    cInput.Font = Enum.Font.GothamMedium
    cInput.TextSize = 12
    cInput.TextColor3 = Color3.fromRGB(240, 240, 245)
    cInput.PlaceholderColor3 = Color3.fromRGB(90, 90, 105)
    cInput.Text = ""
    cInput.ClearTextOnFocus = false
    cInput.TextXAlignment = Enum.TextXAlignment.Left
    UI:registerUpdater(function() cInput.PlaceholderText = tr("placeholder_config") end)
    cInput.PlaceholderText = tr("placeholder_config")

    SettingsTab:CreateSection("sec_saved_configs")
    local configListFrame = Instance.new("Frame", SettingsTab.container)
    configListFrame.Size = UDim2.new(1, -10, 0, 150)
    configListFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    configListFrame.BorderSizePixel = 0
    Instance.new("UICorner", configListFrame).CornerRadius = UDim.new(0, 8)

    local configScroll = Instance.new("ScrollingFrame", configListFrame)
    configScroll.Size = UDim2.new(1, -12, 1, -12)
    configScroll.Position = UDim2.new(0, 6, 0, 6)
    configScroll.BackgroundTransparency = 1
    configScroll.BorderSizePixel = 0
    configScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    configScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    configScroll.ScrollBarThickness = 3
    configScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 255)
    local configListLayout = Instance.new("UIListLayout", configScroll)
    configListLayout.Padding = UDim.new(0, 4)

    local function refreshConfigList()
        for _, child in ipairs(configScroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("Frame") then child:Destroy() end
        end
        local configs = listConfigs()
        local currentAutoload = getAutoload()
        if #configs == 0 then
            local empty = Instance.new("TextLabel", configScroll)
            empty.Size = UDim2.new(1, 0, 0, 30)
            empty.BackgroundTransparency = 1
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 11
            empty.TextColor3 = Color3.fromRGB(90, 90, 105)
            empty.Text = tr("no_configs")
            return
        end
        for _, name in ipairs(configs) do
            local entry = Instance.new("Frame", configScroll)
            entry.Size = UDim2.new(1, -4, 0, 32)
            entry.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
            entry.BorderSizePixel = 0
            Instance.new("UICorner", entry).CornerRadius = UDim.new(0, 6)

            local nameLbl = Instance.new("TextLabel", entry)
            nameLbl.Size = UDim2.new(0.5, 0, 1, 0)
            nameLbl.Position = UDim2.new(0, 10, 0, 0)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 11
            nameLbl.TextColor3 = (currentAutoload == name) and Color3.fromRGB(255, 180, 50) or Color3.fromRGB(240, 240, 245)
            nameLbl.Text = (currentAutoload == name and "⚡ " or "") .. name
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left

            local loadBtn = Instance.new("TextButton", entry)
            loadBtn.Size = UDim2.new(0, 50, 0, 22)
            loadBtn.Position = UDim2.new(1, -110, 0.5, -11)
            loadBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
            loadBtn.Text = tr("btn_load")
            loadBtn.Font = Enum.Font.GothamBold
            loadBtn.TextSize = 10
            loadBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
            loadBtn.AutoButtonColor = false
            Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 4)
            loadBtn.MouseButton1Click:Connect(function()
                loadConfigNamed(name)
                refreshConfigList()
            end)

            local autoBtn = Instance.new("TextButton", entry)
            autoBtn.Size = UDim2.new(0, 22, 0, 22)
            autoBtn.Position = UDim2.new(1, -55, 0.5, -11)
            autoBtn.BackgroundColor3 = (currentAutoload == name) and Color3.fromRGB(255, 180, 50) or Color3.fromRGB(35, 35, 45)
            autoBtn.Text = "⚡"
            autoBtn.Font = Enum.Font.GothamBold
            autoBtn.TextSize = 11
            autoBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
            autoBtn.AutoButtonColor = false
            Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 4)
            autoBtn.MouseButton1Click:Connect(function()
                if currentAutoload == name then clearAutoload() else setAutoload(name) end
                refreshConfigList()
            end)

            local delBtn = Instance.new("TextButton", entry)
            delBtn.Size = UDim2.new(0, 22, 0, 22)
            delBtn.Position = UDim2.new(1, -28, 0.5, -11)
            delBtn.BackgroundColor3 = Color3.fromRGB(60, 15, 20)
            delBtn.Text = "x"
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 14
            delBtn.TextColor3 = Color3.fromRGB(255, 40, 40)
            delBtn.AutoButtonColor = false
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
            delBtn.MouseButton1Click:Connect(function()
                deleteConfigNamed(name)
                refreshConfigList()
            end)
        end
    end

    cInput.FocusLost:Connect(function(enterPressed)
        if enterPressed and cInput.Text ~= "" then
            saveConfigNamed(cInput.Text)
            cInput.Text = ""
            refreshConfigList()
        end
    end)

    SettingsTab:CreateButton({
        NameKey = "btn_refresh",
        Callback = function()
            refreshConfigList()
            Window:Notify(tr("tab_settings"), tr("notify_refreshed"), 2, "info")
        end,
    })

    SettingsTab:CreateButton({
        NameKey = "btn_disable_autoload",
        Callback = function()
            clearAutoload()
            refreshConfigList()
        end,
    })

    refreshConfigList()
    UI:onLanguageChanged(refreshConfigList)

    SettingsTab:CreateSection("sec_optimizations")
    SettingsTab:CreateButton({
        NameKey = "btn_max_fps",
        Callback = function()
            State.lowGraphics = true; applyLowGraphics(true)
            State.noShadows = true; applyNoShadows(true)
            State.noFog = true; applyNoFog(true)
            State.noParticles = true; applyNoParticles(true)
            Window:Notify(tr("sec_optimizations"), tr("notify_boost_on"), 3, "success")
        end,
    })

    SettingsTab:CreateButton({
        NameKey = "btn_reset_opt",
        Callback = function()
            State.lowGraphics = false; applyLowGraphics(false)
            State.noShadows = false; applyNoShadows(false)
            State.noFog = false; applyNoFog(false)
            State.noParticles = false; applyNoParticles(false)
            Window:Notify(tr("sec_optimizations"), tr("notify_opt_reset"), 3, "info")
        end,
    })

    SettingsTab:CreateSection("sec_danger")
    SettingsTab:CreateButton({
        NameKey = "btn_unload",
        Danger = true,
        Callback = function()
            UNLOADED = true
            restoreAll()
            clearAllESP()
            stopAirJump()
            for value, original in pairs(reloadOriginals) do
                pcall(function() value.Value = original end)
            end
            reloadOriginals = {}
            if fovCircle and fovCircle.Remove then
                pcall(function() fovCircle:Remove() end)
            end
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = 16
                hum.JumpPower = 50
            end
            if silentOriginalCam then
                Camera.CFrame = silentOriginalCam
                silentOriginalCam = nil
            end
            if workspace.CurrentCamera then
                workspace.CurrentCamera.FieldOfView = originalFOV
            end
            applyLowGraphics(false)
            applyNoShadows(false)
            applyNoFog(false)
            applyNoParticles(false)
            Window:Notify(tr("btn_unload"), tr("notify_unloaded"), 2, "warning")
            task.wait(0.3)
            Window:Destroy()
        end,
    })

    -- ========================================================
    -- CREDITS
    -- ========================================================

    local CreditsTab = Window:CreateTab("tab_credits", "➕")
    CreditsTab:CreateSection("sec_founder")
    CreditsTab:CreateLabel({ Text = "MeiMei - Founder & Head Developer", Color = Color3.fromRGB(255, 70, 76) })
    CreditsTab:CreateLabel({ Text = "Culidx - Founder & Helper", Color = Color3.fromRGB(255, 208, 102) })
    CreditsTab:CreateSection("sec_community")
    CreditsTab:CreateLabel({ TextKey = "credits_discord", Color = Color3.fromRGB(88, 101, 242) })
    CreditsTab:CreateButton({
        NameKey = "btn_copy_discord",
        Callback = function()
            if setclipboard then
                pcall(function() setclipboard("https://discord.gg/j3TkJh6uYp") end)
                Window:Notify(tr("btn_copy_discord"), tr("notify_copied"), 3, "success")
            end
        end,
    })
    CreditsTab:CreateSection("sec_version")
    CreditsTab:CreateLabel({ Text = FULL_VERSION, Color = Color3.fromRGB(140, 140, 155) })
    CreditsTab:CreateLabel({ TextKey = "credits_copyright", Color = Color3.fromRGB(90, 90, 105) })

    -- ========================================================
    -- FINAL INIT
    -- ========================================================

    UI:setLanguage(State.language or "en")
    refreshConfigList()

    task.defer(function()
        local autoloadName = getAutoload()
        if autoloadName then
            task.wait(1)
            loadConfigNamed(autoloadName)
            refreshConfigList()
        end
    end)

    Window:Notify(tr("window_title"), tr("notify_arsenal_loaded"), 4, "success")
    print("[BetaX] " .. FULL_VERSION .. " loaded!")
end

getgenv().BetaX_Embedded_GAME_NAME = "arsenal"
getgenv().BetaX_Embedded_GAME_MODULE = Arsenal
return Arsenal