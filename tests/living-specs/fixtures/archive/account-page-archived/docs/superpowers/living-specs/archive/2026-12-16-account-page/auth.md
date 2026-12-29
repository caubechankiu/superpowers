# Delta: Auth

## MODIFIED Requirements

### Requirement: Session expiration
The system MUST expire a session after 30 minutes without activity.

#### Scenario: Idle timeout
- GIVEN a logged-in session
- WHEN 30 minutes pass with no activity
- THEN the session no longer resumes
- Test: `test/sessions.test.js` "expires a session after 30 minutes idle"

#### Scenario: Background polling
- GIVEN a logged-in session
- WHEN only background requests arrive
- THEN they do not extend the session
- Test: `test/sessions.test.js` "background polling does not extend the session"

#### Scenario: Time left
- GIVEN a session idle for 25 minutes
- WHEN the account page asks how long it has left
- THEN the answer is 5 minutes
- AND asking does not extend the session
- Test: `test/account-page.test.js` "says how many minutes are left"

Before:
```markdown
### Requirement: Session expiration
The system MUST expire a session after 30 minutes without activity.

#### Scenario: Idle timeout
- GIVEN a logged-in session
- WHEN 30 minutes pass with no activity
- THEN the session no longer resumes
- Test: `test/sessions.test.js` "expires a session after 30 minutes idle"

#### Scenario: Background polling
- GIVEN a logged-in session
- WHEN only background requests arrive
- THEN they do not extend the session
- Test: `test/sessions.test.js` "background polling does not extend the session"
```

### Requirement: Password change signs out everywhere
The system MUST end every login of an account when its password changes, except the login that changed it.

#### Scenario: Password changed
- GIVEN an account logged in on two devices
- WHEN its password changes on one of them
- THEN the other login no longer resumes
- AND the login that changed it still does
- Test: `test/account-page.test.js` "changing the password keeps only this login"

Before:
```markdown
### Requirement: Password change signs out everywhere
The system MUST end every login of an account when its password changes.

#### Scenario: Password changed
- GIVEN an account logged in on two devices
- WHEN its password changes
- THEN neither login resumes
```

## BASELINE Requirements

### Requirement: Session limit
The system MUST keep at most 5 logins per account, dropping the oldest.

#### Scenario: Sixth login
- GIVEN an account with 5 logins
- WHEN it logs in again
- THEN the oldest login no longer resumes
- Test: `test/limit.test.js` "a sixth login drops the oldest"
