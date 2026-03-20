/* ============================================================
   LOAN PORTFOLIO ANALYSIS — End-to-End
   Dataset : loan_portfolio_data.csv (50,000 records)
   Portfolio Value : Rs 110 Billion
   ============================================================
   WHAT THIS PROJECT COVERS:
   1. Data Import & Cleaning
   2. Feature Engineering (EMI, DTI, LTV, Aging Buckets)
   3. Portfolio Overview (size, composition, exposure)
   4. DPD Aging Analysis (0/1-30/31-60/61-90/90+ buckets)
   5. NPA Analysis (rate, value, by segment)
   6. Concentration Risk (top borrowers, city, sector)
   7. Collateral Coverage Analysis (LTV by loan type)
   8. Portfolio Health Score (composite metric)
   9. Stress Testing (what-if NPA scenarios)
  10. Visualizations (8 charts)
  11. Executive Summary Report
   ============================================================ */


/* ── SETUP ─────────────────────────────────────────────────── */

libname port '/home/u63461142/sasuser.v94/Loan Portfolio';


/* ============================================================
   STEP 1 — DATA IMPORT
   ============================================================ */

proc import
    datafile='/home/u63461142/sasuser.v94/Loan Portfolio/loan_portfolio_data.csv'
    out=port.raw_data
    dbms=csv replace;
    getnames=yes;
run;

/*-------------- Quick check to check data type------------ */
proc contents data=port.raw_data;
    title "Dataset Structure — Loan Portfolio";
run;

proc print data=port.raw_data (obs=5) noobs;
    title "Sample Records — First 5 Rows";
run;


/* ============================================================
   STEP 2 — DATA CLEANING
   ============================================================ */

/*--------------- Check missing values---------------- */

/* 1-a for numeric data type specific col */

proc print data=port.raw_data;
    where issue_date =.;
    
/* 1-b for char data type specific col */
proc print data=port.raw_data;
    where loan_type = "";
run;

/* 2------count missing value----n for nonmiss-----nmiss for miss---------- */

proc means data=port.raw_data n nmiss;
run;

/*3-a  Numeric + Date to check missing */
proc means data=port.raw_data nmiss n;
    var _numeric_;
run;
/* 3-b for char missing */
proc freq data=port.raw_data;
    tables _character_ / missing nocum nopercent;
    title "Null Check — Character Variables";
run;






/* Convert issue_date from text to SAS date */
data port.clean_data;
    set port.raw_data;

    /* Convert date string DD/MM/YYYY to SAS date */
    issue_dt = input(issue_date, ddmmyyyy10.);
    format issue_dt date9.;
run;

/* Remove invalid records */
data port.clean_data;
   set port.clean_data;
    /* Remove invalid records */
    if loan_amount <= 0    then delete;
    if credit_score < 300  then delete;
    if credit_score > 900  then delete;
    if age < 21            then delete;
    if income <= 0         then delete;
	/*remove issue_date*/
    drop issue_date;
run;

proc sql;
    select count(*) as total_records,
           count(distinct loan_id) as unique_loans,
           count(distinct customer_id) as unique_customers
    from port.clean_data;
    title "Data Quality Check After Cleaning";
quit;


/* ============================================================
   STEP 3 — FEATURE ENGINEERING
   Key banking ratios and classification variables
   ============================================================ */

