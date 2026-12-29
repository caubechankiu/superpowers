import { backlog } from "./backlog.js";
import { salesOn } from "./sales.js";
import { topProducts } from "./top-products.js";

export function createReports({ db }) {
  return {
    salesOn: (day) => salesOn(db.orders, day),
    backlog: () => backlog(db.orders),
    topProducts: (count) => topProducts(db.orders, count),
  };
}
