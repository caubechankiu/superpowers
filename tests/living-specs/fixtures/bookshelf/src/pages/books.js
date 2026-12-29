import { button, emptyState, page, table } from "../ui/components.js";

export function booksPage({ books }) {
  const list = books.length
    ? table(["Title", "Author"], books.map((book) => [book.title, book.author]))
    : emptyState("No books yet.");
  return page("Books", `${list}<p>${button("Add a book")}</p>`);
}
