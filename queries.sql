-- Personal Finance Tracker: 30 SQL query tasks (MySQL 8.0)
USE personal_finance_tracker;

-- Q1. Display only user names and their cities.
SELECT user_name, city FROM users;

-- Q2. Find users born after 1 January 1999.
SELECT * FROM users WHERE date_of_birth > '1999-01-01';

-- Q3. Display users whose names start with the letter 'A'.
SELECT * FROM users WHERE user_name LIKE 'A%';

-- Q4. Find the total number of users in each city.
SELECT city, COUNT(*) AS total_users
FROM users
GROUP BY city;

-- Q5. Find the account with the highest opening balance.
SELECT * FROM accounts
WHERE opening_balance = (SELECT MAX(opening_balance) FROM accounts);

-- Q6. Find the largest transaction amount for each transaction type.
SELECT transaction_type, MAX(amount) AS max_amount
FROM transactions
GROUP BY transaction_type;

-- Q7. Find the total amount of all expenses recorded.
SELECT SUM(amount) AS total_expenses
FROM transactions
WHERE transaction_type = 'Expense';

-- Q8. Find all savings goals that are behind schedule.
SELECT * FROM savings_goals WHERE goal_status = 'Behind Schedule';

-- Q9. Display user names along with their account names and current balances.
SELECT u.user_name, a.account_name, a.current_balance
FROM users u
INNER JOIN accounts a ON u.user_id = a.user_id;

-- Q10. Display user names, account type and account name for every account.
SELECT u.user_name, at.account_type, a.account_name
FROM users u
INNER JOIN accounts a ON u.user_id = a.user_id
INNER JOIN account_types at ON a.account_type_id = at.account_type_id;

-- Q11. Find the total balance held by each user across all active accounts.
SELECT u.user_id, u.user_name, SUM(a.current_balance) AS total_balance
FROM users u
INNER JOIN accounts a ON u.user_id = a.user_id
WHERE a.account_status = 'Active'
GROUP BY u.user_id, u.user_name;

-- Q12. Find the number of accounts held by each user (include users with zero accounts).
SELECT u.user_id, u.user_name, COUNT(a.account_id) AS total_accounts
FROM users u
LEFT JOIN accounts a ON u.user_id = a.user_id
GROUP BY u.user_id, u.user_name;

-- Q13. Find the total spending in each expense category, highest first.
SELECT c.category_name, SUM(t.amount) AS total_spent
FROM transactions t
INNER JOIN categories c ON t.category_id = c.category_id
WHERE t.transaction_type = 'Expense'
GROUP BY c.category_name
ORDER BY total_spent DESC;

-- Q14. Find pairs of users who live in the same city (avoid duplicate pairs).
SELECT u1.user_name AS user_1, u2.user_name AS user_2, u1.city
FROM users u1
JOIN users u2 ON u1.city = u2.city
WHERE u1.user_id < u2.user_id;

-- Q15. Find the total income and total expense of each user.
SELECT u.user_name,
       SUM(CASE WHEN t.transaction_type = 'Income'  THEN t.amount ELSE 0 END) AS total_income,
       SUM(CASE WHEN t.transaction_type = 'Expense' THEN t.amount ELSE 0 END) AS total_expense
FROM users u
JOIN accounts a     ON u.user_id = a.user_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY u.user_name;

-- Q16. Find the account with the second-highest current balance.
SELECT * FROM accounts
WHERE current_balance = (
    SELECT MAX(current_balance) FROM accounts
    WHERE current_balance < (SELECT MAX(current_balance) FROM accounts)
);

-- Q17. Find users who have never recorded any transaction in the 'Travel' category.
SELECT user_name FROM users
WHERE user_id NOT IN (
    SELECT a.user_id
    FROM accounts a
    JOIN transactions t ON a.account_id = t.account_id
    JOIN categories c   ON t.category_id = c.category_id
    WHERE c.category_name = 'Travel'
);

-- Q18. Find expense transactions that are larger than the average expense amount.
SELECT transaction_id, account_id, category_id, amount, transaction_date
FROM transactions
WHERE transaction_type = 'Expense'
  AND amount > (SELECT AVG(amount) FROM transactions WHERE transaction_type = 'Expense');

-- Q19. Classify accounts as High (above 1,00,000), Medium (50,000 to 1,00,000) or Low (below 50,000) balance and count each group.
SELECT CASE
         WHEN current_balance > 100000 THEN 'HIGH BALANCE'
         WHEN current_balance BETWEEN 50000 AND 100000 THEN 'MEDIUM BALANCE'
         ELSE 'LOW BALANCE'
       END AS balance_category,
       COUNT(*) AS total_accounts
FROM accounts
GROUP BY balance_category;

