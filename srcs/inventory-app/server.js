const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 8080;

app.use(cors());
app.use(express.json());

// Stockage en mémoire (pas de base de données)
let movies = [];
let nextId = 1;

// Health check
app.get('/health', (req, res) => {
  res.json({ 
    status: 'Inventory API is running', 
    timestamp: new Date().toISOString() 
  });
});

// GET /api/movies
app.get('/api/movies', (req, res) => {
  const { title } = req.query;
  let result = movies;
  
  if (title) {
    result = movies.filter(movie => 
      movie.title.toLowerCase().includes(title.toLowerCase())
    );
  }
  
  res.json(result);
});

// POST /api/movies
app.post('/api/movies', (req, res) => {
  const { title, description } = req.body;
  
  if (!title || !description) {
    return res.status(400).json({ error: 'Title and description are required' });
  }
  
  const movie = {
    id: nextId++,
    title,
    description,
    created_at: new Date().toISOString(),
    updated_at: new Date().toISOString()
  };
  
  movies.push(movie);
  res.status(201).json(movie);
});

// GET /api/movies/:id
app.get('/api/movies/:id', (req, res) => {
  const movie = movies.find(m => m.id === parseInt(req.params.id));
  if (!movie) {
    return res.status(404).json({ error: 'Movie not found' });
  }
  res.json(movie);
});

// PUT /api/movies/:id
app.put('/api/movies/:id', (req, res) => {
  const movie = movies.find(m => m.id === parseInt(req.params.id));
  if (!movie) {
    return res.status(404).json({ error: 'Movie not found' });
  }
  
  const { title, description } = req.body;
  if (title) movie.title = title;
  if (description) movie.description = description;
  movie.updated_at = new Date().toISOString();
  
  res.json(movie);
});

// DELETE /api/movies/:id
app.delete('/api/movies/:id', (req, res) => {
  const index = movies.findIndex(m => m.id === parseInt(req.params.id));
  if (index === -1) {
    return res.status(404).json({ error: 'Movie not found' });
  }
  
  movies.splice(index, 1);
  res.json({ message: 'Movie deleted successfully' });
});

// DELETE /api/movies
app.delete('/api/movies', (req, res) => {
  const count = movies.length;
  movies = [];
  nextId = 1;
  res.json({ message: 'All movies deleted successfully', deletedCount: count });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Inventory API running on port ${PORT}`);
});