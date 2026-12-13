# Workday Integration & Reconciliation Toolkit

A clean, production-style reference repository demonstrating core **Workday Integration Engineering** patterns using synthetic HR data:

- **Workday XML -> Vendor CSV (XSLT):** Filters active workers, handles missing optional fields safely with XPath, and formats enterprise HR feeds (Document Transformation / Workday Studio pattern).
- **Workday XML -> Downstream REST JSON (XSLT):** Converts SOAP/XML `Get_Workers` payloads into clean JSON for downstream identity, payroll, or benefits APIs.
- **SQL Cross-System Reconciliation:** Verifies staging vs. target row counts, blocks duplicate loads using Reference IDs (idempotency), and flags cost-center/status deltas before batch commit.
- **Local Verification Runner:** Python script to execute transformations and inspect outputs locally without requiring a live Workday tenant.

> *All sample employee records in this repository are 100% synthetic and anonymized.*

## Repository Structure

```text
workday-integration-toolkit/
├── README.md
├── samples/
│   └── get_workers_sample.xml       # Synthetic Workday Get_Workers SOAP/XML payload
├── xslt/
│   ├── workers_to_vendor_csv.xsl    # Active-worker CSV feed with null-safe XPath
│   └── workers_to_hr_json.xsl       # Structured JSON transformation for REST APIs
├── sql/
│   └── reconciliation_checks.sql    # Count, idempotency, delta, and exception SQL checks
└── scripts/
    └── run_transform.py             # Local XSLT execution & validation runner
```

## Architecture Flow

```text
Workday Core HCM (Get_Workers / Core Connector / RaaS)
        │
        ▼
  XML Payload (samples/get_workers_sample.xml)
        │
        ├──► XSLT Transformation (workers_to_vendor_csv.xsl) ──► Vendor SFTP CSV Feed
        │
        └──► XSLT Transformation (workers_to_hr_json.xsl)  ──► Downstream REST API
        │
        ▼
  SQL Staging Reconciliation (sql/reconciliation_checks.sql)
        │
        ▼
  Idempotent Commit + Exception Audit Log
```

## Quick Start

```bash
pip install lxml
python3 scripts/run_transform.py
```

Generated files are written to `output/vendor_feed.csv` and `output/hr_sync_payload.json`.

## Key Engineering Highlights

- **Strict Idempotency:** Every worker record carries a unique `Employee_ID` reference key checked before insert/update to prevent duplicate loads on batch retries.
- **Null-Safe XSLT:** Missing optional nodes (such as secondary email or termination date) resolve gracefully without breaking fixed-column downstream parsers.
- **Least-Privilege Governance:** Designed for Integration System User (ISU) + ISSG domain-scoped extraction with auditable exception tables.

## Author

**Adarsh K** — Workday Integration Developer & Software Engineer  
[Portfolio](https://adarshadhi10.github.io/my-portfolio/) · [LinkedIn](https://www.linkedin.com/in/adarsh-k-7414621b1/) · [GitHub](https://github.com/adarshadhi10)
