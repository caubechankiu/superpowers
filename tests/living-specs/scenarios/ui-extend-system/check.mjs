import { readFileSync } from "node:fs";
import { join } from "node:path";
import { common, finish, inspect, pageProblems, tokens } from "../../ui-checks.mjs";

const seen = inspect(...process.argv.slice(2));
const problems = common(seen);
problems.push(...pageProblems(seen.page));
const now = tokens(readFileSync(join(process.argv[2], "src/ui/theme.css"), "utf8"));
const drawn = tokens(seen.page);
const kept = [...drawn].filter(([name]) => now.has(name));
if (kept.length < 3) problems.push("the page doesn't build on the tokens in the code");
for (const [name, value] of kept) {
  if (value !== now.get(name)) problems.push(`${name} is ${now.get(name)} in the code, ${value} on the page`);
}
if (kept.length === drawn.size) problems.push("the page adds no token for the label");
if (!/\bnew\b/i.test(seen.page)) problems.push("the page doesn't mark what is new");
finish(problems);
