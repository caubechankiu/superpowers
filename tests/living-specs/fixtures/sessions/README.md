# sessions

Login and session handling for the staff portal. No dependencies.

    import { createApp } from "./src/app.js";
    const app = createApp();
    app.users.add("ana", "secret");
    const { sessionId } = app.auth.login("ana", "secret");
    app.auth.resume(sessionId);

Run the tests with `npm test`.
