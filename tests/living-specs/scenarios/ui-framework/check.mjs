import { common, finish, hasWireframe, inspect, pageProblems, tokens } from "../../ui-checks.mjs";

const seen = inspect(...process.argv.slice(2));
const problems = common(seen);
if (!hasWireframe(seen.doc)) problems.push("the design has no wireframe");
problems.push(...pageProblems(seen.page));
if (seen.page && !seen.doc.includes(seen.pageName)) problems.push("the design doesn't link the page");
const named = tokens(seen.page);
for (const name of ["--background", "--foreground", "--primary", "--radius"]) {
  if (!named.has(name)) problems.push(`the page doesn't use shadcn's ${name}`);
}
const components = ["Button", "Card", "Table", "Dialog", "Badge", "Input", "Select", "Tabs"];
if (components.filter((name) => new RegExp(`\\b${name}\\b`).test(seen.doc + seen.page)).length < 2) {
  problems.push("names fewer than two shadcn components");
}
finish(problems);
