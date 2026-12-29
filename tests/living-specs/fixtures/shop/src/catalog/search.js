export function createSearch({ products }) {
  return {
    find(text) {
      const words = text.toLowerCase().split(/\s+/).filter(Boolean);
      return products
        .all()
        .filter((p) => !p.retired)
        .filter((p) => words.every((w) => `${p.sku} ${p.name}`.toLowerCase().includes(w)));
    },
  };
}
