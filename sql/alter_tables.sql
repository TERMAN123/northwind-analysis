SELECT
    customerID,
    COUNT(*) AS total
FROM customers
GROUP BY customerID
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS null_ids
FROM customers
WHERE customerID IS NULL;



DESCRIBE orders;
DESCRIBE products;
DESCRIBE order_details;

USE northwind_source;

ALTER TABLE customers
MODIFY customerID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (customerID);

ALTER TABLE employees
MODIFY employeeID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (employeeID);

ALTER TABLE orders
MODIFY orderID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (orderID);

ALTER TABLE products
MODIFY productID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (productID);

ALTER TABLE categories
MODIFY categoryID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (categoryID);

ALTER TABLE suppliers
MODIFY supplierID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (supplierID);

ALTER TABLE shippers
MODIFY shipperID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (shipperID);

ALTER TABLE regions
MODIFY regionID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (regionID);

ALTER TABLE territories
MODIFY territoryID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (territoryID);

ALTER TABLE order_details
MODIFY orderID VARCHAR(20) NOT NULL,
MODIFY productID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (orderID, productID);

ALTER TABLE employee_territories
MODIFY employeeID VARCHAR(20) NOT NULL,
MODIFY territoryID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (employeeID, territoryID);

SHOW KEYS FROM customers;
SHOW KEYS FROM orders;
SHOW KEYS FROM products;

SELECT customerID, COUNT(*)
FROM customers
GROUP BY customerID
HAVING COUNT(*) > 1;

SELECT customerID
FROM customers
WHERE customerID IS NULL;

-- Check duplicate IDs
SELECT
    customerID,
    COUNT(*) AS total
FROM customers
GROUP BY customerID
HAVING COUNT(*) > 1;

-- Check NULL IDs
SELECT *
FROM customers
WHERE customerID IS NULL;

ALTER TABLE customers
MODIFY customerID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (customerID);

SHOW KEYS FROM customers;

-- Check duplicate IDs
SELECT
    employeeID,
    COUNT(*) AS total
FROM employees
GROUP BY employeeID
HAVING COUNT(*) > 1;

-- Check NULL IDs
SELECT *
FROM employees
WHERE employeeID IS NULL;

ALTER TABLE employees
MODIFY employeeID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (employeeID);

SHOW KEYS FROM employees;

-- Check duplicate IDs
SELECT
    orderID,
    COUNT(*) AS total
FROM orders
GROUP BY orderID
HAVING COUNT(*) > 1;

-- Check NULL IDs
SELECT *
FROM orders
WHERE orderID IS NULL;

ALTER TABLE orders
MODIFY orderID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (orderID);

SHOW KEYS FROM orders;

SELECT productID, COUNT(*) AS total
FROM products
GROUP BY productID
HAVING COUNT(*) > 1;

SELECT *
FROM products
WHERE productID IS NULL;

ALTER TABLE products
MODIFY productID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (productID);

SHOW KEYS FROM products;

SELECT categoryID, COUNT(*) AS total
FROM categories
GROUP BY categoryID
HAVING COUNT(*) > 1;

SELECT *
FROM categories
WHERE categoryID IS NULL;

ALTER TABLE categories
MODIFY categoryID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (categoryID);

SHOW KEYS FROM categories;

SELECT supplierID, COUNT(*) AS total
FROM suppliers
GROUP BY supplierID
HAVING COUNT(*) > 1;

SELECT *
FROM suppliers
WHERE supplierID IS NULL;

ALTER TABLE suppliers
MODIFY supplierID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (supplierID);

SHOW KEYS FROM suppliers;

SELECT shipperID, COUNT(*) AS total
FROM shippers
GROUP BY shipperID
HAVING COUNT(*) > 1;

SELECT *
FROM shippers
WHERE shipperID IS NULL;

ALTER TABLE shippers
MODIFY shipperID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (shipperID);

ALTER TABLE regions
MODIFY regionID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (regionID);

ALTER TABLE territories
MODIFY territoryID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (territoryID);

ALTER TABLE order_details
MODIFY orderID VARCHAR(20) NOT NULL,
MODIFY productID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (orderID, productID);

ALTER TABLE employee_territories
MODIFY employeeID VARCHAR(20) NOT NULL,
MODIFY territoryID VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (employeeID, territoryID);


SELECT o.customerID
FROM orders o
LEFT JOIN customers c
    ON o.customerID = c.customerID
WHERE o.customerID IS NOT NULL
  AND c.customerID IS NULL;
  
ALTER TABLE orders
MODIFY customerID VARCHAR(20) NULL;

ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customerID)
REFERENCES customers(customerID);

SELECT o.employeeID
FROM orders o
LEFT JOIN employees e
    ON o.employeeID = e.employeeID
WHERE o.employeeID IS NOT NULL
  AND e.employeeID IS NULL;
  
ALTER TABLE orders
MODIFY employeeID VARCHAR(20) NULL;

ALTER TABLE orders
ADD CONSTRAINT fk_orders_employees
FOREIGN KEY (employeeID)
REFERENCES employees(employeeID);

DESCRIBE orders;
DESCRIBE shippers;

SELECT o.shipperID
FROM orders o
LEFT JOIN shippers s
    ON o.shipperID = s.shipperID
WHERE o.shipperID IS NOT NULL
  AND s.shipperID IS NULL;
  
ALTER TABLE order_details
ADD CONSTRAINT fk_order_details_orders
FOREIGN KEY (orderID)
REFERENCES orders(orderID);

