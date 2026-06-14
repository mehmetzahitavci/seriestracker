import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../state/series_provider.dart';
import '../widgets/custom_network_image.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Series'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      Provider.of<SeriesProvider>(context, listen: false).setSearchQuery(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search series...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Consumer<SeriesProvider>(
                  builder: (context, provider, child) {
                    return PopupMenuButton<SortOption>(
                      icon: const Icon(Icons.sort, color: Colors.indigo),
                      tooltip: 'Sort Series',
                      onSelected: (SortOption result) {
                        provider.setSortOption(result);
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<SortOption>>[
                        const PopupMenuItem<SortOption>(
                          value: SortOption.recentlyUpdated,
                          child: Text('Recently Updated'),
                        ),
                        const PopupMenuItem<SortOption>(
                          value: SortOption.titleAZ,
                          child: Text('Title (A-Z)'),
                        ),
                        const PopupMenuItem<SortOption>(
                          value: SortOption.titleZA,
                          child: Text('Title (Z-A)'),
                        ),
                        const PopupMenuItem<SortOption>(
                          value: SortOption.progressLowHigh,
                          child: Text('Progress (Low to High)'),
                        ),
                        const PopupMenuItem<SortOption>(
                          value: SortOption.progressHighLow,
                          child: Text('Progress (High to Low)'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: Consumer<SeriesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final displayedSeries = provider.filteredSeries;

          if (displayedSeries.isEmpty) {
            return const Center(
              child: Text(
                'No series found.\nAdjust your search or add a new one!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: displayedSeries.length,
            itemBuilder: (context, index) {
              final series = displayedSeries[index];
              final double progress = series.totalEpisodes > 0 ? series.currentEpisode / series.totalEpisodes : 0.0;
              final bool isCompleted = series.currentEpisode >= series.totalEpisodes;

              return Dismissible(
                key: ValueKey(series.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white, size: 32),
                ),
                confirmDismiss: (direction) async {
                  HapticFeedback.heavyImpact();
                  return await showDialog(
                    context: context,
                    builder: (BuildContext ctx) {
                      return AlertDialog(
                        title: const Text('Delete Series?'),
                        content: Text('Are you sure you want to remove "${series.title}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Delete', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      );
                    },
                  );
                },
                onDismissed: (direction) {
                  provider.deleteSeries(series.id!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${series.title} deleted.'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.redAccent,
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
                          color: isCompleted ? Colors.green : Colors.indigo,
                          width: 6,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 4),
                          leading: CustomNetworkImage(
                            imageUrl: series.imageUrl,
                            width: 50,
                            height: 75,
                          ),
                          title: Text(
                            series.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              isCompleted ? 'Completed ' : 'Episodes: ${series.currentEpisode} / ${series.totalEpisodes}',
                              style: TextStyle(
                                color: isCompleted ? Colors.green.shade700 : Colors.grey.shade700,
                                fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'I watched an episode!',
                                icon: const Icon(Icons.add_circle),
                                color: isCompleted ? Colors.grey : Colors.indigo,
                                iconSize: 28,
                                splashRadius: 24,
                                splashColor: Colors.indigo.withValues(alpha: 0.3),
                                onPressed: isCompleted ? null : () {
                                  HapticFeedback.mediumImpact();
                                  final updatedSeries = series.copyWith(
                                    currentEpisode: series.currentEpisode + 1,
                                  );
                                  provider.updateSeries(updatedSeries);
                                },
                              ),
                              IconButton(
                                tooltip: 'Toggle Favorite',
                                icon: Icon(
                                  series.isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: series.isFavorite ? Colors.redAccent : Colors.grey.shade400,
                                ),
                                splashRadius: 24,
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  final updatedSeries = series.copyWith(
                                    isFavorite: !series.isFavorite,
                                  );
                                  provider.updateSeries(updatedSeries);
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            context.push('/detail/${series.id}');
                          },
                        ),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey.shade200,
                          color: isCompleted ? Colors.green : Colors.indigo,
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/form'),
        tooltip: 'Add Custom Series',
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}