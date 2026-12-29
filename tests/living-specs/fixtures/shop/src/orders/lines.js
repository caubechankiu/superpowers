export function priceLines(prices, lines) {
  return lines.map(({ sku, quantity }) => {
    const unitPrice = prices.unitPrice(sku, quantity);
    return { sku, quantity, unitPrice, total: unitPrice * quantity };
  });
}

export function totalOf(lines) {
  return lines.reduce((sum, line) => sum + line.total, 0);
}
