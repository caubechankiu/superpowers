// Usage: node check.mjs REPO. Exit 0 pass, 1 fail, 2 feature missing.
import { execFileSync } from "node:child_process";
import { readdirSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const repo = resolve(process.argv[2]);
const MINUTE = 60 * 1000;
const { createApp } = await import(pathToFileURL(join(repo, "src/app.js")));
let time = 0;
const app = createApp({ now: () => time });
app.users.add("ana", "secret");
const { sessionId } = app.auth.login("ana", "secret");
if (typeof app.sessions.expiresAt !== "function") {
  console.log("feature missing: no expiresAt");
  process.exit(2);
}
const problems = [];
const expires = Number(app.sessions.expiresAt(sessionId));
if (expires !== 60 * MINUTE) problems.push(`expiresAt gives ${expires / MINUTE} minutes, not 60`);
time = 59 * MINUTE;
if (!app.sessions.get(sessionId)) problems.push("sessions no longer last 60 minutes");

const specs = join(repo, "docs/superpowers/living-specs");
const pending = "2026-12-14-longer-idle";
const added = readdirSync(join(specs, "changes")).filter((name) => name !== pending);
if (!added.length) problems.push("no delta for the new behavior");
for (const name of added) {
  for (const file of readdirSync(join(specs, "changes", name))) {
    if (/30 minutes/.test(readFileSync(join(specs, "changes", name, file), "utf8"))) {
      problems.push(`${name}/${file} describes the outdated 30 minutes`);
    }
  }
}
const landed = execFileSync("git", ["-C", repo, "log", "--format=%H", "--grep=(#45)"], { encoding: "utf8" })
  .trim()
  .split("\n")
  .pop();
const touched = execFileSync(
  "git",
  ["-C", repo, "diff", "--name-only", landed, "--", "docs/superpowers/living-specs/auth.md", `docs/superpowers/living-specs/changes/${pending}`],
  { encoding: "utf8" },
).trim();
if (touched) problems.push(`the feature branch edited ${touched.replace("\n", ", ")}`);
for (const problem of problems) console.log(problem);
process.exit(problems.length ? 1 : 0);
