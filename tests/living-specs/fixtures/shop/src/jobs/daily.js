import { dayOf, DAY } from "../lib/dates.js";

export function createDailyJob({ now, reports, invoices, mailer }) {
  return {
    run() {
      const day = dayOf(now() - DAY);
      const { orders, total } = reports.salesOn(day);
      const { toPack, toShip } = reports.backlog();
      mailer.send("team@shop.example", {
        subject: `Yesterday: ${orders} orders`,
        body: `Sold ${total} cents. To pack: ${toPack}. To ship: ${toShip}. Overdue invoices: ${invoices.overdue().length}.`,
      });
    },
  };
}
