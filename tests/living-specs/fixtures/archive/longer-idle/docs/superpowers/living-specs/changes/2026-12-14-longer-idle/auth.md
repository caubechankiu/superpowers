# Delta: Auth

## MODIFIED Requirements

### Requirement: Session expiration
The system MUST expire a session after 60 minutes without activity.

#### Scenario: Idle timeout
- GIVEN a logged-in session
- WHEN 60 minutes pass with no activity
- THEN the session no longer resumes
- Test: `test/sessions.test.js` "expires a session after 60 minutes idle"

#### Scenario: Background polling
- GIVEN a logged-in session
- WHEN only background requests arrive
- THEN they do not extend the session
- Test: `test/sessions.test.js` "background polling does not extend the session"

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
