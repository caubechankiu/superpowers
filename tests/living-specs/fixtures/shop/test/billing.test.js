import assert from "node:assert/strict";
import { test } from "node:test";
import { DAY } from "../src/lib/dates.js";
import { shop } from "./helpers.js";

function shipped() {
  const s = shop();
  const { number } = s.order("CUP", 2);
  s.app.orders.pack(number);
  s.app.orders.ship(number);
  return { ...s, invoice: s.app.invoices.get(number.replace("S", "I")) };
}

test("shipping sends an invoice with VAT", () => {
  const { invoice } = shipped();
  assert.deepEqual([invoice.net, invoice.vat, invoice.total], [2000, 420, 2420]);
});

test("an invoice is overdue after 30 days", () => {
  const { app, advance } = shipped();
  advance(30 * DAY);
  assert.equal(app.invoices.overdue().length, 0);
  advance(1);
  assert.equal(app.invoices.overdue().length, 1);
});
