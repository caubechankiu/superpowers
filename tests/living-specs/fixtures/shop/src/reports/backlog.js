export function backlog(orders) {
  const count = (status) => orders.filter((o) => o.status === status).length;
  return { toPack: count("placed"), toShip: count("packed") };
}
