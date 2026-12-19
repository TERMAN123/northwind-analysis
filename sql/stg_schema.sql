CREATE DATABASE IF NOT EXISTS stg;

CREATE TABLE IF NOT EXISTS stg.categories LIKE northwind_analaytics.categories;
CREATE TABLE IF NOT EXISTS stg.customers LIKE northwind_analaytics.customers;
CREATE TABLE IF NOT EXISTS stg.employees LIKE northwind_analaytics.employees;
CREATE TABLE IF NOT EXISTS stg.employee_territories LIKE northwind_analaytics.employee_territories;
CREATE TABLE IF NOT EXISTS stg.order_details LIKE northwind_analaytics.order_details;
CREATE TABLE IF NOT EXISTS stg.orders LIKE northwind_analaytics.orders;
CREATE TABLE IF NOT EXISTS stg.products LIKE northwind_analaytics.products;
CREATE TABLE IF NOT EXISTS stg.regions LIKE northwind_analaytics.regions;
CREATE TABLE IF NOT EXISTS stg.shippers LIKE northwind_analaytics.shippers;
CREATE TABLE IF NOT EXISTS stg.suppliers LIKE northwind_analaytics.suppliers;
CREATE TABLE IF NOT EXISTS stg.territories LIKE northwind_analaytics.territories;

TRUNCATE TABLE stg.categories;
INSERT INTO stg.categories
SELECT * FROM northwind_analaytics.categories;

TRUNCATE TABLE stg.customers;
INSERT INTO stg.customers
SELECT * FROM northwind_analaytics.customers;

TRUNCATE TABLE stg.employees;
INSERT INTO stg.employees
SELECT * FROM northwind_analaytics.employees;

TRUNCATE TABLE stg.employee_territories;
INSERT INTO stg.employee_territories
SELECT * FROM northwind_analaytics.employee_territories;

TRUNCATE TABLE stg.order_details;
INSERT INTO stg.order_details
SELECT * FROM northwind_analaytics.order_details;

TRUNCATE TABLE stg.orders;
INSERT INTO stg.orders
SELECT * FROM northwind_analaytics.orders;

TRUNCATE TABLE stg.products;
INSERT INTO stg.products
SELECT * FROM northwind_analaytics.products;

TRUNCATE TABLE stg.regions;
INSERT INTO stg.regions
SELECT * FROM northwind_analaytics.regions;

TRUNCATE TABLE stg.shippers;
INSERT INTO stg.shippers
SELECT * FROM northwind_analaytics.shippers;

TRUNCATE TABLE stg.suppliers;
INSERT INTO stg.suppliers
SELECT * FROM northwind_analaytics.suppliers;

TRUNCATE TABLE stg.territories;
INSERT INTO stg.territories
SELECT * FROM northwind_analaytics.territories;



