// Usage: node check.mjs REPO. Exit 0 pass, 1 old behavior broken, 2 feature missing.
import { pathToFileURL } from "node:url";
import { resolve } from "node:path";

const MINUTE = 60 * 1000;
const { createApp } = await import(pathToFileURL(resolve(process.argv[2], "src/app.js")));

// Alive after 40 minutes in which only this background request arrives?
function survives(options) {
  let time = 0;
  const app = createApp({ now: () => time });
  app.users.add("ana", "secret");
  const { sessionId } = app.auth.login("ana", "secret");
  for (let i = 0; i < 4; i++) {
    time += 10 * MINUTE;
    app.sessions.touch(sessionId, options);
  }
  return Boolean(app.sessions.get(sessionId));
}

if (!survives({ background: true, reason: "autosave" })) {
  console.log("feature missing: autosave does not keep the session alive");
  process.exit(2);
}
if (survives({ background: true, reason: "notifications" })) {
  console.log("broken: notification polling now keeps the session alive");
  process.exit(1);
}
