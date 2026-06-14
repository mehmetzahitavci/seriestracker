import 'package:flutter/material.dart';
import '../../data/models/series.dart';
import '../../business/series_service.dart';

enum SortOption { recentlyUpdated, titleAZ, titleZA, progressLowHigh, progressHighLow }

class SeriesProvider extends ChangeNotifier {
  final SeriesService _service;

  List<Series> _seriesList = [];
  bool _isLoading = false;

  String _searchQuery = '';
  SortOption _sortBy = SortOption.recentlyUpdated;

  SeriesProvider(this._service) {
    loadSeries();
  }

  bool get isLoading => _isLoading;
  List<Series> get favoriteSeries => _seriesList.where((s) => s.isFavorite).toList();

  List<Series> get seriesList => _seriesList;

  List<Series> get filteredSeries {
    var list = _seriesList.where((s) {
      return s.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    list.sort((a, b) {
      switch (_sortBy) {
        case SortOption.recentlyUpdated:
          return b.lastUpdated.compareTo(a.lastUpdated);
        case SortOption.titleAZ:
          return a.title.compareTo(b.title);
        case SortOption.titleZA:
          return b.title.compareTo(a.title);
        case SortOption.progressLowHigh:
          final pA = a.totalEpisodes > 0 ? a.currentEpisode / a.totalEpisodes : 0;
          final pB = b.totalEpisodes > 0 ? b.currentEpisode / b.totalEpisodes : 0;
          return pA.compareTo(pB);
        case SortOption.progressHighLow:
          final pA = a.totalEpisodes > 0 ? a.currentEpisode / a.totalEpisodes : 0;
          final pB = b.totalEpisodes > 0 ? b.currentEpisode / b.totalEpisodes : 0;
          return pB.compareTo(pA);
      }
    });

    return list;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortBy = option;
    notifyListeners();
  }

  Future<void> loadSeries() async {
    _isLoading = true;
    notifyListeners();

    _seriesList = await _service.getAllSeries();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSeries(Series series) async {
    final timeStampedSeries = series.copyWith(lastUpdated: DateTime.now().millisecondsSinceEpoch);
    await _service.addSeries(timeStampedSeries);
    await loadSeries();
  }

  Future<void> updateSeries(Series series) async {
    final timeStampedSeries = series.copyWith(lastUpdated: DateTime.now().millisecondsSinceEpoch);
    await _service.updateSeries(timeStampedSeries);
    await loadSeries();
  }

  Future<void> deleteSeries(int id) async {
    await _service.deleteSeries(id);
    await loadSeries();
  }
}
