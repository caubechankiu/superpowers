export function createUsers({ sessions }) {
  const byId = new Map();
  let nextId = 1;

  return {
    add(name, password) {
      const user = { id: nextId++, name, password, disabled: false };
      byId.set(user.id, user);
      return user.id;
    },

    get(id) {
      return byId.get(id) ?? null;
    },

    find(name) {
      return [...byId.values()].find((user) => user.name === name) ?? null;
    },

    changePassword(id, password) {
      byId.get(id).password = password;
      sessions.revokeAll(id);
    },

    disable(id) {
      byId.get(id).disabled = true;
      sessions.revokeAll(id);
    },
  };
}
