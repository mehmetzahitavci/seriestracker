import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/dao/series_dao_impl.dart';
import 'business/series_service.dart';
import 'ui/state/series_provider.dart';
import 'router/app_router.dart';

void main() {
  final seriesDao = SeriesDaoImpl();

  final seriesService = SeriesService(seriesDao);

  runApp(
    ChangeNotifierProvider(
      create: (context) => SeriesProvider(seriesService),
      child: const SeriesTrackerApp(),
    ),
  );
}

class SeriesTrackerApp extends StatelessWidget {
  const SeriesTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Series Tracker',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      routerConfig: AppRouter.router,
    );
  }
}
