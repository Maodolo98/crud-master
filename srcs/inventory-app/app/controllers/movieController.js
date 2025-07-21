const { Movie } = require('../models');
const { Op } = require('sequelize');

const movieController = {
  // GET /api/movies - Récupérer tous les films
  async getAllMovies(req, res) {
    try {
      const { title } = req.query;
      let whereClause = {};
      
      if (title) {
        whereClause.title = {
          [Op.iLike]: `%${title}%`
        };
      }
      
      const movies = await Movie.findAll({ where: whereClause });
      res.json(movies);
    } catch (error) {
      console.error('Error fetching movies:', error);
      res.status(500).json({ error: 'Failed to fetch movies' });
    }
  },

  // GET /api/movies/:id - Récupérer un film par ID
  async getMovieById(req, res) {
    try {
      const { id } = req.params;
      const movie = await Movie.findByPk(id);
      
      if (!movie) {
        return res.status(404).json({ error: 'Movie not found' });
      }
      
      res.json(movie);
    } catch (error) {
      console.error('Error fetching movie:', error);
      res.status(500).json({ error: 'Failed to fetch movie' });
    }
  },

  // POST /api/movies - Créer un nouveau film
  async createMovie(req, res) {
    try {
      const { title, description } = req.body;
      
      if (!title || !description) {
        return res.status(400).json({ 
          error: 'Title and description are required' 
        });
      }
      
      const movie = await Movie.create({ title, description });
      res.status(201).json(movie);
    } catch (error) {
      console.error('Error creating movie:', error);
      res.status(500).json({ error: 'Failed to create movie' });
    }
  },

  // PUT /api/movies/:id - Modifier un film
  async updateMovie(req, res) {
    try {
      const { id } = req.params;
      const { title, description } = req.body;
      
      const movie = await Movie.findByPk(id);
      if (!movie) {
        return res.status(404).json({ error: 'Movie not found' });
      }
      
      await movie.update({ title, description });
      res.json(movie);
    } catch (error) {
      console.error('Error updating movie:', error);
      res.status(500).json({ error: 'Failed to update movie' });
    }
  },

  // DELETE /api/movies/:id - Supprimer un film
  async deleteMovie(req, res) {
    try {
      const { id } = req.params;
      const movie = await Movie.findByPk(id);
      
      if (!movie) {
        return res.status(404).json({ error: 'Movie not found' });
      }
      
      await movie.destroy();
      res.json({ message: 'Movie deleted successfully' });
    } catch (error) {
      console.error('Error deleting movie:', error);
      res.status(500).json({ error: 'Failed to delete movie' });
    }
  },

  // DELETE /api/movies - Supprimer tous les films
  async deleteAllMovies(req, res) {
    try {
      const deletedCount = await Movie.destroy({ where: {} });
      res.json({ 
        message: 'All movies deleted successfully', 
        deletedCount 
      });
    } catch (error) {
      console.error('Error deleting all movies:', error);
      res.status(500).json({ error: 'Failed to delete all movies' });
    }
  }
};

module.exports = movieController;