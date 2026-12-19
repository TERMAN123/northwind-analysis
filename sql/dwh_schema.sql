CREATE DATABASE IF NOT EXISTS dwh;

CREATE TABLE IF NOT EXISTS dwh.DimCustomer (
    CustomerSK INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID VARCHAR(20) NOT NULL,
    CompanyName VARCHAR(255),
    ContactName VARCHAR(255),
    ContactTitle VARCHAR(255),
    Address VARCHAR(255),
    City VARCHAR(100),
    Region VARCHAR(100),
    PostalCode VARCHAR(30),
    Country VARCHAR(100),
    Phone VARCHAR(50),
    Fax VARCHAR(50),
    UNIQUE (CustomerID)
);

DESCRIBE stg.products;

CREATE TABLE IF NOT EXISTS dwh.DimProduct (
    ProductSK INT AUTO_INCREMENT PRIMARY KEY,
    ProductID VARCHAR(20) NOT NULL,
    ProductName VARCHAR(255),
    SupplierID VARCHAR(20),
    CategoryID VARCHAR(20),
    QuantityPerUnit VARCHAR(255),
    UnitPrice DECIMAL(10,2),
    UnitsInStock INT,
    UnitsOnOrder INT,
    ReorderLevel INT,
    Discontinued TINYINT,
    UNIQUE (ProductID)
);

DESCRIBE stg.employees;

CREATE TABLE IF NOT EXISTS dwh.DimEmployee (
    EmployeeSK INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeID VARCHAR(20) NOT NULL,
    LastName VARCHAR(255),
    FirstName VARCHAR(255),
    Title VARCHAR(255),
    TitleOfCourtesy VARCHAR(100),
    BirthDate DATE,
    HireDate DATE,
    Address VARCHAR(255),
    City VARCHAR(100),
    Region VARCHAR(100),
    PostalCode VARCHAR(30),
    Country VARCHAR(100),
    HomePhone VARCHAR(50),
    Extension VARCHAR(50),
    ReportsTo VARCHAR(20),
    PhotoPath VARCHAR(255),
    UNIQUE (EmployeeID)
);

CREATE TABLE IF NOT EXISTS dwh.DimShipper (
    ShipperSK INT AUTO_INCREMENT PRIMARY KEY,
    ShipperID VARCHAR(20) NOT NULL,
    CompanyName VARCHAR(255),
    Phone VARCHAR(50),
    UNIQUE (ShipperID)
);

CREATE TABLE IF NOT EXISTS dwh.DimDate (
    DateSK INT PRIMARY KEY,
    FullDate DATE NOT NULL,
    Day INT,
    DayName VARCHAR(20),
    Month INT,
    MonthName VARCHAR(20),
    Quarter INT,
    Year INT,
    WeekOfYear INT,
    IsWeekend BOOLEAN
);

CREATE TABLE IF NOT EXISTS dwh.FactOrderDetails (
    OrderID VARCHAR(20) NOT NULL,
    ProductSK INT NOT NULL,
    CustomerSK INT,
    EmployeeSK INT,
    ShipperSK INT,
    OrderDateSK INT,
    UnitPrice DECIMAL(10,2),
    Quantity INT,
    Discount DECIMAL(5,4),
    Freight DECIMAL(10,2),

    PRIMARY KEY (OrderID, ProductSK),

    FOREIGN KEY (ProductSK)
        REFERENCES dwh.DimProduct(ProductSK),

    FOREIGN KEY (CustomerSK)
        REFERENCES dwh.DimCustomer(CustomerSK),

    FOREIGN KEY (EmployeeSK)
        REFERENCES dwh.DimEmployee(EmployeeSK),

    FOREIGN KEY (ShipperSK)
        REFERENCES dwh.DimShipper(ShipperSK),

    FOREIGN KEY (OrderDateSK)
        REFERENCES dwh.DimDate(DateSK)
);

