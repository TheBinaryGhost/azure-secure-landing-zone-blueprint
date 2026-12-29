import os
from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector

app = Flask(__name__)
CORS(app)


def get_db_connection():
    """Open a MySQL connection using environment variables."""
    return mysql.connector.connect(
        host=os.environ.get("DB_HOST", "127.0.0.1"),
        user=os.environ.get("DB_USER", "appuser"),
        password=os.environ["DB_PASSWORD"],
        database=os.environ.get("DB_NAME", "appdb"),
    )


@app.route("/submit", methods=["POST"])
def submit_data():
    data = request.get_json(silent=True) or {}
    name = data.get("name", "").strip()
    email = data.get("email", "").strip()
    message = data.get("message", "").strip()

    if not (name and email and message):
        return jsonify({"error": "name, email, and message are required."}), 400

    db = get_db_connection()
    try:
        cursor = db.cursor()
        query = "INSERT INTO submissions (name, email, message) VALUES (%s, %s, %s)"
        cursor.execute(query, (name, email, message))
        db.commit()
        cursor.close()
    finally:
        db.close()

    return jsonify({"message": "Data inserted successfully."}), 200


if __name__ == "__main__":
    debug_mode = os.environ.get("FLASK_DEBUG", "false").lower() == "true"
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "5000")), debug=debug_mode)
