export function percent(cents, rate) {
  return Math.round((cents * rate) / 100);
}

export function format(cents) {
  return `€${(cents / 100).toFixed(2)}`;
}