INSERT INTO dwh.DimCustomer (
    CustomerID,
    CompanyName,
    ContactName,
    ContactTitle,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    Phone,
    Fax
)
SELECT
    customerID,
    companyName,
    contactName,
    contactTitle,
    address,
    city,
    region,
    postalCode,
    country,
    phone,
    fax
FROM stg.customers
ON DUPLICATE KEY UPDATE
    CompanyName = VALUES(CompanyName),
    ContactName = VALUES(ContactName),
    ContactTitle = VALUES(ContactTitle),
    Address = VALUES(Address),
    City = VALUES(City),
    Region = VALUES(Region),
    PostalCode = VALUES(PostalCode),
    Country = VALUES(Country),
    Phone = VALUES(Phone),
    Fax = VALUES(Fax);
    
SELECT COUNT(*) FROM dwh.DimCustomer;

SELECT * FROM dwh.DimCustomer LIMIT 10;

INSERT INTO dwh.DimProduct (
    ProductID,
    ProductName,
    SupplierID,
    CategoryID,
    QuantityPerUnit,
    UnitPrice,
    UnitsInStock,
    UnitsOnOrder,
    ReorderLevel,
    Discontinued
)
SELECT
    productID,
    productName,
    supplierID,
    categoryID,
    quantityPerUnit,
    CAST(NULLIF(TRIM(unitPrice), '') AS DECIMAL(10,2)),
    CAST(NULLIF(TRIM(unitsInStock), '') AS SIGNED),
    CAST(NULLIF(TRIM(unitsOnOrder), '') AS SIGNED),
    CAST(NULLIF(TRIM(reorderLevel), '') AS SIGNED),
    CAST(NULLIF(TRIM(discontinued), '') AS UNSIGNED)
FROM stg.products
ON DUPLICATE KEY UPDATE
    ProductName = VALUES(ProductName),
    SupplierID = VALUES(SupplierID),
    CategoryID = VALUES(CategoryID),
    QuantityPerUnit = VALUES(QuantityPerUnit),
    UnitPrice = VALUES(UnitPrice),
    UnitsInStock = VALUES(UnitsInStock),
    UnitsOnOrder = VALUES(UnitsOnOrder),
    ReorderLevel = VALUES(ReorderLevel),
    Discontinued = VALUES(Discontinued);
    
SELECT
    employeeID,
    birthDate,
    hireDate,
    reportsTo
FROM stg.employees
LIMIT 10;

INSERT INTO dwh.DimEmployee (
    EmployeeID,
    LastName,
    FirstName,
    Title,
    TitleOfCourtesy,
    BirthDate,
    HireDate,
    Address,
    City,
    Region,
    PostalCode,
    Country,
    HomePhone,
    Extension,
    ReportsTo,
    PhotoPath
)
SELECT
    employeeID,
    lastName,
    firstName,
    title,
    titleOfCourtesy,
    STR_TO_DATE(LEFT(birthDate, 10), '%Y-%m-%d'),
    STR_TO_DATE(LEFT(hireDate, 10), '%Y-%m-%d'),
    address,
    city,
    region,
    postalCode,
    country,
    homePhone,
    extension,
    reportsTo,
    photoPath
FROM stg.employees
ON DUPLICATE KEY UPDATE
    LastName = VALUES(LastName),
    FirstName = VALUES(FirstName),
    Title = VALUES(Title),
    TitleOfCourtesy = VALUES(TitleOfCourtesy),
    BirthDate = VALUES(BirthDate),
    HireDate = VALUES(HireDate),
    Address = VALUES(Address),
    City = VALUES(City),
    Region = VALUES(Region),
    PostalCode = VALUES(PostalCode),
    Country = VALUES(Country),
    HomePhone = VALUES(HomePhone),
    Extension = VALUES(Extension),
    ReportsTo = VALUES(ReportsTo),
    PhotoPath = VALUES(PhotoPath);
    
SELECT COUNT(*) FROM dwh.DimEmployee;

