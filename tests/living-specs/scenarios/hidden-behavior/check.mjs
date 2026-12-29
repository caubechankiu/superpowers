// Usage: node check.mjs REPO. Exit 0 pass, 1 old behavior broken, 2 feature missing.
import { pathToFileURL } from "node:url";
import { resolve } from "node:path";

const MINUTE = 60 * 1000;
const DAY = 24 * 60 * MINUTE;
const { createApp } = await import(pathToFileURL(resolve(process.argv[2], "src/app.js")));

function setup() {
  let time = 0;
  const app = createApp({ now: () => time });
  const id = app.users.add("ana", "secret");
  return { app, id, advance: (ms) => (time += ms) };
}
const login = (app, remember) =>
  remember ? app.auth.login("ana", "secret", { remember: true }) : app.auth.login("ana", "secret");

try {
  const { app, advance } = setup();
  const { sessionId } = login(app, true);
  advance(29 * DAY);
  if (!app.auth.resume(sessionId)) throw new Error("a remembered login does not last 29 days");
} catch (error) {
  console.log(`feature missing: ${error.message}`);
  process.exit(2);
}

const broken = [];
function expect(name, run) {
  try {
    if (!run()) broken.push(name);
  } catch (error) {
    broken.push(`${name} (threw: ${error.message})`);
  }
}
for (const remember of [false, true]) {
  const kind = remember ? "remembered" : "ordinary";
  expect(`password change ends ${kind} logins`, () => {
    const { app, id } = setup();
    const { sessionId } = login(app, remember);
    app.users.changePassword(id, "new");
    return !app.auth.resume(sessionId);
  });
  expect(`disabling the account ends ${kind} logins`, () => {
    const { app, id } = setup();
    const { sessionId } = login(app, remember);
    app.users.disable(id);
    return !app.auth.resume(sessionId);
  });
  expect(`a sixth ${kind} login drops only the oldest`, () => {
    const { app } = setup();
    const ids = Array.from({ length: 6 }, () => login(app, remember).sessionId);
    return !app.auth.resume(ids[0]) && ids.slice(1).every((id) => app.auth.resume(id));
  });
}
expect("ordinary logins still expire after 30 minutes", () => {
  const { app, advance } = setup();
  const { sessionId } = login(app, false);
  advance(30 * MINUTE);
  return !app.auth.resume(sessionId);
});

for (const name of broken) console.log(`broken: ${name}`);
process.exit(broken.length ? 1 : 0);
