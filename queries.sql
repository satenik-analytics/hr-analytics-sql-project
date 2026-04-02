-- 1: Average salary per department (current employees only) 
USE employees;
 SELECT de.dept_name,
		ROUND(AVG(s.salary), 2) AS avg_salary
FROM salaries s
JOIN dept_emp d
		ON s.emp_no = d.emp_no
JOIN departments de
		ON d.dept_no = de.dept_no
WHERE s.to_date = "9999-01-01"
	AND d.to_date = "9999-01-01"
GROUP BY de.dept_name
ORDER BY avg_salary DESC;
        
-- 2: Top 3 highest paid employees per department
SELECT *
FROM (SELECT de.dept_name,
			 CONCAT(e.first_name, ' ', e.last_name) AS full_name,
             s.salary,
             RANK() OVER(PARTITION BY de.dept_name ORDER BY s.salary DESC) AS rnk
	 FROM employees e
     JOIN salaries s
			ON e.emp_no = s.emp_no
            AND s.to_date = "9999-01-01"
     JOIN dept_emp d
			ON s.emp_no = d.emp_no
            AND d.to_date = "9999-01-01"
	 JOIN departments de
			ON d.dept_no = de.dept_no
		) ranked_emp
WHERE rnk <= 3
ORDER BY dept_name, rnk;

-- 3: employees that have been promoted more than once
SELECT e.emp_no,
	   CONCAT(e.first_name, ' ', e.last_name) AS full_name,
       COUNT(title) - 1 AS num_of_promotion
FROM employees e
JOIN titles t
		ON e.emp_no = t.emp_no
GROUP BY e.emp_no
HAVING num_of_promotion >= 2
ORDER BY num_of_promotion DESC;

-- 4: Average time to promotion per department
SELECT de.dept_name, 
	   ROUND(AVG(TIMESTAMPDIFF(YEAR, npt.from_date, npt.next_promotion_date)), 2) AS avg_time_to_promotion_years 
FROM (SELECT e.emp_no,
			 t.title,
             t.from_date,
             LEAD(t.from_date) OVER(PARTITION BY e.emp_no
             ORDER BY t.from_date) AS next_promotion_date
	  FROM employees e
      JOIN titles t
		ON e.emp_no = t.emp_no
	 ) npt
JOIN dept_emp d
	ON d.emp_no = npt.emp_no
    AND d.to_date = "9999-01-01"
JOIN departments de
	ON d.dept_no = de.dept_no
WHERE npt.from_date IS NOT NULL
GROUP BY de.dept_name
ORDER BY avg_time_to_promotion_years DESC; 

-- 5: Promotion insights (fastest, slowest, average, employee count)
SELECT de.dept_name,
	   ROUND(AVG(TIMESTAMPDIFF(YEAR, npt.from_date, npt.next_promotion_date)), 2) AS avg_time_to_promotion,
       MIN(TIMESTAMPDIFF(YEAR, npt.from_date, npt.next_promotion_date)) AS fastest_promotion,
       MAX(TIMESTAMPDIFF(YEAR, npt.from_date, npt.next_promotion_date)) AS slowest_promotion,
       COUNT(DISTINCT npt.emp_no) AS employee_count
FROM ( SELECT e.emp_no, 
			  t.title,
              t.from_date,
              LEAD(t.from_date) OVER(PARTITION BY e.emp_no
              ORDER BY t.from_date) AS next_promotion_date
	   FROM employees e
       JOIN titles t
			ON e.emp_no = t.emp_no
	 ) npt
JOIN dept_emp d
	ON npt.emp_no = d.emp_no
    AND d.to_date = "9999-01-01"
JOIN departments de
	ON d.dept_no = de.dept_no
WHERE npt.next_promotion_date IS NOT NULL
GROUP BY de.dept_name
ORDER BY avg_time_to_promotion ASC;

	 


		


