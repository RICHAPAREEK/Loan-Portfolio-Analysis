/* ============================================================
   STEP 6 — NPA ANALYSIS  (from Loan_Portfolio_Analysis_.sas)
   NPA = Non Performing Asset (DPD > 90 days)
   PROC SQL with CASE WHEN conditional aggregation
   ============================================================ */

/* 6a: NPA summary — Gross NPA ratio */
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
    from feature_data;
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
    from feature_data
    group by loan_type
    order by npa_rate_pct desc;
    title "NPA Analysis by Loan Type";
quit;
