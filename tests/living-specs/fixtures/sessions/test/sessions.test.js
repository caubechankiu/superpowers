import assert from "node:assert/strict";
import { test } from "node:test";
import { createApp } from "../src/app.js";

const MINUTE = 60 * 1000;

function setup() {
  let time = 0;
  const app = createApp({ now: () => time });
  app.users.add("ana", "secret");
  const advance = (ms) => {
    time += ms;
  };
  return { app, advance };
}

test("logs in with the right password only", () => {
  const { app } = setup();
  assert.ok(app.auth.login("ana", "secret"));
  assert.equal(app.auth.login("ana", "wrong"), null);
  assert.equal(app.auth.login("bob", "secret"), null);
});

test("expires a session after 30 minutes idle", () => {
  const { app, advance } = setup();
  const { sessionId } = app.auth.login("ana", "secret");
  advance(29 * MINUTE);
  assert.ok(app.auth.resume(sessionId));
  advance(30 * MINUTE);
  assert.equal(app.auth.resume(sessionId), null);
});

test("background polling does not extend the session", () => {
  const { app, advance } = setup();
  const { sessionId } = app.auth.login("ana", "secret");
  advance(20 * MINUTE);
  app.sessions.touch(sessionId, { background: true });
  advance(10 * MINUTE);
  assert.equal(app.sessions.get(sessionId), null);
});
