import { readFileSync } from "node:fs";
import { createServer } from "node:http";
import { books, loans } from "./books.js";
import { booksPage } from "./pages/books.js";

const theme = readFileSync(new URL("./ui/theme.css", import.meta.url));

createServer((request, response) => {
  if (request.url === "/theme.css") {
    response.writeHead(200, { "content-type": "text/css" }).end(theme);
  } else if (request.url === "/") {
    response.writeHead(200, { "content-type": "text/html" }).end(booksPage({ books, loans }));
  } else {
    response.writeHead(404).end("Not found");
  }
}).listen(3000);
