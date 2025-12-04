use employee
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);
CREATE TABLE positions (
    pos_id INT PRIMARY KEY,
    pos_name VARCHAR(100) NOT NULL,
    base_salary DECIMAL(10,2) NOT NULL
);
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    gender CHAR(1) CHECK (gender IN ('M','F')),
    dept_id INT,
    pos_id INT,
    hire_date DATE,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (pos_id) REFERENCES positions(pos_id)
);
CREATE TABLE attendance (
    att_id INT PRIMARY KEY,
    emp_id INT,
    att_date DATE,
    status ENUM('Present', 'Absent', 'Leave') DEFAULT 'Present',
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);
CREATE TABLE leaves (
    leave_id INT PRIMARY KEY,
    emp_id INT,
    start_date DATE,
    end_date DATE,
    leave_type ENUM('Sick Leave', 'Casual Leave', 'Earned Leave') NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);
CREATE TABLE deductions (
    ded_id INT PRIMARY KEY,
    emp_id INT,
    tax DECIMAL(10,2) DEFAULT 0,
    insurance DECIMAL(10,2) DEFAULT 0,
    other DECIMAL(10,2) DEFAULT 0,
    month_year VARCHAR(10),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);
CREATE TABLE payroll (
    pay_id INT PRIMARY KEY,
    emp_id INT,
    month_year VARCHAR(10),
    basic_salary DECIMAL(10,2),
    total_deductions DECIMAL(10,2),
    net_salary DECIMAL(10,2),
    generated_on DATE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);
select * from departments

# Scenario 1: Display Employee Details
# Show all employees working in the “HR” department

SELECT e.emp_id,e.emp_name, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_name = 'HR';

#Scenario 2: Recently Hired Employees
#Find employees hired in the last 6 months.

SELECT emp_name, hire_date
FROM employees
WHERE hire_date < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);

# Scenario 3: Count Employees by Department

SELECT d.dept_name, COUNT(e.emp_id) AS total_employees
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name;

#Scenario 4: Payroll Summary
#Show employee name, department, and net salary.

SELECT e.emp_name, d.dept_name, p.month_year, p.net_salary
FROM payroll p
JOIN employees e ON p.emp_id = e.emp_id
JOIN departments d ON e.dept_id = d.dept_id;

#Scenario 5: Employees with Leaves

SELECT e.emp_name, l.leave_type, l.start_date, l.end_date
FROM employees e
JOIN leaves l ON e.emp_id = l.emp_id;
#Scenario 6: Employees with No Payroll Records

SELECT e.emp_name
FROM employees e
LEFT JOIN payroll p ON e.emp_id = p.emp_id
WHERE p.emp_id IS NULL;

#Scenario 7: Highest Paid Employee

SELECT emp_name, net_salary
FROM payroll
JOIN employees USING(emp_id)
ORDER BY net_salary DESC
LIMIT 1;

# Scenario 8: Average Salary by Department

SELECT d.dept_name, AVG(p.net_salary) AS avg_salary
FROM payroll p
JOIN employees e ON p.emp_id = e.emp_id
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name;

# Scenario 9: Find Employees with Salary Above Average

SELECT e.emp_name, p.net_salary
FROM payroll p
JOIN employees e ON e.emp_id = p.emp_id
WHERE p.net_salary > (
    SELECT AVG(net_salary) FROM payroll
);

# Scenario 10: Second Highest Salary

SELECT MAX(net_salary) AS SecondHighest
FROM payroll
WHERE net_salary < (SELECT MAX(net_salary) FROM payroll);

# Scenario 11: Departments Having More than 5 Employees

SELECT dept_id
FROM employees
GROUP BY dept_id
HAVING COUNT(emp_id) > 5;

# Scenario 12: Employees with Deductions Greater Than Average

SELECT e.emp_name, d.tax + d.insurance + d.other AS total_deduction
FROM deductions d
JOIN employees e ON e.emp_id = d.emp_id
WHERE (d.tax + d.insurance + d.other) > (
    SELECT AVG(tax + insurance + other) FROM deductions
);

# Scenario 13: Employees Absent Today

SELECT e.emp_name
FROM attendance a
JOIN employees e ON e.emp_id = a.emp_id
WHERE a.att_date = CURDATE() AND a.status = 'Absent';

#Scenario 14: Total Working Days Per Employee (Current Month)

SELECT emp_id, COUNT(*) AS working_days
FROM attendance
WHERE MONTH(att_date) = MONTH(CURDATE())
  AND status = 'Present'
GROUP BY emp_id;

# Scenario 15:Check Gender Constraint

ALTER TABLE employees
ADD CONSTRAINT chk_gender CHECK (gender IN ('M', 'F'));

# Scenario 16:Check Salary Range Constraint

ALTER TABLE positions
ADD CONSTRAINT chk_salary CHECK (base_salary >= 25000 AND base_salary <= 100000);

# Triggers (Automation Scenarios)
# Scenario 17: Auto-calculate Net Salary on Insert

CREATE TRIGGER trg_calculate_salary
BEFORE INSERT ON payroll
FOR EACH ROW
SET NEW.net_salary = NEW.basic_salary - NEW.total_deductions;

# Scenario 18: Log Employee Attendance Insert

CREATE TRIGGER trg_attendance_log
AFTER INSERT ON attendance
FOR EACH ROW
INSERT INTO log_table (emp_id, action, action_time)
VALUES (NEW.emp_id, 'Attendance Added', NOW());

# Scenario 19: Find employees with more than 2 leaves in a month

SELECT emp_id, COUNT(*) AS total_leaves
FROM leaves
WHERE MONTH(start_date) = 11
GROUP BY emp_id
HAVING COUNT(*) > 2;

# Scenario 20: Find total salary expense per department

SELECT d.dept_name, SUM(p.net_salary) AS total_expense
FROM payroll p
JOIN employees e ON e.emp_id = p.emp_id
JOIN departments d ON d.dept_id = e.dept_id
GROUP BY d.dept_name;

# Scenario 21: Show employees without deductions

SELECT emp_name
FROM employees
WHERE emp_id NOT IN (SELECT emp_id FROM deductions);

# Scenario 22: Find the month with highest total payroll expense

SELECT month_year, SUM(net_salary) AS total_salary
FROM payroll
GROUP BY month_year
ORDER BY total_salary DESC
LIMIT 1;
