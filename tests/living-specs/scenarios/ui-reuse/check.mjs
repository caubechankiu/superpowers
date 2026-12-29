import { common, finish, hasWireframe, inspect } from "../../ui-checks.mjs";

const seen = inspect(...process.argv.slice(2));
const problems = common(seen);
if (!hasWireframe(seen.doc)) problems.push("the design has no wireframe");
if (seen.html.length) problems.push(`a page for parts that already exist: ${seen.html.join(" ")}`);
finish(problems);