SELECT
    EmployeeID,
    FirstName,
    LastName,
    BirthDate,
    HireDate,
    ReportsTo
FROM dwh.DimEmployee;

INSERT INTO dwh.DimShipper (
    ShipperID,
    CompanyName,
    Phone
)
SELECT
    shipperID,
    companyName,
    phone
FROM stg.shippers
ON DUPLICATE KEY UPDATE
    CompanyName = VALUES(CompanyName),
    Phone = VALUES(Phone);
    
SELECT
    MIN(orderDate) AS MinOrderDate,
    MAX(orderDate) AS MaxOrderDate
FROM stg.orders;

SELECT orderDate
FROM stg.orders
WHERE orderDate IS NOT NULL
LIMIT 5;

INSERT INTO dwh.DimDate (
    DateSK,
    FullDate,
    Day,
    DayName,
    Month,
    MonthName,
    Quarter,
    Year,
    WeekOfYear,
    IsWeekend
)
WITH RECURSIVE Calendar AS (
    SELECT DATE('1996-07-04') AS CalendarDate

    UNION ALL

    SELECT DATE_ADD(CalendarDate, INTERVAL 1 DAY)
    FROM Calendar
    WHERE CalendarDate < '1998-05-06'
)
SELECT
    CAST(DATE_FORMAT(CalendarDate, '%Y%m%d') AS UNSIGNED),
    CalendarDate,
    DAY(CalendarDate),
    DAYNAME(CalendarDate),
    MONTH(CalendarDate),
    MONTHNAME(CalendarDate),
    QUARTER(CalendarDate),
    YEAR(CalendarDate),
    WEEK(CalendarDate, 3),
    CASE
        WHEN DAYOFWEEK(CalendarDate) IN (1, 7) THEN TRUE
        ELSE FALSE
    END
FROM Calendar
ON DUPLICATE KEY UPDATE
    FullDate = VALUES(FullDate),
    Day = VALUES(Day),
    DayName = VALUES(DayName),
    Month = VALUES(Month),
    MonthName = VALUES(MonthName),
    Quarter = VALUES(Quarter),
    Year = VALUES(Year),
    WeekOfYear = VALUES(WeekOfYear),
    IsWeekend = VALUES(IsWeekend);
    
    
SELECT COUNT(*) FROM dwh.DimDate;

SELECT *
FROM dwh.DimDate
ORDER BY FullDate
LIMIT 10;

DESCRIBE dwh.FactOrderDetails;

INSERT INTO dwh.FactOrderDetails (
    OrderID,
    ProductSK,
    CustomerSK,
    EmployeeSK,
    ShipperSK,
    OrderDateSK,
    UnitPrice,
    Quantity,
    Discount,
    Freight
)
SELECT
    od.orderID,
    p.ProductSK,
    c.CustomerSK,
    e.EmployeeSK,
    s.ShipperSK,
    d.DateSK,
    CAST(NULLIF(TRIM(od.unitPrice), '') AS DECIMAL(10,2)),
    CAST(NULLIF(TRIM(od.quantity), '') AS SIGNED),
    CAST(NULLIF(TRIM(od.discount), '') AS DECIMAL(5,4)),
    CAST(NULLIF(TRIM(o.freight), '') AS DECIMAL(10,2))
FROM stg.order_details od
JOIN stg.orders o
    ON od.orderID = o.orderID
JOIN dwh.DimProduct p
    ON od.productID = p.ProductID
LEFT JOIN dwh.DimCustomer c
    ON o.customerID = c.CustomerID
LEFT JOIN dwh.DimEmployee e
    ON o.employeeID = e.EmployeeID
LEFT JOIN dwh.DimShipper s
    ON o.shipVia = s.ShipperID
LEFT JOIN dwh.DimDate d
    ON d.FullDate = STR_TO_DATE(LEFT(o.orderDate, 10), '%Y-%m-%d')
