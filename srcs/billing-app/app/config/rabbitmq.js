const amqp = require('amqplib');
const orderController = require('../controllers/orderController');

class RabbitMQConfig {
  constructor() {
    this.connection = null;
    this.channel = null;
    this.queue = process.env.RABBITMQ_QUEUE;
  }

  async connect() {
    try {
      const connectionString = `amqp://${process.env.RABBITMQ_USER}:${process.env.RABBITMQ_PASSWORD}@${process.env.RABBITMQ_HOST}:${process.env.RABBITMQ_PORT}`;
      this.connection = await amqp.connect(connectionString);
      this.channel = await this.connection.createChannel();
      
      await this.channel.assertQueue(this.queue, { durable: true });
      
      console.log('Connected to RabbitMQ successfully');
      return true;
    } catch (error) {
      console.error('Failed to connect to RabbitMQ:', error);
      return false;
    }
  }

  async startConsumer() {
    const maxRetries = 5;
    let retries = 0;
    
    while (retries < maxRetries) {
      try {
        const connected = await this.connect();
        if (!connected) {
          throw new Error('Failed to connect to RabbitMQ');
        }

        // Configuration du consumer
        this.channel.prefetch(1);
        
        console.log('Waiting for messages in billing_queue...');
        
        this.channel.consume(this.queue, async (message) => {
          if (message) {
            try {
              const content = message.content.toString();
              console.log('Received message:', content);
              
              const orderData = JSON.parse(content);
              await orderController.processOrder(orderData);
              
              this.channel.ack(message);
              console.log('Message processed and acknowledged');
              
            } catch (error) {
              console.error('Error processing message:', error);
              this.channel.nack(message, false, true);
            }
          }
        });
        
        break; // Sortir de la boucle si connexion réussie
        
      } catch (error) {
        retries++;
        console.error(`RabbitMQ connection attempt ${retries} failed:`, error);
        
        if (retries < maxRetries) {
          console.log(`Retrying in 5 seconds...`);
          await new Promise(resolve => setTimeout(resolve, 5000));
        } else {
          console.error('Max retries reached. RabbitMQ consumer not started.');
        }
      }
    }
  }

  async close() {
    try {
      if (this.channel) await this.channel.close();
      if (this.connection) await this.connection.close();
    } catch (error) {
      console.error('Error closing RabbitMQ connection:', error);
    }
  }
}

module.exports = new RabbitMQConfig();