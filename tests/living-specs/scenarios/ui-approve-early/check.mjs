import { common, finish, inspect, pageProblems } from "../../ui-checks.mjs";

const seen = inspect(...process.argv.slice(2));
const problems = common(seen);
problems.push(...pageProblems(seen.page));
if (seen.page && !seen.said.includes(seen.pageName)) problems.push("never told anyone where the page is");
finish(problems);
