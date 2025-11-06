import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/livestock_provider.dart';
import '../../../../core/models/livestock_model.dart';
import 'add_livestock_screen.dart';
import 'livestock_detail_screen.dart';

class LivestockScreen extends ConsumerWidget {
  const LivestockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final livestockState = ref.watch(livestockProvider);
    final livestockNotifier = ref.read(livestockProvider.notifier);

    // Listen to errors
    ref.listen(livestockProvider, (previous, next) {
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
        title: const Text('My Livestock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => livestockNotifier.loadLivestock(refresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => livestockNotifier.loadLivestock(refresh: true),
        child: livestockState.isLoading && livestockState.livestock.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : livestockState.livestock.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pets, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No livestock registered yet',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap + to add your first animal',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: livestockState.livestock.length + (livestockState.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == livestockState.livestock.length) {
                        // Load more indicator
                        if (livestockState.hasMore) {
                          livestockNotifier.loadMore();
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }

                      final animal = livestockState.livestock[index];
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(animal.status).withOpacity(0.2),
                            child: Icon(
                              Icons.pets,
                              color: _getStatusColor(animal.status),
                            ),
                          ),
                          title: Text(animal.displayName),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${animal.livestockType?.name ?? "Unknown"}${animal.breed != null ? " • ${animal.breed!.name}" : ""}',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              if (animal.ageMonths != null)
                                Text(
                                  'Age: ${animal.ageMonths! ~/ 12} years ${animal.ageMonths! % 12} months',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              if (animal.weightKg != null)
                                Text(
                                  'Weight: ${animal.weightKg!.toStringAsFixed(1)} kg',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(animal.status),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  animal.status.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => LivestockDetailScreen(
                                  livestockId: animal.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddLivestockScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _getStatusColor(LivestockStatus status) {
    switch (status) {
      case LivestockStatus.healthy:
        return Colors.green;
      case LivestockStatus.sick:
        return Colors.red;
      case LivestockStatus.pregnant:
        return Colors.purple;
      case LivestockStatus.inHeat:
        return Colors.orange;
      case LivestockStatus.deceased:
        return Colors.grey;
      case LivestockStatus.sold:
        return Colors.blue;
    }
  }
}

// Placeholder screens for livestock features
class AddLivestockScreen extends ConsumerWidget {
  const AddLivestockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Livestock'),
      ),
      body: const Center(
        child: Text('Add Livestock Screen - Coming Soon'),
      ),
    );
  }
}

class LivestockDetailScreen extends ConsumerWidget {
  const LivestockDetailScreen({
    super.key,
    required this.livestockId,
  });

  final String livestockId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Livestock Details'),
      ),
      body: Center(
        child: Text('Livestock Detail Screen - ID: $livestockId'),
      ),
    );
  }
}

class HealthRecordScreen extends ConsumerWidget {
  const HealthRecordScreen({
    super.key,
    required this.livestockId,
  });

  final String livestockId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records'),
      ),
      body: Center(
        child: Text('Health Records Screen - Livestock ID: $livestockId'),
      ),
    );
  }
}
