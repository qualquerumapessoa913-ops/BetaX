-- ============================================================
-- BetaXLoader.lua
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local BASE_URL = "https://raw.githubusercontent.com/qualquerumapessoa913-ops/BetaX/Moon-Angel/dist/"

if getgenv().BetaX_Unload and type(getgenv().BetaX_Unload) == "function" then
    pcall(getgenv().BetaX_Unload)
    getgenv().BetaX_Unload = nil
end

local function fetch(url)
    local ok, src = pcall(function()
        if game.HttpGetAsync then return game:HttpGetAsync(url) end
        return game:HttpGet(url)
    end)
    if not ok or not src or src == "" then return nil, "HTTP failed: " .. tostring(src) end
    if src:sub(1, 3) == "404" or src:find("404: Not Found", 1, true) then return nil, "404: " .. url end
    if src:lower():find("<!doctype html", 1, true) then return nil, "HTML instead of Lua: " .. url end
    return src
end

local function loadUI()
    if getgenv().BetaX_Embedded_UI then return getgenv().BetaX_Embedded_UI end
    if _G.BetaX_Embedded_UI then return _G.BetaX_Embedded_UI end
    local src, err = fetch(BASE_URL .. "BetaXUI.lua")
    if not src then error("[BetaX] " .. tostring(err)) end
    local fn, cerr = loadstring(src)
    if not fn then error("[BetaX] Compile error in BetaXUI.lua: " .. tostring(cerr)) end
    return fn()
end

local UI = loadUI()

local GAMES = { [286090429] = "arsenal" }

local function loadGameModule(gameName)
    if getgenv().BetaX_Embedded_GAME_NAME == gameName then
        if getgenv().BetaX_Embedded_GAME_MODULE then return getgenv().BetaX_Embedded_GAME_MODULE end
        if getgenv().BetaX_Embedded_GAME_SOURCE then
            local fn, err = loadstring(getgenv().BetaX_Embedded_GAME_SOURCE)
            if not fn then return nil, "Dev error: " .. tostring(err) end
            return fn()
        end
    end
    local src, err = fetch(BASE_URL .. "games/" .. gameName .. ".lua")
    if not src then return nil, tostring(err) end
    local fn, cerr = loadstring(src)
    if not fn then return nil, "Compile error in " .. gameName .. ": " .. tostring(cerr) end
    return fn()
end

local gameName = GAMES[game.PlaceId]
if not gameName then
    warn("[BetaX] Unsupported PlaceId: " .. tostring(game.PlaceId))
    return
end

local Compat = {
    IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
    setclipboard = function(text)
        if setclipboard then pcall(function() setclipboard(text) end) end
    end,
}

local ctx = { Language = {}, UI = UI, Compat = Compat, gameName = gameName }

task.spawn(function()
    local mod, err = loadGameModule(gameName)
    if not mod then warn("[BetaX] " .. tostring(err)); return end
    local ok, initErr
    if type(mod) == "table" and type(mod.Init) == "function" then
        ok, initErr = pcall(mod.Init, ctx)
    elseif type(mod) == "function" then
        ok, initErr = pcall(mod, ctx)
    else
        ok, initErr = false, "Invalid module format"
    end
    if not ok then warn("[BetaX] Init error: " .. tostring(initErr))
    else print("[BetaX] " .. gameName .. " initialized successfully.") end
end)

getgenv().BetaX_Unload = function()
    local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
    if gui then gui:Destroy() end
    print("[BetaX] Unloaded.")
end
_G.__BETAX_UNLOAD = getgenv().BetaX_Unload

print("[BetaX] Loader ready. PlaceId: " .. tostring(game.PlaceId))