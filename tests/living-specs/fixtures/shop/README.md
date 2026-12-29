# shop

Order desk for the wholesale team: catalog, customers on account, orders,
stock, invoices, reports. Everything is in memory behind `createApp()`; the
real storage adapters live in the deployment repo.

    import { createApp } from "./src/app.js";
    const app = createApp();

Money is in cents. Run the tests with `npm test`.
