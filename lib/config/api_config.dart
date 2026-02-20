/// TMDB API key. Get a free key at https://www.themoviedb.org/settings/api
/// Set via: flutter run --dart-define=TMDB_API_KEY=your_key
const String tmdbApiKey = String.fromEnvironment(
  'TMDB_API_KEY',
  defaultValue: '', // Replace with your key for quick testing, or run with --dart-define
);

const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';
