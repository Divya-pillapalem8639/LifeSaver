from app.extentions import db


class Donor(db.Model):

    __tablename__ = "donors"

    donor_id = db.Column(
        db.Integer,
        primary_key=True,
        autoincrement=True
    )

    name = db.Column(db.String(100), nullable=False)

    age = db.Column(db.Integer, nullable=False)

    gender = db.Column(db.String(30), nullable=False)

    blood_group = db.Column(db.String(3), nullable=False)

    phone = db.Column(db.String(15), nullable=False)

    email = db.Column(db.String(120), nullable=False)

    city = db.Column(db.String(100), nullable=False)

    address = db.Column(db.Text, nullable=False)

    availability = db.Column(
        db.Boolean,
        nullable=False,
        default=True
    )

        created_at = db.Column(
        db.TIMESTAMP,
        nullable=True,
        server_default=db.func.current_timestamp()
    )

    def to_dict(self):

        return {
            "id": self.donor_id,
            "name": self.name,
            "age": self.age,
            "blood_group": self.blood_group,
            "city": self.city
        }
