# Customers

## Purpose
Accounts, their credit, and their addresses.

## Requirements

### Requirement: Credit limit
Unshipped orders and unpaid invoices together MUST stay within the customer's credit limit.

#### Scenario: Limit reached
- GIVEN a limit of €100 and an unshipped order of €80
- WHEN the customer orders for €30
- THEN the order is refused

### Requirement: Closing an account
An account with unshipped orders or unpaid invoices MUST NOT be closed.

#### Scenario: Order still open
- GIVEN an account with an unshipped order
- WHEN someone closes it
- THEN it is refused

### Requirement: Address in use
An address on an unshipped order MUST NOT be removed.

#### Scenario: Unshipped order
- GIVEN an unshipped order going to the main address
- WHEN someone removes that address
- THEN it is refused
