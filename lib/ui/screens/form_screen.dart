import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/series.dart';
import '../state/series_provider.dart';

class FormScreen extends StatefulWidget {
  final int? seriesId;

  const FormScreen({super.key, this.seriesId});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _totalEpController = TextEditingController();
  final _currentEpController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    if (widget.seriesId != null) {
      final provider = Provider.of<SeriesProvider>(context, listen: false);
      final existingSeries = provider.seriesList.firstWhere((s) => s.id == widget.seriesId);

      _titleController.text = existingSeries.title;
      _totalEpController.text = existingSeries.totalEpisodes.toString();
      _currentEpController.text = existingSeries.currentEpisode.toString();
      _descriptionController.text = existingSeries.description;
      _imageUrlController.text = existingSeries.imageUrl;
      _isFavorite = existingSeries.isFavorite;
    } else {
      _currentEpController.text = '0';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _totalEpController.dispose();
    _currentEpController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text.trim();
      final totalEp = int.parse(_totalEpController.text.trim());
      final currentEp = int.parse(_currentEpController.text.trim());
      final description = _descriptionController.text.trim();
      final imageUrl = _imageUrlController.text.trim();

      final provider = Provider.of<SeriesProvider>(context, listen: false);

      final series = Series(
        id: widget.seriesId,
        title: title,
        totalEpisodes: totalEp,
        currentEpisode: currentEp,
        isFavorite: _isFavorite,
        description: description,
        imageUrl: imageUrl,
      );

      if (widget.seriesId == null) {
        provider.addSeries(series);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Series created successfully!'), behavior: SnackBarBehavior.floating),
        );
      } else {
        provider.updateSeries(series);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Series updated!'), behavior: SnackBarBehavior.floating),
        );
      }

      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.seriesId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Series' : 'Add Custom Series'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Series Title *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tv),
              ),
              validator: (value) => value == null || value.trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _totalEpController,
              decoration: const InputDecoration(
                labelText: 'Total Episodes *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.format_list_numbered),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Required';
                final total = int.tryParse(value);
                if (total == null || total <= 0) return 'Must be greater than 0';
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _currentEpController,
              decoration: const InputDecoration(
                labelText: 'Current Episode',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.play_circle_outline),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Required';
                final current = int.tryParse(value);
                final total = int.tryParse(_totalEpController.text) ?? 0;

                if (current == null || current < 0) return 'Must be 0 or greater';
                if (current > total) return 'Cannot exceed total episodes';
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'Image URL (Optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.image),
                hintText: 'https://example.com/image.jpg',
              ),
              keyboardType: TextInputType.url,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final uri = Uri.tryParse(value);
                  if (uri == null || !uri.isAbsolute) return 'Enter a valid URL';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text('Mark as Favorite'),
              secondary: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : Colors.grey,
              ),
              value: _isFavorite,
              onChanged: (bool value) {
                setState(() {
                  _isFavorite = value;
                });
              },
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _saveForm,
              icon: const Icon(Icons.save),
              label: Text(
                isEditing ? 'Update Series' : 'Save Series',
                style: const TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}