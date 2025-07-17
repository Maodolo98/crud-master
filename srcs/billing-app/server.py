#!/usr/bin/env python3

from app import create_app
from app.config import Config

if __name__ == '__main__':
    app = create_app()
    
    print(f"💳 Billing API starting on port {Config.API_PORT}")
    print(f"📊 Database: {Config.SQLALCHEMY_DATABASE_URI}")
    print(f"🐰 RabbitMQ: {Config.RABBITMQ_HOST}:{Config.RABBITMQ_PORT}")
    print(f"📬 Queue: {Config.RABBITMQ_QUEUE}")
    print(f"🔧 Debug mode: {Config.DEBUG}")
    
    app.run(
        host='0.0.0.0',
        port=Config.API_PORT,
        debug=Config.DEBUG
    )