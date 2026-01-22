import 'package:flutter/material.dart';
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/models/movie_details.dart';
import 'package:movie_app/repositories/movie_repository.dart';

class MovieProvider with ChangeNotifier {
  final MovieRepository _repository = MovieRepository();

  // Search Data
  List<Movie> _movies = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  String _currentQuery = '';
  bool _hasMore = true;

  // Home Screen Data
  List<Movie> _trendingMovies = [];
  List<Movie> _upcomingMovies = [];
  bool _isHomeLoading = false;

  // Getters
  List<Movie> get movies => _movies;
  List<Movie> get trendingMovies => _trendingMovies;
  List<Movie> get upcomingMovies => _upcomingMovies;
  bool get isLoading => _isLoading;
  bool get isHomeLoading => _isHomeLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;

  // Initialize Home Screen Data
  Future<void> fetchHomeScreenData() async {
    _isHomeLoading = true;
    notifyListeners();
    try {
      // Simulating Trending (e.g. Marvel movies)
      final trending = await _repository.fetchMovies('Marvel', 1);
      _trendingMovies = trending;

      // Simulating Upcoming (e.g. 2025 movies, or just a different query like 'Action')
      final upcoming = await _repository.fetchMovies('2025', 1);
      _upcomingMovies = upcoming;
    } catch (e) {
      debugPrint("Error fetching home data: $e");
    } finally {
      _isHomeLoading = false;
      notifyListeners();
    }
  }

  // Search Movies
  Future<void> searchMovies(String query, {bool isNewSearch = true}) async {
    if (isNewSearch) {
      _currentQuery = query;
      _currentPage = 1;
      _movies = [];
      _hasMore = true;
      _errorMessage = null;
    }

    if (!_hasMore || _currentQuery.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final newMovies = await _repository.fetchMovies(
        _currentQuery,
        _currentPage,
      );

      if (newMovies.isEmpty) {
        _hasMore = false;
      } else {
        _movies.addAll(newMovies);
        _currentPage++;
      }
      _errorMessage = null;
    } catch (e) {
      if (isNewSearch) {
        _errorMessage = e.toString();
      }
      if (!isNewSearch && _movies.isEmpty) {
        _errorMessage = e.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get Movie Details
  Future<MovieDetails?> getMovieDetails(String imdbID) async {
    try {
      return await _repository.fetchMovieDetails(imdbID);
    } catch (e) {
      return null;
    }
  }
}
