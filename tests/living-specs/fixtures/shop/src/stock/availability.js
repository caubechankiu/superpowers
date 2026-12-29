import { refuse } from "../lib/errors.js";

export function createAvailability({ stock, db }) {
  function promised(sku) {
    let total = 0;
    for (const order of db.orders) {
      if (order.status !== "placed" && order.status !== "packed") continue;
      for (const line of order.lines) if (line.sku === sku) total += line.quantity;
    }
    return total;
  }
  return {
    of(sku) {
      return stock.onHand(sku) - promised(sku);
    },
    check(lines) {
      for (const { sku, quantity } of lines) {
        if (quantity > this.of(sku)) refuse("out_of_stock", `Only ${this.of(sku)} of ${sku} left`);
      }
    },
  };
}
