const Sequelize = require('sequelize');
const sequelize = require('../config/database');

const db = {};

// Import des modèles
const Movie = require('./movie')(sequelize, Sequelize.DataTypes);

db.Sequelize = Sequelize;
db.sequelize = sequelize;
db.Movie = Movie;

module.exports = db;