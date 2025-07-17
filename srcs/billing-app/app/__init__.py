from flask import Flask
from flask_cors import CORS
from .config import Config
from .models import db
from .consumer import BillingConsumer

def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)
    
    # Initialisation des extensions
    db.init_app(app)
    CORS(app)
    
    # Création des tables
    with app.app_context():
        db.create_all()
    
    # Initialisation et démarrage du consumer RabbitMQ
    consumer = BillingConsumer(app)
    consumer.start_in_thread()
    
    # Routes pour le health check
    @app.route('/health', methods=['GET'])
    def health_check():
        return {
            'status': 'healthy',
            'service': 'billing-api'
        }, 200
    
    # Route pour visualiser les commandes (optionnel, pour debug)
    @app.route('/orders', methods=['GET'])
    def get_orders():
        from .models import Order
        orders = Order.query.all()
        return {
            'orders': [order.to_dict() for order in orders],
            'count': len(orders)
        }, 200
    
    return app