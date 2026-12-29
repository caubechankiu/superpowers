import assert from "node:assert/strict";
import { test } from "node:test";
import { createApp } from "../src/app.js";

function setup() {
  let time = 0;
  const app = createApp({ now: () => time });
  const id = app.users.add("ana", "secret");
  const login = () => app.auth.login("ana", "secret").sessionId;
  return { app, id, login, advance: (ms) => (time += ms) };
}

test("a sixth login drops the oldest", () => {
  const { app, login } = setup();
  const ids = Array.from({ length: 6 }, login);
  assert.equal(app.auth.resume(ids[0]), null);
  assert.ok(app.auth.resume(ids[1]));
});
