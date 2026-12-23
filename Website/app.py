
import os
from datetime import date, datetime

from dotenv import load_dotenv
from flask import Flask, flash, redirect, render_template, request, url_for
import pymysql
from pymysql.cursors import DictCursor

load_dotenv()
app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY") or os.urandom(32)


def connect():
    return pymysql.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=int(os.getenv("DB_PORT", "3306")),
        user=os.getenv("DB_USER", "root"),
        password=os.getenv("DB_PASSWORD", ""),
        database=os.getenv("DB_NAME", "manicuresalondb"),
        charset="utf8mb4",
        cursorclass=DictCursor,
        autocommit=False,
    )


def read_all(sql, params=()):
    con = connect()
    try:
        with con.cursor() as cur:
            cur.execute(sql, params)
            return cur.fetchall()
    finally:
        con.close()


@app.get("/")
def index():
    return redirect(url_for("customer"))


@app.route("/customer", methods=["GET", "POST"])
def customer():
    if request.method == "POST":
        con = None
        try:
            client_id = int(request.form["client_id"])
            technician_id = int(request.form["technician_id"])
            service_id = int(request.form["service_id"])
            chosen_date = request.form["date"]
            chosen_time = request.form["time"]
            parking_id = (int(request.form["parking_id"])
                          if request.form.get("parking_id") else None)
            start_time = datetime.strptime(chosen_time, "%H:%M").time()
            booking_date = date.fromisoformat(chosen_date)
            if booking_date < date.today():
                raise ValueError("Please choose today or a future date.")

            con = connect()
            with con.cursor() as cur:
                cur.execute("SELECT duration FROM service WHERE serviceID = %s",
                            (service_id,))
                service = cur.fetchone()
                if not service:
                    raise ValueError("Please select a valid service.")
                duration = service["duration"]

                # A technician must be working for the entire appointment.
                cur.execute("""
                    SELECT 1 FROM works_shift w
                    JOIN shift s ON s.shiftID = w.shiftID
                    WHERE w.employeeID = %s AND s.shiftDate = %s
                      AND TIME_TO_SEC(%s) >= TIME_TO_SEC(s.startTime)
                      AND TIME_TO_SEC(%s) + %s * 60 <= TIME_TO_SEC(s.endTime)
                    LIMIT 1
                """, (technician_id, chosen_date, chosen_time,
                       chosen_time, duration))
                if not cur.fetchone():
                    raise ValueError("Technician is not scheduled for this full time slot.")

                # Unlike the table triggers, this checks overlapping durations.
                def has_overlap(field, value):
                    if field not in {"employeeID", "parkingID"}:
                        raise ValueError("Invalid overlap check")
                    cur.execute(f"""
                        SELECT a.appointmentID
                        FROM appointment a
                        JOIN includes i ON i.appointmentID = a.appointmentID
                        JOIN service s ON s.serviceID = i.serviceID
                        WHERE a.{field} = %s
                          AND a.appointmentDate = %s
                          AND a.status <> 'Cancelled'
                        GROUP BY a.appointmentID, a.appointmentTime
                        HAVING TIME_TO_SEC(%s) <
                               TIME_TO_SEC(a.appointmentTime) + SUM(s.duration) * 60
                           AND TIME_TO_SEC(a.appointmentTime) <
                               TIME_TO_SEC(%s) + %s * 60
                        LIMIT 1
                    """, (value, chosen_date, chosen_time, chosen_time, duration))
                    return cur.fetchone() is not None

                if has_overlap("employeeID", technician_id):
                    raise ValueError("Technician has an overlapping appointment.")
                if parking_id is not None:
                    cur.execute("SELECT 1 FROM parking_space WHERE parkingID = %s AND isActive = 1",
                                (parking_id,))
                    if not cur.fetchone():
                        raise ValueError("Please select an active parking space.")
                    if has_overlap("parkingID", parking_id):
                        raise ValueError("Parking space is occupied during that period.")

                # Two linked INSERTs form one transaction.
                cur.execute("""
                    INSERT INTO appointment
                    (appointmentDate, appointmentTime, status, employeeID, clientID, parkingID)
                    VALUES (%s, %s, 'Scheduled', %s, %s, %s)
                """, (chosen_date, chosen_time, technician_id, client_id, parking_id))
                appointment_id = cur.lastrowid
                cur.execute("INSERT INTO includes (appointmentID, serviceID) VALUES (%s, %s)",
                            (appointment_id, service_id))
            con.commit()
            flash(f"Appointment #{appointment_id} booked successfully!", "success")
            return redirect(url_for("customer"))
        except (ValueError, KeyError, pymysql.MySQLError) as exc:
            if con:
                con.rollback()
            flash(f"Booking unsuccessful: {exc}", "error")
        finally:
            if con:
                con.close()

    try:
        services = read_all("SELECT serviceID, serviceName, price, duration FROM service ORDER BY serviceID")
        technicians = read_all("""
            SELECT e.employeeID, CONCAT(e.firstName, ' ', e.lastName) AS fullName
            FROM employee e JOIN nail_technician n ON n.employeeID = e.employeeID
            ORDER BY e.firstName
        """)
        clients = read_all("""
            SELECT clientID, CONCAT(firstName, ' ', lastName) AS fullName
            FROM client ORDER BY firstName
        """)
        dates = read_all("""
            SELECT DISTINCT DATE_FORMAT(shiftDate, '%%Y-%%m-%%d') AS day
            FROM shift WHERE shiftDate >= CURRENT_DATE() ORDER BY day
        """)
        parking = read_all("""
            SELECT parkingID, spaceNumber FROM parking_space
            WHERE isActive = 1 ORDER BY spaceNumber
        """)
    except pymysql.MySQLError as exc:
        return render_template("error.html", message=str(exc)), 503
    return render_template("customer.html", services=services, technicians=technicians,
                           clients=clients, dates=dates, parking=parking)


