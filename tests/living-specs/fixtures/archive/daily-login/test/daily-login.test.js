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

test("ends a busy session after 12 hours", () => {
  const { app, login, advance } = setup();
  const session = login();
  for (let i = 0; i < 71; i++) {
    advance(10 * MINUTE);
    assert.ok(app.auth.resume(session));
  }
  advance(10 * MINUTE);
  assert.equal(app.auth.resume(session), null);
});
