import { refuse } from "../lib/errors.js";

export function createPayments({ invoices, events }) {
  return {
    record(invoiceNumber, amount) {
      const invoice = invoices.get(invoiceNumber);
      if (amount > invoice.total - invoice.paid) refuse("overpaid", "That is more than what is due");
      invoice.paid += amount;
      if (invoice.paid === invoice.total) events.emit("invoice.paid", invoice);
      return invoice;
    },
  };
}
