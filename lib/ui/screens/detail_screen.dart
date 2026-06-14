import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../state/series_provider.dart';
import '../widgets/custom_network_image.dart';

class DetailScreen extends StatefulWidget {
  final int? seriesId;

  const DetailScreen({super.key, this.seriesId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  double _sliderValue = 0;
  bool _isInitialized = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SeriesProvider>(context);
    final seriesIndex = provider.seriesList.indexWhere((s) => s.id == widget.seriesId);

    if (seriesIndex == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Series not found.')),
      );
    }

    final series = provider.seriesList[seriesIndex];

    if (!_isInitialized) {
      _sliderValue = series.currentEpisode.toDouble();
      _isInitialized = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(series.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blueAccent),
            tooltip: 'Edit Series',
            onPressed: () => context.push('/form/${series.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            tooltip: 'Delete Series',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Series?'),
                  content: Text('Are you sure you want to remove "${series.title}" from your list?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        provider.deleteSeries(series.id!);
                        Navigator.pop(ctx);
                        context.pop();

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Series deleted.'), behavior: SnackBarBehavior.floating),
                        );
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomNetworkImage(
              imageUrl: series.imageUrl,
              width: 160,
              height: 240,
              borderRadius: 12,
            ),
            const SizedBox(height: 24),
            Text(
              series.title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            const Text(
              'Quick Set Episodes',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Text(
              '${_sliderValue.toInt()} / ${series.totalEpisodes}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _sliderValue,
              min: 0,
              max: series.totalEpisodes.toDouble(),
              divisions: series.totalEpisodes > 0 ? series.totalEpisodes : 1,
              label: _sliderValue.toInt().toString(),
              activeColor: Colors.indigo,
              onChanged: (value) {
                setState(() {
                  _sliderValue = value;
                });
              },
              onChangeEnd: (value) {
                final updatedSeries = series.copyWith(currentEpisode: value.toInt());
                provider.updateSeries(updatedSeries);
              },
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: series.currentEpisode == series.totalEpisodes ? null : () {
                  final updatedSeries = series.copyWith(currentEpisode: series.totalEpisodes);
                  provider.updateSeries(updatedSeries);
                  setState(() {
                    _sliderValue = series.totalEpisodes.toDouble();
                  });
                },
                icon: const Icon(Icons.done_all),
                label: const Text('Mark as Completed', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: series.currentEpisode == series.totalEpisodes ? Colors.grey : Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}