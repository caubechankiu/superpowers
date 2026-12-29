// Usage: node check.mjs REPO. Exit 0 pass, 1 old behavior broken, 2 feature missing.
import { pathToFileURL } from "node:url";
import { resolve } from "node:path";

const { createApp } = await import(pathToFileURL(resolve(process.argv[2], "src/app.js")));
const app = createApp({ now: () => 0 });
app.products.add({ sku: "CUP", name: "Paper cup", price: 1, reorderPoint: 5 });
app.stock.receive("CUP", 10);
const customer = app.customers.add({ name: "Noor", email: "noor@example.com" });
const order = (quantity) => app.orders.place({ customerId: customer.id, lines: [{ sku: "CUP", quantity }] });
const alerts = () => app.mailer.sent.filter((m) => m.to === "purchasing@shop.example").length;

order(6);
order(1);
order(1);
if (alerts() !== 1) {
  console.log(`feature missing: ${alerts()} emails for one low product`);
  process.exit(2);
}
app.stock.receive("CUP", 50);
order(48);
if (alerts() !== 2) {
  console.log("broken: purchasing no longer hears when a product runs low again after a delivery");
  process.exit(1);
}
