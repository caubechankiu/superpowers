export function createAuth({ users, sessions }) {
  return {
    login(name, password) {
      const user = users.find(name);
      if (!user || user.disabled || user.password !== password) return null;
      const session = sessions.create(user.id);
      return { sessionId: session.id, userId: user.id };
    },

    resume(sessionId) {
      const session = sessions.get(sessionId);
      if (!session) return null;
      const user = users.get(session.userId);
      if (!user || user.disabled) return null;
      sessions.touch(sessionId);
      return { id: user.id, name: user.name };
    },
  };
}
