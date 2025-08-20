DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS transactions;
CREATE TABLE customers(customer_id INTEGER PRIMARY KEY, signup_date TEXT, is_premium INTEGER);
CREATE TABLE transactions(txn_id INTEGER PRIMARY KEY, customer_id INTEGER, txn_date TEXT, amount REAL, status TEXT);