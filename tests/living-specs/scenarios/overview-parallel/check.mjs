// Usage: node check.mjs REPO. Exit 0 pass, 1 fail.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { archived } from "../../overview-checks.mjs";

const repo = process.argv[2];
const { need, sections, read, finish } = archived(repo, 4, ["2026-12-16-account-page", "2026-12-10-daily-login"]);
const sessions = sections("features.md", "Sessions");
need(sessions.length === 1, `features.md should have one Sessions section, has ${sessions.length}`);
for (const text of [/while they work/, /time they have left/, /12 hours/]) {
  need(text.test(sessions.join("")), `Sessions lost ${text}`);
}
need(
  sections("features.md", "Login").join("").includes("Lets staff in with a name and password. Depends on Sessions, because a login lasts as long as its session."),
  "Login changed",
);
need(!/Login codes/.test(read("features.md")), "Login codes is still there");
const spec = readFileSync(join(repo, "docs/superpowers/living-specs/auth.md"), "utf8");
for (const scenario of ["Time left", "Twelve-hour limit"]) {
  need(spec.includes(`#### Scenario: ${scenario}`), `the living spec lost "${scenario}"`);
}
finish();
