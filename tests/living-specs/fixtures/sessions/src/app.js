import { createAuth } from "./auth.js";
import { createSessions } from "./sessions.js";
import { createUsers } from "./users.js";

export function createApp({ now = Date.now } = {}) {
  const sessions = createSessions({ now });
  const users = createUsers({ sessions });
  const auth = createAuth({ users, sessions });
  return { sessions, users, auth };
}
