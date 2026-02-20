import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../data/local_catalog.dart';
import '../models/movie.dart';

class MovieService {
  MovieService._();
  static final MovieService instance = MovieService._();

  bool get hasApiKey => tmdbApiKey.isNotEmpty;

  Future<List<Movie>> _get(String path) async {
    if (!hasApiKey) return [];
    final uri = Uri.parse('$tmdbBaseUrl$path');
    final url = uri.query.isEmpty
        ? Uri.parse('$uri?api_key=$tmdbApiKey')
        : Uri.parse('$uri&api_key=$tmdbApiKey');
    try {
      final res = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => http.Response('', 408),
      );
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>?;
      final list = data?['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => Movie.fromJson(e as Map<String, dynamic>))
          .where((m) => m.title.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Movie>> getTrending() async {
    if (!hasApiKey) return Future.value(LocalCatalog.trending);
    return _get('/trending/movie/day');
  }

  Future<List<Movie>> getPopular() async {
    if (!hasApiKey) return Future.value(LocalCatalog.popular);
    return _get('/movie/popular');
  }

  Future<List<Movie>> getTopRated() async {
    if (!hasApiKey) return Future.value(LocalCatalog.popular);
    return _get('/movie/top_rated');
  }

  Future<List<Movie>> getNowPlaying() async {
    if (!hasApiKey) return Future.value(LocalCatalog.trending);
    return _get('/movie/now_playing');
  }

  Future<List<Movie>> getAction() async {
    if (!hasApiKey) return Future.value(LocalCatalog.action);
    return _get('/discover/movie?with_genres=28');
  }

  Future<List<Movie>> getComedy() async {
    if (!hasApiKey) return Future.value(LocalCatalog.comedy);
    return _get('/discover/movie?with_genres=35');
  }

  Future<List<Movie>> getDrama() async {
    if (!hasApiKey) return Future.value(LocalCatalog.drama);
    return _get('/discover/movie?with_genres=18');
  }
}
