# Nontonin

A Flutter movie discovery app powered by TMDB.

## Setup

Create a `.env` file in the project root and add your TMDB Read Access Token:

```env
TMDB_READ_ACCESS_TOKEN=your_read_access_token
```

Run the app with `flutter run`. The home screen loads popular, now playing,
top-rated, and upcoming movies. Search and watchlist are available from the
bottom navigation bar.

The token is bundled with a Flutter client and can be extracted from a
released app. Use a backend to protect credentials in production, and rotate
any token that has been shared publicly.
