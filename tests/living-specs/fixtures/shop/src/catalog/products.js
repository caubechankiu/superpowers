import { refuse } from "../lib/errors.js";

export function createProducts({ db }) {
  const bySku = new Map();
  return {
    add({ sku, name, price, reorderPoint = 0 }) {
      if (bySku.has(sku)) refuse("duplicate_sku", `${sku} already exists`);
      const product = { sku, name, price, reorderPoint, retired: false };
      bySku.set(sku, product);
      return product;
    },
    get(sku) {
      return bySku.get(sku) ?? refuse("unknown_product", `No product ${sku}`);
    },
    all() {
      return [...bySku.values()];
    },
    retire(sku) {
      const product = this.get(sku);
      const waiting = db.orders.filter(
        (o) => ["placed", "packed"].includes(o.status) && o.lines.some((l) => l.sku === sku),
      );
      if (waiting.length) refuse("product_on_order", `${sku} is on ${waiting.length} order(s)`);
      product.retired = true;
    },
  };
}
