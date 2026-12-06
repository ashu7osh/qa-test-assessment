# QA Engineer Take-Home Assessment

**Candidate:** Ashutosh Jatav  
**Company:** Algohire Technologies  
**Role:** QA Engineer

## Project Overview

This assessment evaluates the quality of a hotel booking platform through exploratory testing, test case design, API testing, SQL data verification, defect reporting and test strategy development.

## Testing Scope

- Public website and admin functionality
- Functional, UI, UX and negative testing
- REST API validation and authentication
- UI/API integration testing
- Database integrity and payment verification
- Risk-based test strategy

## Testing Environment

| Component | Details |
|---|---|
| Website | https://automationintesting.online/ |
| REST API | https://restful-booker.herokuapp.com |
| Browser | Google Chrome 158.0.8127.88 |
| Operating System | Windows 10 |
| Device | Laptop |
| API Testing | Postman |
| Database | PostgreSQL – DB Fiddle |
| Test Data | Synthetic data |
| Environment | Public shared testing environment |

## Deliverables

| Deliverable | Location |
|---|---|
| Assessment Report | [report.pdf](report/report.pdf) |
| Test Cases | [test-cases.xlsx](test-cases/test-cases.xlsx) |
| Postman Collection | [collection.json](api/collection.json) |
| SQL Queries and Data Audit | [queries.sql](sql/queries.sql) |
| UI Evidence | [evidence/ui](evidence/ui/) |
| API Evidence | [evidence/api](evidence/api/) |
| Documentation Evidence | [evidence/docs](evidence/docs/) |
| SQL Evidence | [evidence/sql](evidence/sql/) |

## Assessment Summary

| Activity | Count |
|---|---:|
| Exploratory testing sessions | 3 |
| Test cases designed | 35 |
| Standalone API requests | 19 |
| Website API comparison requests | 5 |
| Chained API workflow requests | 8 |
| Mandatory SQL queries | 4 |
| Data audit queries | 17 |
| Documented findings | 10 |

## How to Run

### API Testing

1. Import `api/collection.json` into Postman.
2. Configure the required collection variables and authentication credentials.
3. Run the Booking Lifecycle folder in sequence.
4. Execute negative, edge and permission scenarios individually.
5. Review assertion results and response details.

### SQL Verification

1. Open DB Fiddle and select PostgreSQL.
2. Load the original schema and dataset supplied in the assessment.
3. Execute the queries from `sql/queries.sql`.
4. Compare the results with the SQL evidence.

## Testing Limitations

The website and API are shared demonstration environments where records may reset or change. The supplied SQL dataset is independent of both applications. Findings requiring business rule clarification or further verification are identified in the report.

## Walkthrough Video

Video link: [Add video link here]

## AI Tool Usage

ChatGPT was used to assist with test case design, SQL query preparation, assertion guidance and report organisation.
Testing was performed using Chrome, Postman and DB Fiddle.
AI-assisted outputs were checked against observed responses and query results before inclusion.