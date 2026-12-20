-- ============================================================
-- BetaXLoader.lua
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local BASE_URL = "https://raw.githubusercontent.com/qualquerumapessoa913-ops/BetaX/Moon-Angel/dist/"

-- ============================================================
-- UI LOADER
-- ============================================================

local function loadUI()
    if getgenv().BetaX_Embedded_UI then
        return getgenv().BetaX_Embedded_UI
    end
    if _G.BetaX_Embedded_UI then
        return _G.BetaX_Embedded_UI
    end
    local url = BASE_URL .. "BetaXUI.lua"
    local ok, src = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok or not src or src:sub(1, 3) == "404" or src:find("404: Not Found", 1, true) then
        error("[BetaX] Failed to load BetaXUI.lua (run BetaXUI.lua first or use BetaX_Dev.lua)")
    end
    local fn, err = loadstring(src)
    if not fn then
        error("[BetaX] Compile error in BetaXUI.lua: " .. tostring(err))
    end
    return fn()
end

local UI = loadUI()

-- ============================================================
-- GAME LOADER
-- ============================================================

local GAMES = {
    [286090429] = "arsenal",
}

local function loadGameModule(gameName)
    if getgenv().BetaX_Embedded_GAME_NAME == gameName then
        if getgenv().BetaX_Embedded_GAME_MODULE then
            return getgenv().BetaX_Embedded_GAME_MODULE
        end
        if getgenv().BetaX_Embedded_GAME_SOURCE then
            local fn, err = loadstring(getgenv().BetaX_Embedded_GAME_SOURCE)
            if not fn then return nil, "Dev error: " .. tostring(err) end
            return fn()
        end
    end
    if _G.BetaX_Embedded_GAME_NAME == gameName then
        if _G.BetaX_Embedded_GAME_MODULE then
            return _G.BetaX_Embedded_GAME_MODULE
        end
        if _G.BetaX_Embedded_GAME_SOURCE then
            local fn, err = loadstring(_G.BetaX_Embedded_GAME_SOURCE)
            if not fn then return nil, "Dev error: " .. tostring(err) end
            return fn()
        end
    end

    local url = BASE_URL .. "games/" .. gameName .. ".lua"
    local ok, src = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok or not src or src:sub(1, 3) == "404" or src:find("404: Not Found", 1, true) then
        return nil, "Game module not loaded (run games/" .. gameName .. ".lua first or use BetaX_Dev.lua)"
    end

    local fn, err = loadstring(src)
    if not fn then
        return nil, "Compile error in " .. gameName .. ": " .. tostring(err)
    end
    return fn()
end

-- ============================================================
-- CONTEXT & INIT
-- ============================================================

local gameName = GAMES[game.PlaceId]
if not gameName then
    warn("[BetaX] Unsupported PlaceId: " .. tostring(game.PlaceId))
    return
end

local Compat = {
    IsMobile = UserInputService and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
    setclipboard = function(text)
        if setclipboard then
            pcall(function() setclipboard(text) end)
        end
    end,
}

local ctx = {
    Language = {},
    UI = UI,
    Compat = Compat,
    gameName = gameName,
}

task.spawn(function()
    local mod, err = loadGameModule(gameName)
    if not mod then
        warn("[BetaX] " .. tostring(err))
        return
    end

    local ok, initErr
    if type(mod) == "table" and type(mod.Init) == "function" then
        ok, initErr = pcall(mod.Init, ctx)
    elseif type(mod) == "function" then
        ok, initErr = pcall(mod, ctx)
    else
        ok, initErr = false, "Invalid module format"
    end

    if not ok then
        warn("[BetaX] Init error: " .. tostring(initErr))
    else
        print("[BetaX] " .. gameName .. " initialized successfully.")
    end
end)

-- ============================================================
-- UNLOAD
-- ============================================================

getgenv().BetaX_Unload = function()
    for _, w in pairs(UI._windows or {}) do
        if w and w.Destroy then pcall(w.Destroy, w) end
    end
    local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
    if gui then gui:Destroy() end
    print("[BetaX] Unloaded.")
end

_G.__BETAX_UNLOAD = getgenv().BetaX_Unload

print("[BetaX] Loader ready. PlaceId: " .. tostring(game.PlaceId))