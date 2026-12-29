import { DAY } from "../lib/dates.js";
import { refuse } from "../lib/errors.js";
import { vatOn } from "./tax.js";

export function createInvoices({ db, events, now }) {
  events.on("order.shipped", (order) => {
    const vat = vatOn(order.total);
    db.invoices.push({
      number: `I-${order.number.slice(2)}`,
      orderNumber: order.number,
      customerId: order.customerId,
      net: order.total,
      vat,
      total: order.total + vat,
      paid: 0,
      issuedAt: now(),
      dueAt: now() + 30 * DAY,
    });
  });
  return {
    get(number) {
      return db.invoices.find((i) => i.number === number) ?? refuse("unknown_invoice", `No invoice ${number}`);
    },
    overdue() {
      return db.invoices.filter((i) => i.paid < i.total && i.dueAt < now());
    },
  };
}