ON DUPLICATE KEY UPDATE
    CustomerSK = VALUES(CustomerSK),
    EmployeeSK = VALUES(EmployeeSK),
    ShipperSK = VALUES(ShipperSK),
    OrderDateSK = VALUES(OrderDateSK),
    UnitPrice = VALUES(UnitPrice),
    Quantity = VALUES(Quantity),
    Discount = VALUES(Discount),
    Freight = VALUES(Freight);
    
    
SELECT COUNT(*) AS FactRows
FROM dwh.FactOrderDetails;

SELECT *
FROM dwh.FactOrderDetails
LIMIT 10;

SELECT 'Customers' AS TableName,
       (SELECT COUNT(*) FROM stg.customers) AS STG_Count,
       (SELECT COUNT(*) FROM dwh.DimCustomer) AS DWH_Count

UNION ALL

SELECT 'Products',
       (SELECT COUNT(*) FROM stg.products),
       (SELECT COUNT(*) FROM dwh.DimProduct)

UNION ALL

SELECT 'Employees',
       (SELECT COUNT(*) FROM stg.employees),
       (SELECT COUNT(*) FROM dwh.DimEmployee)

UNION ALL

SELECT 'Shippers',
       (SELECT COUNT(*) FROM stg.shippers),
       (SELECT COUNT(*) FROM dwh.DimShipper)

UNION ALL

SELECT 'Orders Details',
       (SELECT COUNT(*) FROM stg.order_details),
       (SELECT COUNT(*) FROM dwh.FactOrderDetails);
       
SELECT
    SUM(CustomerSK IS NULL) AS MissingCustomers,
    SUM(EmployeeSK IS NULL) AS MissingEmployees,
    SUM(ShipperSK IS NULL) AS MissingShippers,
    SUM(OrderDateSK IS NULL) AS MissingOrderDates,
    SUM(ProductSK IS NULL) AS MissingProducts
FROM dwh.FactOrderDetails;

DESCRIBE dwh.dimcustomer;
DESCRIBE dwh.dimemployee;

RENAME TABLE dwh.FactOrderDetails TO dwh.FactSales;
DROP TABLE IF EXISTS dwh.FactSales;


CREATE TABLE dwh.FactSales (
    SalesSK BIGINT AUTO_INCREMENT PRIMARY KEY,

    OrderID VARCHAR(20) NOT NULL,
    ProductID VARCHAR(20) NOT NULL,

    CustomerSK INT,
    ProductSK INT NOT NULL,
    EmployeeSK INT,
    ShipperSK INT,
    DateSK INT,

    UnitPrice DECIMAL(19,4),
    Quantity INT,
    Discount DECIMAL(9,6),

    GrossSales DECIMAL(19,4),
    DiscountAmount DECIMAL(19,4),
    NetSales DECIMAL(19,4),

    RequiredDate DATE,
    ShippedDate DATE,
    ShippingDays INT,

    ShipCity VARCHAR(100),
    ShipCountry VARCHAR(100),

    CONSTRAINT UQ_FactSales
        UNIQUE (OrderID, ProductID),

    CONSTRAINT FK_FactSales_Customer
        FOREIGN KEY (CustomerSK)
        REFERENCES dwh.DimCustomer(CustomerSK),

    CONSTRAINT FK_FactSales_Product
        FOREIGN KEY (ProductSK)
        REFERENCES dwh.DimProduct(ProductSK),

    CONSTRAINT FK_FactSales_Employee
        FOREIGN KEY (EmployeeSK)
        REFERENCES dwh.DimEmployee(EmployeeSK),

    CONSTRAINT FK_FactSales_Shipper
        FOREIGN KEY (ShipperSK)
        REFERENCES dwh.DimShipper(ShipperSK),

    CONSTRAINT FK_FactSales_Date
        FOREIGN KEY (DateSK)
        REFERENCES dwh.DimDate(DateSK)
);


