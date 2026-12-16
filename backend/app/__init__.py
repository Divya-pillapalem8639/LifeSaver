
from flask import Flask
from flask_cors import CORS
from flask_migrate import Migrate
from app.config import Config
from app.extentions import db


def create_app(test_config=None):

    app = Flask(__name__)

    app.config.from_object(Config)

    # Apply test configuration before initializing SQLAlchemy
    if test_config is not None:
        app.config.update(test_config)

    db.init_app(app)
    Migrate(app, db)

    CORS(
        app,
        resources={
            r"/api/*": {
                "origins": "http://127.0.0.1:5500"
            }
        }
    )

    @app.route("/")
    def home():
        return {
            "message": "Welcome to LifeSaver Backend",
            "status": "success"
        }

    from app.routes.health import health_bp
    from app.routes.donors import donors_bp
    from app.routes.database import database_bp
    from app.models.donor import Donor
    app.register_blueprint(health_bp)
    app.register_blueprint(donors_bp)
    app.register_blueprint(database_bp)

    return app
