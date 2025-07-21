const express = require('express');
const amqp = require('amqplib');
const { createInventoryProxy } = require('./proxy');

const router = express.Router();

// Proxy pour l'API Inventory
router.use('/movies', createInventoryProxy());

// Route pour l'API Billing (RabbitMQ)
router.post('/billing', async (req, res) => {
  try {
    const { user_id, number_of_items, total_amount } = req.body;
    
    // Validation des données
    if (!user_id || !number_of_items || !total_amount) {
      return res.status(400).json({ 
        error: 'Missing required fields: user_id, number_of_items, total_amount' 
      });
    }

    // Connexion à RabbitMQ
    const connection = await amqp.connect(`amqp://${process.env.RABBITMQ_USER}:${process.env.RABBITMQ_PASSWORD}@${process.env.RABBITMQ_HOST}:${process.env.RABBITMQ_PORT}`);
    const channel = await connection.createChannel();
    
    const queue = process.env.RABBITMQ_QUEUE;
    await channel.assertQueue(queue, { durable: true });
    
    // Envoi du message
    const message = JSON.stringify({
      user_id: user_id.toString(),
      number_of_items: number_of_items.toString(),
      total_amount: total_amount.toString()
    });
    
    channel.sendToQueue(queue, Buffer.from(message), { persistent: true });
    
    console.log(`Message sent to billing queue: ${message}`);
    
    await channel.close();
    await connection.close();
    
    res.json({ 
      success: true, 
      message: 'Order sent to billing service',
      data: { user_id, number_of_items, total_amount }
    });
    
  } catch (error) {
    console.error('Billing Error:', error);
    res.status(500).json({ error: 'Failed to process billing request' });
  }
});

module.exports = router;