import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/series.dart';
import '../state/series_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: Consumer<SeriesProvider>(
        builder: (context, provider, child) {
          final allSeries = provider.seriesList;

          if (allSeries.isEmpty) {
            return const Center(
              child: Text(
                'No data to show yet.\nStart tracking some series!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final totalSeries = allSeries.length;
          final completedSeries = allSeries.where((s) => s.totalEpisodes > 0 && s.currentEpisode >= s.totalEpisodes).length;
          final notStartedSeries = allSeries.where((s) => s.currentEpisode == 0).length;
          final watchingSeries = totalSeries - completedSeries - notStartedSeries;

          final totalWatchedEpisodes = allSeries.fold<int>(0, (sum, s) => sum + s.currentEpisode);
          final totalEpisodesAll = allSeries.fold<int>(0, (sum, s) => sum + s.totalEpisodes);

          final double overallProgress = totalEpisodesAll > 0 ? totalWatchedEpisodes / totalEpisodesAll : 0.0;
          final int percent = (overallProgress * 100).toInt();

          final List<Series> sortedByWatched = List.from(allSeries)
            ..sort((a, b) => b.currentEpisode.compareTo(a.currentEpisode));
          final top3Watched = sortedByWatched.take(3).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '📊 Your Viewing Stats',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Overall Progress',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
                            ),
                            Text(
                              '$percent%',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: overallProgress,
                            minHeight: 12,
                            backgroundColor: Colors.grey.shade200,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$totalWatchedEpisodes / $totalEpisodesAll episodes watched',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildGridCard('Total', totalSeries.toString(), '📚', Colors.blue),
                    _buildGridCard('Completed', completedSeries.toString(), '🏆', Colors.orange),
                    _buildGridCard('Watching', watchingSeries.toString(), '▶️', Colors.green),
                    _buildGridCard('Not Started', notStartedSeries.toString(), '⏳', Colors.grey),
                  ],
                ),
                const SizedBox(height: 24),

                if (top3Watched.isNotEmpty && top3Watched.first.currentEpisode > 0) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                    child: Text(
                      'Top Watched',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: top3Watched.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final series = top3Watched[index];
                        final progress = series.totalEpisodes > 0 ? series.currentEpisode / series.totalEpisodes : 0.0;

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      series.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '${series.currentEpisode}/${series.totalEpisodes}',
                                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey.shade200,
                                  color: progress >= 1.0 ? Colors.green : Colors.indigo,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGridCard(String title, String count, String emoji, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(
              count,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}