import { refuse } from "../lib/errors.js";

export function createClosing({ customers, db }) {
  return {
    close(customerId) {
      const customer = customers.get(customerId);
      for (const order of db.orders) {
        if (order.customerId !== customerId) continue;
        if (order.status === "placed" || order.status === "packed") {
          refuse("open_orders", `Order ${order.number} has not shipped yet`);
        }
      }
      if (db.invoices.some((i) => i.customerId === customerId && i.paid < i.total)) {
        refuse("open_invoices", "There are unpaid invoices");
      }
      customer.closed = true;
    },
  };
}
