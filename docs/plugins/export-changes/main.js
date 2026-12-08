/// <reference path="../sern.d.ts" />
// Export changes: runs scripts/export.ps1, which gets this plugin's settings as SERN_SETTING_*
// environment variables. The plugin passes nothing itself; it only checks a folder is chosen.
// "Preview…" and "Open export folder" have scope "settings": they're buttons on the plugin's
// card in Settings → Plugins, not commands in the palette.

const CANCELLED = ["You chose not to run it.", "The script was stopped."];

/** Runs a script; null if the user said no or stopped it. */
async function runScript(name, options) {
  try {
    const out = await sern.scripts.run(name, options);
    if (out.code !== 0) throw new Error(out.stderr.trim() || `The script failed (code ${out.code}).`);
    return out;
  } catch (e) {
    if (CANCELLED.includes(e.message)) return null;
    throw e;
  }
}

/** Whether a folder to export to is set; tells the user where to set it if not. */
async function hasFolder() {
  if ((await sern.settings.get())["out-dir"]) return true;
  sern.ui.toast("Choose a folder to export to: Settings → Plugins → Export changes → Settings…", "error");
  return false;
}

sern.commands.register("export", async () => {
  if (!(await hasFolder())) return;
  const out = await runScript("export", { show: "log", title: "Export changes" });
  if (out) sern.ui.toast(out.stdout.trim().split("\n").pop(), "success");
});

// Button: lists what an export would copy, without copying. Settings buttons also run with no
// repository open (ctx.repo is null then), and this one needs one.
sern.commands.register("preview", async (ctx) => {
  if (!ctx.repo) {
    sern.ui.toast("Open a repository first: the preview lists its changed files.", "error");
    return;
  }
  if (!(await hasFolder())) return;
  const out = await runScript("export", { args: ["-DryRun"] });
  if (out) await sern.ui.showOutput(`Export preview · ${ctx.repo.name}`, out.stdout);
});

// Button: opens the chosen folder in Explorer.
sern.commands.register("open-folder", async () => {
  if (await hasFolder()) await runScript("open-folder");
});
