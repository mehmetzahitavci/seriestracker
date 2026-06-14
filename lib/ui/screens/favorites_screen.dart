import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../state/series_provider.dart';
import '../widgets/custom_network_image.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: Consumer<SeriesProvider>(
        builder: (context, provider, child) {
          final favorites = provider.favoriteSeries;

          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text(
                    'No favorites yet.\nTap the ❤️ on a series to add some!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final series = favorites[index];
              final double progress = series.totalEpisodes > 0 ? series.currentEpisode / series.totalEpisodes : 0.0;
              final bool isCompleted = series.currentEpisode >= series.totalEpisodes;

              return Dismissible(
                key: ValueKey('fav_${series.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.heart_broken, color: Colors.white, size: 32),
                ),
                onDismissed: (direction) {
                  final updatedSeries = series.copyWith(isFavorite: false);
                  provider.updateSeries(updatedSeries);

                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${series.title} removed from favorites'),
                      behavior: SnackBarBehavior.floating,
                      action: SnackBarAction(
                        label: 'UNDO',
                        textColor: Colors.orangeAccent,
                        onPressed: () {
                          provider.updateSeries(series.copyWith(isFavorite: true));
                        },
                      ),
                    ),
                  );
                },
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: isCompleted ? 1 : 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: isCompleted ? Colors.green.shade50 : Colors.white,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: isCompleted ? Colors.green : Colors.redAccent,
                          width: 6,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 4),
                          leading: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CustomNetworkImage(
                                imageUrl: series.imageUrl,
                                width: 50,
                                height: 75,
                              ),
                              const Positioned(
                                top: -4,
                                right: -4,
                                child: CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Colors.white,
                                  child: Icon(Icons.favorite, color: Colors.red, size: 14),
                                ),
                              ),
                            ],
                          ),
                          title: Text(
                            series.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              isCompleted ? 'Completed 🎉' : 'Episodes: ${series.currentEpisode} / ${series.totalEpisodes}',
                              style: TextStyle(
                                color: isCompleted ? Colors.green.shade700 : Colors.grey.shade700,
                                fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                          trailing: const Padding(
                            padding: EdgeInsets.only(right: 8.0),
                            child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            context.push('/detail/${series.id}');
                          },
                        ),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey.shade200,
                          color: isCompleted ? Colors.green : Colors.redAccent,
                          minHeight: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}