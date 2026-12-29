export function createNumbers() {
  let next = 1001;
  return () => `S-${next++}`;
}
