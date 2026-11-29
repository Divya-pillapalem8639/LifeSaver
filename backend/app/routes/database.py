from flask import Blueprint
from sqlalchemy import text
from app.extentions import db

database_bp = Blueprint("database", __name__)

@database_bp.route("/api/db-health", methods=["GET"])
def database_health():

    try:
        db.session.execute(text("SELECT 1"))

        return {
            "status": "success",
            "message": "MySQL database connected successfully"
        }, 200

    except Exception:
        db.session.rollback()

        return {
            "status": "error",
            "message": "Database connection failed"
        }, 500