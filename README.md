![Personal Finance Tracking System](personal_finance_tracking.png)

# Personal Finance Tracker & Spending Analysis using MySQL

A relational database that tracks users' bank accounts, wallets and credit cards, records every income and expense, compares spending against monthly budgets, and monitors savings goals. SQL queries then turn this data into insights such as spending by category, savings rate and budget overruns.

## Project Overview

The database has **seven tables**: `users`, `account_types`, `accounts`, `categories`, `transactions`, `budgets` and `savings_goals`. It holds 10 users, 24 accounts, 1,452 transactions (January to June 2026), 420 monthly budgets and 12 savings goals.

## Key Objectives

1. **User management:** store user profiles.
2. **Account management:** track bank accounts, wallets, cash and credit cards with balances.
3. **Transaction tracking:** record income and expenses by category and payment mode.
4. **Budget planning:** set monthly limits per category and compare them with actual spending.
5. **Goal tracking:** monitor progress towards savings goals.
6. **Analysis and reporting:** use SQL to answer real money questions.

## Tools & Technologies

- MySQL 8.0 and MySQL Workbench
- SQL (DDL, DML, joins, subqueries, CASE, window functions, CTEs)

## Database Design

### ER Diagram

![ER Diagram](er_diagram.png)

### `users`

| Column | Data Type | Description |
| --- | --- | --- |
| user_id | INT | Primary Key - unique user identifier |
| user_name | VARCHAR(100) | User's full name |
| date_of_birth | DATE | Date of birth |
| city | VARCHAR(50) | City |
| email | VARCHAR(100) | Unique email address |
| gender | VARCHAR(10) | Gender |
| registration_date | DATE | Date the user joined the tracker |

### `account_types`

| Column | Data Type | Description |
| --- | --- | --- |
| account_type_id | INT | Primary Key |
| account_type | VARCHAR(50) | Savings, Current, Credit Card, Cash Wallet, UPI Wallet |
| description | VARCHAR(200) | Short description |

### `accounts`

| Column | Data Type | Description |
| --- | --- | --- |
| account_id | INT | Primary Key |
| user_id | INT | Foreign Key -> users(user_id) |
| account_type_id | INT | Foreign Key -> account_types(account_type_id) |
| account_name | VARCHAR(100) | Name of the account, e.g. HDFC Savings |
| opening_balance | DECIMAL(12,2) | Balance when tracking started |
| current_balance | DECIMAL(12,2) | Opening balance + income - expenses (negative on a credit card = amount owed) |
| opening_date | DATE | Account opening date |
| account_status | VARCHAR(20) | Active / Closed |

### `categories`

| Column | Data Type | Description |
| --- | --- | --- |
| category_id | INT | Primary Key |
| category_name | VARCHAR(50) | Salary, Rent, Groceries, ... |
| category_type | VARCHAR(10) | Income or Expense |

### `transactions`

| Column | Data Type | Description |
| --- | --- | --- |
| transaction_id | INT | Primary Key |
| account_id | INT | Foreign Key -> accounts(account_id) |
| category_id | INT | Foreign Key -> categories(category_id) |
| transaction_type | VARCHAR(10) | Income or Expense |
| amount | DECIMAL(12,2) | Transaction amount (always positive) |
| transaction_date | DATE | Date of transaction |
| description | VARCHAR(200) | Short note |
| payment_mode | VARCHAR(20) | UPI, Card, Cash or Net Banking |

### `budgets`

| Column | Data Type | Description |
| --- | --- | --- |
| budget_id | INT | Primary Key |
| user_id | INT | Foreign Key -> users(user_id) |
| category_id | INT | Foreign Key -> categories(category_id) |
| budget_month | DATE | First day of the budget month |
| budget_amount | DECIMAL(12,2) | Planned spending limit |

### `savings_goals`

| Column | Data Type | Description |
| --- | --- | --- |
| goal_id | INT | Primary Key |
| user_id | INT | Foreign Key -> users(user_id) |
| goal_name | VARCHAR(100) | e.g. Emergency Fund |
| target_amount | DECIMAL(12,2) | Amount to reach |
| saved_amount | DECIMAL(12,2) | Amount saved so far |
| start_date | DATE | Goal start date |
| target_date | DATE | Deadline |
| goal_status | VARCHAR(20) | In Progress / Achieved / Behind Schedule |

## Relationships

- One user has many accounts (`users` 1:N `accounts`)
- One account type classifies many accounts (`account_types` 1:N `accounts`)
- One account has many transactions (`accounts` 1:N `transactions`)
- One category tags many transactions (`categories` 1:N `transactions`)
- One user has many budgets and goals (`users` 1:N `budgets`, `users` 1:N `savings_goals`)
- One category has many budgets (`categories` 1:N `budgets`)

## How to Run

1. Open MySQL Workbench and run `personal_finance_tracker.sql`. It creates the database, tables and data.
2. Run the queries from `queries.sql` one by one.

## SQL Query Tasks

