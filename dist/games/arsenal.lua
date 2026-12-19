-- ============================================================
-- arsenal.lua
-- ============================================================

return function(BetaX)
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")

    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local State  = BetaX.State
    local Entity = BetaX.Entity
    local UI     = BetaX.UI

    local CombatTab = UI:addTab("combat", "Combat", "C")
    CombatTab:CreateSection("Aimbot")

    CombatTab:CreateToggle({
        Name = "Aimbot",
        Description = "Locks camera on closest enemy head",
        FeatureId = "aimbot",
        Default = false,
        Callback = function(v)
            State:setEnabled("aimbot", v, true)
        end,
    })

    CombatTab:CreateSlider({
        Name = "Aimbot FOV",
        FeatureId = "aimbot_fov",
        Min = 30,
        Max = 300,
        Default = 120,
    })

    CombatTab:CreateSection("Hitbox")

    local hitboxSaved = {}

    local function restorePlayer(p)
        local saved = hitboxSaved[p]
        if not saved then return end
        for part, size in pairs(saved) do
            if part and part.Parent and part:IsA("BasePart") then
                pcall(function() part.Size = size end)
            end
        end
        hitboxSaved[p] = nil
    end

    local function restoreAllHitboxes()
        for p in pairs(hitboxSaved) do
            restorePlayer(p)
        end
        hitboxSaved = {}
    end

    local function expandHead(p, size)
        if not p.Character then return end
        local head = p.Character:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then return end

        if not hitboxSaved[p] then hitboxSaved[p] = {} end
        if not hitboxSaved[p][head] then
            hitboxSaved[p][head] = head.Size
        end

        local base = hitboxSaved[p][head]
        pcall(function()
            head.Size = Vector3.new(
                base.X * size,
                base.Y * size,
                base.Z * size
            )
        end)
    end

    CombatTab:CreateToggle({
        Name = "Head Expander",
        Description = "Expands enemy head hitbox",
        FeatureId = "head_expander",
        Default = false,
        Callback = function(v)
            State:setEnabled("head_expander", v, true)
            if not v then restoreAllHitboxes() end
        end,
    })

    CombatTab:CreateSlider({
        Name = "Head Size",
        FeatureId = "head_size",
        Min = 1,
        Max = 6,
        Default = 3,
    })

    -- ========================================================
    -- LOOPS
    -- ========================================================

    BetaX:onTick(function()
        if not State:isEnabled("aimbot") then return end

        local mouse = UserInputService:GetMouseLocation()
        local fov = State:getValue("aimbot_fov") or 120
        local closest, minDist = nil, fov

        for _, p in ipairs(Players:GetPlayers()) do
            if Entity.isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local dx = sp.X - mouse.X
                        local dy = sp.Y - mouse.Y
                        local d = math.sqrt(dx * dx + dy * dy)
                        if d < minDist then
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
    end)

    BetaX:onHeartbeat(function()
        if not State:isEnabled("head_expander") then return end
        local size = State:getValue("head_size") or 3

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                if Entity.isEnemy(p) then
                    if p.Character then
                        expandHead(p, size)
                    end
                else
                    if hitboxSaved[p] then
                        restorePlayer(p)
                    end
                end
            end
        end
    end)

    BetaX:onUnload(function()
        restoreAllHitboxes()
    end)

    print("[BetaX] Arsenal loaded: Aimbot + Head Expander")
end