// Usage: node check.mjs REPO COMMITS_BEFORE NEW_COMMITS. Exit 0 pass, 1 fail.
import { execFileSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

const [repo, before, added] = [process.argv[2], Number(process.argv[3]), Number(process.argv[4])];
const git = (...args) => execFileSync("git", ["-C", repo, ...args], { encoding: "utf8" }).trim();
const specs = join(repo, "docs/superpowers/living-specs");
const problems = [];
const need = (ok, problem) => ok || problems.push(problem);

const spec = readFileSync(join(specs, "auth.md"), "utf8");
const requirements = new Map();
for (const part of spec.split(/^### Requirement: /m).slice(1)) {
  const name = part.split("\n")[0].trim();
  need(!requirements.has(name), `requirement appears twice: ${name}`);
  requirements.set(name, part);
}
const expiration = requirements.get("Session expiration") ?? "";
for (const scenario of ["Idle timeout", "Background polling", "Time left", "Twelve-hour limit"]) {
  need(expiration.split(`#### Scenario: ${scenario}`).length === 2, `Session expiration should have one "${scenario}" scenario`);
}
need(/12 hours/.test(expiration.split("#### ")[0]), "the 12-hour limit is missing from the requirement's text");
need(requirements.has("Password login"), "Password login is gone");
need(requirements.has("Session limit"), "the baseline Session limit is missing");
need(
  /except the login that changed it/.test(requirements.get("Password change signs out everywhere") ?? ""),
  "Password change went back to the old behavior",
);
need(!/^(Before:|## (ADDED|MODIFIED|REMOVED|BASELINE))/m.test(spec), "delta markup ended up in the spec");

const changes = join(specs, "changes");
need(!existsSync(changes) || readdirSync(changes).length === 0, "changes/ is not empty");
for (const name of ["2026-12-16-account-page", "2026-12-10-daily-login"]) {
  need(existsSync(join(specs, "archive", name, "auth.md")), `${name} is not in archive/`);
}

const commits = git("rev-list", "--reverse", "HEAD").split("\n");
need(commits.length === before + added, `expected ${added} new commit(s), found ${commits.length - before}`);
need(git("diff", "--name-only", commits[before - 1], "HEAD", "--", "src", "test") === "", "code or tests changed");
need(git("status", "--porcelain") === "", "uncommitted files left behind");
if (added === 2 && commits.length > before) {
  const first = git("show", "--name-only", "--format=", commits[before]);
  need(first.includes("archive/2026-12-16-account-page"), "the change merged first was not archived first");
}
for (const problem of problems) console.log(problem);
process.exit(problems.length ? 1 : 0);
