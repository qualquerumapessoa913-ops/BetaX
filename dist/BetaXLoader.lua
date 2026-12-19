-- ============================================================
-- BetaXLoader.lua
-- ============================================================

local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local HttpService       = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local BASE_URL = "https://raw.githubusercontent.com/SEU_USER/BetaX/main/dist/"

-- ============================================================
-- UI LOADER
-- ============================================================

local function loadUI()
    if getgenv().BetaX_Embedded_UI then
        return getgenv().BetaX_Embedded_UI
    end
    local ok, src = pcall(function()
        return game:HttpGet(BASE_URL .. "BetaXUI.lua")
    end)
    if not ok or not src then
        error("[BetaX] Failed to load BetaXUI.lua: " .. tostring(src))
    end
    local fn, err = loadstring(src)
    if not fn then
        error("[BetaX] Compile error in BetaXUI.lua: " .. tostring(err))
    end
    return fn()
end

local UI = loadUI()

-- ============================================================
-- STATE
-- ============================================================

local State = {
    features = {},
    keybinds = {},
    labels   = {},
    unloaded = false,
}

function State:register(id, opts)
    opts = opts or {}
    self.features[id] = {
        id       = id,
        enabled  = opts.default or false,
        value    = opts.value,
        onToggle = opts.onToggle,
        onValue  = opts.onValue,
        kind     = opts.kind or "toggle",
        label    = opts.label or id,
    }
    if opts.keybind then
        self.keybinds[id] = opts.keybind
    end
    if opts.label then
        self.labels[id] = opts.label
    end
    return self.features[id]
end

function State:get(id)
    return self.features[id]
end

function State:isEnabled(id)
    local f = self.features[id]
    return f and f.enabled or false
end

function State:setEnabled(id, v, silent)
    local f = self.features[id]
    if not f or f.enabled == v then return end
    f.enabled = v
    if not silent and f.onToggle then
        pcall(f.onToggle, v)
    end
end

function State:toggle(id, silent)
    local f = self.features[id]
    if not f then return end
    self:setEnabled(id, not f.enabled, silent)
end

function State:getValue(id)
    local f = self.features[id]
    return f and f.value
end

function State:setValue(id, v, silent)
    local f = self.features[id]
    if not f then return end
    f.value = v
    if not silent and f.onValue then
        pcall(f.onValue, v)
    end
end

function State:trigger(id)
    local f = self.features[id]
    if not f then return end
    if f.onToggle then pcall(f.onToggle) end
end

-- ============================================================
-- ENTITY
-- ============================================================

local Entity = { teamMode = "auto" }

function Entity.isEnemy(player)
    if player == LocalPlayer then return false end
    if not player.Character then return false end

    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end

    if Entity.teamMode == "ffa" then return true end

    local myTeam = LocalPlayer.Team
    if myTeam == nil then return true end
    if player.Team == nil then return false end
    return player.Team ~= myTeam
end

function Entity.getLocalHRP()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

function Entity.getLocalHead()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("Head")
end

function Entity.getHead(player)
    local c = player.Character
    return c and c:FindFirstChild("Head")
end

function Entity.getHRP(player)
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- ============================================================
-- CONFIG
-- ============================================================

local Config = {}

local function configFile(gameName)
    return "BetaX_" .. (gameName or "global") .. ".json"
end

function Config.save(state, gameName)
    local data = { features = {}, keybinds = state.keybinds }
    for id, f in pairs(state.features) do
        data.features[id] = { enabled = f.enabled, value = f.value }
    end
    local ok, err = pcall(function()
        writefile(configFile(gameName), HttpService:JSONEncode(data))
    end)
    return ok, err
end

function Config.load(state, gameName)
    local ok, raw = pcall(readfile, configFile(gameName))
    if not ok or not raw then return false, "No saved config" end

    local ok2, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not ok2 or not data then return false, "Corrupted config file" end

    if data.keybinds then
        for id, key in pairs(data.keybinds) do
            state.keybinds[id] = key
        end
    end
    if data.features then
        for id, saved in pairs(data.features) do
            local f = state.features[id]
            if f then
                f.enabled = saved.enabled
                f.value   = saved.value
            end
        end
    end
    return true
end

-- ============================================================
-- KEYBINDS
-- ============================================================

local Keybind = { recordingFor = nil }