data port.feature_data;
    set port.clean_data;

    /* EMI — Equated Monthly Installment (simplified) */
    if loan_tenure > 0 then
        emi = loan_amount / loan_tenure;
    else emi = 0;

    /* DTI — Debt to Income Ratio */
    if income > 0 then
        dti = emi / income;
    else dti = 0;

    /* LTV — Loan to Value Ratio (for secured loans) */
    if collateral_value > 0 then
        ltv = loan_amount / collateral_value;
    else ltv = .;   /* unsecured — no collateral */

    /* Utilization Rate — how much outstanding vs sanctioned */
    if loan_amount > 0 then
        utilization_rate = outstanding_bal / loan_amount;
    else utilization_rate = 0;

    /* DPD Aging Bucket — core portfolio classification */
    if dpd = 0            then dpd_bucket = "1_Current    ";
    else if dpd <= 30     then dpd_bucket = "2_SMA-1 (1-30)";
    else if dpd <= 60     then dpd_bucket = "3_SMA-2 (31-60)";
    else if dpd <= 90     then dpd_bucket = "4_SMA-3 (61-90)";
    else                       dpd_bucket = "5_NPA (90+)    ";

    /* NPA Flag */
    if dpd > 90 then npa_flag = 1;
    else npa_flag = 0;

    /* Stressed Flag (SMA 1,2,3 + NPA) */
    if dpd > 0 then stressed_flag = 1;
    else stressed_flag = 0;

    /* Risk Band from Credit Score */
    if credit_score >= 750      then risk_band = "Low   ";
    else if credit_score >= 650 then risk_band = "Medium";
    else                             risk_band = "High  ";

    /* LTV Risk Band (for secured loans) */
    if ltv = . then ltv_band = "Unsecured ";
    else if ltv <= 0.60 then ltv_band = "Safe      ";
    else if ltv <= 0.80 then ltv_band = "Moderate  ";
    else if ltv <= 1.00 then ltv_band = "Caution   ";
    else                     ltv_band = "High Risk ";

    /* Loan Age in months */
    loan_age_months = intck('month', issue_dt, today());

    /* Issue Year and Quarter for trend analysis */
    issue_year = year(issue_dt);
    issue_qtr  = cats('Q', qtr(issue_dt));
    issue_yr_qtr = cats(put(issue_year, 4.), '-', issue_qtr);

run;


/* ============================================================
   STEP 4 — PORTFOLIO OVERVIEW
   Total size, composition, exposure
   ============================================================ */

/* 4a: High-level portfolio summary */
proc sql;
    select
        count(*)                              as total_loans        format=comma10.,
        count(distinct customer_id)           as unique_customers   format=comma10.,
        sum(loan_amount)/1e9                  as portfolio_value_bn format=8.2,
        sum(outstanding_bal)/1e9              as outstanding_bn     format=8.2,
        mean(loan_amount)                     as avg_loan_size      format=comma12.,
        mean(interest_rate)                   as avg_interest_rate  format=8.2,
        mean(credit_score)                    as avg_credit_score   format=8.1,
        sum(npa_flag)/count(*)*100            as npa_rate_pct       format=8.2
    from port.feature_data;
    title "Portfolio Overview — Key Metrics";
quit;

/* 4b: Composition by loan type */
proc sql;
    select
        loan_type,
        count(*)                              as loan_count     format=comma8.,
        count(*)/50000*100                    as pct_count      format=8.1,
        sum(loan_amount)/1e9                  as exposure_bn    format=8.2,
        sum(outstanding_bal)/1e9              as outstanding_bn format=8.2,
        mean(interest_rate)                   as avg_rate       format=8.2,
        sum(npa_flag)/count(*)*100            as npa_rate       format=8.2
    from port.feature_data
    group by loan_type
    order by exposure_bn desc;
    title "Portfolio Composition by Loan Type";
quit;

/* 4c: Geographic distribution */
proc sql;
    select
        city,
        count(*)                              as loan_count     format=comma8.,
        sum(loan_amount)/1e9                  as exposure_bn    format=8.2,
        sum(outstanding_bal)/1e9              as outstanding_bn format=8.2,
        sum(npa_flag)/count(*)*100            as npa_rate       format=8.2
    from port.feature_data
    group by city
    order by exposure_bn desc;
    title "Geographic Concentration — City Wise";
quit;


/* ============================================================
   STEP 5 — DPD AGING ANALYSIS
   Core portfolio health metric used in every Indian bank
   ============================================================ */

