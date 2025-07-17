from flask import Blueprint, request, jsonify
from sqlalchemy.exc import SQLAlchemyError
from .models import db, Movie

api_bp = Blueprint('api', __name__)

@api_bp.route('/api/movies', methods=['GET'])
def get_movies():
    """Récupère tous les films ou filtre par titre"""
    try:
        title_filter = request.args.get('title')
        
        if title_filter:
            movies = Movie.query.filter(Movie.title.ilike(f'%{title_filter}%')).all()
        else:
            movies = Movie.query.all()
        
        return jsonify({
            'movies': [movie.to_dict() for movie in movies],
            'count': len(movies)
        }), 200
        
    except SQLAlchemyError as e:
        return jsonify({'error': 'Database error occurred'}), 500

@api_bp.route('/api/movies', methods=['POST'])
def create_movie():
    """Crée un nouveau film"""
    try:
        data = request.get_json()
        
        if not data or 'title' not in data:
            return jsonify({'error': 'Title is required'}), 400
        
        movie = Movie(
            title=data['title'],
            description=data.get('description', '')
        )
        
        db.session.add(movie)
        db.session.commit()
        
        return jsonify({
            'message': 'Movie created successfully',
            'movie': movie.to_dict()
        }), 201
        
    except SQLAlchemyError as e:
        db.session.rollback()
        return jsonify({'error': 'Database error occurred'}), 500

@api_bp.route('/api/movies', methods=['DELETE'])
def delete_all_movies():
    """Supprime tous les films"""
    try:
        deleted_count = Movie.query.delete()
        db.session.commit()
        
        return jsonify({
            'message': f'Deleted {deleted_count} movies successfully'
        }), 200
        
    except SQLAlchemyError as e:
        db.session.rollback()
        return jsonify({'error': 'Database error occurred'}), 500

@api_bp.route('/api/movies/<int:movie_id>', methods=['GET'])
def get_movie(movie_id):
    """Récupère un film par son ID"""
    try:
        movie = Movie.query.get_or_404(movie_id)
        return jsonify({'movie': movie.to_dict()}), 200
        
    except Exception as e:
        return jsonify({'error': 'Movie not found'}), 404

@api_bp.route('/api/movies/<int:movie_id>', methods=['PUT'])
def update_movie(movie_id):
    """Met à jour un film par son ID"""
    try:
        movie = Movie.query.get_or_404(movie_id)
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        if 'title' in data:
            movie.title = data['title']
        if 'description' in data:
            movie.description = data['description']
        
        db.session.commit()
        
        return jsonify({
            'message': 'Movie updated successfully',
            'movie': movie.to_dict()
        }), 200
        
    except SQLAlchemyError as e:
        db.session.rollback()
        return jsonify({'error': 'Database error occurred'}), 500
    except Exception as e:
        return jsonify({'error': 'Movie not found'}), 404

@api_bp.route('/api/movies/<int:movie_id>', methods=['DELETE'])
def delete_movie(movie_id):
    """Supprime un film par son ID"""
    try:
        movie = Movie.query.get_or_404(movie_id)
        db.session.delete(movie)
        db.session.commit()
        
        return jsonify({
            'message': 'Movie deleted successfully',
            'movie': movie.to_dict()
        }), 200
        
    except SQLAlchemyError as e:
        db.session.rollback()
        return jsonify({'error': 'Database error occurred'}), 500
    except Exception as e:
        return jsonify({'error': 'Movie not found'}), 404

@api_bp.route('/health', methods=['GET'])
def health_check():
    """Point de contrôle de santé de l'API"""
    return jsonify({
        'status': 'healthy',
        'service': 'inventory-api'
    }), 200