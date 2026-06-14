import 'package:sqflite/sqflite.dart';
import '../models/series.dart';
import '../database/database_helper.dart';
import 'series_dao.dart';

class SeriesDaoImpl extends SeriesDao {
  final dbHelper = DatabaseHelper.instance;

  @override
  Future<int> insertSeries(Series series) async {
    final db = await dbHelper.database;
    return await db.insert(
        'series',
        series.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace
    );
  }

  @override
  Future<List<Series>> getAllSeries() async {
    final db = await dbHelper.database;
    final result = await db.query('series');

    return result.map((map) => Series.fromMap(map)).toList();
  }

  @override
  Future<int> updateSeries(Series series) async {
    final db = await dbHelper.database;
    return await db.update(
      'series',
      series.toMap(),
      where: 'id = ?',
      whereArgs: [series.id],
    );
  }

  @override
  Future<int> deleteSeries(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      'series',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