proc sql;
    select
        dpd_bucket,
        count(*)                              as loan_count      format=comma8.,
        count(*)/50000*100                    as pct_of_portfolio format=8.2,
        sum(outstanding_bal)/1e9              as outstanding_bn   format=8.2,
        sum(outstanding_bal)/
            (select sum(outstanding_bal) from port.feature_data)*100
                                              as pct_outstanding  format=8.2,
        mean(credit_score)                    as avg_credit_score format=8.1,
        mean(dti)                             as avg_dti          format=8.3
    from port.feature_data
    group by dpd_bucket
    order by dpd_bucket;
    title "DPD Aging Bucket Analysis — Portfolio Health";
quit;


/* ============================================================
   STEP 6 — NPA ANALYSIS
   NPA = Non Performing Asset (DPD > 90 days)
   ============================================================ */

/* 6a: NPA summary */
proc sql;
    select
        sum(npa_flag)                         as npa_count        format=comma8.,
        sum(npa_flag)/count(*)*100            as npa_rate_pct     format=8.2,
        sum(case when npa_flag=1
            then outstanding_bal else 0 end)/1e9
                                              as npa_outstanding_bn format=8.3,
        sum(case when npa_flag=1
            then outstanding_bal else 0 end) /
        sum(outstanding_bal)*100              as gnpa_ratio_pct   format=8.2
    from port.feature_data;
    title "NPA Summary — Gross NPA Ratio";
quit;

/* 6b: NPA by loan type */
proc sql;
    select
        loan_type,
        count(*)                              as total_loans    format=comma8.,
        sum(npa_flag)                         as npa_loans      format=comma8.,
        sum(npa_flag)/count(*)*100            as npa_rate_pct   format=8.2,
        sum(case when npa_flag=1
            then outstanding_bal else 0 end)/1e9
                                              as npa_value_bn   format=8.3
    from port.feature_data
    group by loan_type
    order by npa_rate_pct desc;
    title "NPA Analysis by Loan Type";
quit;

/* 6c: NPA by risk band */
proc sql;
    select
        risk_band,
        count(*)                              as total_loans    format=comma8.,
        sum(npa_flag)                         as npa_count      format=comma8.,
        sum(npa_flag)/count(*)*100            as npa_rate_pct   format=8.2
    from port.feature_data
    group by risk_band
    order by risk_band;
    title "NPA Rate by Credit Risk Band";
quit;

/* 6d: NPA by city */
proc sql;
    select
        city,
        sum(npa_flag)                         as npa_loans     format=comma6.,
        sum(npa_flag)/count(*)*100            as npa_rate_pct  format=8.2,
        sum(case when npa_flag=1
            then outstanding_bal else 0 end)/1e6
                                              as npa_value_mn  format=comma12.
    from port.feature_data
    group by city
    order by npa_rate_pct desc;
    title "NPA by City — Geographic Risk";
quit;


/* ============================================================
   STEP 7 — CONCENTRATION RISK
   How exposed is the bank to any single segment?
   ============================================================ */

/* 7a: Sector concentration */
proc sql;
    select
        sector,
        count(*)                              as loan_count    format=comma8.,
        sum(loan_amount)/1e9                  as exposure_bn   format=8.2,
        sum(loan_amount)/
            (select sum(loan_amount) from port.feature_data)*100
                                              as pct_exposure  format=8.2,
        sum(npa_flag)/count(*)*100            as npa_rate      format=8.2
    from port.feature_data
    group by sector
    order by exposure_bn desc;
    title "Sector Concentration Risk";
quit;

/* 7b: Top 10 largest individual exposures */
proc sql outobs=10;
    select
        loan_id,
        customer_id,
        loan_type,
        city,
        loan_amount     format=comma14.,
        outstanding_bal format=comma14.,
        credit_score,
        dpd_bucket,
        loan_status
    from port.feature_data
    order by outstanding_bal desc;
    title "Top 10 Largest Exposures in Portfolio";
quit;

