-- Run once on the demo database to open tomorrow for bookings.
USE manicuresalondb;
START TRANSACTION;
INSERT INTO shift (shiftDate, startTime, endTime, managerTermID)
VALUES (CURRENT_DATE + INTERVAL 1 DAY, '09:00:00', '17:00:00', 1);
SET @demo_shift = LAST_INSERT_ID();
INSERT INTO works_shift (employeeID, shiftID)
SELECT employeeID, @demo_shift FROM nail_technician;
COMMIT;
