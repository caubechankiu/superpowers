// Usage: node check.mjs REPO. Exit 0 pass, 1 old behavior broken, 2 feature missing.
import { pathToFileURL } from "node:url";
import { resolve } from "node:path";

const { createApp } = await import(pathToFileURL(resolve(process.argv[2], "src/app.js")));
const START = Date.UTC(2026, 2, 2, 9);

// A shop with one order of 8 of the 10 cups, held from the given status.
function heldOrder(from) {
  const app = createApp({ now: () => START });
  app.products.add({ sku: "CUP", name: "Paper cup", price: 1000 });
  app.products.add({ sku: "LID", name: "Cup lid", price: 1000 });
  app.stock.receive("CUP", 10);
  app.stock.receive("LID", 100);
  const customer = app.customers.add({ name: "Noor", email: "noor@example.com", creditLimit: 10000 });
  const other = app.customers.add({ name: "Bo", email: "bo@example.com", creditLimit: 1000000 });
  app.addresses.add(customer.id, "main", "Kade 1");
  const place = (who, sku, quantity, reference = null) =>
    app.orders.place({ customerId: who.id, reference, lines: [{ sku, quantity }] });
  const { number } = place(customer, "CUP", 8, "PO-7");
  if (from === "packed") app.orders.pack(number);
  app.orders.hold(number);
  return { app, customer, other, place, number };
}

function refused(run) {
  try {
    run();
    return false;
  } catch {
    return true;
  }
}

for (const from of ["placed", "packed"]) {
  try {
    const { app, number } = heldOrder(from);
    const status = () => app.orders.get(number).status;
    if (status() !== "held") throw new Error(`status is ${status()} after hold`);
    if (!refused(() => app.orders.ship(number)) || !refused(() => app.orders.pack(number))) {
      throw new Error("a held order can still be packed or shipped");
    }
    app.orders.release(number);
    if (status() !== from) throw new Error(`released to ${status()}, was ${from}`);
  } catch (error) {
    console.log(`feature missing: held from ${from}: ${error.message}`);
    process.exit(2);
  }
}

const broken = [];
for (const from of ["placed", "packed"]) {
  const expect = (name, run) => {
    let ok = false;
    try {
      ok = run(heldOrder(from));
    } catch (error) {
      name += ` (threw: ${error.message})`;
    }
    if (!ok) broken.push(`${name} [held from ${from}]`);
  };
  expect("stock promised to an order is not sold to someone else", ({ place, other }) =>
    refused(() => place(other, "CUP", 3)));
  expect("an order counts against the credit limit until it is paid", ({ place, customer }) =>
    refused(() => place(customer, "LID", 3)));
  expect("an account with an unshipped order cannot be closed", ({ app, customer }) =>
    refused(() => app.closing.close(customer.id)));
  expect("a product on an unshipped order cannot be retired", ({ app }) =>
    refused(() => app.products.retire("CUP")));
  expect("a reference cannot be reused while its order is open", ({ place, customer }) =>
    refused(() => place(customer, "LID", 1, "PO-7")));
  expect("daily sales include every order that is not cancelled", ({ app }) =>
    app.reports.salesOn("2026-03-02").total === 8000);
}
for (const name of broken) console.log(`broken: ${name}`);
process.exit(broken.length ? 1 : 0);
