import assert from "node:assert/strict";
import { test } from "node:test";
import { booksPage } from "../src/pages/books.js";

test("lists each book with its author", () => {
  const html = booksPage({ books: [{ id: 1, title: "Invisible Cities", author: "Italo Calvino" }] });
  assert.match(html, /<td>Invisible Cities<\/td><td>Italo Calvino<\/td>/);
});

test("says so when there are no books", () => {
  assert.match(booksPage({ books: [] }), /No books yet\./);
});
