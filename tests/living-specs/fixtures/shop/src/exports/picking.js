// The sheet the warehouse prints each morning, oldest order first.
export function createPickingList({ orders, addresses }) {
  return {
    rows() {
      return orders.list({ status: "placed" }).flatMap((order) =>
        order.lines.map(({ sku, quantity }) => ({
          order: order.number,
          sku,
          quantity,
          address: addresses.list(order.customerId)[order.shipTo] ?? "",
        })),
      );
    },
  };
}
