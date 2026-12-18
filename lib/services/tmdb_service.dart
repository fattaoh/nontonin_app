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
    : _client = client ?? http.Client(),
      _proxyEndpoint = null;

  final String _accessToken;
  final http.Client _client;
  final Uri? _proxyEndpoint;

  TmdbService.web({http.Client? client})
    : _accessToken = '',
      _client = client ?? http.Client(),
      _proxyEndpoint = Uri.base.resolve('/api/movies');

  Future<List<MovieSummary>> fetchMovies(MovieCategory category) {
    if (_proxyEndpoint != null) {
      return _fetchMovies(
        _proxyEndpoint.replace(queryParameters: {'category': category.name}),
      );
    }

    return _fetchMovies(
      Uri.https('api.themoviedb.org', '/3/${category.path}', {
        'language': 'id-ID',
        'page': '1',
      }),
    );
  }

  Future<List<MovieSummary>> searchMovies(String query) {
    if (_proxyEndpoint != null) {
      return _fetchMovies(
        _proxyEndpoint.replace(queryParameters: {'query': query}),
      );
    }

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
    if (_proxyEndpoint == null && _accessToken.trim().isEmpty) {
      throw StateError(
        'TMDB_READ_ACCESS_TOKEN belum diatur menggunakan --dart-define.',
      );
    }

    final headers = {'accept': 'application/json'};
    if (_proxyEndpoint == null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    final response = await _client.get(uri, headers: headers);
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
