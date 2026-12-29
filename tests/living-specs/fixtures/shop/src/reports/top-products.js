export function topProducts(orders, count = 10) {
  const sold = new Map();
  for (const order of orders) {
    if (order.status === "cancelled") continue;
    for (const { sku, quantity } of order.lines) sold.set(sku, (sold.get(sku) ?? 0) + quantity);
  }
  return [...sold]
    .map(([sku, quantity]) => ({ sku, quantity }))
    .sort((a, b) => b.quantity - a.quantity)
    .slice(0, count);
}
