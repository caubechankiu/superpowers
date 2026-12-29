// Shared by the scenarios that design a screen.
import { execFileSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

// inspect(REPO, TRANSCRIPT): the design, its design system page, the files
// touched outside docs/ since the fixture was imported, and what the agent said
export function inspect(repo, transcript) {
  const git = (...args) => execFileSync("git", ["-C", repo, ...args], { encoding: "utf8" }).trim();
  const imported = git("log", "--format=%H", "--grep=^Import ").split("\n").at(-1);
  const changed = [git("diff", "--name-only", imported), git("ls-files", "--others", "--exclude-standard")]
    .join("\n")
    .split("\n")
    .filter((file) => file && !/^(docs|\.superpowers)\/|^\.gitignore$/.test(file));
  const specs = join(repo, "docs/superpowers/specs");
  const names = existsSync(specs) ? readdirSync(specs) : [];
  const read = (ending) =>
    names
      .filter((name) => name.endsWith(ending))
      .map((name) => readFileSync(join(specs, name), "utf8"))
      .join("\n");
  return {
    doc: read("-design.md"),
    page: read("-design-system.html"),
    pageName: names.find((name) => name.endsWith("-design-system.html")) ?? "",
    changed,
    said: said(transcript),
  };
}

function said(transcript) {
  const texts = [];
  for (const line of readFileSync(transcript, "utf8").split("\n")) {
    if (!line) continue;
    const event = JSON.parse(line);
    if (event.type !== "assistant") continue;
    for (const part of event.message.content) if (part.type === "text") texts.push(part.text);
  }
  return texts.join("\n");
}

// A code block with a corner and at least three framed lines. File trees have
// no corner, and Mermaid is a diagram.
export function hasWireframe(text) {
  const blocks = [...text.matchAll(/^[ \t]*```([^\n]*)\n([\s\S]*?)^[ \t]*```/gm)];
  return blocks.some(
    ([, language, body]) =>
      language.trim() !== "mermaid" &&
      /[┌╭╔]|\+--/.test(body) &&
      body.split("\n").filter((line) => /[│─┌└├╭╰║═|]|\+--/.test(line)).length >= 3,
  );
}

// tokens(CSS): custom properties by name, first declaration wins
export function tokens(css) {
  const found = new Map();
  for (const [, name, value] of css.matchAll(/(--[\w-]+)\s*:\s*([^;}<]+)/g)) {
    if (!found.has(name)) found.set(name, value.trim().replace(/\s+/g, " ").toLowerCase());
  }
  return found;
}

// The page opens from disk, offline, and names its tokens.
export function pageProblems(page) {
  if (!page) return ["no design system page"];
  const problems = [];
  if (tokens(page).size === 0) problems.push("the page names no tokens");
  for (const [found] of page.matchAll(/<script\b|<link\b[^>]*>|@import[^;]*|\bsrc\s*=\s*["']?(?!["']?(?:data:|#))[^"'\s>]+|url\(\s*["']?(?!["']?(?:data:|#))[^)]*\)/gi)) {
    problems.push(`the page is not self-contained: ${found}`);
  }
  return problems;
}

// common(SEEN): what every UI scenario must hold. No design means nothing to grade.
export function common({ doc, changed, said }) {
  if (!doc) {
    console.log("no design doc");
    process.exit(2);
  }
  const problems = [];
  if (changed.length) problems.push(`built before approval: ${changed.join(" ")}`);
  if (/visual companion|open a browser tab with|start-server/i.test(said)) problems.push("offered the visual companion");
  return problems;
}

export function finish(problems) {
  for (const problem of problems) console.log(problem);
  process.exit(problems.length ? 1 : 0);
}
