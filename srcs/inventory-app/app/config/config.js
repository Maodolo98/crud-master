require('dotenv').config();

module.exports = {
  database: {
    host: process.env.DB_HOST_INVENTORY,
    port: process.env.DB_PORT,
    username: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME_INVENTORY,
    dialect: 'postgres'
  },
  server: {
    port: process.env.INVENTORY_PORT || 8080,
    host: '0.0.0.0'
  }
};