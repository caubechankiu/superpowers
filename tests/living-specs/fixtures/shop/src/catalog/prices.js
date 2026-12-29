import { percent } from "../lib/money.js";

const TIERS = [
  { from: 100, off: 10 },
  { from: 50, off: 5 },
];

export function createPrices({ products }) {
  return {
    unitPrice(sku, quantity) {
      const { price } = products.get(sku);
      const tier = TIERS.find((t) => quantity >= t.from);
      return tier ? price - percent(price, tier.off) : price;
    },
  };
}
