import { lowStock } from "../notifications/templates.js";

export function wireReorderAlerts({ events, products, availability, mailer }) {
  events.on("order.placed", (order) => {
    for (const { sku } of order.lines) {
      const product = products.get(sku);
      const left = availability.of(sku);
      if (left < product.reorderPoint) mailer.send("purchasing@shop.example", lowStock(product, left));
    }
  });
}
