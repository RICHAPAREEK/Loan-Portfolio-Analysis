/* ============================================================
   STEP 4 — PORTFOLIO OVERVIEW  (from Loan_Portfolio_Analysis_.sas)
   PROC SQL aggregation: high-level summary + composition by loan type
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
    from feature_data;
    title "Portfolio Overview — Key Metrics";
quit;

/* 4b: Composition by loan type */
proc sql;
    select
        loan_type,
        count(*)                              as loan_count     format=comma8.,
        sum(loan_amount)/1e9                  as exposure_bn    format=8.2,
        sum(outstanding_bal)/1e9              as outstanding_bn format=8.2,
        mean(interest_rate)                   as avg_rate       format=8.2,
        sum(npa_flag)/count(*)*100            as npa_rate       format=8.2
    from feature_data
    group by loan_type
    order by exposure_bn desc;
    title "Portfolio Composition by Loan Type";
quit;
