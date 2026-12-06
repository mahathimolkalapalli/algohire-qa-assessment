# QA Engineer Take-Home Assessment — Shady Meadows B&B & Restful-Booker

**Candidate:** Mahathi Molkalapalli  

## Scope & Target Systems
- **Web Application (Parts 1–3, 6–7):** `https://automationintesting.online` (Public booking site & `/admin` portal)
- **REST API (Parts 4, 6):** `https://restful-booker.herokuapp.com`
- **Database Audit (Parts 5–6):** PostgreSQL 19.0 (`algohire_qa` via pgAdmin 4, using reference timestamp `2026-03-01 00:00`)

## Test Environment
- **OS & Device:** Windows 11 Laptop (x64)
- **Browsers:** Google Chrome & Microsoft Edge (with Chrome DevTools Network/Console inspection)
- **Tools:** Postman, Newman CLI, PostgreSQL 19.0 / pgAdmin 4, VS Code, Git
- **Test Window:** December 5, 2026 (10:20 AM – 11:50 PM IST)

## Repository Index
- `report/report.pdf` — Complete 7-part QA Assessment Report (Product Brief, 3 Exploratory Sessions, API & Docs-vs-Reality Analysis, 11 Bug Reports, and Test Strategy)
- `test-cases/test-cases.xlsx` — 35 structured test cases across UI, UX, Functional, Negative/Edge, Integration, and Non-Functional layers (with 8 priority automation candidates marked)
- `api/collection.json` — Postman collection (15 requests including a 7-step chained CRUD flow with assertions; all tokens blanked)
- `sql/queries.sql` — PostgreSQL verification queries, 15 data audit findings, and API cross-checks with one-line explanations
- `evidence/` — Timestamped screenshots, DevTools payloads/responses, Postman Runner results, and pgAdmin query outputs mapped to bug IDs
- `automation/` — Newman CLI automation setup and README for running core API flows with environment variables

## Walkthrough Video (≤ 3 Minutes)
- **Video Link:** https://drive.google.com/file/d/1bnYWnVQrT_O4C-aRXIc0RC-iQvedImGL/view?usp=sharing
## AI Tools Disclosure
I used Google Gemini as a productivity assistant to organize report structure, verify SQL syntax, and refine Postman test assertions. Every exploratory session, bug reproduction, DevTools trace, API request/response, and SQL query output in this repository was executed and independently verified by me on my local environment.cd automation