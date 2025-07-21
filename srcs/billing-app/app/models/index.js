const Sequelize = require('sequelize');
const sequelize = require('../config/database');

const db = {};

// Import des modèles
const Order = require('./order')(sequelize, Sequelize.DataTypes);

db.Sequelize = Sequelize;
db.sequelize = sequelize;
db.Order = Order;

module.exports = db;