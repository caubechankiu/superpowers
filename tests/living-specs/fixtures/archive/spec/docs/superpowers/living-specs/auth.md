# Auth

## Purpose
Login and session handling for the staff portal.

## Requirements

### Requirement: Password login
The system MUST start a session only for the right password.

#### Scenario: Right and wrong password
- GIVEN an account
- WHEN someone logs in with the right password
- THEN a session starts
- AND a wrong password or unknown name starts none
- Test: `test/sessions.test.js` "logs in with the right password only"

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