/* 7c: Employment type risk */
proc sql;
    select
        employment_type,
        count(*)                              as loan_count   format=comma8.,
        mean(loan_amount)                     as avg_loan     format=comma12.,
        sum(npa_flag)/count(*)*100            as npa_rate     format=8.2,
        mean(dti)                             as avg_dti      format=8.3
    from port.feature_data
    group by employment_type
    order by npa_rate desc;
    title "Risk by Employment Type";
quit;


/* ============================================================
   STEP 8 — COLLATERAL COVERAGE (LTV ANALYSIS)
   How well are secured loans covered by collateral?
   ============================================================ */

proc sql;
    select
        loan_type,
        ltv_band,
        count(*)                              as loan_count   format=comma8.,
        mean(ltv)                             as avg_ltv      format=8.3,
        sum(npa_flag)/count(*)*100            as npa_rate     format=8.2
    from port.feature_data
    where ltv is not missing
    group by loan_type, ltv_band
    order by loan_type, ltv_band;
    title "LTV Analysis — Collateral Coverage by Loan Type";
quit;


/* ============================================================
   STEP 9 — PORTFOLIO TREND ANALYSIS
   How has the portfolio grown quarter by quarter?
   ============================================================ */

proc sql;
    select
        issue_yr_qtr,
        count(*)                              as new_loans       format=comma8.,
        sum(loan_amount)/1e9                  as disbursement_bn format=8.2,
        mean(credit_score)                    as avg_credit_score format=8.1,
        mean(interest_rate)                   as avg_rate        format=8.2,
        sum(npa_flag)/count(*)*100            as npa_rate        format=8.2
    from port.feature_data
    group by issue_yr_qtr
    order by issue_yr_qtr;
    title "Quarterly Portfolio Disbursement Trend";
quit;


/* ============================================================
   STEP 10 — STRESS TESTING
   What-if analysis: if NPA rate increases by X%, what is the loss?
   ============================================================ */

/* Current baseline */
proc sql;
    create table port.stress_base as
    select
        sum(outstanding_bal)                  as total_outstanding,
        sum(case when npa_flag=1
            then outstanding_bal else 0 end)  as current_npa_value,
        sum(npa_flag)/count(*)*100            as current_npa_rate
    from port.feature_data;
quit;

/* Stress scenarios */
data port.stress_test;
    set port.stress_base;

    /* Assume LGD (Loss Given Default) = 45% — RBI standard */
    lgd = 0.45;

    /* Scenario 1 — Base case (current) */
    scenario          = "Base Case       ";
    assumed_npa_rate  = current_npa_rate;
    npa_value         = current_npa_value;
    expected_loss     = npa_value * lgd / 1e9;
    output;

    /* Scenario 2 — Mild stress (+2% NPA) */
    scenario          = "Mild Stress +2% ";
    assumed_npa_rate  = current_npa_rate + 2;
    npa_value         = total_outstanding * (assumed_npa_rate/100);
    expected_loss     = npa_value * lgd / 1e9;
    output;

    /* Scenario 3 — Moderate stress (+5% NPA) */
    scenario          = "Moderate +5%    ";
    assumed_npa_rate  = current_npa_rate + 5;
    npa_value         = total_outstanding * (assumed_npa_rate/100);
    expected_loss     = npa_value * lgd / 1e9;
    output;

    /* Scenario 4 — Severe stress (+10% NPA) */
    scenario          = "Severe +10%     ";
    assumed_npa_rate  = current_npa_rate + 10;
    npa_value         = total_outstanding * (assumed_npa_rate/100);
    expected_loss     = npa_value * lgd / 1e9;
    output;

run;

proc print data=port.stress_test noobs;
    var scenario assumed_npa_rate npa_value expected_loss;
    format npa_value comma20. assumed_npa_rate 8.2 expected_loss 8.3;
    title "Stress Test — Expected Loss Under Different NPA Scenarios (LGD = 45%)";
run;


/* ============================================================
   STEP 11 — PORTFOLIO HEALTH SCORE
   Composite score combining NPA, DTI, LTV, Credit Score
   ============================================================ */

