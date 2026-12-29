-- 1. TEST RULE D (Previous Default)
WITH flagged AS (
  SELECT loan_status,
         CASE WHEN cb_person_default_on_file = 'Y' THEN 1 ELSE 0 END AS rule_d
  FROM loans
)
SELECT 'Rule D (Previous Default)' AS policy, 
       SUM(rule_d) AS declined, 
       SUM(rule_d * loan_status) AS defaults_avoided, 
       SUM(rule_d * (1 - loan_status)) AS good_loans_lost,
       ROUND(1.0 * SUM(rule_d * loan_status) / SUM(rule_d * (1 - loan_status)), 2) AS efficiency_ratio
FROM flagged;

-- 2. RECALCULATE D-G LENDING SHARE (Re-run Query 20)
WITH total AS (SELECT SUM(loan_amnt) AS grand_total, SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END) AS total_defaulted FROM loans)
SELECT 
    CASE WHEN loan_grade IN ('D','E','F','G') THEN 'D-G' ELSE 'A-C' END AS grade_grp,
    ROUND(100.0 * SUM(loan_amnt) / (SELECT grand_total FROM total), 1) AS pct_of_all_lending,
    ROUND(100.0 * SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END) / (SELECT total_defaulted FROM total), 1) AS pct_of_total_defaulted
FROM loans GROUP BY grade_grp;

-- 3. GET EXACT GRADE A LTI > 30% RATE
SELECT 
    ROUND(100.0 * AVG(loan_status), 1) AS exact_rate
FROM loans
WHERE loan_grade = 'A' AND loan_percent_income >= 0.30;

-- 4. RENTER VS NON-RENTER IN GRADES D-G
SELECT 
    CASE WHEN person_home_ownership = 'RENT' THEN 'Renter' ELSE 'Non-Renter' END AS housing,
    COUNT(*) AS loans,
    ROUND(100.0 * AVG(loan_status), 1) AS default_rate
FROM loans
WHERE loan_grade IN ('D','E','F','G')
GROUP BY housing;