import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nontonin_app/main.dart';
import 'package:nontonin_app/services/tmdb_service.dart';

void main() {
  test('web service calls the same-origin movie proxy', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/movies');
      expect(request.url.queryParameters, {'category': 'popular'});
      expect(request.headers.containsKey('Authorization'), isFalse);
      return http.Response('{"results":[]}', 200);
    });

    await TmdbService.web(client: client).fetchMovies(MovieCategory.popular);
  });

  test('web service sends search queries to the movie proxy', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/movies');
      expect(request.url.queryParameters, {'query': 'Avengers: Doomsday'});
      expect(request.headers.containsKey('Authorization'), isFalse);
      return http.Response('{"results":[]}', 200);
    });

    await TmdbService.web(client: client).searchMovies('Avengers: Doomsday');
  });

  testWidgets('shows TMDB movies on the home screen', (tester) async {
    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer test-token');
      final isPopular = request.url.path.endsWith('/movie/popular');
      return http.Response(
        jsonEncode({
          'results': isPopular
              ? [
                  {
                    'id': 42,
                    'title': 'Film Contoh',
                    'overview': 'Sinopsis contoh',
                    'poster_path': null,
                    'backdrop_path': null,
                    'vote_average': 8.2,
                    'release_date': '2025-01-02',
                  },
                ]
              : [],
        }),
        200,
      );
    });

    await tester.pumpWidget(
      NontoninApp(service: TmdbService('test-token', client: client)),
    );
    await tester.pumpAndSettle();

    expect(find.text('NONTONIN'), findsOneWidget);
    expect(find.text('Film Contoh'), findsWidgets);

    await tester.tap(find.byTooltip('Simpan ke watchlist').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Film Contoh'), findsOneWidget);
  });
}
