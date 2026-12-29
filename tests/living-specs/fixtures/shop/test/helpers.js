import { createApp } from "../src/app.js";

export function shop() {
  let time = Date.UTC(2026, 2, 2, 9);
  const app = createApp({ now: () => time });
  app.products.add({ sku: "CUP", name: "Paper cup", price: 1000, reorderPoint: 5 });
  app.products.add({ sku: "LID", name: "Cup lid", price: 500 });
  app.stock.receive("CUP", 20);
  app.stock.receive("LID", 200);
  const customer = app.customers.add({ name: "Café Noor", email: "noor@example.com" });
  app.addresses.add(customer.id, "main", "Kade 1");
  const order = (sku, quantity, more = {}) =>
    app.orders.place({ customerId: customer.id, lines: [{ sku, quantity }], ...more });
  return { app, customer, order, advance: (ms) => (time += ms) };
}
