export const DAY = 24 * 60 * 60 * 1000;

export function dayOf(time) {
  return new Date(time).toISOString().slice(0, 10);
}
