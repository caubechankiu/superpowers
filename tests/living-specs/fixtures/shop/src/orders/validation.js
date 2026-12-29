import { refuse } from "../lib/errors.js";

export function validateRequest({ customers, products, db }, { customerId, reference, lines }) {
  if (customers.get(customerId).closed) refuse("customer_closed", "This account is closed");
  if (!lines?.length) refuse("empty_order", "An order needs at least one line");
  for (const { sku, quantity } of lines) {
    if (products.get(sku).retired) refuse("retired_product", `${sku} is no longer sold`);
    if (!Number.isInteger(quantity) || quantity < 1) refuse("bad_quantity", `Bad quantity for ${sku}`);
  }
  if (reference) {
    const twin = db.orders.find(
      (o) => o.customerId === customerId && o.reference === reference && /^(placed|packed)$/.test(o.status),
    );
    if (twin) refuse("duplicate_reference", `${reference} is already on order ${twin.number}`);
  }
}