ALTER TABLE order_details
ADD CONSTRAINT fk_order_details_products
FOREIGN KEY (productID)
REFERENCES products(productID);

ALTER TABLE products
MODIFY categoryID VARCHAR(20) NULL;

ALTER TABLE products
ADD CONSTRAINT fk_products_categories
FOREIGN KEY (categoryID)
REFERENCES categories(categoryID);

ALTER TABLE products
MODIFY supplierID VARCHAR(20) NULL;

ALTER TABLE products
ADD CONSTRAINT fk_products_suppliers
FOREIGN KEY (supplierID)
REFERENCES suppliers(supplierID);

ALTER TABLE orders
MODIFY employeeID VARCHAR(20) NULL;

ALTER TABLE territories
MODIFY regionID VARCHAR(20) NULL;

ALTER TABLE territories
ADD CONSTRAINT fk_territories_regions
FOREIGN KEY (regionID)
REFERENCES regions(regionID);

ALTER TABLE employee_territories
ADD CONSTRAINT fk_employee_territories_employees
FOREIGN KEY (employeeID)
REFERENCES employees(employeeID);

ALTER TABLE employee_territories
ADD CONSTRAINT fk_employee_territories_territories
FOREIGN KEY (territoryID)
REFERENCES territories(territoryID);

ALTER TABLE orders
MODIFY shipVia VARCHAR(20) NULL;

ALTER TABLE orders
ADD CONSTRAINT fk_orders_shippers
FOREIGN KEY (shipVia)
REFERENCES shippers(shipperID);

ALTER TABLE employees
MODIFY reportsTo VARCHAR(20) NULL;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

DESCRIBE employees;

ALTER TABLE employees
MODIFY reportsTo VARCHAR(20) NULL;ALTER TABLE employees
MODIFY reportsTo VARCHAR(20) NULL;

ALTER TABLE employees
ADD CONSTRAINT fk_employees_reports_to
FOREIGN KEY (reportsTo)
REFERENCES employees(employeeID);

SELECT
    e.employeeID,
    e.reportsTo
FROM employees e
LEFT JOIN employees manager
    ON e.reportsTo = manager.employeeID
WHERE e.reportsTo IS NOT NULL
  AND e.reportsTo != ''
  AND manager.employeeID IS NULL;
  
SELECT employeeID, reportsTo
FROM employees;

SELECT employeeID, reportsTo
FROM employees
WHERE reportsTo = ''
   OR TRIM(reportsTo) = '';
   
SELECT
    e.employeeID,
    e.reportsTo
FROM employees e
LEFT JOIN employees m
    ON TRIM(e.reportsTo) = TRIM(m.employeeID)
WHERE e.reportsTo IS NOT NULL
  AND m.employeeID IS NULL;
  
  SELECT employeeID
FROM employees
WHERE employeeID = '2';
SELECT
    employeeID,
    CONCAT('[', reportsTo, ']') AS reportsTo_value,
    LENGTH(reportsTo) AS value_length
FROM employees;

SELECT
    employeeID,
    reportsTo
FROM employees
WHERE reportsTo IS NOT NULL;

SHOW CREATE TABLE employees;

SELECT
    e.employeeID,
    e.reportsTo
FROM employees e
WHERE e.reportsTo IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM employees m
      WHERE TRIM(m.employeeID) = TRIM(e.reportsTo)
  );
  
  SELECT employeeID, reportsTo
FROM employees
WHERE reportsTo IS NOT NULL;


SELECT
    TABLE_NAME AS Child_Table,
    COLUMN_NAME AS FK_Column,
    REFERENCED_TABLE_NAME AS Parent_Table,
    REFERENCED_COLUMN_NAME AS PK_Column,
    CONSTRAINT_NAME AS FK_Name
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'northwind_analaytics'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

ALTER TABLE employees
ADD COLUMN reportsTo VARCHAR(20) NULL; -- Օգտագործիր միայն եթե սյունակը դեռ չկա

ALTER TABLE employees
ADD CONSTRAINT fk_employees_reportsTo
FOREIGN KEY (reportsTo) REFERENCES employees(employeeID)
ON DELETE SET NULL
ON UPDATE CASCADE;

SELECT e.employeeID, e.lastName, e.reportsTo
FROM employees e
LEFT JOIN employees m ON e.reportsTo = m.employeeID
WHERE e.reportsTo IS NOT NULL
  AND m.employeeID IS NULL;
  
-- Դատարկ տողերը կամ չհամընկնող արժեքները դարձնել NULL (եթե ճիշտ է տրամաբանորեն)
UPDATE employees e
LEFT JOIN employees m ON e.reportsTo = m.employeeID
SET e.reportsTo = NULL
WHERE e.reportsTo IS NOT NULL
  AND (TRIM(e.reportsTo) = '' OR m.employeeID IS NULL);
  
SET SQL_SAFE_UPDATES = 0;

UPDATE employees e
LEFT JOIN employees m ON e.reportsTo = m.employeeID
SET e.reportsTo = NULL
WHERE e.reportsTo IS NOT NULL
  AND (TRIM(e.reportsTo) = '' OR m.employeeID IS NULL);

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE employees
ADD CONSTRAINT fk_employees_reportsTo
FOREIGN KEY (reportsTo) REFERENCES employees(employeeID)
ON DELETE SET NULL
ON UPDATE CASCADE;