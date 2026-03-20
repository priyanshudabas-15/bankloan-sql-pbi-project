use project_financial_loan;
-- Good Loans vs Bad Loans
SELECT 
    CASE 
        WHEN loan_status IN ('Fully Paid', 'Current') THEN 'Good Loan'
        ELSE 'Bad Loan'
    END AS loan_category,
    COUNT(id) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_received_amount
FROM financial_loan
GROUP BY loan_category;

-- Percentage of Bad Loans
SELECT 
    ROUND(
        100.0 * SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS bad_loan_percentage
FROM financial_loan;

-- Purpose-wise Loan Distribution
SELECT 
    purpose,
    COUNT(id) AS total_loans,
    SUM(loan_amount) AS total_funded_amount
FROM financial_loan
GROUP BY purpose
ORDER BY total_funded_amount DESC;

-- Grade-wise Loan Analysis
SELECT 
    grade,
    COUNT(id) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_received_amount,
    ROUND(AVG(int_rate), 2) AS avg_interest_rate
FROM financial_loan
GROUP BY grade
ORDER BY grade;

-- Term-wise Loan Analysis
SELECT 
    term,
    COUNT(id) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_received_amount
FROM financial_loan;


-- Interest Rate Category Analysis
SELECT 
    CASE
        WHEN int_rate < 0.10 THEN 'Low Interest'
        WHEN int_rate BETWEEN 0.10 AND 0.15 THEN 'Medium Interest'
        ELSE 'High Interest'
    END AS interest_category,
    COUNT(id) AS total_loans,
    SUM(loan_amount) AS total_funded_amount
FROM financial_loan
GROUP BY interest_category;

-- Income Group Analysis
SELECT 
    CASE
        WHEN annual_income < 50000 THEN 'Low Income'
        WHEN annual_income BETWEEN 50000 AND 100000 THEN 'Middle Income'
        ELSE 'High Income'
    END AS income_group,
    COUNT(id) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    ROUND(AVG(int_rate), 2) AS avg_interest_rate
FROM financial_loan
GROUP BY income_group
ORDER BY total_loans DESC;   

-- Rank States by Loan Amount
SELECT 
    address_state,
    SUM(loan_amount) AS total_funded_amount,
    RANK() OVER (ORDER BY SUM(loan_amount) DESC) AS state_rank
FROM financial_loan
GROUP BY address_state;

-- Compare Loan Amount with State Average
SELECT 
    id,
    address_state,
    loan_amount,
    ROUND(AVG(loan_amount) OVER (PARTITION BY address_state), 2) AS state_avg_loan,
    ROUND(loan_amount - AVG(loan_amount) OVER (PARTITION BY address_state), 2) AS difference_from_avg
FROM financial_loan;

-- Grade-wise Default Ranking
SELECT 
    grade,
    COUNT(CASE WHEN loan_status = 'Charged Off' THEN 1 END) AS charged_off_count,
    COUNT(*) AS total_loans,
    ROUND(100.0 * COUNT(CASE WHEN loan_status = 'Charged Off' THEN 1 END) / COUNT(*), 2) AS default_rate
FROM financial_loan
GROUP BY grade
ORDER BY default_rate DESC;