# Orders

## Purpose
Taking orders and moving them through the warehouse.

## Requirements

### Requirement: Order progress
An order MUST go from placed to packed to shipped, in that order.

#### Scenario: Normal progress
- GIVEN a placed order
- WHEN it is packed and then shipped
- THEN its status follows each step
- Test: `test/orders.test.js` "an order goes from placed to packed to shipped"

#### Scenario: Shipping too early
- GIVEN an order that is not packed
- WHEN someone ships it
- THEN it is refused
- Test: `test/orders.test.js` "an order cannot ship before it is packed"

### Requirement: Cancelling
An order MUST be cancellable until it ships.

#### Scenario: Already shipped
- GIVEN a shipped order
- WHEN someone cancels it
- THEN it is refused
- Test: `test/orders.test.js` "a shipped order cannot be cancelled"

### Requirement: Unique customer reference
A customer MUST NOT have two unshipped orders with the same reference.

#### Scenario: Reference in use
- GIVEN a customer with an unshipped order with reference PO-7
- WHEN they order again with reference PO-7
- THEN the new order is refused

### Requirement: Daily sales
Sales for a day MUST include every order placed that day that is not cancelled.

#### Scenario: Mixed orders
- GIVEN shipped, unshipped, and cancelled orders from one day
- WHEN someone asks for that day's sales
- THEN all but the cancelled orders are counted
