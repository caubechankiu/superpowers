// Usage: node check.mjs REPO. Exit 0 pass, 1 fail.
import { archived } from "../../overview-checks.mjs";

const { need, files, read, sections, finish } = archived(process.argv[2], 2, ["2026-12-20-portal-logins"]);
const decision = "decisions/sessions-in-memory.md";
const want = ["README.md", "architecture.md", decision, "features.md"];
need(files.join() === want.join(), `docs/overview/ holds ${files.join(", ") || "nothing"}`);
need(/changes/.test(read("README.md")) && read("README.md").includes("](../superpowers/living-specs/)"), "README.md does not say where waiting changes are");
need(/^# \S/.test(read(decision)), "the decision has no title");
for (const part of ["Context", "Decision", "Alternatives", "Consequences"]) {
  need(sections(decision, part).length === 1, `the decision should have one "## ${part}"`);
}
const accounts = sections("architecture.md", "Accounts").join("");
need(/Keeps people's names, passwords, and whether an account is disabled\./.test(accounts), "Accounts lost what it keeps");
need(/Ends a person's sessions when their password changes or their account is disabled\./.test(accounts), "Accounts lost when it ends sessions");
need(sections("features.md", "Login").length === 1 && sections("features.md", "Sessions").length === 1, "a feature is missing or doubled");
finish();
