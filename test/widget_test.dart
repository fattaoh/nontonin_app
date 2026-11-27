import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nontonin_app/main.dart';
import 'package:nontonin_app/services/tmdb_service.dart';

void main() {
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
