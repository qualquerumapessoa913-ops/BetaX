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

fs.writeFileSync(path.join(DIST_DIR, "BetaX_Dev.lua"), devBundle);

console.log(`Built dist/BetaX_Dev.lua (${devBundle.length} bytes)`);