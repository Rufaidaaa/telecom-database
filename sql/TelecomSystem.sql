Create Database TelecomSystem;
Use TelecomSystem;

-- Tables Creation 
CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    PhoneNumber VARCHAR(20),
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE ServicePlan (
    PlanID INT PRIMARY KEY,
    PlanName VARCHAR(50) NOT NULL,
    PlanType ENUM('Prepaid', 'Postpaid') NOT NULL,
    MonthlyFee DECIMAL(10, 2) NOT NULL,
    DataLimit INT NOT NULL,         -- in MB
    CallMinutes INT NOT NULL,
    SMSLimit INT NOT NULL
);

CREATE TABLE Subscription (
    SubscriptionID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    PlanID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    IsActive BOOLEAN NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (PlanID) REFERENCES ServicePlan(PlanID)
);

CREATE TABLE `Usage` (
    UsageID INT PRIMARY KEY,
    SubscriptionID INT NOT NULL,
    UsageDate DATE NOT NULL,
    CallDuration INT DEFAULT 0,
    SMSCount INT DEFAULT 0,
    DataUsed DECIMAL(10,2) DEFAULT 0.00, -- in MB
    FOREIGN KEY (SubscriptionID) REFERENCES Subscription(SubscriptionID)
);

CREATE TABLE Billing (
    BillID INT PRIMARY KEY,
    SubscriptionID INT NOT NULL,
    BillingDate DATE NOT NULL,
    TotalAmount DECIMAL(10, 2) NOT NULL,
    Status ENUM('Paid', 'Unpaid') NOT NULL,
    FOREIGN KEY (SubscriptionID) REFERENCES Subscription(SubscriptionID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY,
    BillID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    AmountPaid DECIMAL(10, 2) NOT NULL,
    PaymentMethod VARCHAR(50) NOT NULL,
    FOREIGN KEY (BillID) REFERENCES Billing(BillID)
);

CREATE TABLE NetworkElement (
    ElementID INT PRIMARY KEY,
    Region VARCHAR(100) NOT NULL,
    Type ENUM('Tower', 'Switch') NOT NULL,
    Description VARCHAR(200)
);

CREATE TABLE UsageNetworkMapping (
    MappingID INT PRIMARY KEY,
    UsageID INT NOT NULL,
    ElementID INT NOT NULL,
    FOREIGN KEY (UsageID) REFERENCES `Usage`(UsageID),
    FOREIGN KEY (ElementID) REFERENCES NetworkElement(ElementID)
);

CREATE TABLE SupportTicket (
    TicketID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OpenDate DATE NOT NULL,
    IssueType VARCHAR(100) NOT NULL,
    Description TEXT,
    Status ENUM('Open', 'Resolved', 'Closed') NOT NULL,
    ResolutionDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

-- Values Insertion
INSERT INTO Customer VALUES 
(1, 'Alice', 'Johnson', '1990-05-20', 'alice@example.com', '1234567890', '123 Main St'),
(2, 'Bob', 'Smith', '1985-08-10', 'bob@example.com', '9876543210', '456 Oak Ave'),
(3, 'Charlie', 'Lee', '1993-11-15', 'charlie@example.com', '1112223333', '789 Pine Rd'),
(4, 'Dana', 'Brown', '1988-01-25', 'dana@example.com', '4445556666', '321 Maple Ln');

INSERT INTO ServicePlan VALUES 
(101, 'Basic Plan', 'Prepaid', 9.99, 1000, 100, 50),
(102, 'Standard Plan', 'Postpaid', 19.99, 5000, 500, 200),
(103, 'Premium Plan', 'Postpaid', 29.99, 10000, 1000, 500);

INSERT INTO Subscription VALUES 
(1001, 1, 101, '2024-01-01', NULL, TRUE),
(1002, 2, 102, '2024-02-01', NULL, TRUE),
(1003, 3, 102, '2024-03-01', NULL, TRUE),
(1004, 4, 103, '2024-01-15', NULL, TRUE);

INSERT INTO `Usage` VALUES 
(2001, 1001, '2024-06-01', 20, 5, 150.50),
(2002, 1002, '2024-06-01', 60, 20, 300.75),
(2003, 1003, '2024-06-02', 45, 10, 250.00),
(2004, 1004, '2024-06-03', 90, 30, 900.00);

INSERT INTO Billing VALUES 
(3001, 1001, '2024-06-01', 10.00, 'Paid'),
(3002, 1002, '2024-06-01', 25.00, 'Unpaid'),
(3003, 1003, '2024-06-01', 22.50, 'Paid'),
(3004, 1004, '2024-06-01', 30.00, 'Paid');

INSERT INTO Payment VALUES 
(4001, 3001, '2024-06-02', 10.00, 'Credit Card'),
(4002, 3003, '2024-06-03', 22.50, 'Bank Transfer'),
(4003, 3004, '2024-06-04', 30.00, 'Credit Card');

INSERT INTO NetworkElement VALUES 
(5001, 'North Zone', 'Tower', 'Primary North Tower'),
(5002, 'South Zone', 'Switch', 'Main South Switch'),
(5003, 'East Zone', 'Tower', 'Backup East Tower');

INSERT INTO UsageNetworkMapping VALUES 
(6001, 2001, 5001),
(6002, 2002, 5002),
(6003, 2003, 5003),
(6004, 2004, 5001);

INSERT INTO SupportTicket VALUES 
(7001, 1, '2024-06-05', 'Network Issue', 'Call drops frequently.', 'Open', NULL),
(7002, 2, '2024-06-06', 'Billing Query', 'Why was I overcharged?', 'Resolved', '2024-06-07'),
(7003, 3, '2024-06-07', 'Data Issue', 'High data usage reported.', 'Closed', '2024-06-09');

-- Complex Sub-queries and Joins
-- Customer Information Retrieval
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    c.Email,
    c.PhoneNumber,
    sp.PlanName,
    sp.PlanType,
    sp.MonthlyFee
FROM 
    Customer c
JOIN Subscription s ON c.CustomerID = s.CustomerID
JOIN ServicePlan sp ON s.PlanID = sp.PlanID
WHERE s.IsActive = TRUE;

-- Service Plan Management
SELECT 
    sp.PlanName,
	sp.PlanType,
    COUNT(s.SubscriptionID) AS TotalSubscribers
FROM 
    ServicePlan sp
LEFT JOIN Subscription s ON sp.PlanID = s.PlanID
GROUP BY sp.PlanName, sp.PlanType;

-- Usage History Analysis
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    u.UsageDate,
    SUM(u.CallDuration) AS TotalCallMinutes,
    SUM(u.SMSCount) AS TotalSMS,
    SUM(u.DataUsed) AS TotalDataMB
FROM 
    Customer c
JOIN Subscription s ON c.CustomerID = s.CustomerID
JOIN `Usage` u ON s.SubscriptionID = u.SubscriptionID
GROUP BY c.CustomerID, u.UsageDate;

-- Billing Details
SELECT 
    b.BillID,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    b.BillingDate,
    b.TotalAmount,
    b.Status
FROM 
    Billing b
JOIN Subscription s ON b.SubscriptionID = s.SubscriptionID
JOIN Customer c ON s.CustomerID = c.CustomerID;

-- Network Performance Indicator
SELECT 
    ne.ElementID,
    ne.Type,
    ne.Region,
    COUNT(unm.UsageID) AS UsageEvents
FROM 
    NetworkElement ne
LEFT JOIN UsageNetworkMapping unm ON ne.ElementID = unm.ElementID
GROUP BY ne.ElementID;

-- Monthly Bill Calculation
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    SUM(b.TotalAmount) AS TotalJuneBill
FROM 
    Customer c
JOIN Subscription s ON c.CustomerID = s.CustomerID
JOIN Billing b ON s.SubscriptionID = b.SubscriptionID
WHERE 
    MONTH(b.BillingDate) = 6 AND YEAR(b.BillingDate) = 2024
GROUP BY c.CustomerID;

-- High-Value Customers Based on Usage
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    SUM(u.CallDuration) AS TotalCallMinutes,
    SUM(u.DataUsed) AS TotalDataMB
FROM 
    Customer c
JOIN Subscription s ON c.CustomerID = s.CustomerID
JOIN `Usage` u ON s.SubscriptionID = u.SubscriptionID
GROUP BY c.CustomerID
HAVING SUM(u.CallDuration) > 500 OR SUM(u.DataUsed) > 1000;

-- Subquery: Most Recent Payment Per Customer
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS FullName,
    p.PaymentDate,
    p.AmountPaid
FROM 
    Customer c
JOIN Subscription s ON c.CustomerID = s.CustomerID
JOIN Billing b ON s.SubscriptionID = b.SubscriptionID
JOIN Payment p ON b.BillID = p.BillID
WHERE 
    p.PaymentDate = (
        SELECT MAX(p2.PaymentDate)
        FROM Payment p2
        JOIN Billing b2 ON p2.BillID = b2.BillID
        JOIN Subscription s2 ON b2.SubscriptionID = s2.SubscriptionID
        WHERE s2.CustomerID = c.CustomerID
    );
