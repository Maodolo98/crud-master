import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    # Base de données
    DB_HOST = os.getenv('INVENTORY_DB_HOST', 'localhost')
    DB_PORT = os.getenv('INVENTORY_DB_PORT', '5432')
    DB_NAME = os.getenv('INVENTORY_DB_NAME', 'movies_db')
    DB_USER = os.getenv('DB_USER', 'postgres')
    DB_PASSWORD = os.getenv('DB_PASSWORD', 'password')
    
    # Configuration SQLAlchemy
    SQLALCHEMY_DATABASE_URI = f'postgresql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}'
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    
    # API
    API_PORT = int(os.getenv('INVENTORY_API_PORT', '8080'))
    
    # Debug
    DEBUG = os.getenv('DEBUG', 'False').lower() == 'true'