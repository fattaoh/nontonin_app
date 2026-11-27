import 'dart:convert';

import 'package:http/http.dart' as http;

enum MovieCategory {
  popular('movie/popular', 'Populer'),
  nowPlaying('movie/now_playing', 'Sedang tayang'),
  topRated('movie/top_rated', 'Rating tertinggi'),
  upcoming('movie/upcoming', 'Segera tayang');

  const MovieCategory(this.path, this.label);

  final String path;
  final String label;
}

class TmdbService {
  TmdbService(this._accessToken, {http.Client? client})
    : _client = client ?? http.Client();

  final String _accessToken;
  final http.Client _client;

  Future<List<MovieSummary>> fetchMovies(MovieCategory category) {
    return _fetchMovies(
      Uri.https('api.themoviedb.org', '/3/${category.path}', {
        'language': 'id-ID',
        'page': '1',
      }),
    );
  }

  Future<List<MovieSummary>> searchMovies(String query) {
    return _fetchMovies(
      Uri.https('api.themoviedb.org', '/3/search/movie', {
        'query': query,
        'language': 'id-ID',
        'include_adult': 'false',
        'page': '1',
      }),
    );
  }

  Future<List<MovieSummary>> _fetchMovies(Uri uri) async {
    if (_accessToken.trim().isEmpty) {
      throw StateError('TMDB_READ_ACCESS_TOKEN belum diatur di file .env.');
    }

    final response = await _client.get(
      uri,
      headers: {
        'Authorization': 'Bearer $_accessToken',
        'accept': 'application/json',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('TMDB mengembalikan HTTP ${response.statusCode}.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List<dynamic>;
    return results
        .map((item) => MovieSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

class MovieSummary {
  const MovieSummary({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
  });

  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final DateTime? releaseDate;

  factory MovieSummary.fromJson(Map<String, dynamic> json) {
    final releaseDateString = json['release_date'] as String?;
    return MovieSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Tanpa judul',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      releaseDate: releaseDateString == null || releaseDateString.isEmpty
          ? null
          : DateTime.tryParse(releaseDateString),
    );
  }
}
