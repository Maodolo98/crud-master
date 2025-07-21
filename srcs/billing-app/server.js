const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
require('dotenv').config();

const { sequelize } = require('./app/models');
const orderController = require('./app/controllers/orderController');
const rabbitmqConfig = require('./app/config/rabbitmq');

const app = express();
const PORT = process.env.BILLING_PORT || 8081;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// Logging middleware
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.url}`);
  next();
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'Billing API is running', timestamp: new Date().toISOString() });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('Billing API Error:', err);
  res.status(500).json({ error: 'Internal Server Error' });
});

// Synchronisation de la base de données et démarrage du serveur
sequelize.sync({ force: false })
  .then(() => {
    console.log('Database synchronized successfully');
    
    // Démarrage du serveur HTTP
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`Billing API running on port ${PORT}`);
    });
    
    // Démarrage du consumer RabbitMQ
    rabbitmqConfig.startConsumer();
  })
  .catch(err => {
    console.error('Failed to sync database:', err);
  });