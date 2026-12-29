# Overview: Portal logins
Base: @BASE@

## README.md

### What this is
Decides who may use the staff portal, and for how long.

### Where to start
Read [Architecture](architecture.md) first, then [Features](features.md).
Work that is merged but not described here yet is under `changes/` in
[living specs](../superpowers/living-specs/).

## architecture.md

### How it fits together
```mermaid
graph LR
  Login --> Accounts
  Login --> Sessions
  Accounts --> Sessions
```

### Accounts
Keeps people's names, passwords, and whether an account is disabled. Ends a person's sessions when their password changes or their account is disabled. Disabled accounts are refused in `src/auth.js`.

### Login
Checks a name and password against Accounts, and starts a session when they match.

### Sessions
Remembers who is logged in, and forgets them when their time is up.

## features.md

### Login
Lets staff in with a name and password. Depends on Sessions, because a login lasts as long as its session.

### Sessions
Keeps people logged in while they work, and logs them out when they stop.

## decisions/sessions-in-memory.md

### Sessions are kept in memory

#### Context
The portal runs as a single process, and a login lasts half an hour without activity.

#### Decision
Sessions live in the memory of that process.

#### Alternatives
A database would keep people logged in across a restart, but it is one more thing to run.

#### Consequences
A restart logs everyone out. Running a second process needs a new decision.
