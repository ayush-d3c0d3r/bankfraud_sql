/* -----------------------------------------------------------
   1. DROP EXISTING TABLES
----------------------------------------------------------- */
DROP TABLE IF EXISTS FraudFlags;
DROP TABLE IF EXISTS Transactions;
DROP TABLE IF EXISTS Accounts;
DROP TABLE IF EXISTS Customers;

/* -----------------------------------------------------------
   2. CREATE TABLES
----------------------------------------------------------- */
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE Accounts (
    account_id INT PRIMARY KEY,
    customer_id INT,
    account_type VARCHAR(20),
    balance DECIMAL(12,2),
    FOREIGN KEY(customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Transactions (
    txn_id INT PRIMARY KEY,
    account_id INT,
    amount DECIMAL(12,2),
    txn_type VARCHAR(10),
    txn_date DATE,
    location VARCHAR(50),
    FOREIGN KEY(account_id) REFERENCES Accounts(account_id)
);

CREATE TABLE FraudFlags (
    flag_id INT PRIMARY KEY,
    txn_id INT,
    reason VARCHAR(255),
    FOREIGN KEY(txn_id) REFERENCES Transactions(txn_id)
);

/* -----------------------------------------------------------
   3. INSERT SAMPLE DATA
----------------------------------------------------------- */
INSERT INTO Customers VALUES
(1,'Ayush','Bhubaneswar','2023-01-01'),
(2,'Raghav','Mumbai','2023-02-10'),
(3,'Tina','Delhi','2023-03-05');

INSERT INTO Accounts VALUES
(101,1,'Savings',50000),
(102,2,'Savings',120000),
(103,3,'Current',200000);

INSERT INTO Transactions VALUES
(1,101,5000,'Debit','2024-01-10','Bhubaneswar'),
(2,101,45000,'Debit','2024-01-10','Bhubaneswar'),
(3,101,200,'Debit','2024-01-10','Cuttack'),

(4,102,100000,'Debit','2024-01-05','Mumbai'),
(5,102,50000,'Credit','2024-01-08','Pune'),

(6,103,150000,'Debit','2024-01-12','Delhi'),
(7,103,100,'Debit','2024-01-12','Chennai');

INSERT INTO FraudFlags VALUES
(1,4,'High value transaction'),
(2,6,'Suspicious withdrawal');

/* -----------------------------------------------------------
   4. QUERY 1 – High value transactions
----------------------------------------------------------- */
SELECT * FROM Transactions
WHERE amount > 50000;

/* -----------------------------------------------------------
   5. QUERY 2 – Transactions in two cities on same day
----------------------------------------------------------- */
SELECT t1.account_id, t1.location AS loc1, t2.location AS loc2, t1.txn_date
FROM Transactions t1
JOIN Transactions t2 
ON t1.account_id = t2.account_id 
AND t1.txn_id <> t2.txn_id
AND t1.txn_date = t2.txn_date
WHERE t1.location <> t2.location;

/* -----------------------------------------------------------
   6. QUERY 3 – Total debit per account
----------------------------------------------------------- */
SELECT account_id, SUM(amount) AS total_debit
FROM Transactions
WHERE txn_type = 'Debit'
GROUP BY account_id;

/* -----------------------------------------------------------
   7. QUERY 4 – Debit > 50% of account balance
----------------------------------------------------------- */
SELECT a.account_id, a.balance, SUM(t.amount) AS debit_sum
FROM Accounts a
JOIN Transactions t ON a.account_id = t.account_id
WHERE t.txn_type = 'Debit'
GROUP BY a.account_id, a.balance
HAVING debit_sum > (a.balance * 0.5);

/* -----------------------------------------------------------
   8. QUERY 5 – Multiple transactions on the same day
----------------------------------------------------------- */
SELECT customer_id, COUNT(*) AS txn_count, txn_date
FROM Accounts a
JOIN Transactions t ON a.account_id = t.account_id
GROUP BY customer_id, txn_date
HAVING COUNT(*) >= 2;

/* -----------------------------------------------------------
   9. QUERY 6 – Transactions by city
----------------------------------------------------------- */
SELECT location, COUNT(*) AS total_txns
FROM Transactions
GROUP BY location;

/* -----------------------------------------------------------
   10. QUERY 7 – Credits vs Debits per account
----------------------------------------------------------- */
SELECT account_id,
SUM(CASE WHEN txn_type = 'Credit' THEN amount ELSE 0 END) AS total_credit,
SUM(CASE WHEN txn_type = 'Debit' THEN amount ELSE 0 END) AS total_debit
FROM Transactions
GROUP BY account_id;

/* -----------------------------------------------------------
   11. QUERY 8 – Customer risk score
----------------------------------------------------------- */
SELECT 
    c.customer_id,
    c.name,
    COUNT(DISTINCT f.flag_id) AS fraud_flags,
    COUNT(CASE WHEN t.amount > 50000 THEN 1 END) AS high_value_txns,
    (COUNT(DISTINCT f.flag_id) + 
     COUNT(CASE WHEN t.amount > 50000 THEN 1 END)) AS risk_score
FROM Customers c
LEFT JOIN Accounts a ON c.customer_id = a.customer_id
LEFT JOIN Transactions t ON a.account_id = t.account_id
LEFT JOIN FraudFlags f ON t.txn_id = f.txn_id
GROUP BY c.customer_id, c.name;

/* -----------------------------------------------------------
   12. QUERY 9 – Biggest debit per customer
----------------------------------------------------------- */
SELECT c.customer_id, c.name, MAX(t.amount) AS biggest_debit
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
JOIN Transactions t ON a.account_id = t.account_id
WHERE t.txn_type = 'Debit'
GROUP BY c.customer_id, c.name;

/* -----------------------------------------------------------
   13. QUERY 10 – Total suspicious transactions
----------------------------------------------------------- */
SELECT COUNT(*) AS suspicious_count FROM FraudFlags;

/* -----------------------------------------------------------
   14. QUERY 11 – Detailed flagged transactions
----------------------------------------------------------- */
SELECT f.flag_id, c.name, t.amount, t.location, f.reason
FROM FraudFlags f
JOIN Transactions t ON f.txn_id = t.txn_id
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id;

/* -----------------------------------------------------------
   15. QUERY 12 – Accounts with > 3 transactions
----------------------------------------------------------- */
SELECT account_id, COUNT(*) AS total_txns
FROM Transactions
GROUP BY account_id
HAVING COUNT(*) > 3;

/* -----------------------------------------------------------
   16. QUERY 13 – Customers transacting in 2 different cities
----------------------------------------------------------- */
SELECT DISTINCT c.customer_id, c.name
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
JOIN Transactions t1 ON a.account_id = t1.account_id
JOIN Transactions t2 ON a.account_id = t2.account_id
WHERE t1.location <> t2.location;

/* -----------------------------------------------------------
   17. QUERY 14 – Monthly transaction summary
----------------------------------------------------------- */
SELECT 
    DATE_FORMAT(txn_date, '%Y-%m') AS month,
    COUNT(*) AS total_txns,
    SUM(amount) AS total_amount
FROM Transactions
GROUP BY DATE_FORMAT(txn_date, '%Y-%m');

/* -----------------------------------------------------------
   18. QUERY 15 – Total balance per customer
----------------------------------------------------------- */
SELECT c.customer_id, c.name, SUM(a.balance) AS customer_balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.name;
