import { format } from "../lib/money.js";

export const orderPlaced = (order) => ({
  subject: `We have your order ${order.number}`,
  body: `Thank you. Your order comes to ${format(order.total)} before VAT.`,
});

export const orderShipped = (order) => ({
  subject: `Order ${order.number} is on its way`,
  body: `It is going to your ${order.shipTo} address.`,
});

export const orderCancelled = (order) => ({
  subject: `Order ${order.number} is cancelled`,
  body: "Nothing will be charged.",
});

export const lowStock = (product, left) => ({
  subject: `Low stock: ${product.sku}`,
  body: `${product.name}: ${left} left, reorder at ${product.reorderPoint}.`,
});
