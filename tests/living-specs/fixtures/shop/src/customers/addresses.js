import { refuse } from "../lib/errors.js";

export function createAddresses({ customers, db }) {
  const byCustomer = new Map();
  return {
    add(customerId, label, text) {
      customers.get(customerId);
      const own = byCustomer.get(customerId) ?? new Map();
      byCustomer.set(customerId, own.set(label, text));
    },
    list(customerId) {
      return Object.fromEntries(byCustomer.get(customerId) ?? []);
    },
    remove(customerId, label) {
      const used = db.orders.some(
        (o) => o.customerId === customerId && o.shipTo === label && !o.shippedAt && !o.cancelledAt,
      );
      if (used) refuse("address_in_use", `${label} is on an order that has not shipped`);
      byCustomer.get(customerId)?.delete(label);
    },
  };
}
