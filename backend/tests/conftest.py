
import pytest

from app import create_app
from app.extentions import db
from app.models.donor import Donor


@pytest.fixture
def client():

    app = create_app({
        "TESTING": True,
        "SQLALCHEMY_DATABASE_URI": "sqlite://",
        "SQLALCHEMY_TRACK_MODIFICATIONS": False
    })

    with app.app_context():

        db.create_all()

        with app.test_client() as test_client:
            yield test_client

        db.session.remove()
        db.drop_all()
