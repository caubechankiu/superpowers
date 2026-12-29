export function customerRoutes({ customers, addresses, credit, closing }) {
  return [
    ["GET", /^\/customers\/([^/]+)$/, ([id]) => ({ ...customers.get(id), creditUsed: credit.used(id) })],
    ["GET", /^\/customers\/([^/]+)\/addresses$/, ([id]) => addresses.list(id)],
    ["DELETE", /^\/customers\/([^/]+)\/addresses\/([^/]+)$/, ([id, label]) => addresses.remove(id, label)],
    ["POST", /^\/customers\/([^/]+)\/close$/, ([id]) => closing.close(id)],
  ];
}
