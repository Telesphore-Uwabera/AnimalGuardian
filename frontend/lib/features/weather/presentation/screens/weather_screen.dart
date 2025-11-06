import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/weather_provider.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherProvider);
    final weatherNotifier = ref.read(weatherProvider.notifier);
    final weather = weatherState.weather ?? {};

    // Listen to errors
    ref.listen(weatherProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => weatherNotifier.loadWeather(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => weatherNotifier.loadWeather(),
        child: weatherState.isLoading && weather.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current Weather
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      weather['location'] ?? 'Nyagatare',
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      DateFormat('MMMM dd, yyyy').format(DateTime.now()),
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                                Icon(
                                  _getWeatherIcon(weather['condition'] ?? 'Sunny'),
                                  size: 48,
                                  color: Colors.orange,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${weather['temperature'] ?? 28}°C',
                                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      weather['condition'] ?? 'Sunny',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    Text(
                                      'High: ${weather['high'] ?? 30}° / Low: ${weather['low'] ?? 15}°',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Weather Details
                    Text(
                      'Details',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            _WeatherDetailRow(
                              icon: Icons.water_drop,
                              label: 'Humidity',
                              value: '${weather['humidity'] ?? 65}%',
                            ),
                            const Divider(),
                            _WeatherDetailRow(
                              icon: Icons.air,
                              label: 'Wind Speed',
                              value: '${weather['wind_speed'] ?? 12} km/h',
                            ),
                            const Divider(),
                            _WeatherDetailRow(
                              icon: Icons.compress,
                              label: 'Pressure',
                              value: '${weather['pressure'] ?? 1013} hPa',
                            ),
                            const Divider(),
                            _WeatherDetailRow(
                              icon: Icons.visibility,
                              label: 'Visibility',
                              value: '${weather['visibility'] ?? 10} km',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Health Alerts
                    if (weather['alerts'] != null && (weather['alerts'] as List).isNotEmpty) ...[
                      Text(
                        'Health Alerts',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...((weather['alerts'] as List).map((alert) {
                        return Card(
                          color: Colors.orange.withOpacity(0.1),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        alert['type']?.toString().toUpperCase() ?? 'Alert',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange,
                                        ),
                                      ),
                                      Text(
                                        alert['message'] ?? '',
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList()),
                      const SizedBox(height: 16),
                    ],
                    
                    // 7-Day Forecast
                    Text(
                      '7-Day Forecast',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: weather['forecast'] != null 
                            ? (weather['forecast'] as List).length 
                            : 7,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          if (weather['forecast'] != null) {
                            final forecast = (weather['forecast'] as List)[index];
                            return ListTile(
                              leading: Icon(
                                _getWeatherIcon(forecast['condition'] ?? 'Sunny'),
                                color: _getWeatherIconColor(forecast['condition'] ?? 'Sunny'),
                              ),
                              title: Text(forecast['day'] ?? 'Day ${index + 1}'),
                              trailing: Text(
                                '${forecast['high'] ?? 28}° / ${forecast['low'] ?? 15}°',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }
                          // Fallback to default
                          final days = ['Today', 'Tomorrow', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          final temps = ['28°/18°', '30°/20°', '25°/16°', '27°/19°', '29°/21°', '26°/17°', '24°/15°'];
                          return ListTile(
                            leading: Icon(
                              Icons.wb_sunny,
                              color: Colors.orange,
                            ),
                            title: Text(days[index]),
                            trailing: Text(
                              temps[index],
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    final lower = condition.toLowerCase();
    if (lower.contains('sunny') || lower.contains('clear')) {
      return Icons.wb_sunny;
    } else if (lower.contains('cloud')) {
      return Icons.cloud;
    } else if (lower.contains('rain')) {
      return Icons.grain;
    } else if (lower.contains('storm')) {
      return Icons.thunderstorm;
    }
    return Icons.wb_sunny;
  }

  Color _getWeatherIconColor(String condition) {
    final lower = condition.toLowerCase();
    if (lower.contains('sunny') || lower.contains('clear')) {
      return Colors.orange;
    } else if (lower.contains('cloud')) {
      return Colors.grey;
    } else if (lower.contains('rain')) {
      return Colors.blue;
    } else if (lower.contains('storm')) {
      return Colors.purple;
    }
    return Colors.orange;
  }
}

class _WeatherDetailRow extends StatelessWidget {
  const _WeatherDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
