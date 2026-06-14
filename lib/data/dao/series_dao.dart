import '../models/series.dart';

abstract class SeriesDao {
  Future<int> insertSeries(Series series);
  Future<List<Series>> getAllSeries();
  Future<int> updateSeries(Series series);
  Future<int> deleteSeries(int id);
}
