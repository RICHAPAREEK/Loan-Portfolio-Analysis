/* ============================================================
   STEP 11 — PORTFOLIO HEALTH SCORE  (from Loan_Portfolio_Analysis_.sas)
   Composite score combining NPA, DTI, LTV, Credit Score (0-100)
   ============================================================ */

data health_score;
    set feature_data;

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
        sum(outstanding_bal)/1e9              as outstanding_bn format=8.2,
        mean(health_score)                    as avg_score     format=8.1,
        sum(npa_flag)/count(*)*100            as npa_rate      format=8.2
    from health_score
    group by health_grade
    order by health_grade;
    title "Portfolio Health Score Distribution";
quit;
