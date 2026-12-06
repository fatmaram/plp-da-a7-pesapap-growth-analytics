# PesaPap Growth Analytics

Ramadhan Fatuma Soud · PLP Data Analytics specialization

This project builds a SQLite database from the supplied seed-77 PesaPap generator, audits transaction timing, measures growth and retention, and evaluates a simplified onboarding screen. A separate notebook covers the Duka SQL and KPI labs and the free-delivery experiment. The PesaPap RFM notebook also covers Lab 5.4.

**Headline recommendation** Audit experiment assignment and logging before expanding the simplified screen. B converted at 13.81% versus 10.46% for A, a gain of 3.34 percentage points. The observed 50/50 allocation check returned p = 0.0374. If that review clears the discrepancy, use a staged rollout with downstream guardrails.

## Tables and keys

| Table | Grain and content | Primary key | Foreign key |
| --- | --- | --- | --- |
| users | One registered user with signup date, county and acquisition channel | user_id | None |
| transactions | One transaction with date, product and amount in KES | txn_id | user_id → users.user_id |
| experiment | One assignment per user with arm and conversion flag | user_id | user_id → users.user_id |
| valid_transactions | View of transaction rows dated on or after signup | txn_id inherited | user_id → users.user_id |

The notebook validates the logical keys before loading with pandas. The raw CSV tables are preserved in SQLite. The post-signup view excludes 3,737 of 12,000 transactions across 1,749 users. Transaction value measures money moved or spent through PesaPap. Platform revenue is unavailable.

## Run the project

1. Install dependencies with `python -m pip install -r requirements.txt`.
2. Run `python generate_data.py` to create the CSVs. The PesaPap notebook also runs this script automatically.
3. Open [pesapap_analysis.ipynb](pesapap_analysis.ipynb) and restart the kernel, then run all cells from the repository root. This builds the database, runs [queries.sql](sql/queries.sql), and reproduces the metrics and charts.
4. For [week5_labs.ipynb](week5_labs.ipynb), place the original `duka_sales.csv` from the [Duka assignment](https://github.com/fatmaram/plp-da-a3-duka-sales-and-agent-cleanup) in the repository root and run all cells. This builds `duka.db`.
5. Read the [growth memo](reports/growth_memo.md) for the decision and caveats.

The [PLP brief](https://academy.powerlearnprojectafrica.org/module/6a19f6b39f479a63ded07f73?study=true&week=6adbabb1cca13c8d34b88716&assignment=6afc984b76527c989eab3e8a) mentions SQL questions a–h but its description ends after the generator without listing their wording. The eight labeled questions in this repository follow the scenario and the published SQL requirements. Lab 5.4 follows the raw-input method in Section 5.8 and includes a second view built from post-signup records.
