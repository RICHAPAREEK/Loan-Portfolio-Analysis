# 🏦 Loan Portfolio Analysis
### End-to-End Banking Analytics | SAS Studio | 50,000 Records | ₹110 Billion Portfolio

---

## 📌 Project Overview

This project performs a **complete end-to-end Loan Portfolio Analysis** on a dataset of 50,000 loan records representing a ₹110 billion banking portfolio.

It replicates the actual analytical workflows used by **Risk, Credit, and Portfolio Management teams** in Indian commercial banks — covering everything from data cleaning and feature engineering to NPA analysis, stress testing, and an executive summary report.

> **Tools Used:** SAS Studio (Base SAS · PROC SQL · PROC SGPLOT · DATA Step)

---

## 📊 Key Metrics

| Metric | Value |
|---|---|
| Total Loan Records | 50,000 |
| Portfolio Value | ₹110 Billion |
| Analysis Modules | 13 |
| Visualizations | 8 Charts |
| Stress Test Scenarios | 4 |

---

## 🗂️ Repository Structure

```
Loan_Portfolio_Analysis/
│
├── Loan_Portfolio_Analysis.sas     # Main SAS program (all 13 steps)
├── loan_portfolio_data.csv         # Input dataset (50,000 records)
├── README.md                       # This file
└── outputs/                        # Exported charts and reports (optional)
```

---

## ⚙️ How to Run

1. Upload `loan_portfolio_data.csv` to your SAS Studio home directory inside a folder named **`Loan Portfolio`**
2. Open `Loan_Portfolio_Analysis.sas` in SAS Studio
3. Update the **libname path** on line 1 to match your SAS home directory:
   ```sas
   libname port '/your/sas/home/path/Loan Portfolio';
   ```
4. Click **Run All** — the program executes all 13 steps sequentially
5. Charts appear in the Output panel. Executive Summary prints at the end

---

## 📋 What This Project Covers

### Step 1 — Data Import & Quality Check
- Load `loan_portfolio_data.csv` using `PROC IMPORT`
- Inspect dataset structure with `PROC CONTENTS`
- Print sample rows with `PROC PRINT`

### Step 2 — Data Cleaning
- Check missing values for numeric columns (`PROC MEANS`) and character columns (`PROC FREQ`)
- Remove invalid records: negative loan amounts, credit scores outside 300–900, age below 21, zero income
- Convert date strings (`DD/MM/YYYY`) to SAS date format using `INPUT` function

### Step 3 — Feature Engineering
Derives 10+ banking-specific calculated fields:

| Feature | Description |
|---|---|
| `EMI` | Equated Monthly Installment (loan amount / tenure) |
| `DTI` | Debt-to-Income Ratio (EMI / income) |
| `LTV` | Loan-to-Value Ratio (loan amount / collateral value) |
| `utilization_rate` | Outstanding balance / Loan amount |
| `dpd_bucket` | DPD aging classification (Current / SMA-1 / SMA-2 / SMA-3 / NPA) |
| `npa_flag` | 1 if DPD > 90 days, else 0 |
| `stressed_flag` | 1 if DPD > 0 (includes all SMA + NPA) |
| `risk_band` | Credit score band (Low / Medium / High) |
| `ltv_band` | LTV band (Safe / Moderate / Caution / High Risk / Unsecured) |
| `loan_age_months` | Age of loan from issue date to today |
| `issue_yr_qtr` | Issue year and quarter for trend analysis |

### Step 4 — Portfolio Overview
- High-level KPIs: total loans, unique customers, portfolio value, outstanding balance, average loan size, average interest rate, average credit score, NPA rate
- Portfolio composition breakdown by **loan type** and **city**

### Step 5 — DPD Aging Analysis
Classifies loans into RBI-standard buckets:

| Bucket | DPD Range | Classification |
|---|---|---|
| Current | 0 days | Healthy |
| SMA-1 | 1–30 days | Early Warning |
| SMA-2 | 31–60 days | Watch List |
| SMA-3 | 61–90 days | Sub-Standard |
| NPA | 90+ days | Non-Performing |

Reports loan count, % of portfolio, outstanding balance, avg credit score, and avg DTI per bucket.

### Step 6 — NPA Analysis
- Calculates **Gross NPA Ratio** (NPA outstanding / total outstanding × 100)
- NPA breakdown by loan type, credit risk band, and city
- Identifies highest-risk geographic and product segments

### Step 7 — Concentration Risk
- **Sector-wise** exposure and NPA rate
- **Top 10 largest** individual borrower exposures by outstanding balance
- **Employment type** risk profile (NPA rate and avg DTI)

### Step 8 — Collateral Coverage (LTV Analysis)
- LTV band distribution per loan type
- Identifies under-collateralized loans
- Compares NPA rates across LTV bands

### Step 9 — Quarterly Trend Analysis
- Disbursement trend from **2020 to 2024** by quarter
- Tracks: new loans disbursed, total disbursement (₹ Bn), avg credit score, avg interest rate, NPA rate — quarter by quarter

