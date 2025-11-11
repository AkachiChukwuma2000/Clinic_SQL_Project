# 🏥 Healthcare SQL Project: Hospital Patient Management

This project simulates a **hospital database** for managing patient admissions, treatments, and billing records using **SQL**.

---

## 🎯 Project Overview
The goal of this project is to:

- Design a relational database for hospital operations.
- Execute SQL queries to analyze patient, treatment, and billing data.
- Generate actionable insights from the data.

---

## 🧩 Database Schema
The project consists of the following tables:

1. **patients** – patient demographic information.
2. **admissions** – tracks hospital visits and admission dates.
3. **treatments** – stores medical procedures and associated costs.
4. **billing** – stores payment details and outstanding balances.

---

## 🧠 Key SQL Objectives
1. Retrieve all patient admission histories.
2. Calculate total revenue per treatment type.
3. Find average length of stay by diagnosis.
4. Identify top-paying patients.
5. Analyze monthly billing performance.
6. Detect patients with unpaid bills.

---

## 🧮 Example SQL Query
```sql
-- Total revenue per treatment type
SELECT 
    t.treatment_name,
    SUM(b.amount_paid) AS total_revenue
FROM treatments t
JOIN billing b ON t.treatment_id = b.treatment_id
GROUP BY t.treatment_name
ORDER BY total_revenue DESC;
