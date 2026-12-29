import { dayOf } from "../lib/dates.js";

export function createAccountingExport({ db }) {
  return {
    csv(day) {
      const rows = db.invoices
        .filter((i) => dayOf(i.issuedAt) === day)
        .map((i) => [i.number, i.customerId, i.net, i.vat, i.total].join(";"));
      return ["number;customer;net;vat;total", ...rows].join("\n");
    },
  };
}