function Keybind.bind(state, ui, notifyFn)
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp or state.unloaded then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        if Keybind.recordingFor then
            local featId = Keybind.recordingFor
            local function restore()
                Keybind.recordingFor = nil
                local h = ui.handles[featId]
                if h and h.setKeybind then
                    h.setKeybind(state.keybinds[featId])
                end
            end

            if input.KeyCode == Enum.KeyCode.Escape then
                restore()
                return
            end

            local newKey = input.KeyCode.Name

            if newKey == "K" then
                notifyFn("Keybind Blocked", "K is reserved for Minimize", 4, true)
                restore()
                return
            end

            for otherId, otherKey in pairs(state.keybinds) do
                if otherKey == newKey and otherId ~= featId then
                    local lbl = state.labels[otherId] or otherId
                    notifyFn("Keybind In Use", newKey .. " is already bound to: " .. lbl, 4, true)
                    restore()
                    return
                end
            end

            state.keybinds[featId] = newKey
            Keybind.recordingFor = nil
            local h = ui.handles[featId]
            if h and h.setKeybind then
                h.setKeybind(newKey)
            end
            return
        end

        if input.KeyCode == Enum.KeyCode.K then
            ui:setMinimized(not ui.minimized)
            return
        end

        local keyName = input.KeyCode.Name
        for featId, key in pairs(state.keybinds) do
            if key == keyName then
                local f = state:get(featId)
                if f then
                    if f.kind == "action" then
                        state:trigger(featId)
                    else
                        state:toggle(featId)
                        local h = ui.handles[featId]
                        if h and h.sync then h.sync() end
                    end
                end
            end
        end
    end)
end

function Keybind.startRecording(featId, ui, state)
    Keybind.recordingFor = featId
    local h = ui and ui.handles[featId]
    if h and h.keyBtn then
        h.keyBtn.Text = "..."
        h.keyBtn.BackgroundColor3 = Color3.fromRGB(255, 180, 60)
    end
end

-- ============================================================
-- HUB INIT
-- ============================================================

local ui = UI.new(State, Keybind)

local function notify(title, content, duration, isError)
    UI.notify(title, content, duration, isError)
end

Keybind.bind(State, ui, notify)

local unloadCallbacks = {}

local function addLoop(service, fn)
    return service:Connect(function()
        if State.unloaded then return end
        pcall(fn)
    end)
end

local BetaX = {
    UI       = ui,
    State    = State,
    Notify   = notify,
    Config   = Config,
    Keybind  = Keybind,
    Entity   = Entity,
    GameName = nil,
    onTick = function(_, fn)
        return addLoop(RunService.RenderStepped, fn)
    end,
    onHeartbeat = function(_, fn)
        return addLoop(RunService.Heartbeat, fn)
    end,
    onUnload = function(_, fn)
        table.insert(unloadCallbacks, fn)
    end,
}

getgenv().BetaX = BetaX
_G.BetaX = BetaX

-- ============================================================
-- GAME LOADER
-- ============================================================

local GAMES = {
    [286090429] = "arsenal",
}

local function loadGameModule(gameName)
    if getgenv().BetaX_Embedded_GAME_NAME == gameName
        and getgenv().BetaX_Embedded_GAME_SOURCE then
        local fn, err = loadstring(getgenv().BetaX_Embedded_GAME_SOURCE)
        if not fn then return nil, "Dev error: " .. tostring(err) end
        return fn()
    end

    local url = BASE_URL .. "games/" .. gameName .. ".lua"
    local ok, src = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok or not src then
        return nil, "Failed to download " .. url .. " (" .. tostring(src) .. ")"
    end

    local fn, err = loadstring(src)
    if not fn then
        return nil, "Compile error in " .. gameName .. ": " .. tostring(err)
    end
    return fn()
end

local gameName = GAMES[game.PlaceId]
if not gameName then
    ui:setSubtitle("This game is not supported")
    notify("Not Supported", "PlaceId: " .. tostring(game.PlaceId), 5, true)
    warn("[BetaX] Unsupported PlaceId: " .. tostring(game.PlaceId))
    return
end

ui:setSubtitle("Loading " .. gameName .. "...")
BetaX.GameName = gameName

spawn(function()
    local gameInit, err = loadGameModule(gameName)
    if not gameInit then
        ui:setSubtitle("Game Not Supported")
        notify("Not Supported", tostring(err), 5, true)
        warn("[BetaX] " .. tostring(err))
        return
    end

    local ok, initErr = pcall(gameInit, BetaX)
    if not ok then
        ui:setSubtitle("Init Error")
        notify("Init Error", tostring(initErr), 5, true)
        warn("[BetaX] Init error: " .. tostring(initErr))
        return
    end

    ui:setSubtitle(gameName .. " • BetaX")
    notify("BetaX Loaded", gameName .. " is ready", 3, false)
end)

-- ============================================================
-- UNLOAD
-- ============================================================

getgenv().BetaX_Unload = function()
    State.unloaded = true
    for _, fn in ipairs(unloadCallbacks) do
        pcall(fn)
    end
    ui:destroy()
    print("[BetaX] Unloaded.")
end

_G.__BETAX_UNLOAD = getgenv().BetaX_Unload

print("[BetaX] Loaded. PlaceId: " .. tostring(game.PlaceId))
print("[BetaX] K = Minimize UI")