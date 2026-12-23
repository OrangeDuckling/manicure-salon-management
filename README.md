# Manicure Salon Management System

A MySQL database and local Flask demo for booking salon appointments and tracking inventory. The database enforces booking rules and updates stock when a purchase order arrives.

## My contribution

I’m Antoni El Chartouni. I implemented the SQL component for this three-person LAU Database Systems project with Charbel Mansour and Anthony Mansour. The Flask interface is shared team work. My database work includes 20 tables, 20 triggers, an appointment summary view and reporting queries.

## Explore the SQL

- [Schema and triggers](Database/ManicureSalonDB_portable.sql) — look for `trg_appointment_no_double_booking_insert` and `trg_order_receive_stock` to see how the database checks appointments and updates inventory.
- [Appointment summary](Database/views.sql) joins clients and technicians to their appointments.
- [Demo queries](Database/demo_queries.sql) calculate service totals, show stock levels and demonstrate rollback. The commented overlap test should raise error 1644 on fresh demo data.

## Run locally

Use a disposable MySQL 8 instance. The dump drops and recreates tables in `manicuresalondb`. Never import it over an existing salon database. The demo has no admin authentication. Keep it on localhost and use fictional data only.

1. In MySQL Workbench run `Database/ManicureSalonDB_portable.sql`, then `Database/views.sql`. Run `Database/demo_shift.sql` once to add a shift for tomorrow because the original shifts are historical.
2. Configure a local database user with SELECT, INSERT and UPDATE permissions on the demo schema. Copy the environment template and enter those credentials in `Website/.env`. A blank Flask key generates a temporary key on startup.
3. From the repository root in Windows PowerShell, run the following commands, filling in the settings when the editor opens.

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r Website/requirements.txt
Copy-Item Website/.env.example Website/.env
notepad Website/.env
.\.venv\Scripts\python.exe Website/app.py
```

Open http://127.0.0.1:5000/ and book a service tomorrow at 10 AM. Check the appointment in the admin view. To see the stock trigger, run query Q3 before and after marking shipped order 3 as delivered. Compare the quantity in stock for each product with its ordered quantity.
