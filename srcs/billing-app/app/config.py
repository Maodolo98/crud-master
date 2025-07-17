import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    # Base de données
    DB_HOST = os.getenv('BILLING_DB_HOST', 'localhost')
    DB_PORT = os.getenv('BILLING_DB_PORT', '5432')
    DB_NAME = os.getenv('BILLING_DB_NAME', 'billing_db')
    DB_USER = os.getenv('DB_USER', 'postgres')
    DB_PASSWORD = os.getenv('DB_PASSWORD', 'password')
    
    # Configuration SQLAlchemy
    SQLALCHEMY_DATABASE_URI = f'postgresql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}'
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    
    # RabbitMQ
    RABBITMQ_HOST = os.getenv('RABBITMQ_HOST', 'localhost')
    RABBITMQ_PORT = int(os.getenv('RABBITMQ_PORT', '5672'))
    RABBITMQ_USER = os.getenv('RABBITMQ_USER', 'guest')
    RABBITMQ_PASSWORD = os.getenv('RABBITMQ_PASSWORD', 'guest')
    RABBITMQ_QUEUE = os.getenv('RABBITMQ_QUEUE', 'billing_queue')
    
    # API
    API_PORT = int(os.getenv('BILLING_API_PORT', '8081'))
    
    # Debug
    DEBUG = os.getenv('DEBUG', 'False').lower() == 'true'