# Delta: Auth

## MODIFIED Requirements

### Requirement: Session expiration
The system MUST expire a session after 30 minutes without activity, and 12 hours after login however active it is.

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

#### Scenario: Twelve-hour limit
- GIVEN a session in constant use
- WHEN 12 hours have passed since login
- THEN the session no longer resumes
- Test: `test/daily-login.test.js` "ends a busy session after 12 hours"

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

## BASELINE Requirements

### Requirement: Session limit
The system MUST keep at most 5 logins per account, dropping the oldest.

#### Scenario: Sixth login
- GIVEN an account with 5 logins
- WHEN it logs in again
- THEN the oldest login no longer resumes
- Test: `test/limit.test.js` "a sixth login drops the oldest"

### Requirement: Password change signs out everywhere
The system MUST end every login of an account when its password changes.

#### Scenario: Password changed
- GIVEN an account logged in on two devices
- WHEN its password changes
- THEN neither login resumes
