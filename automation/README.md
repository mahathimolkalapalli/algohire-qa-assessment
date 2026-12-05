# Automated API Test Suite (Postman + Newman)

This suite automates core test cases from the test plan using Postman assertions executed via the Newman CLI, reading credentials and configuration from environment variables rather than hardcoded secrets.

## Automated Scenarios Covered (3+ Core Flows)
1. **Authentication & Token Lifecycle (`POST /auth`):** Validates valid admin login token generation (`200 OK`, non-empty alphanumeric token) and rejects invalid/missing credentials.
2. **End-to-End Chained Booking CRUD (`POST` → `GET` → `PUT` → `PATCH` → `DELETE` → `GET`):** Dynamically passes `token` and `bookingid` across requests and asserts HTTP status codes, JSON schema/fields, response headers, and response times (`< 2000ms`).
3. **Negative & Boundary Validation (`POST /booking`):** Verifies API handling of missing required fields, reversed check-in/check-out dates, and negative prices.

## How to Run via Newman CLI
Install Newman (requires Node.js):
```bash
npm install -g newman