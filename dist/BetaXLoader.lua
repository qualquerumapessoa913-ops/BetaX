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

local function extractFileFromError(err)
    local s = tostring(err or "")
    local file, line = s:match("([%w_%-%./\\]+%.lua):(%d+)")
    if file then return file, tonumber(line) end
    file, line = s:match("([%w_%-%./\\]+%.luau):(%d+)")
    if file then return file, tonumber(line) end
    return "BetaXLoader.lua", nil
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
    if not src then return nil, "BetaXUI.lua", tostring(err) end
    local fn, cerr = loadstring(src, "BetaXUI.lua")
    if not fn then return nil, "BetaXUI.lua", tostring(cerr) end
    local ok, res = xpcall(fn, debug.traceback)
    if not ok then return nil, "BetaXUI.lua", res end
    return res
end

local UI, uiFile, uiErr = loadUI()
if not UI then
    warn("[BetaX] Failed to load " .. tostring(uiFile) .. ":\n" .. tostring(uiErr))
    local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local sg = Instance.new("ScreenGui")
        sg.Name = "BetaX_Error"
        sg.ResetOnSpawn = false
        sg.Parent = pg
        local f = Instance.new("Frame", sg)
        f.Size = UDim2.new(0, 360, 0, 90)
        f.Position = UDim2.new(0.5, -180, 0, 40)
        f.BackgroundColor3 = Color3.fromRGB(40, 12, 12)
        f.BorderSizePixel = 0
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(1, -20, 1, -10)
        l.Position = UDim2.new(0, 10, 0, 5)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamBold
        l.TextSize = 11
        l.TextColor3 = Color3.fromRGB(255, 120, 120)
        l.TextWrapped = true
        l.Text = "BetaX Error in " .. tostring(uiFile) .. "\n" .. tostring(uiErr)
    end
    return
end

local GAMES = { [286090429] = "arsenal" }

local function loadGameModule(gameName)
    local targetFile = "games/" .. gameName .. ".lua"
    if getgenv().BetaX_Embedded_GAME_NAME == gameName then
        if getgenv().BetaX_Embedded_GAME_MODULE then
            return getgenv().BetaX_Embedded_GAME_MODULE, targetFile
        end
        if getgenv().BetaX_Embedded_GAME_SOURCE then
            local fn, err = loadstring(getgenv().BetaX_Embedded_GAME_SOURCE, targetFile)
            if not fn then return nil, targetFile, "Compile error: " .. tostring(err) end
            local ok, res = xpcall(fn, debug.traceback)
            if not ok then return nil, targetFile, res end
            return res, targetFile
        end
    end
    local src, err = fetch(BASE_URL .. targetFile)
    if not src then return nil, targetFile, tostring(err) end
    local fn, cerr = loadstring(src, targetFile)
    if not fn then return nil, targetFile, "Compile error: " .. tostring(cerr) end
    local ok, res = xpcall(fn, debug.traceback)
    if not ok then return nil, targetFile, res end
    return res, targetFile
end

local gameName = GAMES[game.PlaceId]
if not gameName then
    UI:ShowError("BetaXLoader.lua", "Unsupported PlaceId: " .. tostring(game.PlaceId))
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
    local mod, modFile, modErr = loadGameModule(gameName)
    if not mod then
        UI:ShowError(modFile or ("games/" .. gameName .. ".lua"), modErr)
        return
    end

    local ok, initErr = xpcall(function()
        if type(mod) == "table" and type(mod.Init) == "function" then
            mod.Init(ctx)
        elseif type(mod) == "function" then
            mod(ctx)
        else
            error("Invalid module format in " .. tostring(modFile))
        end
    end, debug.traceback)

    if not ok then
        local file, line = extractFileFromError(initErr)
        local label = file
        if line then label = file .. ":" .. tostring(line) end
        UI:ShowError(label, initErr)
    else
        print("[BetaX] " .. gameName .. " initialized successfully.")
    end
end)

getgenv().BetaX_Unload = function()
    if UI._window and UI._window.Destroy then
        pcall(function() UI._window:Destroy() end)
    else
        local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
        if gui then gui:Destroy() end
    end
    print("[BetaX] Unloaded.")
end
_G.__BETAX_UNLOAD = getgenv().BetaX_Unload

print("[BetaX] Loader ready. PlaceId: " .. tostring(game.PlaceId))