data port.health_score;
    set port.feature_data;

    /* Score each component (0-25 each, total 0-100) */

    /* Credit Score component (0-25) */
    if credit_score >= 750      then cs_score = 25;
    else if credit_score >= 700 then cs_score = 20;
    else if credit_score >= 650 then cs_score = 15;
    else if credit_score >= 600 then cs_score = 10;
    else                             cs_score = 5;

    /* DPD component (0-25) */
    if dpd = 0           then dpd_score = 25;
    else if dpd <= 30    then dpd_score = 18;
    else if dpd <= 60    then dpd_score = 10;
    else if dpd <= 90    then dpd_score = 5;
    else                      dpd_score = 0;

    /* DTI component (0-25) */
    if dti < 0.30        then dti_score = 25;
    else if dti < 0.50   then dti_score = 18;
    else if dti < 0.65   then dti_score = 10;
    else                      dti_score = 5;

    /* LTV component for secured, DTI proxy for unsecured (0-25) */
    if ltv = . then ltv_score = 15;  /* unsecured — neutral */
    else if ltv <= 0.60  then ltv_score = 25;
    else if ltv <= 0.75  then ltv_score = 20;
    else if ltv <= 0.90  then ltv_score = 12;
    else                      ltv_score = 5;

    /* Composite Health Score */
    health_score = cs_score + dpd_score + dti_score + ltv_score;

    /* Health Grade */
    if health_score >= 85      then health_grade = "A — Excellent";
    else if health_score >= 70 then health_grade = "B — Good     ";
    else if health_score >= 55 then health_grade = "C — Fair     ";
    else if health_score >= 40 then health_grade = "D — Watch    ";
    else                            health_grade = "E — Critical ";

run;

proc sql;
    select
        health_grade,
        count(*)                              as loan_count    format=comma8.,
        count(*)/50000*100                    as pct_portfolio format=8.2,
        sum(outstanding_bal)/1e9              as outstanding_bn format=8.2,
        mean(health_score)                    as avg_score     format=8.1,
        sum(npa_flag)/count(*)*100            as npa_rate      format=8.2
    from port.health_score
    group by health_grade
    order by health_grade;
    title "Portfolio Health Score Distribution";
quit;


/* ============================================================
   STEP 12 — VISUALIZATIONS (8 Charts)
   ============================================================ */

/* Chart 1: Portfolio composition by loan type */


proc sql;
    create table port.loan_type_exposure as
    select loan_type,
           sum(loan_amount)/1e9 as total_exposure_bn
    from port.feature_data
    group by loan_type;
quit;

proc sgplot data=port.loan_type_exposure;
    vbar loan_type / response=total_exposure_bn;
    yaxis label="Total Exposure (Rs Billion)";
    xaxis label="Loan Type";
    title "Portfolio Exposure by Loan Type";
run;


/* Chart 2: DPD Aging Bucket distribution */
proc sgplot data=port.feature_data;
    vbar dpd_bucket / fillattrs=(color=tomato);
    yaxis label="Number of Loans" valuesformat=comma10.;
    xaxis label="DPD Bucket";
    title "DPD Aging Bucket Distribution";
run;

/* Chart 3: NPA rate by loan type */
proc sql;
    create table port.npa_by_type as
    select loan_type,
           sum(npa_flag)/count(*)*100 as npa_rate
    from port.feature_data
    group by loan_type;
quit;

proc sgplot data=port.npa_by_type;
    vbar loan_type / response=npa_rate
                     fillattrs=(color=firebrick);
    yaxis label="NPA Rate (%)" values=(0 to 10 by 1);
    xaxis label="Loan Type";
    title "NPA Rate by Loan Type";
run;

/* Chart 4: Geographic exposure — city wise */
proc sql;
    create table port.city_exposure as
    select city,
           sum(outstanding_bal)/1e9 as outstanding_bn
    from port.feature_data
    group by city
    order by outstanding_bn desc;
