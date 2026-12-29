import { refuse } from "../lib/errors.js";
import { priceLines, totalOf } from "./lines.js";
import { createNumbers } from "./numbers.js";
import { validateRequest } from "./validation.js";

export function createOrders(app) {
  const { now, db, events } = app;
  const nextNumber = createNumbers();

  function move(number, from, to, stamp) {
    const order = api.get(number);
    if (!from.includes(order.status)) {
      refuse("wrong_status", `Order ${number} is ${order.status}`);
    }
    order.status = to;
    order[stamp] = now();
    events.emit(`order.${to}`, order);
    return order;
  }

  const api = {
    place({ customerId, reference = null, shipTo = "main", lines }) {
      validateRequest(app, { customerId, reference, lines });
      const priced = priceLines(app.prices, lines);
      app.availability.check(priced);
      app.credit.check(customerId, totalOf(priced));
      const order = {
        number: nextNumber(),
        customerId,
        reference,
        shipTo,
        lines: priced,
        total: totalOf(priced),
        status: "placed",
        placedAt: now(),
      };
      db.orders.push(order);
      events.emit("order.placed", order);
      return order;
    },
    get(number) {
      return db.orders.find((o) => o.number === number) ?? refuse("unknown_order", `No order ${number}`);
    },
    list({ status, customerId } = {}) {
      return db.orders.filter(
        (o) => (!status || o.status === status) && (!customerId || o.customerId === customerId),
      );
    },
    pack(number) {
      return move(number, ["placed"], "packed", "packedAt");
    },
    ship(number) {
      return move(number, ["packed"], "shipped", "shippedAt");
    },
    cancel(number) {
      return move(number, ["placed", "packed"], "cancelled", "cancelledAt");
    },
  };
  return api;
}
