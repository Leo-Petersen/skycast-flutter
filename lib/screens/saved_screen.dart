import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../services/firestore_service.dart';
import '../widgets/weather_card.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final _firestoreService = FirestoreService();
  Map<String, dynamic>? _selectedWeather;
  bool _loadingWeather = false;

  Future<void> _viewLocation(Map<String, dynamic> location) async {
    setState(() {
      _loadingWeather = true;
      _selectedWeather = null;
    });

    final weather = await WeatherService.getWeatherByCoords(
      lat: location['latitude'],
      lon: location['longitude'],
      city: location['city'],
      country: location['country'],
    );

    setState(() {
      _selectedWeather = weather;
      _loadingWeather = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Locations'),
        leading: _selectedWeather != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _selectedWeather = null),
              )
            : null,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loadingWeather) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_selectedWeather != null) {
      return WeatherCard(
        weather: _selectedWeather!,
        firestoreService: _firestoreService,
      );
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _firestoreService.getSavedLocations(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final locations = snapshot.data ?? [];

        if (locations.isEmpty) {
          return const Center(
            child: Text(
              'No saved locations yet.\nSearch for a city and tap the bookmark icon!',
              textAlign: TextAlign.center,
            ),
          );
        }

        return ListView.separated(
          itemCount: locations.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final loc = locations[i];
            return ListTile(
              leading: const Icon(Icons.location_on),
              title: Text(loc['city']),
              subtitle: Text(loc['country']),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove',
                onPressed: () => _firestoreService.removeLocation(loc['city']),
              ),
              onTap: () => _viewLocation(loc),
            );
          },
        );
      },
    );
  }
}