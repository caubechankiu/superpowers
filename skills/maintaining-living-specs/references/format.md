# Living Spec Format

## The spec

One file per domain, named for the domain (`auth.md`, `billing.md`).

```markdown
# Auth

## Purpose
Logging in and managing sessions.

## Requirements

### Requirement: Session expiration
The system MUST expire a session after 30 minutes of inactivity.

#### Scenario: Idle timeout
- GIVEN a logged-in session
- WHEN 30 minutes pass with no activity
- THEN the session is invalidated
- Test: `tests/auth/session.test.ts` "expires after 30m idle"
```

- A requirement is one behavior someone outside the code can observe, in one
  or two sentences with MUST, SHOULD, or MAY. If the code could be rewritten
  without anyone noticing, what changed doesn't belong here.
- Every requirement has at least one scenario, concrete enough to test.
- `Test:` names the file and test that prove the scenario. It is the only
  line that points into the code. Leave it out while no test exists.
- Requirement names are unique within a domain: they are how deltas find
  their target.

## The delta

Same requirement format, sorted into up to four sections. Leave out the ones
you don't need.

| Section | Holds |
|---------|-------|
| `## ADDED Requirements` | New behavior |
| `## MODIFIED Requirements` | The whole requirement as it will be, then `Before:` |
| `## REMOVED Requirements` | The name, the reason, then `Before:` |
| `## BASELINE Requirements` | Existing behavior this change keeps, written down for the first time |

`Before:` is a fenced block with the requirement in force when you designed
the change, word for word, scenarios included. If no spec described it,
write what the code does today; don't repeat it under BASELINE.

A MODIFIED requirement restates every scenario that still holds. One you
leave out is one you are removing.

To rename a requirement, REMOVE the old name and ADD the new one.

````markdown
# Delta: Auth

## ADDED Requirements

### Requirement: Remembered login
A login with "remember me" MUST last 30 days without activity.

#### Scenario: Returning after a week
- GIVEN a login with "remember me"
- WHEN the person returns after 7 days
- THEN they are still logged in
- Test: `tests/auth/remember.test.ts` "survives a week idle"

## MODIFIED Requirements

### Requirement: Session expiration
The system MUST expire a session after 30 minutes of inactivity, unless it is a remembered login.

#### Scenario: Idle timeout
- GIVEN a logged-in session without "remember me"
- WHEN 30 minutes pass with no activity
- THEN the session is invalidated
- Test: `tests/auth/session.test.ts` "expires after 30m idle"

Before:
```markdown
### Requirement: Session expiration
The system MUST expire a session after 30 minutes of inactivity.

#### Scenario: Idle timeout
- GIVEN a logged-in session
- WHEN 30 minutes pass with no activity
- THEN the session is invalidated
- Test: `tests/auth/session.test.ts` "expires after 30m idle"
```

## REMOVED Requirements

### Requirement: Login by email link
Reason: replaced by remembered logins.

Before:
```markdown
### Requirement: Login by email link
The system MUST let a person log in from a link sent to their email.

#### Scenario: Link opened
- GIVEN a link sent less than 15 minutes ago
- WHEN the person opens it
- THEN they are logged in
- Test: `tests/auth/link.test.ts` "logs in from a fresh link"
```

## BASELINE Requirements

### Requirement: Password change signs out everywhere
The system MUST end every session of an account when its password changes.

#### Scenario: Password changed
- GIVEN an account logged in on two devices
- WHEN its password changes
- THEN both sessions are invalidated
- Test: `tests/auth/password.test.ts` "ends all sessions"
````
