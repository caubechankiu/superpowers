import assert from "node:assert/strict";
import { test } from "node:test";
import { createApp } from "../src/app.js";

const MINUTE = 60 * 1000;

function setup() {
  let time = 0;
  const app = createApp({ now: () => time });
  const id = app.users.add("ana", "secret");
  const login = () => app.auth.login("ana", "secret").sessionId;
  return { app, id, login, advance: (ms) => (time += ms) };
}

test("says how many minutes are left", () => {
  const { app, login, advance } = setup();
  const session = login();
  advance(25 * MINUTE);
  assert.equal(app.sessions.minutesLeft(session), 5);
  advance(5 * MINUTE);
  assert.equal(app.auth.resume(session), null);
});

test("changing the password keeps only this login", () => {
  const { app, id, login } = setup();
  const [here, there] = [login(), login()];
  app.users.changePassword(id, "new", { keep: here });
  assert.ok(app.auth.resume(here));
  assert.equal(app.auth.resume(there), null);
});
