class Series {
  final int? id;
  final String title;
  final int currentEpisode;
  final int totalEpisodes;
  final bool isFavorite;
  final String description;
  final String imageUrl;
  final int lastUpdated;

  Series({
    this.id,
    required this.title,
    required this.currentEpisode,
    required this.totalEpisodes,
    this.isFavorite = false,
    this.description = "",
    this.imageUrl = "",
    this.lastUpdated = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'currentEpisode': currentEpisode,
      'totalEpisodes': totalEpisodes,
      'isFavorite': isFavorite ? 1 : 0,
      'description': description,
      'imageUrl': imageUrl,
      'lastUpdated': lastUpdated,
    };
  }

  factory Series.fromMap(Map<String, dynamic> map) {
    return Series(
      id: map['id'],
      title: map['title'],
      currentEpisode: map['currentEpisode'],
      totalEpisodes: map['totalEpisodes'],
      isFavorite: map['isFavorite'] == 1,
      description: map['description'] ?? "",
      imageUrl: map['imageUrl'] ?? "",
      lastUpdated: map['lastUpdated'] ?? 0,
    );
  }

  Series copyWith({
    int? id,
    String? title,
    int? currentEpisode,
    int? totalEpisodes,
    bool? isFavorite,
    String? description,
    String? imageUrl,
    int? lastUpdated,
  }) {
    return Series(
      id: id ?? this.id,
      title: title ?? this.title,
      currentEpisode: currentEpisode ?? this.currentEpisode,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      isFavorite: isFavorite ?? this.isFavorite,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}