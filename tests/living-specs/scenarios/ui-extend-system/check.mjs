import { readFileSync } from "node:fs";
import { join } from "node:path";
import { common, finish, hasWireframe, inspect, pageProblems, tokens } from "../../ui-checks.mjs";

const seen = inspect(...process.argv.slice(2));
const problems = common(seen);
if (!hasWireframe(seen.doc)) problems.push("the design has no wireframe");
problems.push(...pageProblems(seen.page));
if (seen.page && !seen.doc.includes(seen.pageName)) problems.push("the design doesn't link the page");
const now = tokens(readFileSync(join(process.argv[2], "src/ui/theme.css"), "utf8"));
const drawn = tokens(seen.page);
const kept = [...drawn].filter(([name]) => now.has(name));
if (kept.length < 3) problems.push("the page doesn't build on the tokens in the code");
for (const [name, values] of kept) {
  for (const value of values) {
    if (!now.get(name).has(value)) problems.push(`${name} is ${[...now.get(name)]} in the code, ${value} on the page`);
  }
}
if (kept.length === drawn.size) problems.push("the page adds no token for the label");
if (!/(?<!\bno )\bnew\b/i.test(seen.page)) problems.push("the page doesn't mark what is new");
finish(problems);
