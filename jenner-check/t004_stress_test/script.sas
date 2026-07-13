/* ============================================================
   STEP 10 — STRESS TESTING  (from Loan_Portfolio_Analysis_.sas)
   What-if analysis: if NPA rate increases by X%, what is the loss?
   DATA step with multiple OUTPUT statements per scenario
   ============================================================ */

/* Current baseline */
proc sql;
    create table stress_base as
    select
        sum(outstanding_bal)                  as total_outstanding,
        sum(case when npa_flag=1
            then outstanding_bal else 0 end)  as current_npa_value,
        sum(npa_flag)/count(*)*100            as current_npa_rate
    from feature_data;
quit;

/* Stress scenarios */
data stress_test;
    set stress_base;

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

proc print data=stress_test noobs;
    var scenario assumed_npa_rate npa_value expected_loss;
    format npa_value comma20. assumed_npa_rate 8.2 expected_loss 8.3;
    title "Stress Test — Expected Loss Under Different NPA Scenarios (LGD = 45%)";
run;
