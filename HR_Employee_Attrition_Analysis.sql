CREATE DATABASE IF NOT EXISTS hr_analytics;

USE hr_analytics;
SELECT * FROM employees_raw
LIMIT 10;
-- Check total employee records
SELECT COUNT(*) AS total_employees
FROM employees_raw;

-- Check table structure
DESCRIBE employees_raw;

-- Create a copy for data cleaning
CREATE TABLE employees_clean AS
SELECT * FROM employees_raw;

-- Correct the Age column name
ALTER TABLE employees_clean
RENAME COLUMN `ï»¿Age` TO Age;

-- Check for duplicate employees
SELECT EmployeeNumber, COUNT(*) AS duplicate_count
FROM employees_clean
GROUP BY EmployeeNumber
HAVING COUNT(*) > 1;

-- Check for missing values
SELECT
    COUNT(*) - COUNT(EmployeeNumber) AS missing_employee_id,
    COUNT(*) - COUNT(Age) AS missing_age,
    COUNT(*) - COUNT(Attrition) AS missing_attrition,
    COUNT(*) - COUNT(Department) AS missing_department,
    COUNT(*) - COUNT(MonthlyIncome) AS missing_income,
    COUNT(*) - COUNT(JobRole) AS missing_job_role
FROM employees_clean;

-- Check employee attrition status
SELECT Attrition, COUNT(*) AS employee_count
FROM employees_clean
GROUP BY Attrition;

-- Calculate overall attrition percentage
SELECT
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees_clean;

-- Department-wise attrition analysis
SELECT
    Department,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees_clean
GROUP BY Department
ORDER BY attrition_rate DESC;

-- Job role-wise attrition analysis
SELECT
    JobRole,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees_clean
GROUP BY JobRole
ORDER BY attrition_rate DESC;

-- Overtime vs employee attrition
SELECT
    OverTime,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees_clean
GROUP BY OverTime
ORDER BY attrition_rate DESC;

-- Age group-wise attrition analysis
SELECT
    CASE
        WHEN Age < 25 THEN 'Under 25'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55 and Above'
    END AS age_group,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees_clean
GROUP BY age_group
ORDER BY attrition_rate DESC;

-- Monthly income vs employee attrition
SELECT
    Attrition,
    COUNT(*) AS total_employees,
    ROUND(AVG(MonthlyIncome), 2) AS average_income,
    MIN(MonthlyIncome) AS minimum_income,
    MAX(MonthlyIncome) AS maximum_income
FROM employees_clean
GROUP BY Attrition;

-- Job satisfaction vs employee attrition
SELECT
    JobSatisfaction,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees_clean
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;

-- Department attrition ranking using CTE
WITH department_stats AS (
    SELECT
        Department,
        COUNT(*) AS total_employees,
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) AS employees_left,
        ROUND(
            SUM(CASE WHEN Attrition = 'Yes'
                THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
            2
        ) AS attrition_rate
    FROM employees_clean
    GROUP BY Department
)
SELECT *,
    DENSE_RANK() OVER (
        ORDER BY attrition_rate DESC
    ) AS attrition_rank
FROM department_stats
ORDER BY attrition_rank;

-- Income category analysis using subquery
SELECT
    CASE
        WHEN MonthlyIncome < (
            SELECT AVG(MonthlyIncome)
            FROM employees_clean
        ) THEN 'Below Average'
        ELSE 'Average and Above'
    END AS income_category,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees_clean
GROUP BY income_category
ORDER BY attrition_rate DESC;

-- Create a view for Power BI dashboard

CREATE OR REPLACE VIEW vw_hr_dashboard AS
SELECT *,
    CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END AS attrition_flag,
    CASE
        WHEN Age < 25 THEN 'Under 25'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55 and Above'
    END AS age_group
FROM employees_clean;

-- Validate the dashboard view

SELECT
    COUNT(*) AS total_employees,
    SUM(attrition_flag) AS employees_left,
    ROUND(AVG(attrition_flag) * 100, 2) AS attrition_rate
FROM hr_analytics.vw_hr_dashboard;