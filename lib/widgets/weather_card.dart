import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class WeatherCard extends StatefulWidget {
  final Map<String, dynamic> weather;
  final FirestoreService firestoreService;

  const WeatherCard({
    super.key,
    required this.weather,
    required this.firestoreService,
  });

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  bool _isSaved = false;
  bool _savingInProgress = false;

  @override
  void initState() {
    super.initState();
    _checkSaved();
  }

  @override
  void didUpdateWidget(WeatherCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weather['city'] != widget.weather['city']) {
      _checkSaved();
    }
  }

  Future<void> _checkSaved() async {
    final saved =
        await widget.firestoreService.isLocationSaved(widget.weather['city']);
    if (mounted) setState(() => _isSaved = saved);
  }

  Future<void> _toggleSave() async {
    setState(() => _savingInProgress = true);
    if (_isSaved) {
      await widget.firestoreService.removeLocation(widget.weather['city']);
    } else {
      await widget.firestoreService.saveLocation(widget.weather);
    }
    setState(() {
      _isSaved = !_isSaved;
      _savingInProgress = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.weather;
    final icon = w['icon'] as IconData;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 6,
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // City name + bookmark button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w['city'],
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(
                            w['country'],
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                      _savingInProgress
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : IconButton(
                              icon: Icon(
                                _isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                size: 32,
                              ),
                              tooltip: _isSaved
                                  ? 'Remove from saved'
                                  : 'Save location',
                              onPressed: _toggleSave,
                            ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Big weather icon
                  Icon(icon, size: 90),
                  const SizedBox(height: 12),

                  // Temperature
                  Text(
                    '${(w['temperature'] as num).toStringAsFixed(0)}°F',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),

                  // Description
                  Text(
                    w['description'],
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 32),

                  // Stats row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat(
                        context,
                        Icons.thermostat,
                        'Feels Like',
                        '${(w['feels_like'] as num).toStringAsFixed(0)}°F',
                      ),
                      _stat(
                        context,
                        Icons.water_drop,
                        'Humidity',
                        '${w['humidity']}%',
                      ),
                      _stat(
                        context,
                        Icons.air,
                        'Wind',
                        '${(w['wind_speed'] as num).toStringAsFixed(0)} mph',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(
      BuildContext context, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 28),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}