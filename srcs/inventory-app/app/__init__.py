from flask import Flask
from flask_cors import CORS
from .config import Config
from .models import db
from .routes import api_bp

def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)
    
    # Initialisation des extensions
    db.init_app(app)
    CORS(app)
    
    # Enregistrement des blueprints
    app.register_blueprint(api_bp)
    
    # Création des tables
    with app.app_context():
        db.create_all()
    
    return app