import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    # API Gateway
    API_GATEWAY_PORT = int(os.getenv('API_GATEWAY_PORT', '3000'))
    
    # Services URLs
    INVENTORY_API_URL = f"http://{os.getenv('INVENTORY_VM_IP', 'localhost')}:{os.getenv('INVENTORY_API_PORT', '8080')}"
    BILLING_API_URL = f"http://{os.getenv('BILLING_VM_IP', 'localhost')}:{os.getenv('BILLING_API_PORT', '8081')}"
    
    # RabbitMQ
    RABBITMQ_HOST = os.getenv('RABBITMQ_HOST', 'localhost')
    RABBITMQ_PORT = int(os.getenv('RABBITMQ_PORT', '5672'))
    RABBITMQ_USER = os.getenv('RABBITMQ_USER', 'guest')
    RABBITMQ_PASSWORD = os.getenv('RABBITMQ_PASSWORD', 'guest')
    RABBITMQ_QUEUE = os.getenv('RABB