import { percent } from "../lib/money.js";

export const VAT = 21;

export function vatOn(cents) {
  return percent(cents, VAT);
}
