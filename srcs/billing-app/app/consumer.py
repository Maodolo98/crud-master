import pika
import json
import sys
import logging
from threading import Thread
from .models import db, Order
from .config import Config

class BillingConsumer:
    def __init__(self, app):
        self.app = app
        self.connection = None
        self.channel = None
        self.setup_logging()
        
    def setup_logging(self):
        logging.basicConfig(
            level=logging.INFO,
            format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
        )
        self.logger = logging.getLogger(__name__)
    
    def connect_to_rabbitmq(self):
        """Établit la connexion à RabbitMQ"""
        max_retries = 5
        retry_count = 0
        
        while retry_count < max_retries:
            try:
                credentials = pika.PlainCredentials(
                    Config.RABBITMQ_USER, 
                    Config.RABBITMQ_PASSWORD
                )
                
                parameters = pika.ConnectionParameters(
                    host=Config.RABBITMQ_HOST,
                    port=Config.RABBITMQ_PORT,
                    credentials=credentials
                )
                
                self.connection = pika.BlockingConnection(parameters)
                self.channel = self.connection.channel()
                
                # Déclaration de la queue
                self.channel.queue_declare(queue=Config.RABBITMQ_QUEUE, durable=True)
                
                self.logger.info(f"✅ Connected to RabbitMQ: {Config.RABBITMQ_HOST}:{Config.RABBITMQ_PORT}")
                return True
                
            except Exception as e:
                retry_count += 1
                self.logger.error(f"❌ Failed to connect to RabbitMQ (attempt {retry_count}/{max_retries}): {e}")
                if retry_count < max_retries:
                    import time
                    time.sleep(5)  # Attendre 5 secondes avant de réessayer
                else:
                    self.logger.error("❌ Max retries reached. Could not connect to RabbitMQ.")
                    return False
    
    def process_message(self, ch, method, properties, body):
        """Traite un message reçu de RabbitMQ"""
        try:
            # Décoder le message JSON
            message = json.loads(body.decode('utf-8'))
            self.logger.info(f"📨 Received message: {message}")
            
            # Valider les données requises
            required_fields = ['user_id', 'number_of_items', 'total_amount']
            for field in required_fields:
                if field not in message:
                    self.logger.error(f"❌ Missing required field: {field}")
                    ch.basic_ack(delivery_tag=method.delivery_tag)
                    return
            
            # Créer une nouvelle commande dans la base de données
            with self.app.app_context():
                order = Order(
                    user_id=str(message['user_id']),
                    number_of_items=int(message['number_of_items']),
                    total_amount=float(message['total_amount'])
                )
                
                db.session.add(order)
                db.session.commit()
                
                self.logger.info(f"✅ Order created successfully: {order.to_dict()}")
            
            # Acquitter le message
            ch.basic_ack(delivery_tag=method.delivery_tag)
            
        except json.JSONDecodeError as e:
            self.logger.error(f"❌ Invalid JSON format: {e}")
            ch.basic_ack(delivery_tag=method.delivery_tag)
        except ValueError as e:
            self.logger.error(f"❌ Invalid data type: {e}")
            ch.basic_ack(delivery_tag=method.delivery_tag)
        except Exception as e:
            self.logger.error(f"❌ Error processing message: {e}")
            # Ne pas acquitter le message en cas d'erreur de base de données
            ch.basic_nack(delivery_tag=method.delivery_tag, requeue=True)
    
    def start_consuming(self):
        """Démarre la consommation des messages"""
        if not self.connect_to_rabbitmq():
            self.logger.error("❌ Cannot start consuming - RabbitMQ connection failed")
            return
        
        # Configuration du consumer
        self.channel.basic_qos(prefetch_count=1)
        self.channel.basic_consume(
            queue=Config.RABBITMQ_QUEUE,
            on_message_callback=self.process_message
        )
        
        self.logger.info(f"🔄 Started consuming messages from queue: {Config.RABBITMQ_QUEUE}")
        
        try:
            self.channel.start_consuming()
        except KeyboardInterrupt:
            self.logger.info("🛑 Consumer stopped by user")
            self.channel.stop_consuming()
            self.connection.close()
    
    def start_in_thread(self):
        """Démarre le consumer dans un thread séparé"""
        consumer_thread = Thread(target=self.start_consuming, daemon=True)
        consumer_thread.start()
        self.logger.info("🚀 Billing consumer started in background thread")