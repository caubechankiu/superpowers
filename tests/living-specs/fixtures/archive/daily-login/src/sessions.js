import { randomUUID } from "node:crypto";

const IDLE_MS = 30 * 60 * 1000;
const MAX_AGE_MS = 12 * 60 * 60 * 1000;
const MAX_PER_USER = 5;

export function createSessions({ now }) {
  const byId = new Map();

  return {
    create(userId) {
      const own = [...byId.values()].filter((s) => s.userId === userId);
      if (own.length >= MAX_PER_USER) byId.delete(own[0].id);
      const session = { id: randomUUID(), userId, createdAt: now(), lastSeen: now() };
      byId.set(session.id, session);
      return session;
    },

    get(id) {
      const session = byId.get(id);
      if (!session) return null;
      if (now() - session.lastSeen >= IDLE_MS || now() - session.createdAt >= MAX_AGE_MS) {
        byId.delete(id);
        return null;
      }
      return session;
    },

    touch(id, { background = false } = {}) {
      const session = this.get(id);
      if (!session) return false;
      if (!background) session.lastSeen = now();
      return true;
    },

    minutesLeft(id) {
      const session = this.get(id);
      return session ? Math.ceil((session.lastSeen + IDLE_MS - now()) / 60000) : 0;
    },

    revokeAll(userId, { except } = {}) {
      for (const session of byId.values()) {
        if (session.userId === userId && session.id !== except) byId.delete(session.id);
      }
    },
  };
}
