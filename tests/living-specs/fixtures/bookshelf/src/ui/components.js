// Every page is built from these.
export function escape(text) {
  return String(text).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
}

export function page(title, body) {
  return `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>${escape(title)}</title><link rel="stylesheet" href="/theme.css"></head>
<body><h1>${escape(title)}</h1>${body}</body>
</html>`;
}

export function button(label) {
  return `<button class="button">${escape(label)}</button>`;
}

export function table(headers, rows) {
  const cells = (tag, values) => values.map((v) => `<${tag}>${escape(v)}</${tag}>`).join("");
  const body = rows.map((row) => `<tr>${cells("td", row)}</tr>`).join("");
  return `<table class="table"><thead><tr>${cells("th", headers)}</tr></thead><tbody>${body}</tbody></table>`;
}

export function emptyState(text) {
  return `<p class="empty">${escape(text)}</p>`;
}
