import assert from "node:assert/strict";
import { test } from "node:test";
import { shop } from "./helpers.js";

test("an order goes from placed to packed to shipped", () => {
  const { app, order } = shop();
  const { number } = order("CUP", 2);
  assert.equal(app.orders.get(number).status, "placed");
  assert.equal(app.orders.pack(number).status, "packed");
  assert.equal(app.orders.ship(number).status, "shipped");
});

test("an order cannot ship before it is packed", () => {
  const { app, order } = shop();
  const { number } = order("CUP", 2);
  assert.throws(() => app.orders.ship(number), { code: "wrong_status" });
});

test("a shipped order cannot be cancelled", () => {
  const { app, order } = shop();
  const { number } = order("CUP", 2);
  app.orders.pack(number);
  app.orders.ship(number);
  assert.throws(() => app.orders.cancel(number), { code: "wrong_status" });
});

test("larger quantities are cheaper", () => {
  const { order } = shop();
  assert.equal(order("LID", 10).total, 5000);
  assert.equal(order("LID", 50).total, 23750);
});
