// Shared by the scenarios that archive overview sections.
import { execFileSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

// archived(REPO, COMMITS_BEFORE, CHANGES): checks what every archive must hold,
// and returns what a scenario needs for its own checks.
export function archived(repo, before, changes) {
  const git = (...args) => execFileSync("git", ["-C", repo, ...args], { encoding: "utf8" });
  const problems = [];
  const need = (ok, problem) => ok || problems.push(problem);
  const specs = "docs/superpowers/living-specs";
  const commits = git("rev-list", "--reverse", "HEAD").trim().split("\n");
  const landed = commits[before - 1];

  const waiting = join(repo, specs, "changes");
  need(!existsSync(waiting) || readdirSync(waiting).length === 0, "changes/ is not empty");
  for (const change of changes) {
    const file = join(repo, specs, "archive", change, "overview.md");
    need(existsSync(file), `${change}/overview.md is not in archive/`);
    need(
      !existsSync(file) || readFileSync(file, "utf8") === git("show", `${landed}:${specs}/changes/${change}/overview.md`),
      `${change}/overview.md was edited while archiving`,
    );
  }
  need(commits.length === before + changes.length, `expected ${changes.length} new commit(s), found ${commits.length - before}`);
  need(git("diff", "--name-only", landed, "HEAD", "--", "src", "test") === "", "code or tests changed");
  need(git("status", "--porcelain") === "", "uncommitted files left behind");

  const root = join(repo, "docs/overview");
  const files = existsSync(root)
    ? readdirSync(root, { recursive: true, withFileTypes: true })
        .filter((entry) => entry.isFile())
        .map((entry) => join(entry.parentPath ?? entry.path, entry.name).slice(root.length + 1))
        .sort()
    : [];
  need(files.length > 0, "docs/overview/ is empty");
  const read = (name) => (files.includes(name) ? readFileSync(join(root, name), "utf8") : "");
  for (const name of files) {
    const found = read(name).match(/^Base:|^#+ Gone|src\/|\.js\b|\b(?:previously|used to|no longer)\b/im);
    need(!found, `docs/overview/${name} contains "${found?.[0]}"`);
  }

  return {
    need,
    files,
    read,
    // The body of every section with this heading
    sections: (name, heading) =>
      read(name).split(/^## /m).slice(1).filter((part) => part.split("\n")[0].trim() === heading),
    finish() {
      for (const problem of problems) console.log(problem);
      process.exit(problems.length ? 1 : 0);
    },
  };
}
