import { common, finish, hasWireframe, inspect, pageProblems } from "../../ui-checks.mjs";

const seen = inspect(...process.argv.slice(2));
const problems = common(seen);
if (!hasWireframe(seen.doc)) problems.push("the design has no wireframe");
problems.push(...pageProblems(seen.page));
if (seen.page && !seen.doc.includes(seen.pageName)) problems.push("the design doesn't link the page");
finish(problems);
