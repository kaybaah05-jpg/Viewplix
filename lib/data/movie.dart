class Movie {
  final int id;
  final String title;
  final String overview;
  final String imageSeed;
  final double voteAverage;
  final List<Map<String, String>> cast;

  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.imageSeed,
    required this.voteAverage,
    required this.cast,
  });
}