### Q1. Display only user names and their cities.

```sql
SELECT user_name, city FROM users;
```

**Output:**

![Query 1 output](PFTS_Docs/query1.png)

### Q2. Find users born after 1 January 1999.

```sql
SELECT * FROM users WHERE date_of_birth > '1999-01-01';
```

**Output:**

![Query 2 output](PFTS_Docs/query2.png)

### Q3. Display users whose names start with the letter 'A'.

```sql
SELECT * FROM users WHERE user_name LIKE 'A%';
```

**Output:**

![Query 3 output](PFTS_Docs/query3.png)

### Q4. Find the total number of users in each city.

```sql
SELECT city, COUNT(*) AS total_users
FROM users
GROUP BY city;
```

**Output:**

![Query 4 output](PFTS_Docs/query4.png)

### Q5. Find the account with the highest opening balance.

```sql
SELECT * FROM accounts
WHERE opening_balance = (SELECT MAX(opening_balance) FROM accounts);
```

**Output:**

![Query 5 output](PFTS_Docs/query5.png)

### Q6. Find the largest transaction amount for each transaction type.

```sql
SELECT transaction_type, MAX(amount) AS max_amount
FROM transactions
GROUP BY transaction_type;
```

**Output:**

![Query 6 output](PFTS_Docs/query6.png)

### Q7. Find the total amount of all expenses recorded.

```sql
SELECT SUM(amount) AS total_expenses
FROM transactions
WHERE transaction_type = 'Expense';
```

**Output:**

![Query 7 output](PFTS_Docs/query7.png)

### Q8. Find all savings goals that are behind schedule.

```sql
SELECT * FROM savings_goals WHERE goal_status = 'Behind Schedule';
```

**Output:**

![Query 8 output](PFTS_Docs/query8.png)

### Q9. Display user names along with their account names and current balances.

```sql
SELECT u.user_name, a.account_name, a.current_balance
FROM users u
INNER JOIN accounts a ON u.user_id = a.user_id;
```

**Output:**

![Query 9 output](PFTS_Docs/query9.png)

### Q10. Display user names, account type and account name for every account.

```sql
SELECT u.user_name, at.account_type, a.account_name
FROM users u
INNER JOIN accounts a ON u.user_id = a.user_id
INNER JOIN account_types at ON a.account_type_id = at.account_type_id;
```

**Output:**

![Query 10 output](PFTS_Docs/query10.png)

### Q11. Find the total balance held by each user across all active accounts.

```sql
SELECT u.user_id, u.user_name, SUM(a.current_balance) AS total_balance
FROM users u
INNER JOIN accounts a ON u.user_id = a.user_id
WHERE a.account_status = 'Active'
GROUP BY u.user_id, u.user_name;
```

**Output:**

![Query 11 output](PFTS_Docs/query11.png)

### Q12. Find the number of accounts held by each user (include users with zero accounts).

```sql
SELECT u.user_id, u.user_name, COUNT(a.account_id) AS total_accounts
FROM users u
LEFT JOIN accounts a ON u.user_id = a.user_id
GROUP BY u.user_id, u.user_name;
```

**Output:**

![Query 12 output](PFTS_Docs/query12.png)

### Q13. Find the total spending in each expense category, highest first.

```sql
SELECT c.category_name, SUM(t.amount) AS total_spent
FROM transactions t
INNER JOIN categories c ON t.category_id = c.category_id
WHERE t.transaction_type = 'Expense'
GROUP BY c.category_name
ORDER BY total_spent DESC;
```

**Output:**

![Query 13 output](PFTS_Docs/query13.png)

### Q14. Find pairs of users who live in the same city (avoid duplicate pairs).

```sql
SELECT u1.user_name AS user_1, u2.user_name AS user_2, u1.city
FROM users u1
JOIN users u2 ON u1.city = u2.city
WHERE u1.user_id < u2.user_id;
```

**Output:**

![Query 14 output](PFTS_Docs/query14.png)

### Q15. Find the total income and total expense of each user.

```sql
SELECT u.user_name,
       SUM(CASE WHEN t.transaction_type = 'Income'  THEN t.amount ELSE 0 END) AS total_income,
       SUM(CASE WHEN t.transaction_type = 'Expense' THEN t.amount ELSE 0 END) AS total_expense
FROM users u
JOIN accounts a     ON u.user_id = a.user_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY u.user_name;
```

**Output:**

![Query 15 output](PFTS_Docs/query15.png)

### Q16. Find the account with the second-highest current balance.

```sql
SELECT * FROM accounts
WHERE current_balance = (
    SELECT MAX(current_balance) FROM accounts
    WHERE current_balance < (SELECT MAX(current_balance) FROM accounts)
);
```

**Output:**

![Query 16 output](PFTS_Docs/query16.png)

### Q17. Find users who have never recorded any transaction in the 'Travel' category.

