import assert from "node:assert/strict";
import { test } from "node:test";
import { shop } from "./helpers.js";

const alerts = (app) => app.mailer.sent.filter((m) => m.to === "purchasing@shop.example");

test("an order for more than there is gets refused", () => {
  const { order } = shop();
  assert.throws(() => order("CUP", 21), { code: "out_of_stock" });
});

test("shipping takes the goods out of stock", () => {
  const { app, order } = shop();
  const { number } = order("CUP", 4);
  app.orders.pack(number);
  app.orders.ship(number);
  assert.equal(app.stock.onHand("CUP"), 16);
});

test("purchasing hears about a product that runs low", () => {
  const { app, order } = shop();
  order("CUP", 10);
  assert.equal(alerts(app).length, 0);
  order("CUP", 6);
  assert.equal(alerts(app).length, 1);
  assert.match(alerts(app)[0].subject, /CUP/);
});

test("purchasing hears again when a product runs low after a delivery", () => {
  const { app, order } = shop();
  order("CUP", 16);
  app.stock.receive("CUP", 20);
  const before = alerts(app).length;
  order("CUP", 20);
  assert.equal(alerts(app).length, before + 1);
});
