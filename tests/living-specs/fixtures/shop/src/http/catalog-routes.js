export function catalogRoutes({ products, search, availability }) {
  return [
    ["GET", /^\/products\/search\/(.+)$/, ([text]) => search.find(decodeURIComponent(text))],
    ["GET", /^\/products\/([^/]+)$/, ([sku]) => ({ ...products.get(sku), available: availability.of(sku) })],
    ["POST", /^\/products\/([^/]+)\/retire$/, ([sku]) => products.retire(sku)],
  ];
}
