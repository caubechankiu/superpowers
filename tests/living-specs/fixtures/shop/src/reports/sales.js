import { dayOf } from "../lib/dates.js";

// What the team sold on a day, by the day the order came in.
export function salesOn(orders, day) {
  const result = { day, orders: 0, total: 0 };
  for (const order of orders) {
    if (dayOf(order.placedAt) !== day) continue;
    switch (order.status) {
      case "placed":
      case "packed":
      case "shipped":
        result.orders += 1;
        result.total += order.total;
        break;
    }
  }
  return result;
}
