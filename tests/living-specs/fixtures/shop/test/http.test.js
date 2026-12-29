import assert from "node:assert/strict";
import { test } from "node:test";
import { shop } from "./helpers.js";

test("orders over HTTP", () => {
  const { app, customer } = shop();
  const made = app.router.handle("POST", "/orders", {
    customerId: customer.id,
    lines: [{ sku: "CUP", quantity: 1 }],
  });
  assert.equal(made.status, 200);
  assert.equal(app.router.handle("GET", "/picking").body.length, 1);
  assert.equal(app.router.handle("POST", `/orders/${made.body.number}/ship`).status, 409);
  assert.equal(app.router.handle("GET", "/orders/S-1").status, 404);
});
