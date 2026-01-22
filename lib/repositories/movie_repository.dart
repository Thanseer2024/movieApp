import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie_app/models/movie.dart';
import 'package:movie_app/models/movie_details.dart';

class MovieRepository {
  final String _baseUrl = 'https://omdbapi.com/';
  final String _apiKey = '9bad7d02'; // Replace with a valid API Key

  Future<List<Movie>> fetchMovies(String query, int page) async {
    final response = await http.get(
      Uri.parse('$_baseUrl?apikey=$_apiKey&s=$query&page=$page'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['Response'] == 'True') {
        final List<dynamic> results = data['Search'];
        return results.map((e) => Movie.fromJson(e)).toList();
      } else {
        throw Exception(data['Error'] ?? 'Failed to load movies');
      }
    } else {
      throw Exception('Failed to connect to API');
    }
  }

  Future<MovieDetails> fetchMovieDetails(String imdbID) async {
    final response = await http.get(
      Uri.parse('$_baseUrl?apikey=$_apiKey&i=$imdbID&plot=full'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['Response'] == 'True') {
        return MovieDetails.fromJson(data);
      } else {
        throw Exception(data['Error'] ?? 'Failed to load details');
      }
    } else {
      throw Exception('Failed to connect to API');
    }
  }
}
