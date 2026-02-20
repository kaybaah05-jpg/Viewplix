class Movie {
  const Movie({
    required this.id,
    required this.title,
    this.posterPath,
    this.backdropPath,
    this.overview,
    this.voteAverage,
    this.imageSeed,
    this.cast,
    this.releaseDate,
    this.popularity,
  });

  final int id;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String? overview;
  final double? voteAverage;
  /// When set, poster/backdrop use Picsum (no API key).
  final String? imageSeed;
  final List<Map<String, String>>? cast;
  final String? releaseDate;
  final double? popularity;

  factory Movie.fromJson(Map<String, dynamic> json) {
    List<Map<String, String>>? parsedCast;
    if (json['cast'] is List) {
      parsedCast = (json['cast'] as List)
          .take(8)
          .map((c) => {
            'name': (c['name'] as String?) ?? 'Unknown',
            'character': (c['character'] as String?) ?? 'Unknown Role',
          })
          .toList();
    }

    return Movie(
      id: json['id'] as int,
      title: (json['title'] ?? json['name'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: json['overview'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      imageSeed: json['image_seed'] as String?,
      cast: parsedCast,
      releaseDate: json['release_date'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble(),
    );
  }

  String posterUrl([String size = 'w500']) {
    if (posterPath != null && posterPath!.isNotEmpty) {
      return 'https://image.tmdb.org/t/p/$size$posterPath';
    }
    if (imageSeed != null && imageSeed!.isNotEmpty) {
      return 'https://picsum.photos/seed/$imageSeed/300/450';
    }
    return '';
  }

  String backdropUrl([String size = 'w780']) {
    if (backdropPath != null && backdropPath!.isNotEmpty) {
      return 'https://image.tmdb.org/t/p/$size$backdropPath';
    }
    if (imageSeed != null && imageSeed!.isNotEmpty) {
      return 'https://picsum.photos/seed/$imageSeed/780/439';
    }
    return '';
  }

  bool get hasImage =>
      (posterPath != null && posterPath!.isNotEmpty) ||
      (imageSeed != null && imageSeed!.isNotEmpty);
}
