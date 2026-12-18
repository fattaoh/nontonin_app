# Nontonin

A Flutter movie discovery app powered by TMDB.

## Run locally

Create a `.env.json` file in the project root (it is git-ignored) with your
TMDB Read Access Token:

```json
{
  "TMDB_READ_ACCESS_TOKEN": "your_read_access_token"
}
```

Run the app with the token supplied at build time:

```sh
flutter run --dart-define-from-file=.env.json
```

Native builds use this token directly, so it can be extracted from a released
app. Do not use a production TMDB token in a native client.

## Deploy to Vercel

1. Import this repository into Vercel.
2. In the Vercel project settings, add the environment variable
   `TMDB_READ_ACCESS_TOKEN` with your TMDB Read Access Token.
3. Use the repository root as the project root. `vercel.json` configures the
   Flutter web build and publishes `build/web`.

The web app sends movie requests to the `/api/movies` Vercel Function. The
function reads the token from Vercel's server-side environment, so it is not
included in the Flutter web bundle. For local web development, use
`vercel dev` after installing the Vercel CLI and configuring the same
environment variable.
