import { refuse } from "../lib/errors.js";

export function createCustomers() {
  const byId = new Map();
  let next = 1;
  return {
    add({ name, email, creditLimit = 100000 }) {
      const customer = { id: `C${next++}`, name, email, creditLimit, closed: false };
      byId.set(customer.id, customer);
      return customer;
    },
    get(id) {
      return byId.get(id) ?? refuse("unknown_customer", `No customer ${id}`);
    },
    all() {
      return [...byId.values()];
    },
  };
}
