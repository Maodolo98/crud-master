const { Order } = require('../models');

const orderController = {
  // Traiter une commande depuis RabbitMQ
  async processOrder(orderData) {
    try {
      const { user_id, number_of_items, total_amount } = orderData;
      
      if (!user_id || !number_of_items || !total_amount) {
        throw new Error('Missing required fields in order data');
      }
      
      const order = await Order.create({
        user_id: user_id.toString(),
        number_of_items: number_of_items.toString(),
        total_amount: total_amount.toString()
      });
      
      console.log('Order created successfully:', order.toJSON());
      return order;
      
    } catch (error) {
      console.error('Error processing order:', error);
      throw error;
    }
  },

  // Récupérer toutes les commandes (pour debug/monitoring)
  async getAllOrders(req, res) {
    try {
      const orders = await Order.findAll();
      res.json(orders);
    } catch (error) {
      console.error('Error fetching orders:', error);
      res.status(500).json({ error: 'Failed to fetch orders' });
    }
  },

  // Récupérer une commande par ID
  async getOrderById(req, res) {
    try {
      const { id } = req.params;
      const order = await Order.findByPk(id);
      
      if (!order) {
        return res.status(404).json({ error: 'Order not found' });
      }
      
      res.json(order);
    } catch (error) {
      console.error('Error fetching order:', error);
      res.status(500).json({ error: 'Failed to fetch order' });
    }
  }
};

module.exports = orderController;