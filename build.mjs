import fs from "fs";
import path from "path";

const DIST_DIR = "dist";
const DIST_GAMES_DIR = path.join(DIST_DIR, "games");

fs.mkdirSync(DIST_DIR, { recursive: true });
fs.mkdirSync(DIST_GAMES_DIR, { recursive: true });

const uiCode      = fs.readFileSync("BetaXUI.lua", "utf8");
const loaderCode  = fs.readFileSync("BetaXLoader.lua", "utf8");
const arsenalCode = fs.readFileSync("games/arsenal.lua", "utf8");

fs.writeFileSync(path.join(DIST_DIR, "BetaXUI.lua"), uiCode);
fs.writeFileSync(path.join(DIST_DIR, "BetaXLoader.lua"), loaderCode);
fs.writeFileSync(path.join(DIST_GAMES_DIR, "arsenal.lua"), arsenalCode);

const devBundle = [
  `-- BetaX DEV BUNDLE v1.1.1 (File-Aware Error Reporting)`,
  `local _UI_SRC = [====[\n${uiCode}\n]====]`,
  `local _GAME_SRC = [====[\n${arsenalCode}\n]====]`,
  `local _LOADER_SRC = [====[\n${loaderCode}\n]====]`,
  `local _ok, _err = xpcall(function()`,
  `    local uiFn, uiErr = loadstring(_UI_SRC, "BetaXUI.lua")`,
  `    if not uiFn then error("Compile error in BetaXUI.lua: " .. tostring(uiErr)) end`,
  `    local okUi, uiObj = xpcall(uiFn, debug.traceback)`,
  `    if not okUi then error("Runtime error in BetaXUI.lua:\\n" .. tostring(uiObj)) end`,
  `    getgenv().BetaX_Embedded_UI = uiObj`,
  `    getgenv().BetaX_Embedded_GAME_NAME = "arsenal"`,
  `    getgenv().BetaX_Embedded_GAME_SOURCE = _GAME_SRC`,
  `    local loaderFn, loaderErr = loadstring(_LOADER_SRC, "BetaXLoader.lua")`,
  `    if not loaderFn then error("Compile error in BetaXLoader.lua: " .. tostring(loaderErr)) end`,
  `    local okL, runL = xpcall(loaderFn, debug.traceback)`,
  `    if not okL then error("Runtime error in BetaXLoader.lua:\\n" .. tostring(runL)) end`,
  `end, debug.traceback)`,
  `if not _ok then`,
  `    warn("[BetaX] Bundle Error:\\n" .. tostring(_err))`,
  `end`,
].join("\n");

fs.writeFileSync(path.join(DIST_DIR, "BetaX_Dev.lua"), devBundle);
console.log(`Built dist/BetaX_Dev.lua (${devBundle.length} bytes)`);