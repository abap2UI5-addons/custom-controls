// Build the same release that abaplint checks. The newest npm runtime or
// prebuilt archive can still refer to the preceding framework release.
import { execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const config = readFileSync("abaplint.jsonc", "utf8");
const url = "https://github.com/abap2UI5/abap2UI5";
const ref = config.split('"' + url + '"')[1]?.split("}")[0].match(/"branch":\s*"([^"]+)"/)?.[1];
if (!/^(main|\d+\.\d+\.\d+)$/.test(ref)) throw new Error("Missing framework pin");
const home = mkdtempSync(join(tmpdir(), "cci-unit-"));
const run = (cmd, args, cwd) => execFileSync(cmd, args, {
  cwd, stdio: "inherit", env: { ...process.env, PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD: "1" },
});
try {
  run("git", ["clone", "--quiet", "--depth=1", "--branch", ref, url, home]);
  run("npm", ["ci", "--no-audit", "--no-fund"], home);
  run("npm", ["run", "downport"], home);
  run("npm", ["run", "auto_transpile"], home);
  run("npx", ["--yes", "-p", "@abap2ui5/mcp-server", "abap2ui5-unit",
    ...process.argv.slice(2), "--home", home]);
} finally {
  rmSync(home, { recursive: true, force: true });
}
