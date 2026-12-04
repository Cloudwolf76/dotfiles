// Shim entry for Obsidian (run by ../obsidian instead of /usr/lib/obsidian/app.asar).
// Obsidian only makes its window translucent on macOS; on Linux Electron needs
// `transparent: true` when the BrowserWindow is created, which CSS can't set.
// This hands Obsidian an `electron` module whose BrowserWindow always adds it,
// so the Noctalia snippet's 0.65 background shows the compositor blur.
// Then it loads Obsidian's own loader unchanged.
const Module = require("module");
const path = require("path");
const fs = require("fs");
const electron = require("electron");

const ASAR = "/usr/lib/obsidian/app.asar";
const pkg = JSON.parse(fs.readFileSync(path.join(ASAR, "package.json"), "utf8"));

// The loader finds obsidian.asar and update packages from these.
electron.app.getAppPath = () => ASAR;
electron.app.getVersion = () => pkg.version;

// The vault snippet only loads after the vault and its plugins, so the first
// frames are opaque and use the default colours. Inject the same generated CSS as
// soon as the page DOM exists so the palette and transparency apply at once.
const NOCTALIA_CSS = path.join(electron.app.getPath("home"), ".cache/noctalia/obsidian.css");

class TransparentWindow extends electron.BrowserWindow {
  constructor(options = {}) {
    super({ ...options, transparent: true, backgroundColor: "#00000000" });
    this.webContents.on("dom-ready", () => {
      fs.readFile(NOCTALIA_CSS, "utf8", (err, css) => {
        if (!err && !this.isDestroyed()) this.webContents.insertCSS(css).catch(() => {});
      });
    });
  }
}
const patched = Object.create(electron, {
  BrowserWindow: { value: TransparentWindow, writable: true, enumerable: true },
});
const load = Module._load;
Module._load = function (request, ...rest) {
  return request === "electron" ? patched : load.call(this, request, ...rest);
};

require(path.join(ASAR, "main.js"));
