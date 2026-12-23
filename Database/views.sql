-- Optional view created after the baseline database export.
-- Run this file in MySQL Workbench after importing ManicureSalonDB_portable.sql.
USE manicuresalondb;

CREATE OR REPLACE VIEW v_appointment_summary AS
SELECT
    A.appointmentID,
    A.appointmentDate,
    A.appointmentTime,
    A.status,
    CONCAT(C.firstName, ' ', C.lastName) AS clientName,
    CONCAT(E.firstName, ' ', E.lastName) AS technicianName
FROM appointment A
JOIN client C ON A.clientID = C.clientID
JOIN employee E ON A.employeeID = E.employeeID;
