 
from flask import Flask, render_template, request, redirect, url_for
from db import get_connection
import socket

app = Flask(__name__)

@app.route("/")
def dashboard():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM patients ORDER BY id DESC")
            patients = cur.fetchall()

    return render_template(
        "index.html",
        server=socket.gethostname(),
        patients=patients,
        total_patients=len(patients)
    )

@app.route("/register", methods=["GET", "POST"])
def register():
    if request.method == "POST":
        name = request.form["name"].strip()
        age = request.form.get("age", type=int)
        gender = request.form["gender"]
        department = request.form["department"]
        branch = request.form["branch"]

        if not name or len(name) > 100 or age is None or not 0 <= age <= 120:
            return "Invalid patient information", 400

        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO patients
                    (name, age, gender, department, branch)
                    VALUES (%s, %s, %s, %s, %s)
                    """,
                    (name, age, gender, department, branch)
                )

        return redirect(url_for("dashboard"))

    return render_template("register.html")

@app.route("/health")
def health():
    return {"status": "healthy"}, 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
