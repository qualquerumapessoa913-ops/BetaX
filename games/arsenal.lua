-- ============================================================
-- arsenal.lua
-- ============================================================

return function(BetaX)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local VirtualInput = game:GetService("VirtualInputManager")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")

    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local State  = BetaX.State
    local Entity = BetaX.Entity
    local Notify = BetaX.Notify
    local Config = BetaX.Config
    local UI     = BetaX.UI

    local GAME_VERSION = "1.2"
    local FULL_VERSION = "BetaX V" .. GAME_VERSION .. " - arsenal"
    local SHORT_VERSION = "V" .. GAME_VERSION .. " - arsenal"

    Entity.teamMode = "ffa"

    local Window = UI:CreateWindow({
        Title = "BETAX",
        Subtitle = SHORT_VERSION,
        ToggleKey = Enum.KeyCode.K,
    })

    -- ========================================================
    -- FOV CIRCLE
    -- ========================================================

    local fovCircle = nil
    if Drawing and Drawing.new then
        local ok, c = pcall(function()
            local dr = Drawing.new("Circle")
            dr.Color = Color3.fromRGB(0, 200, 255)
            dr.Thickness = 1.5
            dr.Filled = false
            dr.NumSides = 100
            dr.Transparency = 1
            dr.Radius = 25
            dr.Visible = false
            return dr
        end)
        if ok then fovCircle = c end
    end

    -- ========================================================
    -- COMBAT LOGIC
    -- ========================================================

    local silentHolding, silentTarget, silentOriginalCam = false, nil, nil

    local function getClosestHeadInFov(fovPx)
        local mouse = UserInputService:GetMouseLocation()
        local closest, minDist = nil, fovPx
        for _, p in ipairs(Players:GetPlayers()) do
            if Entity.isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < minDist then
                            minDist = d
                            closest = p
                        end
                    end
                end
            end
        end
        return closest
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp or State.unloaded then return end
        if not State:isEnabled("silent_headshot") then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end

        silentOriginalCam = Camera.CFrame
        local fov = State:getValue("silent_fov") or 120
        local target = getClosestHeadInFov(fov)
        if not target or not target.Character then return end

        silentTarget = target
        silentHolding = true
        local head = target.Character:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
        end
    end)

    UserInputService.InputEnded:Connect(function(input, gp)
        if gp or State.unloaded then return end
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
    -- HEAD EXPANDER LOGIC
    -- ========================================================

    local hitboxSaved = {}

    local function getBasePart(parent, ...)
        if not parent then return nil end
        for _, name in ipairs({ ... }) do
            for _, child in ipairs(parent:GetChildren()) do
                if child.Name == name and child:IsA("BasePart") then
                    return child
                end
            end
        end
        return nil
    end

    local function saveOriginal(player, part)
        if not player or not part then return end
        if not part:IsA("BasePart") then return end
        if not hitboxSaved[player] then hitboxSaved[player] = {} end
        if not hitboxSaved[player][part] then
            local ok, sz = pcall(function() return part.Size end)
            if ok and sz then hitboxSaved[player][part] = sz end
        end
    end

    local function restorePlayer(player)
        if not hitboxSaved[player] then return end
        for part, size in pairs(hitboxSaved[player]) do
            if part and part.Parent and part:IsA("BasePart") then
                pcall(function() part.Size = size end)
            end
        end
        hitboxSaved[player] = nil
    end

    local function restoreAllHitboxes()
        for player in pairs(hitboxSaved) do
            restorePlayer(player)
        end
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

    -- ========================================================
    -- BACKSTAB LOGIC
    -- ========================================================

    local backstabLock = { active = false, target = nil, endTime = 0 }

    local function getClosestEnemyAnywhere()
        local myHRP = Entity.getLocalHRP()
        if not myHRP then return nil end
        local closest, closestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if Entity.isEnemy(p) and p.Character then
                local hrp = Entity.getHRP(p)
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

    local function doBackstab()
        if State.unloaded then return end
        local target = getClosestEnemyAnywhere()
        if not target or not target.Character then
            Notify("Backstab", "No enemy nearby", 3, true)
            return
        end
        local tHRP = Entity.getHRP(target)
        local mHRP = Entity.getLocalHRP()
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

    -- ========================================================
    -- WEAPON LOGIC
    -- ========================================================

    local reloadOriginals = {}

    local function restoreReload()
        for value, original in pairs(reloadOriginals) do
            pcall(function() value.Value = original end)
        end
        reloadOriginals = {}
    end

    local function patchTool(tool)
        if not tool or not tool:IsA("Tool") then return end

        if State:isEnabled("rapid_fire") then
            pcall(function()
                for _, name in ipairs({ "FireRate", "BFireRate", "RateOfFire" }) do
                    local f = tool:FindFirstChild(name)
                    if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                        f.Value = 0.03
                    end
                end
                for _, name in ipairs({ "Cooldown", "EquipTime", "EquipCooldown", "SwapCooldown", "NextFire" }) do
                    local f = tool:FindFirstChild(name)
                    if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                        f.Value = 0
                    end
                end
            end)
        end

        if State:isEnabled("no_recoil") then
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

        if State:isEnabled("fast_reload") and not State:isEnabled("insta_reload") then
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

        if State:isEnabled("insta_reload") then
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

    -- ========================================================
    -- MOVEMENT LOGIC
    -- ========================================================

    local airJumpConn = nil

    local function startAirJump()
        if airJumpConn then airJumpConn:Disconnect() end
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hum = char:WaitForChild("Humanoid")
        hum.JumpPower = 70
        airJumpConn = UserInputService.JumpRequest:Connect(function()
            if State.unloaded or not State:isEnabled("infinite_jump") then return end
            if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end

    local function stopAirJump()
        if airJumpConn then
            airJumpConn:Disconnect()
            airJumpConn = nil
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 50 end
    end

    -- ========================================================
    -- ESP LOGIC
    -- ========================================================

    local espData = {}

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

    local function createESP(p)
        if espData[p] or not p.Character then return end
        local chams = Instance.new("Highlight")
        chams.Adornee = p.Character
        chams.FillColor = Color3.fromRGB(255, 30, 40)
        chams.FillTransparency = 0.6
        chams.OutlineColor = Color3.fromRGB(255, 255, 255)
        chams.OutlineTransparency = 0.3
        chams.Parent = p.Character

        espData[p] = {
            chams    = chams,
            box      = newDrawing("Square", { Thickness = 1.5, Color = Color3.fromRGB(255, 30, 40), Filled = false, Transparency = 1 }),
            name     = newDrawing("Text",   { Size = 14, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255) }),
            distance = newDrawing("Text",   { Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 80, 80) }),
            health   = newDrawing("Line",   { Thickness = 3, Color = Color3.fromRGB(0, 255, 0) }),
            tracer   = newDrawing("Line",   { Thickness = 1.2, Color = Color3.fromRGB(255, 30, 40) }),
            headDot  = newDrawing("Circle", { Radius = 4, NumSides = 20, Thickness = 1, Filled = false, Color = Color3.fromRGB(255, 255, 255) }),
        }
    end

    local function hideESP(p)
        local d = espData[p]
        if not d then return end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            if d[key] then d[key].Visible = false end
        end
        if d.chams then d.chams.Enabled = false end
    end

    local function removeESP(p)
        local d = espData[p]
        if not d then return end
        if d.chams then d.chams:Destroy() end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            local dr = d[key]
            if dr and dr.Remove then pcall(function() dr:Remove() end) end
        end
        espData[p] = nil
    end

    local function clearAllESP()
        for p in pairs(espData) do
            removeESP(p)
        end
        espData = {}
    end

    local function updateESP(p, char)
        local d = espData[p]
        if not d then return end
        if not State:isEnabled("player_esp") or not Entity.isEnemy(p) then
            hideESP(p)
            return
        end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not head or not hrp then
            hideESP(p)
            return
        end
        if not head:IsA("BasePart") or not hrp:IsA("BasePart") then
            hideESP(p)
            return
        end

        local myHRP = Entity.getLocalHRP()
        if not myHRP then return end

        local dist = math.floor((head.Position - myHRP.Position).Magnitude)
        local maxDist = State:getValue("max_distance") or 500
        if dist > maxDist then
            hideESP(p)
            return
        end

        if d.chams then d.chams.Enabled = true end

        local headSp, headOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local hrpSp, hrpOn = Camera:WorldToViewportPoint(hrp.Position)
        local footSp, footOn = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

        if headOn and footOn and d.box then
            local h = math.abs(footSp.Y - headSp.Y)
            local w = h * 0.6
            local cx = (headSp.X + footSp.X) / 2
            local cy = (headSp.Y + footSp.Y) / 2
            d.box.Position = Vector2.new(cx - w / 2, cy - h / 2)
            d.box.Size = Vector2.new(w, h)
            d.box.Visible = true
        elseif d.box then
            d.box.Visible = false
        end

        if headOn and d.name then
            d.name.Position = Vector2.new(headSp.X, headSp.Y - 20)
            d.name.Text = p.Name
            d.name.Visible = true
        elseif d.name then
            d.name.Visible = false
        end

        if headOn and d.distance then
            d.distance.Position = Vector2.new(headSp.X, headSp.Y - 6)
            d.distance.Text = dist .. "m"
            d.distance.Visible = true
        elseif d.distance then
            d.distance.Visible = false
        end

        if headOn and footOn and d.health then
            local h = math.abs(footSp.Y - headSp.Y)
            local maxHP = hum.MaxHealth
            local hr = 1
            if maxHP and maxHP > 0 then
                hr = math.clamp(hum.Health / maxHP, 0, 1)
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
        elseif d.health then
            d.health.Visible = false
        end

        if hrpOn and d.tracer then
            d.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            d.tracer.To = Vector2.new(hrpSp.X, hrpSp.Y)
            d.tracer.Visible = true
        elseif d.tracer then
            d.tracer.Visible = false
        end

        if headOn and d.headDot then
            d.headDot.Position = Vector2.new(headSp.X, headSp.Y)
            d.headDot.Visible = true
        elseif d.headDot then
            d.headDot.Visible = false
        end
    end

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
            table.insert(optBackup.atmosphereData, {
                obj = c,
                D = c.Density,
                H = c.Haze,
                G = c.Glare,
            })
        end
    end

    pcall(function()
        optBackup.qualityLevel = settings().Rendering.QualityLevel
    end)

    local function applyLowGraphics(v)
        if v then
            pcall(function()
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
        else
            if optBackup.qualityLevel then
                pcall(function()
                    settings().Rendering.QualityLevel = optBackup.qualityLevel
                end)
            end
        end
    end

    local function applyNoShadows(v)
        pcall(function()
            Lighting.GlobalShadows = not v
        end)
        if v then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                    pcall(function() d.CastShadow = false end)
                end
            end
        else
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                    pcall(function() d.CastShadow = true end)
                end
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
                    if optBackup.particles[d] == nil then
                        optBackup.particles[d] = d.Enabled
                    end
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

    -- ========================================================
    -- LOOPS
    -- ========================================================

    BetaX:onTick(function()
        if fovCircle then
            local mouse = UserInputService:GetMouseLocation()
            fovCircle.Position = Vector2.new(mouse.X, mouse.Y)
            if State:isEnabled("silent_headshot") then
                fovCircle.Visible = true
                fovCircle.Radius = (State:getValue("silent_fov") or 120) / 6
            elseif State:isEnabled("auto_shoot") then
                fovCircle.Visible = true
                fovCircle.Radius = (State:getValue("auto_shoot_fov") or 100) / 6
            elseif State:isEnabled("aimbot") then
                fovCircle.Visible = true
                fovCircle.Radius = 25
            else
                fovCircle.Visible = false
            end
        end

        if backstabLock.active then
            if tick() >= backstabLock.endTime then
                backstabLock.active = false
                backstabLock.target = nil
            else
                local target = backstabLock.target
                if target and target.Character then
                    local tHRP = Entity.getHRP(target)
                    local mHRP = Entity.getLocalHRP()
                    if tHRP and mHRP and tHRP:IsA("BasePart") and mHRP:IsA("BasePart") then
                        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
                    end
                end
            end
        end

        if silentHolding and silentTarget and silentTarget.Character then
            local head = Entity.getHead(silentTarget)
            if head and head:IsA("BasePart") then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
            end
            return
        end

        if State:isEnabled("aimbot") then
            local mouse = UserInputService:GetMouseLocation()
            local closest, minDist = nil, 25
            for _, p in ipairs(Players:GetPlayers()) do
                if Entity.isEnemy(p) and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if head and head:IsA("BasePart") then
                        local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                        if onScreen and depth and depth > 0 then
                            local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                            if d and d < minDist then
                                minDist = d
                                closest = p
                            end
                        end
                    end
                end
            end
            if closest and closest.Character then
                local head = closest.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
                end
            end
        end
    end)

    local heTick = 0
    BetaX:onHeartbeat(function()
        if State:isEnabled("head_expander") then
            heTick = heTick + 1
            if heTick % 3 == 0 then
                local size = State:getValue("head_size") or 3
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        if Entity.isEnemy(p) then
                            if p.Character then expandPlayer(p, size) end
                        elseif hitboxSaved[p] then
                            restorePlayer(p)
                        end
                    end
                end
            end
        end

        if State:isEnabled("auto_shoot") then
            local mouse = UserInputService:GetMouseLocation()
            local fov = State:getValue("auto_shoot_fov") or 100
            local targetInFov = false
            for _, p in ipairs(Players:GetPlayers()) do
                if Entity.isEnemy(p) and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if head and head:IsA("BasePart") then
                        local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                        if onScreen and depth and depth > 0 then
                            local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                            if d and d < fov and Entity.hasLineOfSight(Camera.CFrame.Position, head) then
                                targetInFov = true
                                break
                            end
                        end
                    end
                end
            end
            if targetInFov then
                pcall(function()
                    VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                    VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                end)
                pcall(function() mouse1click() end)
            end
        end

        if State:isEnabled("rapid_fire")
            or State:isEnabled("no_recoil")
            or State:isEnabled("fast_reload")
            or State:isEnabled("insta_reload") then
            local char = LocalPlayer.Character
            if char then
                for _, c in ipairs(char:GetChildren()) do
                    if c:IsA("Tool") then patchTool(c) end
                end
            end
            local bp = LocalPlayer:FindFirstChild("Backpack")
            if bp then
                for _, c in ipairs(bp:GetChildren()) do
                    if c:IsA("Tool") then patchTool(c) end
                end
            end
        end

        if State:isEnabled("no_particles") then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
                    pcall(function() d.Enabled = false end)
                end
            end
        end
    end)

    BetaX:onTick(function()
        if State:isEnabled("speed") then
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local spd = State:getValue("speed_value") or 50
                if hum and hum.WalkSpeed ~= spd then
                    hum.WalkSpeed = spd
                end
            end
        end

        if State:isEnabled("player_esp") then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    if not espData[p] then createESP(p) end
                    updateESP(p, p.Character)
                end
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(p)
        removeESP(p)
    end)

    task.spawn(function()
        while not State.unloaded do
            if State:isEnabled("rapid_fire")
                or State:isEnabled("no_recoil")
                or State:isEnabled("fast_reload")
                or State:isEnabled("insta_reload") then
                pcall(function()
                    local wFolder = ReplicatedStorage:FindFirstChild("Weapons")
                    if wFolder then
                        for _, d in ipairs(wFolder:GetDescendants()) do
                            if d:IsA("NumberValue") or d:IsA("IntValue") then
                                local n = d.Name:lower()
                                if State:isEnabled("rapid_fire")
                                    and (n == "firerate" or n == "bfirerate" or n == "rateoffire") then
                                    d.Value = 0.03
                                elseif State:isEnabled("rapid_fire")
                                    and (n:find("cooldown") or n:find("equip") or n:find("swap")) then
                                    d.Value = 0
                                elseif State:isEnabled("no_recoil")
                                    and (n == "recoilcontrol" or n:find("recoil")) then
                                    d.Value = 0
                                elseif State:isEnabled("fast_reload")
                                    and not State:isEnabled("insta_reload")
                                    and n:find("reload") then
                                    if not reloadOriginals[d] then
                                        reloadOriginals[d] = d.Value
                                    end
                                    d.Value = reloadOriginals[d] * 0.3
                                elseif State:isEnabled("insta_reload")
                                    and n:find("reload") then
                                    d.Value = 0
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(1)
        end
    end)

    -- ========================================================
    -- TABS
    -- ========================================================

    local CombatTab = Window:CreateTab("Combat", "⚔️")
    CombatTab:CreateSection("Aim")

    CombatTab:CreateToggle({
        Name = "Silent Headshot",
        Description = "Lock camera to enemy head when holding click",
        Icon = "🎯",
        FeatureId = "silent_headshot",
        Keybind = "X",
        Default = false,
        Callback = function(v) State:setEnabled("silent_headshot", v, true) end,
    })

    CombatTab:CreateSlider({
        Name = "Silent FOV",
        Description = "Field of view radius for silent aim",
        Icon = "📐",
        FeatureId = "silent_fov",
        Min = 30,
        Max = 300,
        Default = 120,
    })

    CombatTab:CreateToggle({
        Name = "Aimbot",
        Description = "Continuous camera lock on closest enemy",
        Icon = "🤖",
        FeatureId = "aimbot",
        Default = false,
        Callback = function(v) State:setEnabled("aimbot", v, true) end,
    })

    CombatTab:CreateSection("Hitbox")

    CombatTab:CreateToggle({
        Name = "Head Expander",
        Description = "Enlarge enemy head hitbox",
        Icon = "🔴",
        FeatureId = "head_expander",
        Default = false,
        Callback = function(v)
            State:setEnabled("head_expander", v, true)
            if not v then restoreAllHitboxes() end
        end,
    })

    CombatTab:CreateSlider({
        Name = "Head Size",
        Description = "Multiplier for head size",
        Icon = "📏",
        FeatureId = "head_size",
        Min = 1,
        Max = 8,
        Default = 3,
    })

    CombatTab:CreateSection("Melee")

    CombatTab:CreateToggle({
        Name = "Backstab",
        Description = "Teleport behind closest enemy (Keybind E)",
        Icon = "🗡️",
        FeatureId = "backstab",
        Keybind = "E",
        Default = false,
        Callback = function(v)
            State:setEnabled("backstab", v, true)
            if v then doBackstab() end
        end,
    })

    local WeaponTab = Window:CreateTab("Weapon", "🔫")
    WeaponTab:CreateSection("Recoil")

    WeaponTab:CreateToggle({
        Name = "No Recoil",
        Description = "Remove all weapon recoil",
        Icon = "🎯",
        FeatureId = "no_recoil",
        Default = false,
    })

    WeaponTab:CreateSection("Fire Rate")

    WeaponTab:CreateToggle({
        Name = "Rapid Fire",
        Description = "Reduce fire delay to minimum",
        Icon = "⚡",
        FeatureId = "rapid_fire",
        Default = false,
    })

    WeaponTab:CreateToggle({
        Name = "Fast Reload",
        Description = "Faster reload animation",
        Icon = "🔄",
        FeatureId = "fast_reload",
        Default = false,
        Callback = function(v)
            State:setEnabled("fast_reload", v, true)
            if not v then restoreReload() end
        end,
    })

    WeaponTab:CreateToggle({
        Name = "Insta Reload",
        Description = "Instant reload",
        Icon = "💨",
        FeatureId = "insta_reload",
        Default = false,
    })

    WeaponTab:CreateSection("Auto")

    WeaponTab:CreateToggle({
        Name = "Auto Shoot",
        Description = "Auto-fire when enemy enters FOV",
        Icon = "🔥",
        FeatureId = "auto_shoot",
        Default = false,
    })

    WeaponTab:CreateSlider({
        Name = "Auto Shoot FOV",
        Description = "Radius for auto-fire",
        Icon = "📐",
        FeatureId = "auto_shoot_fov",
        Min = 30,
        Max = 300,
        Default = 100,
    })

    local MoveTab = Window:CreateTab("Movement", "🏃")
    MoveTab:CreateSection("Speed")

    MoveTab:CreateToggle({
        Name = "Speed",
        Description = "Custom walkspeed",
        Icon = "⚡",
        FeatureId = "speed",
        Default = false,
        Callback = function(v)
            State:setEnabled("speed", v, true)
            if not v then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = 16 end
            end
        end,
    })

    MoveTab:CreateSlider({
        Name = "Speed Value",
        Description = "WalkSpeed value",
        Icon = "📏",
        FeatureId = "speed_value",
        Min = 16,
        Max = 300,
        Default = 50,
    })

    MoveTab:CreateSection("Jump")

    MoveTab:CreateToggle({
        Name = "Infinite Jump",
        Description = "Jump mid-air infinitely",
        Icon = "🦘",
        FeatureId = "infinite_jump",
        Default = false,
        Callback = function(v)
            State:setEnabled("infinite_jump", v, true)
            if v then startAirJump() else stopAirJump() end
        end,
    })

    local VisualsTab = Window:CreateTab("Visuals", "👁️")
    VisualsTab:CreateSection("ESP")

    VisualsTab:CreateToggle({
        Name = "Player ESP",
        Description = "Highlight enemies through walls",
        Icon = "👤",
        FeatureId = "player_esp",
        Default = false,
        Callback = function(v)
            State:setEnabled("player_esp", v, true)
            if v then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        createESP(p)
                    end
                end
            else
                clearAllESP()
            end
        end,
    })

    VisualsTab:CreateSlider({
        Name = "Max Distance",
        Description = "ESP render range",
        Icon = "📐",
        FeatureId = "max_distance",
        Min = 100,
        Max = 10000,
        Default = 500,
    })

    VisualsTab:CreateSection("Environment")

    VisualsTab:CreateToggle({
        Name = "Low Graphics",
        Description = "Reduce rendering quality for FPS",
        Icon = "📉",
        FeatureId = "low_graphics",
        Default = false,
        Callback = function(v)
            State:setEnabled("low_graphics", v, true)
            applyLowGraphics(v)
        end,
    })

    VisualsTab:CreateToggle({
        Name = "No Shadows",
        Description = "Remove all shadows",
        Icon = "🌑",
        FeatureId = "no_shadows",
        Default = false,
        Callback = function(v)
            State:setEnabled("no_shadows", v, true)
            applyNoShadows(v)
        end,
    })

    VisualsTab:CreateToggle({
        Name = "No Fog",
        Description = "Remove fog and atmosphere",
        Icon = "🌫️",
        FeatureId = "no_fog",
        Default = false,
        Callback = function(v)
            State:setEnabled("no_fog", v, true)
            applyNoFog(v)
        end,
    })

    VisualsTab:CreateToggle({
        Name = "No Particles",
        Description = "Remove all particle effects",
        Icon = "✨",
        FeatureId = "no_particles",
        Default = false,
        Callback = function(v)
            State:setEnabled("no_particles", v, true)
            applyNoParticles(v)
        end,
    })

    -- ========================================================
    -- SETTINGS TAB & NAMED CONFIGS
    -- ========================================================

    local SettingsTab = Window:CreateTab("Settings", "⚙️")
    SettingsTab:CreateSection("Create Config")

    local configInputFrame = Instance.new("Frame", SettingsTab.container)
    configInputFrame.Size = UDim2.new(1, -10, 0, 40)
    configInputFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    configInputFrame.BorderSizePixel = 0
    Instance.new("UICorner", configInputFrame).CornerRadius = UDim.new(0, 8)

    local cInput = Instance.new("TextBox", configInputFrame)
    cInput.Size = UDim2.new(1, -20, 1, -10)
    cInput.Position = UDim2.new(0, 10, 0, 5)
    cInput.BackgroundTransparency = 1
    cInput.Font = Enum.Font.GothamMedium
    cInput.TextSize = 12
    cInput.TextColor3 = Color3.fromRGB(240, 240, 245)
    cInput.PlaceholderText = "Config name + Enter to save..."
    cInput.PlaceholderColor3 = Color3.fromRGB(90, 90, 105)
    cInput.Text = ""
    cInput.ClearTextOnFocus = false
    cInput.TextXAlignment = Enum.TextXAlignment.Left

    SettingsTab:CreateSection("Saved Configs")

    local configListFrame = Instance.new("Frame", SettingsTab.container)
    configListFrame.Size = UDim2.new(1, -10, 0, 160)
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

    local function applyLoadedOptimizations()
        if State:isEnabled("low_graphics") then applyLowGraphics(true) end
        if State:isEnabled("no_shadows") then applyNoShadows(true) end
        if State:isEnabled("no_fog") then applyNoFog(true) end
        if State:isEnabled("no_particles") then applyNoParticles(true) end
    end

    local function refreshConfigList()
        for _, child in ipairs(configScroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("Frame") then
                child:Destroy()
            end
        end

        local configs = Config.listNamed("arsenal")
        local currentAutoload = Config.getAutoload()

        if #configs == 0 then
            local empty = Instance.new("TextLabel", configScroll)
            empty.Size = UDim2.new(1, 0, 0, 30)
            empty.BackgroundTransparency = 1
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 11
            empty.TextColor3 = Color3.fromRGB(90, 90, 105)
            empty.Text = "No configs saved yet."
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
            loadBtn.Text = "Load"
            loadBtn.Font = Enum.Font.GothamBold
            loadBtn.TextSize = 10
            loadBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
            loadBtn.AutoButtonColor = false
            Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 4)
            loadBtn.MouseButton1Click:Connect(function()
                local ok, err = Config.loadNamed(State, "arsenal", name)
                if ok then
                    UI:syncAll()
                    applyLoadedOptimizations()
                    Window:Notify("Config", "Loaded: " .. name, 3, "success")
                else
                    Window:Notify("Error", tostring(err), 3, "error")
                end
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
                if currentAutoload == name then
                    Config.clearAutoload()
                    Window:Notify("Autoload", "Disabled", 3, "info")
                else
                    Config.setAutoload(name)
                    Window:Notify("Autoload", "Set: " .. name, 3, "success")
                end
                refreshConfigList()
            end)

            local delBtn = Instance.new("TextButton", entry)
            delBtn.Size = UDim2.new(0, 22, 0, 22)
            delBtn.Position = UDim2.new(1, -28, 0.5, -11)
            delBtn.BackgroundColor3 = Color3.fromRGB(60, 15, 20)
            delBtn.Text = "×"
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 14
            delBtn.TextColor3 = Color3.fromRGB(255, 40, 40)
            delBtn.AutoButtonColor = false
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
            delBtn.MouseButton1Click:Connect(function()
                Config.deleteNamed("arsenal", name)
                Window:Notify("Delete", "Deleted: " .. name, 3, "info")
                refreshConfigList()
            end)
        end
    end

    cInput.FocusLost:Connect(function(enterPressed)
        if enterPressed and cInput.Text ~= "" then
            Config.saveNamed(State, "arsenal", cInput.Text)
            Window:Notify("Config", "Saved: " .. cInput.Text, 3, "success")
            cInput.Text = ""
            refreshConfigList()
        end
    end)

    SettingsTab:CreateButton({
        Name = "🔄 Refresh List",
        Callback = function()
            refreshConfigList()
            Window:Notify("Refresh", "Config list updated", 2, "info")
        end,
    })

    SettingsTab:CreateButton({
        Name = "🚫 Disable Autoload",
        Callback = function()
            Config.clearAutoload()
            refreshConfigList()
        end,
    })

    refreshConfigList()

    SettingsTab:CreateSection("Optimizations")

    SettingsTab:CreateButton({
        Name = "⚡ Max FPS Boost",
        Callback = function()
            State:setEnabled("low_graphics", true)
            applyLowGraphics(true)
            State:setEnabled("no_shadows", true)
            applyNoShadows(true)
            State:setEnabled("no_fog", true)
            applyNoFog(true)
            State:setEnabled("no_particles", true)
            applyNoParticles(true)
            UI:syncAll()
            Window:Notify("Boost", "All optimizations enabled", 3, "success")
        end,
    })

    SettingsTab:CreateButton({
        Name = "🔄 Reset Optimizations",
        Callback = function()
            State:setEnabled("low_graphics", false)
            applyLowGraphics(false)
            State:setEnabled("no_shadows", false)
            applyNoShadows(false)
            State:setEnabled("no_fog", false)
            applyNoFog(false)
            State:setEnabled("no_particles", false)
            applyNoParticles(false)
            UI:syncAll()
            Window:Notify("Reset", "Optimizations reset", 3, "info")
        end,
    })

    SettingsTab:CreateSection("Danger Zone")

    SettingsTab:CreateButton({
        Name = "Unload Script",
        Danger = true,
        Callback = function()
            if getgenv().BetaX_Unload then
                getgenv().BetaX_Unload()
            end
        end,
    })

    -- ========================================================
    -- CREDITS TAB
    -- ========================================================

    local CreditsTab = Window:CreateTab("Credits", "➕")
    CreditsTab:CreateSection("Founder & Developer")
    CreditsTab:CreateLabel("Sr Red", Color3.fromRGB(255, 50, 50))

    CreditsTab:CreateSection("Community")
    CreditsTab:CreateLabel("discord.gg/ScZfU2mAGm", Color3.fromRGB(88, 101, 242))
    CreditsTab:CreateButton({
        Name = "📋 Copy Discord Link",
        Callback = function()
            if setclipboard then
                setclipboard("https://discord.gg/ScZfU2mAGm")
                Window:Notify("Copied", "Discord link copied!", 3, "success")
            end
        end,
    })

    CreditsTab:CreateSection("Version")
    CreditsTab:CreateLabel(FULL_VERSION, Color3.fromRGB(140, 140, 155))
    CreditsTab:CreateLabel("© 2026 Sr Red", Color3.fromRGB(90, 90, 105))

    -- ========================================================
    -- AUTOLOAD & CLEANUP
    -- ========================================================

    task.defer(function()
        local autoloadName = Config.getAutoload()
        if autoloadName then
            task.wait(1)
            local ok = Config.loadNamed(State, "arsenal", autoloadName)
            if ok then
                UI:syncAll()
                applyLoadedOptimizations()
                Window:Notify("Autoload", "Loaded: " .. autoloadName, 3, "success")
            end
        end
    end)

    BetaX:onUnload(function()
        restoreAllHitboxes()
        clearAllESP()
        restoreReload()
        stopAirJump()
        if fovCircle and fovCircle.Remove then
            pcall(function() fovCircle:Remove() end)
        end
        applyLowGraphics(false)
        applyNoShadows(false)
        applyNoFog(false)
        applyNoParticles(false)
        if silentOriginalCam then
            Camera.CFrame = silentOriginalCam
            silentOriginalCam = nil
        end
    end)

    print("[BetaX] " .. FULL_VERSION .. " loaded.")
end