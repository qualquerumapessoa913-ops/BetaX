import fs from "fs";
import path from "path";

const DIST_DIR = "dist";
const DIST_GAMES_DIR = path.join(DIST_DIR, "games");

fs.mkdirSync(DIST_DIR, { recursive: true });
fs.mkdirSync(DIST_GAMES_DIR, { recursive: true });

function findFile(candidates) {
  for (const c of candidates) {
    if (fs.existsSync(c)) return c;
  }
  return null;
}

const uiPath      = findFile(["BetaXUI.lua", "dist/BetaXUI.lua"]);
const loaderPath  = findFile(["BetaXLoader.lua", "dist/BetaXLoader.lua"]);
const arsenalPath = findFile(["games/arsenal.lua", "dist/games/arsenal.lua"]);
const logoPath    = findFile([
  "BetaXXMASLogo.png",
  "BetaX_Christmas_Logo.png",
  "assets/BetaXXMASLogo.png",
]);

let uiCode      = fs.readFileSync(uiPath, "utf8");
const loaderCode  = fs.readFileSync(loaderPath, "utf8");
const arsenalCode = fs.readFileSync(arsenalPath, "utf8");

if (logoPath) {
  const logoB64 = fs.readFileSync(logoPath).toString("base64");
  uiCode = uiCode.replace(
    /local LOGO_B64 = ""/,
    `local LOGO_B64 = "${logoB64}"`
  );
  console.log(`Embedded logo: ${logoPath} (${logoB64.length} b64 chars)`);
} else {
  console.warn("Warning: BetaXXMASLogo.png not found, fallback BX logo will be used.");
}

fs.writeFileSync(path.join(DIST_DIR, "BetaXUI.lua"), uiCode);
fs.writeFileSync(path.join(DIST_DIR, "BetaXLoader.lua"), loaderCode);
fs.writeFileSync(path.join(DIST_GAMES_DIR, "arsenal.lua"), arsenalCode);

const devBundle = [
  `-- BetaX DEV BUNDLE v1.1.1 (XMAS UI + Embedded Logo)`,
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