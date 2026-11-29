
from flask import Blueprint, request
from sqlalchemy import func
from sqlalchemy.exc import SQLAlchemyError
import re

from app.extentions import db
from app.models.donor import Donor

donors_bp = Blueprint("donors", __name__)

VALID_BLOOD_GROUPS = [
    "A+", "A-", "B+", "B-",
    "AB+", "AB-", "O+", "O-"
]


# POST: Register a donor
@donors_bp.route("/api/donors", methods=["POST"])
def register_donor():

    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return {
            "status": "error",
            "message": "Request must contain valid JSON"
        }, 400

    name = data.get("name")
    age = data.get("age")
    gender = data.get("gender")
    blood_group = data.get("blood_group")
    phone = data.get("phone")
    email = data.get("email")
    city = data.get("city")
    address = data.get("address")
    availability = data.get("availability")

    required_fields = [
        name, gender, blood_group,
        phone, email, city, address
    ]

    if not all(required_fields) or age is None:
        return {
            "status": "error",
            "message": "All required fields must be provided"
        }, 400

    if not isinstance(name, str) or not name.strip():
        return {"status": "error", "message": "Invalid name"}, 400

    if isinstance(age, bool) or not isinstance(age, int):
        return {"status": "error", "message": "Age must be an integer"}, 400

    if age < 18 or age > 65:
        return {
            "status": "error",
            "message": "Age must be between 18 and 65"
        }, 400

    valid_genders = [
        "female", "male", "other", "prefer-not-to-say"
    ]

    if not isinstance(gender, str) or gender not in valid_genders:
        return {"status": "error", "message": "Invalid gender"}, 400

    if not isinstance(blood_group, str):
        return {"status": "error", "message": "Invalid blood group"}, 400

    blood_group = blood_group.strip().upper()

    if blood_group not in VALID_BLOOD_GROUPS:
        return {"status": "error", "message": "Invalid blood group"}, 400

    if not isinstance(phone, str) or not re.fullmatch(
        r"[6-9][0-9]{9}", phone.strip()
    ):
        return {
            "status": "error",
            "message": "Enter a valid 10-digit Indian mobile number"
        }, 400

    if not isinstance(email, str) or not re.fullmatch(
        r"[^@\s]+@[^@\s]+\.[^@\s]+", email.strip()
    ):
        return {"status": "error", "message": "Invalid email address"}, 400

    if not isinstance(city, str) or not city.strip():
        return {"status": "error", "message": "Invalid city"}, 400

    if not isinstance(address, str) or not address.strip():
        return {"status": "error", "message": "Invalid address"}, 400

    if not isinstance(availability, bool):
        return {
            "status": "error",
            "message": "Availability must be true or false"
        }, 400

    # Create SQLAlchemy donor object
    donor = Donor(
        name=name.strip(),
        age=age,
        gender=gender,
        blood_group=blood_group,
        phone=phone.strip(),
        email=email.strip().lower(),
        city=city.strip(),
        address=address.strip(),
        availability=availability
    )

    try:
        db.session.add(donor)
        db.session.commit()

        return {
            "status": "success",
            "message": "Donor registered successfully",
            "donor_id": donor.donor_id
        }, 201

    except SQLAlchemyError:
        db.session.rollback()

        return {
            "status": "error",
            "message": "Unable to register donor"
        }, 500


# GET: Retrieve and filter donors
@donors_bp.route("/api/donors", methods=["GET"])
def get_donors():

    blood_group = request.args.get("blood_group")
    city = request.args.get("city")

    query = Donor.query

    if blood_group:
        blood_group = blood_group.strip().upper()

        if blood_group not in VALID_BLOOD_GROUPS:
            return {
                "status": "error",
                "message": "Invalid blood group"
            }, 400

        query = query.filter(Donor.blood_group == blood_group)

    if city:
        city = city.strip()

        query = query.filter(
            func.lower(Donor.city) == city.lower()
        )

    try:
        donors = query.order_by(Donor.donor_id.asc()).all()

        public_donors = [
            donor.to_dict()
            for donor in donors
        ]

        return {
            "status": "success",
            "total_donors": len(public_donors),
            "donors": public_donors
        }, 200

    except SQLAlchemyError:
        db.session.rollback()

        return {
            "status": "error",
            "message": "Unable to retrieve donors"
        }, 500
