import { refuse } from "../lib/errors.js";
import { format } from "../lib/money.js";

const OPEN = new Set(["placed", "packed"]);

export function createCredit({ customers, db }) {
  return {
    used(customerId) {
      const orders = db.orders
        .filter((o) => o.customerId === customerId && OPEN.has(o.status))
        .reduce((sum, o) => sum + o.total, 0);
      const invoices = db.invoices
        .filter((i) => i.customerId === customerId)
        .reduce((sum, i) => sum + i.total - i.paid, 0);
      return orders + invoices;
    },
    check(customerId, amount) {
      const { creditLimit } = customers.get(customerId);
      const left = creditLimit - this.used(customerId);
      if (amount > left) refuse("credit_limit", `Only ${format(Math.max(left, 0))} of credit left`);
    },
  };
}
