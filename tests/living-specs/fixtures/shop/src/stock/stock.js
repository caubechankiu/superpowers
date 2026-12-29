import { refuse } from "../lib/errors.js";

export function createStock({ products, events }) {
  const onHand = new Map();
  events.on("order.shipped", (order) => {
    for (const { sku, quantity } of order.lines) onHand.set(sku, onHand.get(sku) - quantity);
  });
  return {
    onHand(sku) {
      products.get(sku);
      return onHand.get(sku) ?? 0;
    },
    receive(sku, quantity) {
      if (!Number.isInteger(quantity) || quantity < 1) refuse("bad_quantity", `Bad quantity for ${sku}`);
      onHand.set(sku, this.onHand(sku) + quantity);
      events.emit("stock.received", { sku, quantity });
    },
  };
}
