/* Self-contained: reads a 25-row real sample from loan_portfolio_data.csv,
   then runs Step 3 feature engineering from Loan_Portfolio_Analysis_.sas. */

/* ---- seed: 25 real rows sampled from loan_portfolio_data.csv, read inline ---- */
data raw_data;
    length loan_id $8 customer_id $6 loan_type $14 sector $9 city $9
           employment_type $14 issue_date $10 loan_status $8;
    infile datalines dsd truncover;
    input loan_id $ customer_id $ loan_type $ sector $ city $
          employment_type $ age income credit_score past_defaults
          loan_amount outstanding_bal collateral_value interest_rate
          loan_tenure issue_date $ dpd loan_status $;
datalines;
LN000001,C16378,Personal Loan,Retail,Kolkata,Self-Employed,21,124400,700,0,102000,60000,0,12.95,12,17/04/2020,0,Active
LN000002,C30531,Education Loan,Education,Pune,Self-Employed,43,261500,751,0,920000,457000,0,12.3,84,06/03/2024,0,Active
LN000003,C22098,Auto Loan,Retail,Delhi,Salaried,60,193800,786,0,1259000,0,1072000,12.45,48,20/10/2022,0,Closed
LN000004,C34080,Auto Loan,Retail,Chennai,Salaried,42,135100,838,0,1217000,379000,1448000,9.87,60,25/10/2024,0,Active
LN000005,C35636,Home Loan,Retail,Bangalore,Salaried,26,63100,584,0,6943000,5651000,11402000,8.83,180,22/02/2021,0,Active
LN000006,C01721,Home Loan,Retail,Pune,Self-Employed,47,54100,765,0,7866000,5783000,13775000,9.28,120,17/11/2020,0,Active
LN000007,C34948,Home Loan,Retail,Mumbai,Business Owner,32,399500,659,0,7973000,3195000,14898000,9.7,300,05/03/2021,0,Active
LN000008,C05766,Business Loan,MSME,Hyderabad,Business Owner,43,92600,669,0,2347000,837000,3363000,13.66,36,20/12/2020,0,Active
LN000009,C18179,Auto Loan,Retail,Bangalore,Salaried,55,47800,807,0,903000,557000,800000,10.59,72,28/12/2020,46,Stressed
LN000010,C29432,Auto Loan,Retail,Delhi,Self-Employed,47,107900,704,0,898000,351000,810000,11.87,48,24/09/2023,0,Active
LN000011,C34550,Home Loan,Retail,Jaipur,Salaried,30,73800,663,1,5673000,0,9522000,9.6,180,03/12/2020,0,Closed
LN000012,C14774,Education Loan,Education,Bangalore,Business Owner,46,289200,699,0,444000,202000,0,10.35,120,04/10/2024,0,Active
LN000013,C38539,Business Loan,MSME,Hyderabad,Salaried,62,149100,675,0,3977000,781000,2773000,16.97,36,26/04/2020,5,Active
LN000014,C19365,Home Loan,Retail,Hyderabad,Salaried,54,114300,692,1,2323000,0,3117000,9.5,240,17/12/2022,0,Closed
LN000015,C23494,Home Loan,Retail,Mumbai,Salaried,22,132800,854,0,7683000,2440000,14237000,11.23,300,26/04/2024,0,Active
LN000016,C28326,Home Loan,Retail,Chennai,Self-Employed,45,84300,735,0,2311000,1271000,4129000,9.86,300,05/11/2023,0,Active
LN000017,C26278,Personal Loan,Retail,Delhi,Self-Employed,30,224300,625,1,607000,432000,0,18.97,48,03/01/2024,0,Active
LN000018,C19581,Personal Loan,Retail,Kolkata,Salaried,51,100800,802,0,348000,0,0,16.63,60,13/01/2022,0,Closed
LN000019,C37712,Personal Loan,Retail,Hyderabad,Self-Employed,30,198000,636,0,525000,242000,0,17.28,12,21/10/2021,0,Active
LN000020,C09684,Home Loan,Retail,Delhi,Salaried,63,145800,689,1,3543000,3093000,5611000,9.56,240,17/03/2021,226,NPA
LN000021,C16809,Auto Loan,Retail,Bangalore,Business Owner,40,272300,658,0,444000,248000,396000,12.12,72,06/09/2022,35,Stressed
LN000022,C21959,Home Loan,Retail,Chennai,Salaried,49,60200,599,3,7597000,1405000,14519000,11.3,120,27/11/2020,0,Active
LN000023,C34861,Home Loan,Retail,Pune,Self-Employed,58,250400,720,1,4816000,4322000,8748000,9.66,180,23/01/2023,154,NPA
LN000024,C01236,Personal Loan,Retail,Hyderabad,Business Owner,42,113400,605,1,275000,152000,0,13.03,60,14/05/2021,0,Active
LN000025,C13026,Personal Loan,Retail,Mumbai,Salaried,36,186900,807,0,518000,120000,0,21.25,24,15/10/2020,0,Active
;
run;


/* ---- STEP 3 feature engineering (verbatim from Loan_Portfolio_Analysis_.sas) ---- */
data feature_data;
    set raw_data;
    issue_dt = input(issue_date, ddmmyyyy10.);
    format issue_dt date9.;

    if loan_tenure > 0 then emi = loan_amount / loan_tenure;
    else emi = 0;

    if income > 0 then dti = emi / income;
    else dti = 0;

    if collateral_value > 0 then ltv = loan_amount / collateral_value;
    else ltv = .;

    if loan_amount > 0 then utilization_rate = outstanding_bal / loan_amount;
    else utilization_rate = 0;

    if dpd = 0            then dpd_bucket = "1_Current    ";
    else if dpd <= 30     then dpd_bucket = "2_SMA-1 (1-30)";
    else if dpd <= 60     then dpd_bucket = "3_SMA-2 (31-60)";
    else if dpd <= 90     then dpd_bucket = "4_SMA-3 (61-90)";
    else                       dpd_bucket = "5_NPA (90+)    ";

    if dpd > 90 then npa_flag = 1;
    else npa_flag = 0;

    if dpd > 0 then stressed_flag = 1;
    else stressed_flag = 0;

    if credit_score >= 750      then risk_band = "Low   ";
    else if credit_score >= 650 then risk_band = "Medium";
    else                             risk_band = "High  ";

    if ltv = . then ltv_band = "Unsecured ";
    else if ltv <= 0.60 then ltv_band = "Safe      ";
    else if ltv <= 0.80 then ltv_band = "Moderate  ";
    else if ltv <= 1.00 then ltv_band = "Caution   ";
    else                     ltv_band = "High Risk ";

    loan_age_months = intck('month', issue_dt, today());
    issue_year = year(issue_dt);
    issue_qtr  = cats('Q', qtr(issue_dt));
    issue_yr_qtr = cats(put(issue_year, 4.), '-', issue_qtr);
run;

/* Observe the engineered features (from Loan_Portfolio_Analysis_.sas Step 3) */
proc print data=feature_data (obs=10) noobs;
    var loan_id loan_type loan_amount emi dti ltv utilization_rate
        dpd_bucket npa_flag stressed_flag risk_band ltv_band;
    title "Feature Engineering — EMI / DTI / LTV / DPD Buckets / Risk Bands";
run;