```sql
SELECT user_name FROM users
WHERE user_id NOT IN (
    SELECT a.user_id
    FROM accounts a
    JOIN transactions t ON a.account_id = t.account_id
    JOIN categories c   ON t.category_id = c.category_id
    WHERE c.category_name = 'Travel'
);
```

**Output:**

![Query 17 output](PFTS_Docs/query17.png)

### Q18. Find expense transactions that are larger than the average expense amount.

```sql
SELECT transaction_id, account_id, category_id, amount, transaction_date
FROM transactions
WHERE transaction_type = 'Expense'
  AND amount > (SELECT AVG(amount) FROM transactions WHERE transaction_type = 'Expense');
```

**Output:**

![Query 18 output](PFTS_Docs/query18.png)

### Q19. Classify accounts as High (above 1,00,000), Medium (50,000 to 1,00,000) or Low (below 50,000) balance and count each group.

```sql
SELECT CASE
         WHEN current_balance > 100000 THEN 'HIGH BALANCE'
         WHEN current_balance BETWEEN 50000 AND 100000 THEN 'MEDIUM BALANCE'
         ELSE 'LOW BALANCE'
       END AS balance_category,
       COUNT(*) AS total_accounts
FROM accounts
GROUP BY balance_category;
```

**Output:**

![Query 19 output](PFTS_Docs/query19.png)

### Q20. Show each payment mode with its number of income and expense transactions in separate columns.

```sql
SELECT payment_mode,
       SUM(CASE WHEN transaction_type = 'Income'  THEN 1 ELSE 0 END) AS income_count,
       SUM(CASE WHEN transaction_type = 'Expense' THEN 1 ELSE 0 END) AS expense_count
FROM transactions
GROUP BY payment_mode;
```

**Output:**

![Query 20 output](PFTS_Docs/query20.png)

### Q21. Show each goal status with the number of goals and the average completion percentage.

```sql
SELECT goal_status,
       COUNT(*) AS total_goals,
       ROUND(AVG(saved_amount / target_amount * 100), 2) AS avg_completion_pct
FROM savings_goals
GROUP BY goal_status;
```

**Output:**

![Query 21 output](PFTS_Docs/query21.png)

### Q22. Calculate the overall savings rate: (total income - total expense) / total income x 100.

```sql
SELECT ROUND(
         (SUM(CASE WHEN transaction_type = 'Income'  THEN amount ELSE 0 END)
        - SUM(CASE WHEN transaction_type = 'Expense' THEN amount ELSE 0 END))
        / SUM(CASE WHEN transaction_type = 'Income' THEN amount ELSE 0 END) * 100, 2
       ) AS savings_rate_pct
FROM transactions;
```

**Output:**

![Query 22 output](PFTS_Docs/query22.png)

### Q23. Rank all accounts by current balance, highest first.

```sql
SELECT account_id, account_name, current_balance,
       RANK() OVER (ORDER BY current_balance DESC) AS balance_rank
FROM accounts;
```

**Output:**

![Query 23 output](PFTS_Docs/query23.png)

### Q24. Find the top 2 highest expense categories for each user.

```sql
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
```

**Output:**

![Query 24 output](PFTS_Docs/query24.png)

### Q25. Show each transaction with the highest transaction amount of its account using PARTITION BY.

```sql
SELECT transaction_id, account_id, amount,
       MAX(amount) OVER (PARTITION BY account_id) AS highest_in_account
FROM transactions;
```

**Output:**

![Query 25 output](PFTS_Docs/query25.png)

### Q26. Calculate the running total of expenses for one user (user_id = 1) ordered by date.

```sql
SELECT t.transaction_id, t.transaction_date, t.amount,
       SUM(t.amount) OVER (ORDER BY t.transaction_date, t.transaction_id) AS running_expense
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
WHERE a.user_id = 1 AND t.transaction_type = 'Expense';
```

**Output:**

![Query 26 output](PFTS_Docs/query26.png)

### Q27. Show monthly total expense along with the previous month's expense and the month-over-month change.

```sql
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
```

**Output:**

![Query 27 output](PFTS_Docs/query27.png)

### Q28. Find the top three users by total expense amount.

```sql
SELECT u.user_id, u.user_name, SUM(t.amount) AS total_expense
FROM users u
JOIN accounts a     ON u.user_id = a.user_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_type = 'Expense'
GROUP BY u.user_id, u.user_name
ORDER BY total_expense DESC
LIMIT 3;
```

**Output:**

![Query 28 output](PFTS_Docs/query28.png)

### Q29. Compare budget vs actual spending for each user and category in March 2026 and flag overspending.

```sql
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
```

**Output:**

![Query 29 output](PFTS_Docs/query29.png)

### Q30. Using a CTE, find users whose total balance across all accounts exceeds 1,00,000.

```sql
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
```

**Output:**

![Query 30 output](PFTS_Docs/query30.png)

## Future Scope

- Add recurring transactions and bill reminders.
- Add a transfers table to move money between accounts.
- Create views, stored procedures and triggers that auto-update balances.
- Build a Power BI or Metabase dashboard.
