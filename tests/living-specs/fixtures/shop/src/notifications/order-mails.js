import { orderCancelled, orderPlaced, orderShipped } from "./templates.js";

export function wireOrderMails({ events, customers, mailer }) {
  const mail = (template) => (order) => mailer.send(customers.get(order.customerId).email, template(order));
  events.on("order.placed", mail(orderPlaced));
  events.on("order.shipped", mail(orderShipped));
  events.on("order.cancelled", mail(orderCancelled));
}
