# Stock

## Purpose
What is in the warehouse, what can still be sold, and when to buy more.

## Requirements

### Requirement: Promised stock
Goods on an unshipped order MUST NOT be sold to anyone else.

#### Scenario: Last items promised
- GIVEN 10 cups in stock and 8 of them on an unshipped order
- WHEN someone orders 3
- THEN the order is refused

### Requirement: Shipping reduces stock
Shipping an order MUST take its goods out of stock.

#### Scenario: Shipped order
- GIVEN 20 cups in stock
- WHEN an order for 4 ships
- THEN 16 are left
- Test: `test/stock.test.js` "shipping takes the goods out of stock"

### Requirement: Low-stock email
Purchasing MUST get an email when an order leaves less of a product than its reorder point.

#### Scenario: Runs low again
- GIVEN a product that ran low and was delivered
- WHEN it runs low again
- THEN purchasing gets another email
- Test: `test/stock.test.js` "purchasing hears again when a product runs low after a delivery"

### Requirement: Retiring a product
A product on an unshipped order MUST NOT be retired.

#### Scenario: Still on order
- GIVEN a product on an unshipped order
- WHEN someone retires it
- THEN it is refused
