require('dotenv').config();

module.exports = {
  database: {
    host: process.env.DB_HOST_BILLING,
    port: process.env.DB_PORT,
    username: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME_BILLING,
    dialect: 'postgres'
  },
  rabbitmq: {
    host: process.env.RABBITMQ_HOST,
    port: process.env.RABBITMQ_PORT,
    username: process.env.RABBITMQ_USER,
    password: process.env.RABBITMQ_PASSWORD,
    queue: process.env.RABBITMQ_QUEUE
  },
  server: {
    port: process.env.BILLING_PORT || 8081,
    host: '0.0.0.0'
  }
};