### Step 10 — Stress Testing
What-if NPA scenarios using **RBI standard LGD of 45%**:

| Scenario | NPA Change | Expected Loss |
|---|---|---|
| Base Case | Current NPA rate | Calculated in ₹ Bn |
| Mild Stress | +2% NPA | Calculated in ₹ Bn |
| Moderate Stress | +5% NPA | Calculated in ₹ Bn |
| Severe Stress | +10% NPA | Calculated in ₹ Bn |

### Step 11 — Portfolio Health Score
Composite **0–100 score** per loan combining 4 components:

| Component | Max Points | Basis |
|---|---|---|
| Credit Score | 25 | 750+ = 25, 700–749 = 20, etc. |
| DPD | 25 | 0 DPD = 25, 90+ DPD = 0 |
| DTI Ratio | 25 | DTI < 0.30 = 25, DTI > 0.65 = 5 |
| LTV Ratio | 25 | LTV ≤ 0.60 = 25, LTV > 1.00 = 5 |

Health Grades assigned: **A (Excellent) → B (Good) → C (Fair) → D (Watch) → E (Critical)**

### Step 12 — Visualizations (8 Charts using PROC SGPLOT)

| Chart | Type | What It Shows |
|---|---|---|
| 1 | Bar | Portfolio exposure by loan type |
| 2 | Bar | DPD aging bucket distribution |
| 3 | Bar | NPA rate by loan type |
| 4 | Horizontal Bar | Geographic exposure by city |
| 5 | Histogram | Credit score distribution across portfolio |
| 6 | Box Plot | DTI ratio distribution by loan type |
| 7 | Line | Quarterly disbursement trend (2020–2024) |
| 8 | Bar | Portfolio outstanding by health grade |

### Step 13 — Executive Summary Report
Single-view table of **9 key portfolio KPIs** — the exact format a bank MD/CEO would review in a board meeting:
- Total Loans & Portfolio Value
- Total Outstanding Balance
- Gross NPA Rate & NPA Outstanding
- Stressed Loans % (SMA + NPA)
- Average Credit Score & DTI
- Portfolio Health A+B Grade %

---

## 🏦 Key Banking Concepts Used

| Term | Full Form | Meaning |
|---|---|---|
| DPD | Days Past Due | Days a borrower has missed payment |
| NPA | Non-Performing Asset | Loan overdue > 90 days (RBI definition) |
| SMA | Special Mention Account | Early-warning stage before NPA |
| EMI | Equated Monthly Installment | Fixed monthly repayment |
| DTI | Debt-to-Income Ratio | EMI as fraction of borrower income |
| LTV | Loan-to-Value Ratio | Loan amount vs collateral value |
| LGD | Loss Given Default | % of loan lost if borrower defaults (RBI: 45%) |
| GNPA | Gross NPA Ratio | NPA outstanding / Total outstanding × 100 |

---

## 🛠️ Tech Stack

| Tool | Used For |
|---|---|
| SAS Studio | Primary development environment |
| DATA Step | Cleaning, feature engineering, health scoring |
| PROC SQL | All aggregations, joins, analytical queries |
| PROC SGPLOT | 8 business visualizations |
| PROC IMPORT | Loading CSV dataset |
| PROC CONTENTS | Inspecting dataset structure |
| PROC MEANS | Missing value check and summary stats |
| PROC FREQ | Character variable null check |

---

## 📁 Dataset — loan_portfolio_data.csv

| Column | Type | Description |
|---|---|---|
| `loan_id` | Character | Unique loan identifier |
| `customer_id` | Character | Unique customer identifier |
| `loan_type` | Character | Home / Personal / Auto / Business / Education |
| `loan_amount` | Numeric | Sanctioned loan amount (₹) |
| `outstanding_bal` | Numeric | Current outstanding balance (₹) |
| `interest_rate` | Numeric | Annual interest rate (%) |
| `loan_tenure` | Numeric | Tenure in months |
| `dpd` | Numeric | Days Past Due |
| `credit_score` | Numeric | Borrower credit score (300–900) |
| `income` | Numeric | Monthly income (₹) |
| `age` | Numeric | Borrower age (years) |
| `city` | Character | City of borrower |
| `sector` | Character | Employment sector |
| `employment_type` | Character | Salaried / Self-Employed / Business |
| `collateral_value` | Numeric | Collateral value for secured loans (₹) |
| `issue_date` | Character | Loan issue date (DD/MM/YYYY) |
| `loan_status` | Character | Active / Closed / Default |

---

## 💡 Highlights

- ✅ Follows **RBI regulatory classification** standards for DPD and NPA
- ✅ Uses **industry-standard LGD of 45%** for stress testing
- ✅ Produces **board-ready executive summary** in SAS output
- ✅ Composite health scoring system mirrors **internal bank risk models**
- ✅ Covers both **retail** (home, auto, personal) and **corporate/business** loan segments

---

## 👤 Author

**[Your Name]**
- LinkedIn: [your-linkedin-url]
- Email: [your-email]

---

*Built as part of a Banking Analytics portfolio project to demonstrate real-world SAS skills in loan risk management.*
