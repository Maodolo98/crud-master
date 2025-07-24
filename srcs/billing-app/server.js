const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 8081;

app.use(cors());
app.use(express.json());

// Stockage en mémoire
let orders = [];
let nextId = 1;

// Health check
app.get('/health', (req, res) => {
  res.json({ 
    status: 'Billing API is running', 
    timestamp: new Date().toISOString() 
  });
});

// Simuler le traitement des commandes
app.post('/process-order', (req, res) => {
  const { user_id, number_of_items, total_amount } = req.body;
  
  const order = {
    id: nextId++,
    user_id,
    number_of_items,
    total_amount,
    created_at: new Date().toISOString()
  };
  
  orders.push(order);
  console.log('Order processed:', order);
  
  res.json({ success: true, order });
});

// Voir les commandes (pour debug)
app.get('/orders', (req, res) => {
  res.json(orders);
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Billing API running on port ${PORT}`);
});