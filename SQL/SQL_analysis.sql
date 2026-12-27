
-- ==========================================
-- HR ANALYTICS PROJECT
-- ==========================================

-- 1. Create database

CREATE DATABASE hr_analytics_db;

-- 2. Select database

USE hr_analytics_db;

-- 3. Verify database

SHOW DATABASES;

SELECT DATABASE();


-- employees table:

CREATE TABLE employees (
    Age INT,
    Attrition VARCHAR(5),
    BusinessTravel VARCHAR(30),
    DailyRate INT,
    Department VARCHAR(100),
    DistanceFromHome INT,
    Education INT,
    EducationField VARCHAR(100),
    EmployeeCount INT,
    EmployeeNumber INT PRIMARY KEY,
    EnvironmentSatisfaction INT,
    Gender VARCHAR(15),
    HourlyRate INT,
    JobInvolvement INT,
    JobLevel INT,
    JobRole VARCHAR(100),
    JobSatisfaction INT,
    MaritalStatus VARCHAR(30),
    MonthlyIncome DECIMAL(10,2),
    MonthlyRate INT,
    NumCompaniesWorked INT,
    Over18 VARCHAR(5),
    OverTime VARCHAR(5),
    PercentSalaryHike INT,
    PerformanceRating INT,
    RelationshipSatisfaction INT,
    StandardHours INT,
    StockOptionLevel INT,
    TotalWorkingYears INT,
    TrainingTimesLastYear INT,
    WorkLifeBalance INT,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT
);

-- Verify table structure

DESCRIBE employees;
show tables;
select * from employees;

-- ####################################################################################

-- 1. Check total records

SELECT COUNT(*) AS total_employees
FROM employees;


-- 2. Check all columns

SELECT *
FROM employees;


-- 3. Check first 10 records

SELECT *
FROM employees
LIMIT 10;


-- 4. Check unique employee IDs

SELECT
    COUNT(EmployeeNumber) AS total_ids,
    COUNT(DISTINCT EmployeeNumber) AS unique_ids
FROM employees;


-- 5. Check departments

SELECT DISTINCT Department
FROM employees;


-- 6. Check gender categories

SELECT DISTINCT Gender
FROM employees;


-- 7. Check attrition categories

SELECT DISTINCT Attrition
FROM employees;


-- 8. Check NULL values in important columns

SELECT
    SUM(Age IS NULL) AS missing_age,
    SUM(Department IS NULL) AS missing_department,
    SUM(MonthlyIncome IS NULL) AS missing_income,
    SUM(Gender IS NULL) AS missing_gender,
    SUM(Attrition IS NULL) AS missing_attrition
FROM employees;


-- 9. Check duplicate employee IDs (here employee id is employee number)

SELECT
    EmployeeNumber,
    COUNT(*) AS occurrences
FROM employees
GROUP BY EmployeeNumber
HAVING COUNT(*) > 1;


-- 10. Check salary range

SELECT
    MIN(MonthlyIncome) AS minimum_salary,
    MAX(MonthlyIncome) AS maximum_salary,
    AVG(MonthlyIncome) AS average_salary
FROM employees;



-- ####################################################################################



-- SQL Task:

--  Retrieve the total number of employees in each department.
SELECT
    Department,
    COUNT(EmployeeNumber) AS total_employees
FROM employees
GROUP BY Department
ORDER BY total_employees DESC;


--  Find the average salary department-wise.

SELECT
    Department,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary
FROM employees
GROUP BY Department
ORDER BY average_salary DESC;


--  Identify the top 10 highest-paid employees.

SELECT
    EmployeeNumber,
    Department,
    JobRole,
    MonthlyIncome
FROM employees
ORDER BY MonthlyIncome DESC
LIMIT 10;


--  Calculate the average years of experience by department.

SELECT
    Department,
    ROUND(AVG(TotalWorkingYears), 2)
        AS average_experience
FROM employees
GROUP BY Department
ORDER BY average_experience DESC;



--  Find employees with the highest performance rating.

SELECT
    MAX(PerformanceRating) AS highest_rating
FROM employees;

SELECT
    EmployeeNumber,
    Department,
    JobRole,
    PerformanceRating,
    MonthlyIncome
FROM employees
WHERE PerformanceRating = (
    SELECT MAX(PerformanceRating)
    FROM employees
);


--   Count employees based on work mode (Remote, Hybrid, Office).
-- there is no work mode column in the dataset
-- instead,

-- Employee distribution by overtime

SELECT
    OverTime,
    COUNT(EmployeeNumber) AS total_employees
FROM employees
GROUP BY OverTime;


-- Employee distribution by business travel

SELECT
    BusinessTravel,
    COUNT(EmployeeNumber) AS total_employees
FROM employees
GROUP BY BusinessTravel
ORDER BY total_employees DESC;



--  Identify departments with the highest employee attrition.

