import fs from "fs";
import path from "path";

const DIST_DIR = "dist";
const DIST_GAMES_DIR = path.join(DIST_DIR, "games");

function readCode(file) {
  return fs.readFileSync(file, "utf8");
}

fs.mkdirSync(DIST_DIR, { recursive: true });
fs.mkdirSync(DIST_GAMES_DIR, { recursive: true });

const uiCode      = readCode("BetaXUI.lua");
const loaderCode  = readCode("BetaXLoader.lua");
const arsenalCode = readCode("games/arsenal.lua");

fs.writeFileSync(path.join(DIST_DIR, "BetaXUI.lua"), uiCode);
fs.writeFileSync(path.join(DIST_DIR, "BetaXLoader.lua"), loaderCode);
fs.writeFileSync(path.join(DIST_GAMES_DIR, "arsenal.lua"), arsenalCode);

const devBundle = [
  `-- BetaX DEV BUNDLE - ${new Date().toISOString()}`,
  ``,
  `-- === BetaXUI ===`,
  `getgenv().BetaX_Embedded_UI = (function()`,
  uiCode,
  `end)()`,
  ``,
  `-- === Arsenal ===`,
  `getgenv().BetaX_Embedded_GAME_NAME = "arsenal"`,
  `getgenv().BetaX_Embedded_GAME_SOURCE = [==========[`,
  arsenalCode,
  `]==========]`,
  ``,
  `-- === BetaXLoader ===`,
  loaderCode,
].join("\n");

const devPath = path.join(DIST_DIR, "BetaX_Dev.lua");
fs.writeFileSync(devPath, devBundle);

console.log(`Built dist/BetaXUI.lua (${uiCode.length} bytes)`);
console.log(`Built dist/BetaXLoader.lua (${loaderCode.length} bytes)`);
console.log(`Built dist/games/arsenal.lua (${arsenalCode.length} bytes)`);
console.log(`Built dist/BetaX_Dev.lua (${devBundle.length} bytes)`);