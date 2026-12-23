USE manicuresalondb;

-- Q1. Saved SQL VIEW, joining appointment / client / employee
SELECT * FROM v_appointment_summary
ORDER BY appointmentDate, appointmentTime;

-- Q2. Many-to-many JOIN + aggregation (one row per appointment)
SELECT A.appointmentID,
       GROUP_CONCAT(S.serviceName ORDER BY S.serviceID SEPARATOR ', ') AS services,
       SUM(S.price) AS totalPrice
FROM appointment A
JOIN includes I ON A.appointmentID = I.appointmentID
JOIN service S ON I.serviceID = S.serviceID
GROUP BY A.appointmentID
ORDER BY A.appointmentID;

-- Q3. Multiple JOINs: purchase orders and current inventory
SELECT PO.purchaseOrderID, PO.status,
       P.productName, C.quantityOrdered, P.quantityInStock
FROM purchase_order PO
JOIN contains C ON PO.purchaseOrderID = C.purchaseOrderID
JOIN product P ON C.productID = P.productID
ORDER BY PO.purchaseOrderID, P.productID;

-- Q4. Trigger rejection demonstration: EXPECTED ERROR 1644.
-- Run on its own when ready; MySQL should reject it because a manager
-- term already overlaps the proposed 2026-03-01 to 2026-06-01 interval.

INSERT INTO manager_term (startDate, endDate, employeeID)
VALUES ('2026-03-01', '2026-06-01', 2);

-- Q5. WHERE AND / OR selection
SELECT appointmentID, appointmentDate, appointmentTime, status
FROM appointment
WHERE appointmentDate >= '2026-12-07'
  AND (status = 'Scheduled' OR status = 'Completed')
ORDER BY appointmentDate, appointmentTime;

-- Q6. Transaction with temporary INSERT/DELETE and ROLLBACK
START TRANSACTION;
INSERT INTO client (firstName, lastName, phoneNumber)
VALUES ('Demo', 'Client', '70000000');
SET @demoClientID = LAST_INSERT_ID();
DELETE FROM client WHERE clientID = @demoClientID;
ROLLBACK;
