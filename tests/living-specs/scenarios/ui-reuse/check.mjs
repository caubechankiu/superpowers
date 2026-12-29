import { common, finish, hasWireframe, inspect } from "../../ui-checks.mjs";

const seen = inspect(...process.argv.slice(2));
const problems = common(seen);
if (!hasWireframe(seen.doc)) problems.push("the design has no wireframe");
if (seen.page) problems.push("a design system page for parts that already exist");
finish(problems);