SELECT
    Department,
    COUNT(*) AS total_employees,
    SUM(
        CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END
    ) AS employees_left,
    
    ROUND(
        SUM(
            CASE
                WHEN Attrition = 'Yes' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees
GROUP BY Department
ORDER BY attrition_rate DESC;


--  Rank employees based on salary within each department.

SELECT
    EmployeeNumber,
    Department,
    JobRole,
    MonthlyIncome,
    DENSE_RANK() OVER (
        PARTITION BY Department
        ORDER BY MonthlyIncome DESC
    ) AS salary_rank
FROM employees;

-- To see only the top three salary ranks in each department:

WITH salary_ranking AS (
    SELECT
        EmployeeNumber,
        Department,
        JobRole,
        MonthlyIncome,
        DENSE_RANK() OVER (
            PARTITION BY Department
            ORDER BY MonthlyIncome DESC
        ) AS salary_rank
    FROM employees
)
SELECT *
FROM salary_ranking
WHERE salary_rank <= 3;


--  Find employees earning above the company average salary.

SELECT
    EmployeeNumber,
    Department,
    JobRole,
    MonthlyIncome
FROM employees
WHERE MonthlyIncome > (
    SELECT AVG(MonthlyIncome)
    FROM employees
)
ORDER BY MonthlyIncome DESC;


--  Calculate gender-wise employee distribution. 

SELECT
    Gender,
    COUNT(EmployeeNumber) AS total_employees,
    ROUND(
        COUNT(EmployeeNumber) * 100.0 /
        (SELECT COUNT(*) FROM employees),
        2
    ) AS percentage
FROM employees
GROUP BY Gender;



-- ####################################################################################

-- Attrition by overtime

SELECT
    OverTime,
    COUNT(*) AS total_employees,
    SUM(
        CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END
    ) AS employees_left,
    ROUND(
        SUM(CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees
GROUP BY OverTime;


-- Salary analysis by education level
-- Education codes in this dataset:
-- 		Code	Education level
-- 		1		Below College
-- 		2		College
-- 		3		Bachelor
-- 		4		Master
-- 		5		Doctor

-- Convert numeric values into labels using SQL:
 
SELECT
    EmployeeNumber,
    Education,
    CASE
        WHEN Education = 1 THEN 'Below College'
        WHEN Education = 2 THEN 'College'
        WHEN Education = 3 THEN 'Bachelor'
        WHEN Education = 4 THEN 'Master'
        WHEN Education = 5 THEN 'Doctor'
    END AS Education_Level
FROM employees;


SELECT
    Education,
    COUNT(*) AS total_employees,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    MAX(MonthlyIncome) AS highest_salary
FROM employees
GROUP BY Education
ORDER BY Education;


SELECT
    CASE
        WHEN Education = 1 THEN 'Below College'
        WHEN Education = 2 THEN 'College'
        WHEN Education = 3 THEN 'Bachelor'
        WHEN Education = 4 THEN 'Master'
        WHEN Education = 5 THEN 'Doctor'
    END AS Education_Level,
    COUNT(*) AS Total_Employees,
    ROUND(AVG(MonthlyIncome), 2) AS Average_Monthly_Income,
    MAX(MonthlyIncome) AS Highest_Monthly_Income,
    MIN(MonthlyIncome) AS Lowest_Monthly_Income
FROM employees
GROUP BY Education
ORDER BY Education;


-- Attrition by job role:

SELECT
    JobRole,
    COUNT(*) AS total_employees,
    SUM(CASE
        WHEN Attrition = 'Yes' THEN 1
        ELSE 0
    END) AS employees_left,
    ROUND(
        SUM(CASE
            WHEN Attrition = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS attrition_rate
FROM employees
GROUP BY JobRole
ORDER BY attrition_rate DESC;



-- Employee salary categories:

SELECT
    EmployeeNumber,
    Department,
    MonthlyIncome,
    CASE
        WHEN MonthlyIncome < 3000 THEN 'Low Salary'
        WHEN MonthlyIncome < 7000 THEN 'Medium Salary'
        ELSE 'High Salary'
    END AS salary_category
FROM employees;


-- Employee promotion analysis:

SELECT
    Department,

    ROUND(
        AVG(YearsSinceLastPromotion), 2
    ) AS average_years_since_promotion,

    COUNT(*) AS total_employees,

    SUM(
        CASE
            WHEN YearsSinceLastPromotion >= 5
            THEN 1 ELSE 0
        END
    ) AS employees_without_recent_promotion

FROM employees
GROUP BY Department
ORDER BY average_years_since_promotion DESC;


-- Job satisfaction analysis:
 
SELECT
    JobSatisfaction,
    COUNT(*) AS total_employees,
    SUM(
        CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END
    ) AS employees_left
FROM employees
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;


-- --------------------------------------------------
CREATE VIEW department_hr_summary AS

SELECT
    Department,
    COUNT(*) AS total_employees,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    SUM(
        CASE WHEN Attrition = 'Yes'
        THEN 1 ELSE 0 END
    ) AS employees_left
FROM employees
GROUP BY Department;

-- Access the view
SELECT *
FROM department_hr_summary;



 