@app.route("/admin", methods=["GET", "POST"])
def admin():
    if request.method == "POST":
        status = request.form.get("status")
        if status not in {"Scheduled", "Completed", "Cancelled", "No-Show"}:
            flash("Invalid status.", "error")
            return redirect(url_for("admin"))
        con = None
        try:
            appointment_id = int(request.form["appointment_id"])
            con = connect()
            with con.cursor() as cur:
                cur.execute("UPDATE appointment SET status = %s WHERE appointmentID = %s",
                            (status, appointment_id))
                if cur.rowcount != 1:
                    raise ValueError("Appointment not found or status unchanged.")
            con.commit()
            flash("Appointment status updated.", "success")
        except (ValueError, pymysql.MySQLError) as exc:
            if con:
                con.rollback()
            flash(str(exc), "error")
        finally:
            if con:
                con.close()
        return redirect(url_for("admin"))

    try:
        appointments = read_all("""
            SELECT a.appointmentID,
                   DATE_FORMAT(a.appointmentDate, '%%d %%b %%Y') AS bookingDate,
                   TIME_FORMAT(a.appointmentTime, '%%H:%%i') AS bookingTime,
                   CONCAT(c.firstName, ' ', c.lastName) AS clientName,
                   CONCAT(e.firstName, ' ', e.lastName) AS technicianName,
                   GROUP_CONCAT(s.serviceName ORDER BY s.serviceID SEPARATOR ', ') AS services,
                   SUM(s.price) AS totalPrice, a.status
            FROM appointment a
            JOIN client c ON c.clientID = a.clientID
            JOIN employee e ON e.employeeID = a.employeeID
            JOIN includes i ON i.appointmentID = a.appointmentID
            JOIN service s ON s.serviceID = i.serviceID
            GROUP BY a.appointmentID, a.appointmentDate, a.appointmentTime,
                     c.firstName, c.lastName, e.firstName, e.lastName, a.status
            ORDER BY a.appointmentDate, a.appointmentTime
        """)
    except pymysql.MySQLError as exc:
        return render_template("error.html", message=str(exc)), 503
    return render_template("admin.html", appointments=appointments)


@app.route("/inventory", methods=["GET", "POST"])
def inventory():
    if request.method == "POST":
        con = None
        try:
            order_id = int(request.form["order_id"])
            con = connect()
            with con.cursor() as cur:
                # Only Shipped orders can be received in this demo.
                cur.execute("""
                    UPDATE purchase_order SET status = 'Delivered'
                    WHERE purchaseOrderID = %s AND status = 'Shipped'
                """, (order_id,))
                if cur.rowcount != 1:
                    raise ValueError("Only shipped orders can be marked delivered.")
            con.commit()
            flash("Order delivered. MySQL trigger updated product stock.", "success")
        except (ValueError, pymysql.MySQLError) as exc:
            if con:
                con.rollback()
            flash(str(exc), "error")
        finally:
            if con:
                con.close()
        return redirect(url_for("inventory"))

    try:
        products = read_all("""
            SELECT productID, productName, quantityInStock, unitPrice
            FROM product ORDER BY productID
        """)
        orders = read_all("""
            SELECT p.purchaseOrderID, p.status, s.companyName AS supplier,
                   COALESCE(SUM(c.quantityOrdered * c.unitPurchasePrice), 0) AS totalCost
            FROM purchase_order p
            JOIN supplier s ON s.supplierID = p.supplierID
            LEFT JOIN contains c ON c.purchaseOrderID = p.purchaseOrderID
            GROUP BY p.purchaseOrderID, p.status, s.companyName
            ORDER BY p.purchaseOrderID
        """)
    except pymysql.MySQLError as exc:
        return render_template("error.html", message=str(exc)), 503
    return render_template("inventory.html", products=products, orders=orders)


if __name__ == "__main__":
    # Local use only; do not expose this demo app to the public Internet.
    app.run(host="127.0.0.1", port=5000, debug=False)
