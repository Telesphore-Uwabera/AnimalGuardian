import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LivestockScreen extends ConsumerWidget {
  const LivestockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Livestock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: 10, // Mock data
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                child: Icon(
                  Icons.pets,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: Text('Cow #${index + 1}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Breed: Holstein • Age: ${2 + index} years'),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: index % 4 == 0 ? Colors.red : Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          index % 4 == 0 ? 'Sick' : 'Healthy',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Navigate to livestock detail
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to add livestock
        },
        child: const Icon(Icons.add),
      ),
    );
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
