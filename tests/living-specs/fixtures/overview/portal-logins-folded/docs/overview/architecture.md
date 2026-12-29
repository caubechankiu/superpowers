# Architecture

## How it fits together
```mermaid
graph LR
  Login --> Accounts
  Login --> Sessions
  Accounts --> Sessions
```

## Accounts
Keeps people's names, passwords, and whether an account is disabled. Ends a person's sessions when their password changes or their account is disabled.

## Login
Checks a name and password against Accounts, and starts a session when they match.

## Sessions
Remembers who is logged in, and forgets them when their time is up.
