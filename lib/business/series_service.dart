import '../data/dao/series_dao.dart';
import '../data/models/series.dart';

class SeriesService {
  final SeriesDao _seriesDao;

  SeriesService(this._seriesDao);

  Future<void> addSeries(Series series) async {
    if (series.title.trim().isEmpty) {
      throw Exception("Series title cannot be empty.");
    }
    if (series.totalEpisodes <= 0) {
      throw Exception("Total episodes must be greater than zero.");
    }
    await _seriesDao.insertSeries(series);
  }

  Future<List<Series>> getAllSeries() async {
    return await _seriesDao.getAllSeries();
  }

  Future<List<Series>> getFavoriteSeries() async {
    final allSeries = await _seriesDao.getAllSeries();
    return allSeries.where((series) => series.isFavorite).toList();
  }

  Future<void> updateSeries(Series series) async {
    if (series.currentEpisode > series.totalEpisodes) {
      throw Exception("Total watched episodes cannot be greater than total episodes.");
    }
    if (series.currentEpisode < 0) {
      throw Exception("Watched episodes number cannot be negative.");
    }
    await _seriesDao.updateSeries(series);
  }

  Future<void> deleteSeries(int id) async {
    await _seriesDao.deleteSeries(id);
  }
}
