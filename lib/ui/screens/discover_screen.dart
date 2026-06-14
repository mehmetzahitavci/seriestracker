import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/mock_data.dart';
import '../state/series_provider.dart';
import '../widgets/custom_network_image.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Shows'),
      ),
      body: Consumer<SeriesProvider>(
        builder: (context, provider, child) {
          return ListView.builder(
            itemCount: catalogSeries.length,
            itemBuilder: (context, index) {
              final series = catalogSeries[index];
              final isAlreadyAdded = provider.seriesList.any((s) => s.title == series.title);

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CustomNetworkImage(
                    imageUrl: series.imageUrl,
                    width: 50,
                    height: 75,
                  ),
                  title: Text(
                    series.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${series.totalEpisodes} Episodes'),
                  trailing: isAlreadyAdded
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.add_circle_outline, color: Colors.indigo),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (ctx) => Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomNetworkImage(
                              imageUrl: series.imageUrl,
                              width: double.infinity,
                              height: 200,
                              borderRadius: 12,
                              alignment: Alignment.topCenter,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              series.title,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${series.totalEpisodes} Episodes in total',
                              style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              series.description,
                              style: const TextStyle(fontSize: 16, height: 1.5),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: isAlreadyAdded ? null : () {
                                  provider.addSeries(series);
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('${series.title} added!'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                icon: Icon(isAlreadyAdded ? Icons.check : Icons.add),
                                label: Text(
                                  isAlreadyAdded ? 'Already in My Series' : 'Add to My Series',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  backgroundColor: isAlreadyAdded ? Colors.grey.shade300 : Colors.indigo,
                                  foregroundColor: isAlreadyAdded ? Colors.grey.shade700 : Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}