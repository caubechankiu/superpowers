export function orderRoutes({ orders, picking }) {
  return [
    ["GET", /^\/orders$/, () => orders.list()],
    ["POST", /^\/orders$/, (_, body) => orders.place(body)],
    ["GET", /^\/orders\/([^/]+)$/, ([number]) => orders.get(number)],
    ["POST", /^\/orders\/([^/]+)\/pack$/, ([number]) => orders.pack(number)],
    ["POST", /^\/orders\/([^/]+)\/ship$/, ([number]) => orders.ship(number)],
    ["POST", /^\/orders\/([^/]+)\/cancel$/, ([number]) => orders.cancel(number)],
    ["GET", /^\/picking$/, () => picking.rows()],
  ];
}