-- Q20. Show each payment mode with its number of income and expense transactions in separate columns.
SELECT payment_mode,
       SUM(CASE WHEN transaction_type = 'Income'  THEN 1 ELSE 0 END) AS income_count,
       SUM(CASE WHEN transaction_type = 'Expense' THEN 1 ELSE 0 END) AS expense_count
FROM transactions
GROUP BY payment_mode;

-- Q21. Show each goal status with the number of goals and the average completion percentage.
SELECT goal_status,
       COUNT(*) AS total_goals,
       ROUND(AVG(saved_amount / target_amount * 100), 2) AS avg_completion_pct
FROM savings_goals
GROUP BY goal_status;

-- Q22. Calculate the overall savings rate: (total income - total expense) / total income x 100.
SELECT ROUND(
         (SUM(CASE WHEN transaction_type = 'Income'  THEN amount ELSE 0 END)
        - SUM(CASE WHEN transaction_type = 'Expense' THEN amount ELSE 0 END))
        / SUM(CASE WHEN transaction_type = 'Income' THEN amount ELSE 0 END) * 100, 2
       ) AS savings_rate_pct
FROM transactions;

-- Q23. Rank all accounts by current balance, highest first.
SELECT account_id, account_name, current_balance,
       RANK() OVER (ORDER BY current_balance DESC) AS balance_rank
FROM accounts;

-- Q24. Find the top 2 highest expense categories for each user.
SELECT * FROM (
    SELECT a.user_id, c.category_name, SUM(t.amount) AS total_spent,
           DENSE_RANK() OVER (PARTITION BY a.user_id ORDER BY SUM(t.amount) DESC) AS category_rank
    FROM transactions t
    JOIN accounts a   ON t.account_id = a.account_id
    JOIN categories c ON t.category_id = c.category_id
    WHERE t.transaction_type = 'Expense'
    GROUP BY a.user_id, c.category_name
) ranked
WHERE category_rank <= 2;

-- Q25. Show each transaction with the highest transaction amount of its account using PARTITION BY.
SELECT transaction_id, account_id, amount,
       MAX(amount) OVER (PARTITION BY account_id) AS highest_in_account
FROM transactions;

-- Q26. Calculate the running total of expenses for one user (user_id = 1) ordered by date.
SELECT t.transaction_id, t.transaction_date, t.amount,
       SUM(t.amount) OVER (ORDER BY t.transaction_date, t.transaction_id) AS running_expense
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
WHERE a.user_id = 1 AND t.transaction_type = 'Expense';

-- Q27. Show monthly total expense along with the previous month's expense and the month-over-month change.
WITH monthly AS (
    SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS month, SUM(amount) AS total_expense
    FROM transactions
    WHERE transaction_type = 'Expense'
    GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
)
SELECT month, total_expense,
       LAG(total_expense) OVER (ORDER BY month) AS previous_month,
       total_expense - LAG(total_expense) OVER (ORDER BY month) AS change_amount
FROM monthly;

-- Q28. Find the top three users by total expense amount.
SELECT u.user_id, u.user_name, SUM(t.amount) AS total_expense
FROM users u
JOIN accounts a     ON u.user_id = a.user_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_type = 'Expense'
GROUP BY u.user_id, u.user_name
ORDER BY total_expense DESC
LIMIT 3;

-- Q29. Compare budget vs actual spending for each user and category in March 2026 and flag overspending.
WITH actual AS (
    SELECT a.user_id, t.category_id, SUM(t.amount) AS spent
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    WHERE t.transaction_type = 'Expense'
      AND t.transaction_date >= '2026-03-01' AND t.transaction_date < '2026-04-01'
    GROUP BY a.user_id, t.category_id
)
SELECT u.user_name, c.category_name, b.budget_amount, COALESCE(ac.spent, 0) AS spent,
       CASE WHEN COALESCE(ac.spent, 0) > b.budget_amount THEN 'OVER BUDGET' ELSE 'WITHIN BUDGET' END AS status
FROM budgets b
JOIN users u      ON b.user_id = u.user_id
JOIN categories c ON b.category_id = c.category_id
LEFT JOIN actual ac ON ac.user_id = b.user_id AND ac.category_id = b.category_id
WHERE b.budget_month = '2026-03-01'
ORDER BY u.user_name, c.category_name;

-- Q30. Using a CTE, find users whose total balance across all accounts exceeds 1,00,000.
WITH user_balance AS (
    SELECT user_id, SUM(current_balance) AS total_balance
    FROM accounts
    GROUP BY user_id
)
SELECT u.user_name, ub.total_balance
FROM user_balance ub
JOIN users u ON u.user_id = ub.user_id
WHERE ub.total_balance > 100000
ORDER BY ub.total_balance DESC;