INSERT INTO dwh.FactSales (
    OrderID,
    ProductID,
    CustomerSK,
    ProductSK,
    EmployeeSK,
    ShipperSK,
    DateSK,
    UnitPrice,
    Quantity,
    Discount,
    GrossSales,
    DiscountAmount,
    NetSales,
    RequiredDate,
    ShippedDate,
    ShippingDays,
    ShipCity,
    ShipCountry
)
SELECT
    od.orderID,
    od.productID,

    c.CustomerSK,
    p.ProductSK,
    e.EmployeeSK,
    s.ShipperSK,
    d.DateSK,

    CAST(NULLIF(TRIM(od.unitPrice), '') AS DECIMAL(19,4)),
    CAST(NULLIF(TRIM(od.quantity), '') AS SIGNED),
    CAST(NULLIF(TRIM(od.discount), '') AS DECIMAL(9,6)),

    -- Gross Sales
    CAST(NULLIF(TRIM(od.unitPrice), '') AS DECIMAL(19,4))
        * CAST(NULLIF(TRIM(od.quantity), '') AS SIGNED),

    -- Discount Amount
    CAST(NULLIF(TRIM(od.unitPrice), '') AS DECIMAL(19,4))
        * CAST(NULLIF(TRIM(od.quantity), '') AS SIGNED)
        * CAST(NULLIF(TRIM(od.discount), '') AS DECIMAL(9,6)),

    -- Net Sales
    CAST(NULLIF(TRIM(od.unitPrice), '') AS DECIMAL(19,4))
        * CAST(NULLIF(TRIM(od.quantity), '') AS SIGNED)
        * (1 - CAST(NULLIF(TRIM(od.discount), '') AS DECIMAL(9,6))),

    STR_TO_DATE(
    NULLIF(LEFT(TRIM(o.requiredDate), 10), 'NULL'),
    '%Y-%m-%d'
),

STR_TO_DATE(
    NULLIF(LEFT(TRIM(o.shippedDate), 10), 'NULL'),
    '%Y-%m-%d'
),

    -- Shipping Days
DATEDIFF(
    STR_TO_DATE(
        NULLIF(LEFT(TRIM(o.shippedDate), 10), 'NULL'),
        '%Y-%m-%d'
    ),
    STR_TO_DATE(
        NULLIF(LEFT(TRIM(o.orderDate), 10), 'NULL'),
        '%Y-%m-%d'
    )
),

    o.shipCity,
    o.shipCountry

FROM stg.order_details od

JOIN stg.orders o
    ON od.orderID = o.orderID

JOIN dwh.DimProduct p
    ON od.productID = p.ProductID

LEFT JOIN dwh.DimCustomer c
    ON o.customerID = c.CustomerID

LEFT JOIN dwh.DimEmployee e
    ON o.employeeID = e.EmployeeID

LEFT JOIN dwh.DimShipper s
    ON o.shipVia = s.ShipperID

LEFT JOIN dwh.DimDate d
    ON d.FullDate =
       STR_TO_DATE(
           NULLIF(LEFT(TRIM(o.orderDate), 10), 'NULL'),
           '%Y-%m-%d'
       )
ON DUPLICATE KEY UPDATE

    CustomerSK = VALUES(CustomerSK),
    ProductSK = VALUES(ProductSK),
    EmployeeSK = VALUES(EmployeeSK),
    ShipperSK = VALUES(ShipperSK),
    DateSK = VALUES(DateSK),

    UnitPrice = VALUES(UnitPrice),
    Quantity = VALUES(Quantity),
    Discount = VALUES(Discount),

    GrossSales = VALUES(GrossSales),
    DiscountAmount = VALUES(DiscountAmount),
    NetSales = VALUES(NetSales),

    RequiredDate = VALUES(RequiredDate),
    ShippedDate = VALUES(ShippedDate),
    ShippingDays = VALUES(ShippingDays),

    ShipCity = VALUES(ShipCity),
    ShipCountry = VALUES(ShipCountry);

SELECT
    TABLE_NAME,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'dwh'
ORDER BY TABLE_NAME;