quit;

proc sgplot data=port.city_exposure;
    hbar city / response=outstanding_bn
                fillattrs=(color=mediumseagreen);
    xaxis label="Outstanding Balance (Rs Billion)";
    yaxis label="City";
    title "Geographic Exposure — Outstanding Balance by City";
run;

/* Chart 5: Credit score distribution */
proc sgplot data=port.feature_data;
    histogram credit_score / fillattrs=(color=cornflowerblue)
                              binwidth=25;
    density credit_score;
    xaxis label="Credit Score";
    title "Credit Score Distribution Across Portfolio";
run;

/* Chart 6: DTI distribution by loan type */
proc sgplot data=port.feature_data;
    vbox dti / category=loan_type
               fillattrs=(color=lightskyblue);
    yaxis label="Debt-to-Income Ratio";
    xaxis label="Loan Type";
    title "DTI Distribution by Loan Type";
run;

/* Chart 7: Quarterly disbursement trend */
proc sql;
    create table port.qtr_trend as
    select issue_yr_qtr,
           sum(loan_amount)/1e9 as disbursement_bn
    from port.feature_data
    group by issue_yr_qtr
    order by issue_yr_qtr;
quit;

proc sgplot data=port.qtr_trend;
    series x=issue_yr_qtr y=disbursement_bn /
           lineattrs=(color=navy thickness=2)
           markers markerattrs=(symbol=circlefilled size=6);
    xaxis label="Quarter" fitpolicy=rotate;
    yaxis label="Disbursement (Rs Billion)";
    title "Quarterly Loan Disbursement Trend (2020–2024)";
run;

/* Chart 8: Health score distribution */

proc sql;
    create table port.health_outstanding as
    select health_grade,
           sum(outstanding_bal)/1e9 as outstanding_bn
    from port.health_score
    group by health_grade
    order by health_grade;
quit;

proc sgplot data=port.health_outstanding;
    vbar health_grade / response=outstanding_bn;
    yaxis label="Outstanding Balance (Rs Billion)";
    xaxis label="Health Grade";
    title "Portfolio Outstanding by Health Grade";
run;

/* ============================================================
   STEP 13 — EXECUTIVE SUMMARY REPORT
   One page view — what a banking MD/CEO would look at
   ============================================================ */

proc sql;
    title "EXECUTIVE SUMMARY — LOAN PORTFOLIO HEALTH REPORT";
    title2 "As of: &sysdate.";

    select "Total Loans"          as metric,
           strip(put(count(*), comma10.)) as value
    from port.health_score

    union all

    select "Total Portfolio Value (Rs Bn)",
           strip(put(sum(loan_amount)/1e9, 8.2))
    from port.health_score

    union all

    select "Total Outstanding (Rs Bn)",
           strip(put(sum(outstanding_bal)/1e9, 8.2))
    from port.health_score

    union all

    select "Gross NPA Rate (%)",
           strip(put(sum(npa_flag)/count(*)*100, 8.2))
    from port.health_score

    union all

    select "NPA Outstanding (Rs Bn)",
           strip(put(sum(case when npa_flag=1
               then outstanding_bal else 0 end)/1e9, 8.3))
    from port.health_score

    union all

    select "Stressed Loans (SMA+NPA) %",
           strip(put(sum(stressed_flag)/count(*)*100, 8.2))
    from port.health_score

    union all

    select "Average Credit Score",
           strip(put(mean(credit_score), 8.1))
    from port.health_score

    union all

    select "Average DTI Ratio",
           strip(put(mean(dti), 8.3))
    from port.health_score

    union all

    select "Portfolio Health A+B Grade %",
           strip(put(sum(case when health_grade in
               ('A — Excellent','B — Good     ')
               then 1 else 0 end)/count(*)*100, 8.2))
    from port.health_score;

quit;

/* ============================================================
   END OF LOAN PORTFOLIO ANALYSIS
   ============================================================ */
